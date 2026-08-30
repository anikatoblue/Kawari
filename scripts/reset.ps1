[CmdletBinding()]
param(
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $Force) {
    $answer = Read-Host 'This deletes all local Kawari accounts, characters, navimeshes, and state. Type RESET to continue'
    if ($answer -cne 'RESET') {
        Write-Host 'Reset cancelled.'
        exit 0
    }
}

$repositoryRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repositoryRoot
try {
    & docker compose down --volumes
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose reset failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}

Write-Host 'Kawari containers and persistent state were removed.'
