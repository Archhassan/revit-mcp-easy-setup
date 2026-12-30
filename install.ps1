# Installs the Revit MCP add-in for one Revit version (2023 to 2027) for the current user.
# The add-in is not stored here. It is the work of LuDattilo and the authors before them:
#   https://github.com/LuDattilo/revit-mcp-server (MIT)
# For 2023 to 2026 this script downloads the ready-made file from there. The original has no
# ready-made file for 2027, so for 2027 it downloads the source and builds it on this PC.
param([ValidateSet(0, 2023, 2024, 2025, 2026, 2027)][int]$RevitVersion = 0)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$log  = Join-Path $root 'build-log.txt'
$cfg  = 'Release R27'

# Pinned to v2.2.1, so that a later change in the original project cannot reach users unchecked.
$repo      = 'https://github.com/LuDattilo/revit-mcp-server'
$commit    = '2c33b848602ca56a4043de603f2914d6fdf0c104'
$sourceUrl = "$repo/archive/$commit.zip"
$readySha  = @{
    2023 = '348F87500C37C7AD2E796691AF7708412C55FED36A2864D2DE2E2EADBF7C8186'
    2024 = 'A58A4FF69703984805C44FDA918F76ADFB574544288477DB10C22C9C4029D5A1'
    2025 = '8786961DCD13A749A440A52067B7CA4E6D2A278A64D783D9BF3D8969D0B06C04'
    2026 = '2C46AD557B69AC3B36FADE076B16E36D7BBB7B1108A2D273EED60A5F2426749B'
}

# Switched off after installation. They delete things or run code in the open model.
$off = 'send_code_to_revit', 'delete_element', 'delete_selection', 'delete_schedule',
       'delete_workset', 'purge_unused', 'wipe_empty_tags'

. (Join-Path $root 'common.ps1')

$work = Join-Path ([IO.Path]::GetTempPath()) ('rmcp27-' + [Guid]::NewGuid().ToString('N').Substring(0, 6))

function Stop-Here($m) {
    Write-Host ''; Write-Host "FAILED: $m" -ForegroundColor Red
    Set-Location -LiteralPath $root   # Windows cannot delete the folder we are standing in
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    exit 1
}

# Unpacks only the entries under $prefix, without that prefix, to keep paths short.
function Expand-Part($zip, $prefix, $dest, $skip = '^$') {
    $base = [IO.Path]::GetFullPath($dest).TrimEnd([char]92, [char]47) + [IO.Path]::DirectorySeparatorChar
    $z = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($e in $z.Entries) {
            $name = $e.FullName.Replace('\', '/')
            if ($name.EndsWith('/') -or -not $name.StartsWith($prefix) -or $name -match $skip) { continue }
            $to = [IO.Path]::GetFullPath((Join-Path $dest $name.Substring($prefix.Length)))
            if (-not $to.StartsWith($base)) { throw "Unexpected path in the download: $name" }
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $to, $true)
        }
    } finally { $z.Dispose() }
}

function Set-CommandsOff($file) {
    $json = [IO.File]::ReadAllText($file) | ConvertFrom-Json
    foreach ($n in $off) {
        $c = @($json.commands | Where-Object { $_.commandName -eq $n })
        if ($c.Count -ne 1) { Stop-Here "Command $n was not found, so it could not be switched off. Nothing was installed." }
        $c[0] | Add-Member -NotePropertyName enabled -NotePropertyValue $false -Force
    }
    [IO.File]::WriteAllText($file, ($json | ConvertTo-Json -Depth 20))
}

