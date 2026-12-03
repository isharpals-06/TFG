param([string]$Pack = '')
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$godot = Join-Path $projectRoot 'Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe'
$driver = Join-Path $projectRoot 'tests\window_close_driver.gd'
$packArgument = if ($Pack) { ' --main-pack "{0}"' -f (Resolve-Path -LiteralPath $Pack).Path } else { '' }
$arguments = '--path "{0}" --script "{1}" --fixed-fps 60{2}' -f $projectRoot,$driver,$packArgument
$tempBase = (Resolve-Path -LiteralPath $env:TEMP).Path.TrimEnd('\')
$testRoot = Join-Path $tempBase ('tfw-window-close-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testRoot | Out-Null
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class ForgottenWorldCloseProbe {
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr window, out uint owner);
    [DllImport("user32.dll", SetLastError=true)] public static extern bool PostMessage(IntPtr window, uint message, IntPtr w, IntPtr l);
    public static bool IsOwnedWindow(IntPtr window, int processId) {
        uint owner;
        return window != IntPtr.Zero && GetWindowThreadProcessId(window,out owner) != 0 && owner == (uint)processId;
    }
}
'@

function Wait-ProbePhase($OwnedProcess, [string]$PhaseFile, [string]$ExpectedPhase) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while ($timer.Elapsed.TotalSeconds -lt 30) {
        if ($OwnedProcess.HasExited) { throw "Probe exited before $ExpectedPhase. Logs retained at $testRoot" }
        if ((Test-Path -LiteralPath $PhaseFile) -and (Get-Content -LiteralPath $PhaseFile -Raw) -eq $ExpectedPhase) { return }
        Start-Sleep -Milliseconds 50
    }
    throw "Timed out waiting for $ExpectedPhase. Logs retained at $testRoot"
}
function Send-OwnedClose($OwnedProcess, [string]$InfoFile) {
    $windowInfo = Get-Content -LiteralPath $InfoFile -Raw | ConvertFrom-Json
    $window = [IntPtr]::new([long]$windowInfo.handle)
    if ($windowInfo.process_id -ne $OwnedProcess.Id -or -not [ForgottenWorldCloseProbe]::IsOwnedWindow($window,$OwnedProcess.Id)) {
        throw "Invalid owned window handle ($($windowInfo.handle), process $($windowInfo.process_id), expected $($OwnedProcess.Id)). Logs retained at $testRoot"
    }
    if (-not [ForgottenWorldCloseProbe]::PostMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero)) {
        throw "Could not send WM_CLOSE to the owned probe window (Win32 $([Runtime.InteropServices.Marshal]::GetLastWin32Error())). Logs retained at $testRoot"
    }
}

$previousAppData = $env:APPDATA
$previousIsolation = $env:TFW_TEST_ISOLATED
$previousCase = $env:TFW_CLOSE_CASE
$ownedProcess = $null
try {
    $env:TFW_TEST_ISOLATED = '1'
    foreach ($mode in @('fresh','healthy','blocked')) {
        $caseData = Join-Path $testRoot $mode
        New-Item -ItemType Directory -Path $caseData | Out-Null
        $env:APPDATA = $caseData
        $env:TFW_CLOSE_CASE = $mode
        $stdout = Join-Path $testRoot ($mode + '-stdout.log')
        $stderr = Join-Path $testRoot ($mode + '-stderr.log')
        $ownedProcess = Start-Process -FilePath $godot -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
        $processHandle = $ownedProcess.Handle
        $userData = Join-Path $caseData 'Godot\app_userdata\The Forgotten World'
        $phaseFile = Join-Path $userData 'window_close_test_phase.txt'
        $windowInfoFile = Join-Path $userData 'window_close_native.json'
        Wait-ProbePhase $ownedProcess $phaseFile 'READY'
        Send-OwnedClose $ownedProcess $windowInfoFile
        if ($mode -eq 'blocked') {
            Wait-ProbePhase $ownedProcess $phaseFile 'BLOCKED'
            $obstruction = [IO.Path]::GetFullPath((Join-Path $userData 'forgotten_world_save.json.tmp'))
            if (-not $obstruction.StartsWith($caseData + '\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Unexpected obstruction path.' }
            Remove-Item -LiteralPath $obstruction
            Send-OwnedClose $ownedProcess $windowInfoFile
        }
        if (-not $ownedProcess.WaitForExit(30000)) { throw "Native close did not exit. Logs retained at $testRoot" }
        $ownedProcess.WaitForExit()
        $ownedProcess.Refresh()
        $output = (Get-Content -LiteralPath $stdout,$stderr) -join "`n"
        if ($ownedProcess.ExitCode -ne 0 -or $output -match '(?im)SCRIPT ERROR:|ERROR:|Parse Error') { throw "Native close failed. Logs retained at $testRoot`n$output" }
        if ($mode -eq 'fresh') {
            if (Test-Path -LiteralPath (Join-Path $userData 'forgotten_world_save.json')) { throw 'Fresh-title exit created an unexpected journey save.' }
        } else {
            $env:TFW_CLOSE_CASE = 'verify'
            $verifyOut = Join-Path $testRoot ($mode + '-verify-out.log')
            $verifyErr = Join-Path $testRoot ($mode + '-verify-err.log')
            $ownedProcess = Start-Process -FilePath $godot -ArgumentList ('--headless ' + $arguments) -WorkingDirectory $projectRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $verifyOut -RedirectStandardError $verifyErr
            $processHandle = $ownedProcess.Handle
            if (-not $ownedProcess.WaitForExit(30000)) { throw "Close verifier timed out. Logs retained at $testRoot" }
            $ownedProcess.WaitForExit()
            $ownedProcess.Refresh()
            $verification = (Get-Content -LiteralPath $verifyOut,$verifyErr) -join "`n"
            if ($ownedProcess.ExitCode -ne 0 -or $verification -match '(?im)SCRIPT ERROR:|ERROR:|Parse Error' -or $verification -notmatch 'WINDOW_CLOSE_VERIFY: PASS') { throw "Close save verification failed. Logs retained at $testRoot`n$verification" }
        }
        Write-Output "WINDOW_CLOSE_CASE: PASS ($mode)"
        $ownedProcess = $null
    }
} finally {
    if ($null -ne $ownedProcess -and -not $ownedProcess.HasExited) {
        $ownedProcess.Kill()
        $ownedProcess.WaitForExit()
    }
    $env:APPDATA = $previousAppData
    $env:TFW_TEST_ISOLATED = $previousIsolation
    $env:TFW_CLOSE_CASE = $previousCase
}
$resolvedRoot = (Resolve-Path -LiteralPath $testRoot).Path
if ((Split-Path -Parent $resolvedRoot) -ne $tempBase -or -not (Split-Path -Leaf $resolvedRoot).StartsWith('tfw-window-close-')) { throw "Refusing unexpected cleanup: $resolvedRoot" }
Remove-Item -LiteralPath $resolvedRoot -Recurse -Force
Write-Output 'WINDOW_CLOSE_REGRESSION: PASS (native WM_CLOSE, three owned Windows processes)'
