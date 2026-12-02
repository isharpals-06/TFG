param([string]$Executable = (Join-Path $PSScriptRoot '..\build\The Forgotten World.exe'))

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$sourceExe = (Resolve-Path -LiteralPath $Executable).Path
$sourceHash = (Get-FileHash -LiteralPath $sourceExe -Algorithm SHA256).Hash.ToLowerInvariant()
$sourceManifest = Join-Path (Split-Path -Parent $sourceExe) 'SHA256SUMS.txt'
if (-not (Test-Path -LiteralPath $sourceManifest) -or -not ((Get-Content -LiteralPath $sourceManifest) -contains "$sourceHash  $(Split-Path -Leaf $sourceExe)")) {
    throw 'The source executable does not match its SHA256SUMS.txt manifest. Rebuild before packaging.'
}

$utf8 = [System.Text.UTF8Encoding]::new($false)
$tempBase = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path.TrimEnd('\')
$tempRoot = Join-Path $tempBase ('tfw-playtest-package-' + [guid]::NewGuid().ToString('N'))
$folderName = 'The Forgotten World Creator Playtest'
$packageRoot = Join-Path $tempRoot $folderName
New-Item -ItemType Directory -Path $packageRoot | Out-Null
Copy-Item -LiteralPath $sourceExe -Destination (Join-Path $packageRoot 'The Forgotten World.exe')
if ((Get-FileHash -LiteralPath (Join-Path $packageRoot 'The Forgotten World.exe') -Algorithm SHA256).Hash.ToLowerInvariant() -ne $sourceHash) {
    throw "Executable changed while copying. Previous package retained; rebuild after export finishes. Staging files: $tempRoot"
}
foreach ($entry in @(
    @('docs\06-operations\PLAYTEST_GUIDE.md','START_HERE.txt'),
    @('docs\05-testing\PLAYTEST_FEEDBACK.md','FEEDBACK.txt'),
    @('design\assets\ASSET_CREDITS.md','ASSET_CREDITS.md'),
    @('LICENSE','LICENSE.txt')
)) {
    Copy-Item -LiteralPath (Join-Path $projectRoot $entry[0]) -Destination (Join-Path $packageRoot $entry[1])
}
$buildInfo = @(
    'The Forgotten World - Creator Playtest',
    "Build ID: $($sourceHash.Substring(0,16))",
    "Executable SHA-256: $sourceHash",
    "Packaged UTC: $([DateTime]::UtcNow.ToString('o'))",
    'Platform: Windows x86_64',
    'Status: creator playtest; first-play duration and final release quality remain unverified.'
)
[IO.File]::WriteAllLines((Join-Path $packageRoot 'BUILD_INFO.txt'), $buildInfo, $utf8)

$expectedFiles = @('ASSET_CREDITS.md','BUILD_INFO.txt','FEEDBACK.txt','LICENSE.txt','START_HERE.txt','The Forgotten World.exe')
$manifestLines = foreach ($name in $expectedFiles) {
    $fileHash = (Get-FileHash -LiteralPath (Join-Path $packageRoot $name) -Algorithm SHA256).Hash.ToLowerInvariant()
    "$fileHash  $name"
}
[IO.File]::WriteAllLines((Join-Path $packageRoot 'SHA256SUMS.txt'), $manifestLines, $utf8)

$candidateZip = Join-Path $tempRoot 'Creator Playtest.zip'
Compress-Archive -LiteralPath $packageRoot -DestinationPath $candidateZip -CompressionLevel Optimal
$verifyRoot = Join-Path $tempRoot 'verify'
Expand-Archive -LiteralPath $candidateZip -DestinationPath $verifyRoot
$topItems = @(Get-ChildItem -LiteralPath $verifyRoot -Force)
if ($topItems.Count -ne 1 -or -not $topItems[0].PSIsContainer -or $topItems[0].Name -ne $folderName) {
    throw "Unexpected archive layout. Review files retained at $tempRoot"
}
$extractedRoot = Join-Path $verifyRoot $folderName
$extractedItems = @(Get-ChildItem -LiteralPath $extractedRoot -Force)
$expectedNames = @($expectedFiles) + @('SHA256SUMS.txt')
if ($extractedItems.Count -ne $expectedNames.Count -or @($extractedItems | Where-Object { $_.PSIsContainer -or $_.Name -notin $expectedNames }).Count -ne 0) {
    throw "Unexpected archive contents. Review files retained at $tempRoot"
}
$extractedManifest = @(Get-Content -LiteralPath (Join-Path $extractedRoot 'SHA256SUMS.txt'))
if (@(Compare-Object $manifestLines $extractedManifest).Count -ne 0) {
    throw "Extracted manifest differs. Review files retained at $tempRoot"
}
foreach ($name in $expectedFiles) {
    $fileHash = (Get-FileHash -LiteralPath (Join-Path $extractedRoot $name) -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($extractedManifest -notcontains "$fileHash  $name") {
        throw "Extracted file failed checksum verification: $name. Files retained at $tempRoot"
    }
}
# This copies the extracted executable again and launches it with isolated APPDATA.
& (Join-Path $PSScriptRoot 'test_windows_package.ps1') -Executable (Join-Path $extractedRoot 'The Forgotten World.exe')

$zipHash = (Get-FileHash -LiteralPath $candidateZip -Algorithm SHA256).Hash.ToLowerInvariant()
$outputRoot = Join-Path $projectRoot 'build\creator-playtest'
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
$zipName = 'The Forgotten World - Creator Playtest.zip'
$outputZip = Join-Path $outputRoot $zipName
$stagedZip = $outputZip + '.tmp'
Copy-Item -LiteralPath $candidateZip -Destination $stagedZip -Force
if ((Get-FileHash -LiteralPath $stagedZip -Algorithm SHA256).Hash.ToLowerInvariant() -ne $zipHash) {
    throw "Staged archive failed checksum verification. Previous package retained; review $tempRoot"
}
$previousZip = ''
if (Test-Path -LiteralPath $outputZip) {
    # A real backup path avoids Windows PowerShell coercing $null to an invalid empty path.
    $previousZip = Join-Path $outputRoot ('previous-playtest-' + [guid]::NewGuid().ToString('N') + '.zip')
    [IO.File]::Replace($stagedZip,$outputZip,$previousZip)
} else {
    Move-Item -LiteralPath $stagedZip -Destination $outputZip
}
[IO.File]::WriteAllText(($outputZip + '.sha256'), "$zipHash  $zipName`r`n", $utf8)
if ((Get-FileHash -LiteralPath $outputZip -Algorithm SHA256).Hash.ToLowerInvariant() -ne $zipHash) {
    throw "Final archive failed checksum verification. Review files retained at $tempRoot"
}
if ($previousZip -and (Test-Path -LiteralPath $previousZip)) {
    Remove-Item -LiteralPath $previousZip -Force
}

$resolvedTempRoot = (Resolve-Path -LiteralPath $tempRoot).Path
if ((Split-Path -Parent $resolvedTempRoot) -ne $tempBase -or -not (Split-Path -Leaf $resolvedTempRoot).StartsWith('tfw-playtest-package-')) {
    throw "Refusing to clean unexpected staging directory: $resolvedTempRoot"
}
Remove-Item -LiteralPath $resolvedTempRoot -Recurse -Force
Write-Output "CREATOR_PLAYTEST_PACKAGE: PASS ($zipHash)"
Write-Output "Archive: $outputZip"
Write-Output "Executable SHA-256: $sourceHash"
