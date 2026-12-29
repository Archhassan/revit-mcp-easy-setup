# Installs the Revit MCP add-in for Revit 2027 for the current user.
# The add-in is not stored here. It is the work of LuDattilo and the authors before them:
#   https://github.com/LuDattilo/revit-mcp-server (MIT)
# This script downloads it from there, builds it for Revit 2027 on this PC and installs it.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$log  = Join-Path $root 'build-log.txt'
$cfg  = 'Release R27'

# Pinned to v2.2.1, so that a later change in the original project cannot reach users unchecked.
$repo      = 'https://github.com/LuDattilo/revit-mcp-server'
$commit    = '2c33b848602ca56a4043de603f2914d6fdf0c104'
$sourceUrl = "$repo/archive/$commit.zip"
# v2.2.1 has no ready-made file for Revit 2027. The server part does not depend on the Revit
# version, so it is taken from the official 2026 file.
$serverUrl = "$repo/releases/download/v2.2.1/mcp-servers-for-revit-v2.2.1-Revit2026.zip"
$serverSha = '2C46AD557B69AC3B36FADE076B16E36D7BBB7B1108A2D273EED60A5F2426749B'

# Switched off after installation. They delete things or run code in the open model.
$off = 'send_code_to_revit', 'delete_element', 'delete_selection', 'delete_schedule',
       'delete_workset', 'purge_unused', 'wipe_empty_tags'

$work = Join-Path ([IO.Path]::GetTempPath()) ('rmcp27-' + [Guid]::NewGuid().ToString('N').Substring(0, 6))

function Stop-Here($m) {
    Write-Host ''; Write-Host "FAILED: $m" -ForegroundColor Red
    Set-Location -LiteralPath $root   # Windows cannot delete the folder we are standing in
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    exit 1
}

# Unpacks only the entries under $prefix, without that prefix, to keep paths short.
function Expand-Part($zip, $prefix, $dest) {
    $base = [IO.Path]::GetFullPath($dest) + [IO.Path]::DirectorySeparatorChar
    $z = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($e in $z.Entries) {
            $name = $e.FullName.Replace('\', '/')
            if ($name.EndsWith('/') -or -not $name.StartsWith($prefix)) { continue }
            $to = [IO.Path]::GetFullPath((Join-Path $dest $name.Substring($prefix.Length)))
            if (-not $to.StartsWith($base)) { throw "Unexpected path in the download: $name" }
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $to, $true)
        }
    } finally { $z.Dispose() }
}

