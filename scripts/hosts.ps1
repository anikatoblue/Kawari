[CmdletBinding()]
param(
    [ValidateSet('Install', 'Remove', 'Status')]
    [string]$Action = 'Status'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$beginMarker = '# BEGIN KAWARI LOCAL'
$endMarker = '# END KAWARI LOCAL'
$trailingNewlineMarker = '# KAWARI ORIGINAL_TRAILING_NEWLINE='
$hostNames = @(
    'admin.ffxiv.localhost',
    'ffxiv.localhost',
    'launcher.ffxiv.localhost',
    'config-dl.ffxiv.localhost',
    'frontier.ffxiv.localhost',
    'patch.ffxiv.localhost',
    'ffxiv-login.square.localhost',
    'dctravel.ffxiv.localhost'
)
$hostsPath = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
$blockPattern = '(?ms)^' + [regex]::Escape($beginMarker) + '\r?\n.*?^' + [regex]::Escape($endMarker) + '\r?\n?'

function Get-PreservedEncoding {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $bytes = [IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 4 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE -and $bytes[2] -eq 0x00 -and $bytes[3] -eq 0x00) {
        return [Text.UTF32Encoding]::new($false, $true)
    }
    if ($bytes.Length -ge 4 -and $bytes[0] -eq 0x00 -and $bytes[1] -eq 0x00 -and $bytes[2] -eq 0xFE -and $bytes[3] -eq 0xFF) {
        return [Text.UTF32Encoding]::new($true, $true)
    }
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return [Text.UTF8Encoding]::new($true)
    }
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
        return [Text.UnicodeEncoding]::new($false, $true)
    }
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
        return [Text.UnicodeEncoding]::new($true, $true)
    }

    return [Text.UTF8Encoding]::new($false)
}

function Remove-KawariBlock {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text
    )

    $match = [regex]::Match($Text, $blockPattern)
    if (-not $match.Success) {
        return $Text
    }

    $start = $match.Index
    $length = $match.Length
    $metadataPattern = '(?m)^' + [regex]::Escape($trailingNewlineMarker) + '(true|false)$'
    $metadata = [regex]::Match($match.Value, $metadataPattern)
    if ($metadata.Success -and $metadata.Groups[1].Value -eq 'false' -and $start -gt 0) {
        if ($start -ge 2 -and $Text.Substring($start - 2, 2) -eq "`r`n") {
            $start -= 2
            $length += 2
        }
        elseif ($Text[$start - 1] -eq "`n") {
            $start--
            $length++
        }
    }

    return $Text.Remove($start, $length)
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

$encoding = Get-PreservedEncoding -Path $hostsPath
$current = [IO.File]::ReadAllText($hostsPath, $encoding)
$hasBeginMarker = $current.Contains($beginMarker)
$hasEndMarker = $current.Contains($endMarker)
$hasCompleteBlock = $hasBeginMarker -and $hasEndMarker
$missingHosts = @($hostNames | Where-Object {
    $current -notmatch "(?m)^127\.0\.0\.1\s+$([regex]::Escape($_))\s*$"
})

if ($Action -eq 'Status') {
    if ($hasCompleteBlock -and $missingHosts.Count -eq 0) {
        Write-Host 'The Kawari hosts-file block is installed.'
        exit 0
    }

    Write-Host 'The Kawari hosts-file block is not installed or is incomplete.'
    exit 1
}

if (-not (Test-IsAdministrator)) {
    throw 'Install and Remove must be run from an elevated PowerShell session.'
}

if ($hasBeginMarker -xor $hasEndMarker) {
    throw 'The Kawari hosts-file block is incomplete. Refusing to modify the hosts file; repair or remove the tagged lines manually.'
}

$withoutBlock = Remove-KawariBlock -Text $current

if ($Action -eq 'Install') {
    if ($hasCompleteBlock -and $missingHosts.Count -eq 0) {
        Write-Host 'The Kawari hosts-file block is already installed.'
        exit 0
    }

    $backupPath = "$hostsPath.kawari-backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $hostsPath -Destination $backupPath
    $newLine = if ($withoutBlock.Contains("`r`n")) { "`r`n" } else { [Environment]::NewLine }
    $hadTrailingNewline = $withoutBlock.EndsWith("`n")
    $blockLines = @(
        $beginMarker
        "$trailingNewlineMarker$($hadTrailingNewline.ToString().ToLowerInvariant())"
    ) + ($hostNames | ForEach-Object { "127.0.0.1 $_" }) + @($endMarker)
    $block = $blockLines -join $newLine
    $separator = if ($withoutBlock.Length -eq 0 -or $hadTrailingNewline) { '' } else { $newLine }
    $updated = $withoutBlock + $separator + $block + $newLine
    [IO.File]::WriteAllText($hostsPath, $updated, $encoding)
    & ipconfig.exe /flushdns | Out-Null
    Write-Host "Installed the Kawari hosts-file block. Backup: $backupPath"
    exit 0
}

if (-not $hasCompleteBlock) {
    Write-Host 'No Kawari hosts-file block was found.'
    exit 0
}

[IO.File]::WriteAllText($hostsPath, $withoutBlock, $encoding)
& ipconfig.exe /flushdns | Out-Null
Write-Host 'Removed the Kawari hosts-file block.'
