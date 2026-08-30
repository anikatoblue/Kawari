[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GamePath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$resolvedGamePath = (Resolve-Path -LiteralPath $GamePath).Path
$installPath = Split-Path -Parent $resolvedGamePath

$expectedVersions = [ordered]@{
    'game\ffxivgame.ver' = '2026.11.25.0000.0000'
    'boot\ffxivboot.ver' = '2026.08.18.0000.0001'
    'game\sqpack\ex1\ex1.ver' = '2026.10.29.0000.0000'
    'game\sqpack\ex2\ex2.ver' = '2026.10.29.0000.0000'
    'game\sqpack\ex3\ex3.ver' = '2026.11.25.0000.0000'
    'game\sqpack\ex4\ex4.ver' = '2026.11.25.0000.0000'
    'game\sqpack\ex5\ex5.ver' = '2026.11.25.0000.0000'
}

if (-not (Test-Path -LiteralPath (Join-Path $resolvedGamePath 'ffxiv_dx11.exe') -PathType Leaf)) {
    throw "ffxiv_dx11.exe was not found under '$resolvedGamePath'."
}

foreach ($entry in $expectedVersions.GetEnumerator()) {
    $versionFile = Join-Path $installPath $entry.Key
    if (-not (Test-Path -LiteralPath $versionFile -PathType Leaf)) {
        throw "Required version file is missing: $versionFile"
    }

    $actualVersion = (Get-Content -LiteralPath $versionFile -Raw).Trim()
    if ($actualVersion -ne $entry.Value) {
        throw "Version mismatch in '$versionFile': expected '$($entry.Value)', found '$actualVersion'."
    }

    Write-Host "Verified $($entry.Key): $actualVersion"
}

Write-Host "FFXIV 7.58h1 preflight passed for '$resolvedGamePath'."
