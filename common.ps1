# Shared by install.ps1, uninstall.ps1 and restore.ps1.
$Years = 2023..2027
$Items = 'revit_mcp_plugin', 'mcp-servers-for-revit.addin'
$BackupRoot = Join-Path $env:LOCALAPPDATA 'RevitMcpEasySetup\backups'

function Get-AddinsDir([int]$year) { Join-Path $env:APPDATA "Autodesk\Revit\Addins\$year" }

function Test-RevitInstalled([int]$year) {
    ($env:ProgramFiles -and (Test-Path -LiteralPath (Join-Path $env:ProgramFiles "Autodesk\Revit $year\Revit.exe"))) -or
    (Test-Path "HKLM:\SOFTWARE\Autodesk\Revit\Autodesk Revit $year")
}

# True if this Revit version is open, or if an open Revit cannot be identified.
# Another version may stay open, because each version has its own add-in folder.
function Test-RevitOpen([int]$year) {
    foreach ($p in @(Get-Process -Name 'Revit' -ErrorAction SilentlyContinue)) {
        if ("$($p.Path)" -match 'Revit (20\d\d)' -and [int]$Matches[1] -ne $year) { continue }
        return $true
    }
    return $false
}

# Asks for one of $choices. A single choice is taken without asking.
function Select-Year([int[]]$choices, [string]$question) {
    if ($choices.Count -eq 1) { return $choices[0] }
    while ($true) {
        $a = "$(Read-Host "$question ($($choices -join ', '))")".Trim()
        if ($a -match '^20\d\d$' -and $choices -contains [int]$a) { return [int]$a }
        Write-Host 'Please type one of the years shown.'
    }
}

function Remove-Addin([int]$year) {
    foreach ($n in $Items) {
        $p = Join-Path (Get-AddinsDir $year) $n
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
    }
}

# Copies the add-in from $from into the Revit folder.
function Copy-Addin([string]$from, [int]$year) {
    $to = Get-AddinsDir $year
    New-Item -ItemType Directory -Force -Path $to | Out-Null
    foreach ($n in $Items) {
        $p = Join-Path $from $n
        if (Test-Path -LiteralPath $p) { Copy-Item -LiteralPath $p -Destination $to -Recurse -Force }
    }
}

# Copies the current add-in to a new backup folder and returns that folder, or nothing.
function Backup-Addin([int]$year) {
    $found = @($Items | ForEach-Object { Join-Path (Get-AddinsDir $year) $_ } | Where-Object { Test-Path -LiteralPath $_ })
    if ($found.Count -eq 0) { return }
    $dir = Join-Path $BackupRoot "$year\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($p in $found) { Copy-Item -LiteralPath $p -Destination $dir -Recurse -Force }
    return $dir
}

function Get-LatestBackup([int]$year) {
    $dir = Join-Path $BackupRoot "$year"
    if (Test-Path -LiteralPath $dir) {
        Get-ChildItem -LiteralPath $dir -Directory | Sort-Object Name | Select-Object -Last 1 -ExpandProperty FullName
    }
}
