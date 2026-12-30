@echo off
set "NODE="
for %%Y in (2023 2024 2025 2026 2027) do if exist "%APPDATA%\Autodesk\Revit\Addins\%%Y\revit_mcp_plugin\Commands\RevitMCPCommandSet\server\runtime\node.exe" set "NODE=%APPDATA%\Autodesk\Revit\Addins\%%Y\revit_mcp_plugin\Commands\RevitMCPCommandSet\server\runtime\node.exe"
if defined NODE goto run
set "NODE=node"
where node >nul 2>&1 || (echo The add-in is not installed. Run INSTALL.bat first.& pause & exit /b 1)
:run
"%NODE%" "%~dp0connect.mjs"
pause
