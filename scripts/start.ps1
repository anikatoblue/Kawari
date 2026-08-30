[CmdletBinding()]
param(
    [switch]$NoBuild,
    [switch]$Foreground
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $repositoryRoot '.env'
$envExamplePath = Join-Path $repositoryRoot '.env.example'

if (-not (Test-Path -LiteralPath $envPath -PathType Leaf)) {
    Copy-Item -LiteralPath $envExamplePath -Destination $envPath
    Write-Host "Created '$envPath' from .env.example."
}

function Get-DotEnvValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    $processValue = [Environment]::GetEnvironmentVariable($Name, 'Process')
    if (-not [string]::IsNullOrWhiteSpace($processValue)) {
        return $processValue
    }

    foreach ($line in Get-Content -LiteralPath $envPath) {
        if ($line -match "^\s*$([regex]::Escape($Name))\s*=\s*(.*)\s*$") {
            return $Matches[1].Trim().Trim('"').Trim("'")
        }
    }

    throw "'$Name' is not configured in '$envPath'."
}

$gamePath = Get-DotEnvValue -Name 'FFXIV_GAME_PATH'
& (Join-Path $PSScriptRoot 'preflight.ps1') -GamePath $gamePath

Push-Location $repositoryRoot
try {
    $arguments = @('compose', 'up')
    if (-not $Foreground) {
        $arguments += '-d'
    }
    if (-not $NoBuild) {
        $arguments += '--build'
    }

    & docker @arguments
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose up failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}

if (-not $Foreground) {
    Write-Host 'Kawari is starting. Open http://ffxiv.localhost:21062/setup after the container becomes healthy.'
    Write-Host 'Run scripts/hosts.ps1 -Action Install from elevated PowerShell if the local hostnames are not installed.'
}
