# Removes the add-in for one Revit version.
param([ValidateSet(0, 2023, 2024, 2025, 2026, 2027)][int]$RevitVersion = 0)
$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'common.ps1')
$year = $RevitVersion
if ($year -eq 0) {
    $have = @($Years | Where-Object { Test-Path -LiteralPath (Join-Path (Get-AddinsDir $_) 'revit_mcp_plugin') })
    if ($have.Count -eq 0) { Write-Host 'The add-in is not installed.'; exit 0 }
    $year = Select-Year $have 'Remove it from which Revit version?'
}
if (Test-RevitOpen $year) { Write-Host "Revit $year is open. Close it first." -ForegroundColor Red; exit 1 }
Remove-Addin $year
Write-Host "Removed from Revit $year. If it is still installed for another version, close Claude Desktop and run CONNECT.bat."