try {
    Set-Content -Path $log -Value "Started $(Get-Date)" -Encoding UTF8
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

    Write-Host '[1/5] Checking tools...'
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) { Stop-Here '.NET 10 SDK was not found. Get it from https://dotnet.microsoft.com/download/dotnet/10.0' }
    $sdks = @(& dotnet --list-sdks)
    if (-not ($sdks | Where-Object { $_ -match '^10\.' })) { Stop-Here '.NET 10 SDK was not found. Get it from https://dotnet.microsoft.com/download/dotnet/10.0' }
    if (Get-Process -Name 'Revit' -ErrorAction SilentlyContinue) { Stop-Here 'Revit is open. Save your work, close Revit, then run this again.' }

    Write-Host '[2/5] Downloading the original project (about 70 MB)...'
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    $srcZip = Join-Path $work 'source.zip'
    $srvZip = Join-Path $work 'server.zip'
    Invoke-WebRequest -Uri $sourceUrl -OutFile $srcZip -UseBasicParsing
    Invoke-WebRequest -Uri $serverUrl -OutFile $srvZip -UseBasicParsing
    if ((Get-FileHash -LiteralPath $srvZip -Algorithm SHA256).Hash -ne $serverSha) { Stop-Here 'The downloaded server file is not the expected one. Nothing was installed.' }
    $src    = Join-Path $work 's'
    $server = Join-Path $work 'server'
    Expand-Part $srcZip "revit-mcp-server-$commit/" $src
    Expand-Part $srvZip 'revit_mcp_plugin/Commands/RevitMCPCommandSet/server/build/'   (Join-Path $server 'build')
    Expand-Part $srvZip 'revit_mcp_plugin/Commands/RevitMCPCommandSet/server/runtime/' (Join-Path $server 'runtime')
    Copy-Item -LiteralPath (Join-Path $src 'server/package.json') -Destination $server

    $cmdFile = Join-Path $src 'command.json'
    $json = [IO.File]::ReadAllText($cmdFile) | ConvertFrom-Json
    foreach ($n in $off) {
        $c = @($json.commands | Where-Object { $_.commandName -eq $n })
        if ($c.Count -ne 1) { Stop-Here "Command $n was not found, so it could not be switched off. Nothing was installed." }
        $c[0] | Add-Member -NotePropertyName enabled -NotePropertyValue $false -Force
    }
    [IO.File]::WriteAllText($cmdFile, ($json | ConvertTo-Json -Depth 20))

    Write-Host '[3/5] Building for Revit 2027 (first run downloads packages, please wait)...'
    Push-Location $src
    try {
        foreach ($proj in 'plugin\RevitMCPPlugin.csproj', 'commandset\RevitMCPCommandSet.csproj') {
            Write-Host "      $proj"
            # stderr from a native program must not abort the script in Windows PowerShell 5.1
            $ErrorActionPreference = 'Continue'
            & dotnet build $proj -c $cfg --nologo 2>&1 | ForEach-Object { "$_" } | Add-Content -Path $log -Encoding UTF8
            $code = $LASTEXITCODE
            $ErrorActionPreference = 'Stop'
            if ($code -ne 0) { Stop-Here "Build error in $proj. Nothing was installed. Details are in build-log.txt." }
        }
    } finally { Pop-Location }

    Write-Host '[4/5] Checking the result...'
    $out    = Join-Path $src "plugin\bin\AddIn 2027 $cfg"
    $plug   = Join-Path $out 'revit_mcp_plugin'
    $cmdset = Join-Path $plug 'Commands\RevitMCPCommandSet'
    New-Item -ItemType Directory -Force -Path $cmdset | Out-Null
    Copy-Item -LiteralPath $server -Destination $cmdset -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $src 'LICENSE') -Destination $plug -Force
    $need = @(
        (Join-Path $out 'mcp-servers-for-revit.addin'),
        (Join-Path $plug 'RevitMCPPlugin.dll'),
        (Join-Path $plug 'tool_schemas.json'),
        (Join-Path $plug 'Commands\commandRegistry.json'),
        (Join-Path $cmdset '2027\RevitMCPCommandSet.dll'),
        (Join-Path $cmdset 'server\build\index.js'),
        (Join-Path $cmdset 'server\runtime\node.exe')
    )
    foreach ($f in $need) { if (-not (Test-Path -LiteralPath $f)) { Stop-Here "Missing file: $f. Nothing was installed." } }

    Write-Host '[5/5] Installing...'
    $addins = Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2027'
    New-Item -ItemType Directory -Force -Path $addins | Out-Null
    $backup = Join-Path $root ('backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    foreach ($n in 'revit_mcp_plugin', 'mcp-servers-for-revit.addin') {
        $old = Join-Path $addins $n
        if (Test-Path -LiteralPath $old) {
            New-Item -ItemType Directory -Force -Path $backup | Out-Null
            Move-Item -LiteralPath $old -Destination $backup
        }
    }
    Copy-Item -LiteralPath $plug -Destination $addins -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $out 'mcp-servers-for-revit.addin') -Destination $addins -Force
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host ''
    if (Test-Path -LiteralPath $backup) { Write-Host "The earlier version was kept in $backup" }
    Write-Host 'DONE. Now close Claude Desktop and run CONNECT.bat.' -ForegroundColor Green
    exit 0
} catch {
    Add-Content -Path $log -Value "$_" -Encoding UTF8
    Stop-Here "$_"
}
