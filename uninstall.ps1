# Removes only the two items that install.ps1 added.
if (Get-Process -Name 'Revit' -ErrorAction SilentlyContinue) { Write-Host 'Revit is open. Close it first.' -ForegroundColor Red; exit 1 }
$addins = Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2027'
foreach ($n in 'revit_mcp_plugin', 'mcp-servers-for-revit.addin') {
    $p = Join-Path $addins $n
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force; Write-Host "Removed $n" }
}
