param([string]$Executable = (Join-Path $PSScriptRoot '..\build\The Forgotten World.exe'))

$ErrorActionPreference = 'Stop'
$sourceFile = (Resolve-Path -LiteralPath $Executable).Path
$manifestFile = Join-Path (Split-Path -Parent $sourceFile) 'SHA256SUMS.txt'
$hash = (Get-FileHash -LiteralPath $sourceFile -Algorithm SHA256).Hash.ToLowerInvariant()
$expected = "$hash  $(Split-Path -Leaf $sourceFile)"
if (-not (Test-Path -LiteralPath $manifestFile) -or -not ((Get-Content -LiteralPath $manifestFile) -contains $expected)) {
    throw 'Executable does not match its SHA256SUMS.txt manifest.'
}

$tempBase = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path.TrimEnd('\')
$testRoot = Join-Path $tempBase ('tfw-package-test-' + [guid]::NewGuid().ToString('N'))
$launchDirectory = Join-Path $testRoot 'package'
$saveDirectory = Join-Path $testRoot 'appdata'
New-Item -ItemType Directory -Path $launchDirectory, $saveDirectory | Out-Null
$copiedFile = Join-Path $launchDirectory (Split-Path -Leaf $sourceFile)
Copy-Item -LiteralPath $sourceFile -Destination $copiedFile
$stdoutFile = Join-Path $testRoot 'stdout.log'
$stderrFile = Join-Path $testRoot 'stderr.log'
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = $saveDirectory
    $gameProcess = Start-Process -FilePath $copiedFile -ArgumentList '--headless --fixed-fps 60 --quit-after 120' -WorkingDirectory $launchDirectory -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdoutFile -RedirectStandardError $stderrFile
    # Retain the native handle so Windows PowerShell can read ExitCode after exit.
    $processHandle = $gameProcess.Handle
    if (-not $gameProcess.WaitForExit(30000)) {
        $gameProcess.Kill()
        $gameProcess.WaitForExit()
        throw "Standalone launch timed out. Logs retained at $testRoot"
    }
    $gameProcess.WaitForExit()
    $gameProcess.Refresh()
    $output = (Get-Content -LiteralPath $stdoutFile, $stderrFile) -join "`n"
    Write-Output $output
    if ($gameProcess.ExitCode -ne 0 -or $output -match '(?im)SCRIPT ERROR:|ERROR:|Parse Error' -or $output -notmatch 'Godot Engine v4\.7\.2') {
        throw "Standalone launch failed (exit code $($gameProcess.ExitCode)). Logs retained at $testRoot"
    }
} finally {
    $env:APPDATA = $previousAppData
}

$resolvedTestRoot = (Resolve-Path -LiteralPath $testRoot).Path
if ((Split-Path -Parent $resolvedTestRoot) -ne $tempBase -or -not (Split-Path -Leaf $resolvedTestRoot).StartsWith('tfw-package-test-')) {
    throw "Refusing to clean unexpected test directory: $resolvedTestRoot"
}
Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
Write-Output "WINDOWS_PACKAGE_STARTUP: PASS ($hash)"
