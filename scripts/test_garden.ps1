param([string]$Pack = '', [string]$TestScript = 'tests\garden_regression.gd', [string]$SuccessMarker = 'GARDEN_REGRESSION: PASS', [int]$MaxFrames = 6000)
$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$testData = Join-Path ([IO.Path]::GetTempPath()) ('tfw-garden-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testData | Out-Null
$previousAppData = $env:APPDATA
$previousIsolation = $env:TFW_TEST_ISOLATED
try {
    $env:APPDATA = $testData
    $env:TFW_TEST_ISOLATED = '1'
    $godot = Join-Path $projectRoot 'Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
    $arguments = @('--headless', '--path', $projectRoot, '--fixed-fps', '60', '--script', (Join-Path $projectRoot $TestScript), '--quit-after', [string]$MaxFrames)
    if ($Pack) { $arguments += @('--main-pack', (Resolve-Path -LiteralPath $Pack).Path) }
    $ErrorActionPreference = 'Continue'
    $output = & $godot @arguments 2>&1
    $result = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $output | ForEach-Object { Write-Output $_ }
    if (($output | Out-String) -match '(?m)SCRIPT ERROR:|ERROR:|Parse Error') { throw 'Godot reported a runtime or script error.' }
    if ($result -ne 0 -or -not ($output -match [regex]::Escape($SuccessMarker))) { throw 'Game regression failed.' }
} finally {
    $env:APPDATA = $previousAppData
    $env:TFW_TEST_ISOLATED = $previousIsolation
}