try {
    Set-Content -Path $log -Value "Started $(Get-Date)" -Encoding UTF8
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

    Write-Host '[1/5] Checking...'
    $year = $RevitVersion
    if ($year -eq 0) {
        $found = @($Years | Where-Object { Test-RevitInstalled $_ })
        if ($found.Count -eq 0) { Stop-Here 'Revit 2023 to 2027 was not found on this PC.' }
        $year = Select-Year $found 'Which Revit version?'
    }
    Write-Host "      Revit $year"
    if (Test-RevitOpen $year) { Stop-Here "Revit $year is open. Save your work, close it, then run this again." }
    $build = $year -eq 2027
    if ($build) {
        $sdks = @()
        if (Get-Command dotnet -ErrorAction SilentlyContinue) { $sdks = @(& dotnet --list-sdks) }
        if (-not ($sdks | Where-Object { $_ -match '^10\.' })) { Stop-Here 'Revit 2027 needs the .NET 10 SDK. Get it from https://dotnet.microsoft.com/download/dotnet/10.0' }
    }

    Write-Host '[2/5] Downloading from the original project (about 70 MB)...'
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    # The server part is the same for all versions, so 2027 takes it from the 2026 file.
    $readyYear = $year
    if ($build) { $readyYear = 2026 }
    $readyZip = Join-Path $work 'ready.zip'
    Invoke-WebRequest -Uri "$repo/releases/download/v2.2.1/mcp-servers-for-revit-v2.2.1-Revit$readyYear.zip" -OutFile $readyZip -UseBasicParsing
    if ((Get-FileHash -LiteralPath $readyZip -Algorithm SHA256).Hash -ne $readySha[$readyYear]) { Stop-Here 'The downloaded file is not the expected one. Nothing was installed.' }
    $src = Join-Path $work 's'

    if ($build) {
        $srcZip = Join-Path $work 'source.zip'
        Invoke-WebRequest -Uri $sourceUrl -OutFile $srcZip -UseBasicParsing
        Expand-Part $srcZip "revit-mcp-server-$commit/" $src
        Set-CommandsOff (Join-Path $src 'command.json')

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
        $out    = Join-Path $src "plugin\bin\AddIn 2027 $cfg"
        $server = 'revit_mcp_plugin/Commands/RevitMCPCommandSet/server/'
        Expand-Part $readyZip $server (Join-Path $out $server) '/node_modules/'
        Copy-Item -LiteralPath (Join-Path $src 'LICENSE') -Destination (Join-Path $out 'revit_mcp_plugin') -Force
    } else {
        Write-Host '[3/5] Unpacking...'
        $out = Join-Path $work 'out'
        Expand-Part $readyZip '' $out '/node_modules/|^scripts/|^[^/]+\.bat$'
        Set-CommandsOff (Join-Path $out 'revit_mcp_plugin\Commands\RevitMCPCommandSet\command.json')
        Set-CommandsOff (Join-Path $out 'revit_mcp_plugin\Commands\commandRegistry.json')
        Copy-Item -LiteralPath (Join-Path $root 'THIRD-PARTY-LICENSE.txt') -Destination (Join-Path $out 'revit_mcp_plugin\LICENSE') -Force
    }

    Write-Host '[4/5] Checking the result...'
    $plug   = Join-Path $out 'revit_mcp_plugin'
    $cmdset = Join-Path $plug 'Commands\RevitMCPCommandSet'
    $need = @(
        (Join-Path $out 'mcp-servers-for-revit.addin'),
        (Join-Path $plug 'RevitMCPPlugin.dll'),
        (Join-Path $plug 'tool_schemas.json'),
        (Join-Path $plug 'Commands\commandRegistry.json'),
        (Join-Path $cmdset "$year\RevitMCPCommandSet.dll"),
        (Join-Path $cmdset 'server\build\index.js'),
        (Join-Path $cmdset 'server\runtime\node.exe')
    )
    foreach ($f in $need) { if (-not (Test-Path -LiteralPath $f)) { Stop-Here "Missing file: $f. Nothing was installed." } }

    Write-Host '[5/5] Installing...'
    if (Test-RevitOpen $year) { Stop-Here "Revit $year was opened meanwhile. Close it, then run this again. Nothing was installed." }
    $backup = Backup-Addin $year
    try {
        Remove-Addin $year
        Copy-Addin $out $year
    } catch {
        $why = "$_"
        if ($backup) { Remove-Addin $year; Copy-Addin $backup $year; Stop-Here "$why The earlier version was put back." }
        Stop-Here $why
    }
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host ''
    if ($backup) { Write-Host "The earlier version was kept. To go back to it, close Revit $year and run RESTORE.bat." }
    Write-Host 'DONE. Now close Claude Desktop and run CONNECT.bat.' -ForegroundColor Green
    exit 0
} catch {
    Add-Content -Path $log -Value "$_" -Encoding UTF8
    Stop-Here "$_"
}
