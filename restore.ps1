# Puts back the version of the add-in that install.ps1 replaced last.
param([ValidateSet(0, 2023, 2024, 2025, 2026, 2027)][int]$RevitVersion = 0)
$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'common.ps1')
$year = $RevitVersion
if ($year -eq 0) {
    $have = @($Years | Where-Object { Get-LatestBackup $_ })
    if ($have.Count -eq 0) { Write-Host 'There is no earlier version to put back.'; exit 0 }
    $year = Select-Year $have 'Put back the earlier version for which Revit?'
}
$from = Get-LatestBackup $year
if (-not $from) { Write-Host "There is no earlier version for Revit $year." -ForegroundColor Red; exit 1 }
if (Test-RevitOpen $year) { Write-Host "Revit $year is open. Close it first." -ForegroundColor Red; exit 1 }
Remove-Addin $year
Copy-Addin $from $year
Write-Host "DONE. The earlier version is back in Revit $year. Now close Claude Desktop and run CONNECT.bat." -ForegroundColor Green
