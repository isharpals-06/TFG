param([string]$Pack = '')

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$godot = Join-Path $projectRoot 'Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$driver = Join-Path $projectRoot 'tests\interrupted_save_driver.gd'
$arguments = '--headless --path "{0}" --script "{1}" --fixed-fps 60 --quit-after 6000' -f $projectRoot, $driver
if ($Pack) { $arguments += ' --main-pack "{0}"' -f (Resolve-Path -LiteralPath $Pack).Path }
$tempBase = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path.TrimEnd('\')
$testRoot = Join-Path $tempBase ('tfw-interrupted-save-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testRoot | Out-Null
$previous = @{}
foreach ($name in @('APPDATA','TFW_TEST_ISOLATED','TFW_SAVE_MODE','TFW_SAVE_STOP_PHASE','TFW_SAVE_READY_PATH')) {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}
$writer = $null
$verifier = $null
try {
    $env:TFW_TEST_ISOLATED = '1'
    foreach ($phase in @('temporary','rotated','promoted')) {
        $phaseRoot = Join-Path $testRoot $phase
        $env:APPDATA = Join-Path $phaseRoot 'appdata'
        New-Item -ItemType Directory -Path $env:APPDATA | Out-Null
        $env:TFW_SAVE_READY_PATH = Join-Path $phaseRoot 'ready.txt'
        $env:TFW_SAVE_STOP_PHASE = $phase
        $env:TFW_SAVE_MODE = 'write'
        $writerOut = Join-Path $phaseRoot 'writer-out.log'
        $writerErr = Join-Path $phaseRoot 'writer-err.log'
        $writer = Start-Process -FilePath $godot -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $writerOut -RedirectStandardError $writerErr
        $writerHandle = $writer.Handle
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while (-not (Test-Path -LiteralPath $env:TFW_SAVE_READY_PATH) -and -not $writer.HasExited -and $timer.ElapsedMilliseconds -lt 15000) {
            Start-Sleep -Milliseconds 20
            $writer.Refresh()
        }
        if ($writer.HasExited -or -not (Test-Path -LiteralPath $env:TFW_SAVE_READY_PATH)) {
            throw "Save writer did not reach $phase. Logs retained at $testRoot"
        }
        if ((Get-Content -LiteralPath $env:TFW_SAVE_READY_PATH -Raw) -ne $phase) { throw 'Unexpected save phase marker.' }
        # Terminate only the live child whose marker we just observed.
        $writer.Kill()
        if (-not $writer.WaitForExit(5000)) { throw 'Save writer did not terminate.' }
        $writer = $null
        $env:TFW_SAVE_MODE = 'verify'
        $verifyOut = Join-Path $phaseRoot 'verify-out.log'
        $verifyErr = Join-Path $phaseRoot 'verify-err.log'
        $verifier = Start-Process -FilePath $godot -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $verifyOut -RedirectStandardError $verifyErr
        $verifyHandle = $verifier.Handle
        if (-not $verifier.WaitForExit(30000)) { throw "Save recovery timed out at $phase. Logs retained at $testRoot" }
        $verifier.WaitForExit()
        $verifier.Refresh()
        $output = (Get-Content -LiteralPath $writerOut, $writerErr, $verifyOut, $verifyErr) -join "`n"
        if ($verifier.ExitCode -ne 0 -or $output -match '(?im)SCRIPT ERROR:|ERROR:|Parse Error' -or $output -notmatch "INTERRUPTED_SAVE_RECOVERY: PASS \($phase\)") {
            Write-Output $output
            throw "Interrupted save recovery failed at $phase. Logs retained at $testRoot"
        }
        $verifier = $null
        Write-Output "INTERRUPTED_SAVE_RECOVERY: PASS ($phase; writer terminated, fresh process restored Continue)"
    }
} finally {
    foreach ($child in @($writer,$verifier)) {
        if ($null -ne $child -and -not $child.HasExited) { $child.Kill(); $null = $child.WaitForExit(5000) }
    }
    foreach ($name in $previous.Keys) { [Environment]::SetEnvironmentVariable($name,$previous[$name],'Process') }
}
$resolved = (Resolve-Path -LiteralPath $testRoot).Path
if ((Split-Path -Parent $resolved) -ne $tempBase -or -not (Split-Path -Leaf $resolved).StartsWith('tfw-interrupted-save-')) {
    throw "Refusing to clean unexpected directory: $resolved"
}
Remove-Item -LiteralPath $resolved -Recurse -Force
Write-Output 'INTERRUPTED_SAVE_REGRESSION: PASS (3 forced terminations)'
