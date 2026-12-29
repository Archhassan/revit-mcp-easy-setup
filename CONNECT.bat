@echo off
set "NODE=%APPDATA%\Autodesk\Revit\Addins\2027\revit_mcp_plugin\Commands\RevitMCPCommandSet\server\runtime\node.exe"
if exist "%NODE%" goto run
set "NODE=node"
where node >nul 2>&1 || (echo The add-in is not installed. Run INSTALL.bat first.& pause & exit /b 1)
:run
"%NODE%" "%~dp0connect.mjs"
pause
