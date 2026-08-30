[CmdletBinding()]
param(
    [switch]$RemoveHosts
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repositoryRoot
try {
    & docker compose down
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose down failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}

if ($RemoveHosts) {
    & (Join-Path $PSScriptRoot 'hosts.ps1') -Action Remove
}
