[CmdletBinding()]
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
. "$project\build\Environment.ps1"
$buildEnvironment = Get-AhmBuildEnvironment $project
$runtime = $buildEnvironment.Runtime
$mods = Join-Path $runtime 'mods'
$output = Join-Path $project 'BuildOutput\Public Decency'
$scripts = Join-Path $output 'Scripts'
$compiler = $buildEnvironment.Compiler
$vanilla = $buildEnvironment.Vanilla
$skse = Join-Path $mods 'Skyrim Script Extender (SKSE64)\Scripts\Source'

# The compile-only interface contains only the API this original script uses.
$contract = [IO.File]::ReadAllText((Join-Path $mods 'Devious Curses\scripts\source\DCurses_MCM.psc'))
foreach ($entry in @('Bool consEnable','Float consGuardScanNude','Int consFineForNudity','Bool consGuardNormal')) {
    $type, $property = $entry.Split(' ')
    if ($contract -notmatch "(?im)^\s*$type\s+Property\s+$property\s*=") { throw "Missing MCM property: $entry" }
}
foreach ($function in @('OnMCMOpened','UpdateSKSE')) {
    if ($contract -notmatch "(?im)^\s*function\s+$function\(\)\s+global\s+Native") { throw "Missing native MCM function: $function" }
}
[IO.Directory]::CreateDirectory($scripts) | Out-Null
$includes = @("$PSScriptRoot\Source", "$PSScriptRoot\build-stubs", $skse, $vanilla,
    "$mods\powerofthree's Papyrus Extender\Source\scripts",
    "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts")
foreach ($name in @('AHM_PublicDecency','TIF_AHM_DecencyWarning','TIF_AHM_DecencyFine')) {
    $result = & $compiler "$PSScriptRoot\Source\$name.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$scripts" 2>&1
    if ($LASTEXITCODE -ne 0 -or ($result -join "`n") -notmatch '0 error\(s\), 0 warning\(s\)' -or !(Test-Path -LiteralPath "$scripts\$name.pex")) {
        $result | Write-Output
        throw "Public decency compilation failed or produced warnings: $name"
    }
    Write-Host "$name`: 0 errors, 0 warnings."
}
dotnet run --no-restore --project "$project\unsafe-rest\Generator\UnsafeRest.csproj" -- public-decency $output
if ($LASTEXITCODE) { throw 'Public decency plugin generation failed.' }
foreach ($relative in @('McmRecorder\Actually Hard Mode - Public Decency.json', 'McmRecorder\Actually Hard Mode - Public Decency\0001_Devious Curses.json', 'SKSE\Plugins\ActuallyHardMode\PublicDecency.json')) {
    $from = Join-Path $PSScriptRoot "Runtime\$relative"
    Get-Content -LiteralPath $from -Raw | ConvertFrom-Json | Out-Null
    $to = Join-Path $output $relative
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
    [IO.File]::Copy($from, $to, $true)
}
if (!$Deploy) { return }

if (@(Get-Process -Name ModOrganizer,SkyrimSE,skse64_loader -ErrorAction SilentlyContinue).Count) { throw 'Close MO2 and Skyrim before deploying.' }
$instance = [IO.File]::ReadAllText((Join-Path $runtime 'ModOrganizer.ini'))
if ($instance -notmatch '(?m)^selected_profile=@ByteArray\(NEF-ORD-Asha-Test\)\s*$') { throw 'Expected active NEF-ORD-Asha-Test profile.' }
$profile = Join-Path $runtime 'profiles\NEF-ORD-Asha-Test'
$list = Join-Path $profile 'modlist.txt'
$pluginList = Join-Path $profile 'plugins.txt'
$loadorder = Join-Path $profile 'loadorder.txt'
$modRows = [IO.File]::ReadAllLines($list)
$pluginRows = [IO.File]::ReadAllLines($pluginList)
if ($modRows -notcontains '+Devious Curses' -or $pluginRows -notcontains '*Devious Curses.esp') { throw 'Devious Curses must already be enabled.' }
if ($modRows -notcontains '+[NoDelete] Actually Hard Mode - Interface') { throw 'Expected existing Actually Hard Mode installation.' }
$name = '[NoDelete] Actually Hard Mode - Public Decency'
$plugin = 'AHM_PublicDecency.esp'
$target = Join-Path $mods $name
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$backup = Join-Path $runtime "__temp__\AHM-PublicDecency-Backup-$stamp"
$assets = @('AHM_PublicDecency.esp', 'SEQ\AHM_PublicDecency.seq', 'Scripts\AHM_PublicDecency.pex',
    'Scripts\TIF_AHM_DecencyWarning.pex','Scripts\TIF_AHM_DecencyFine.pex','SKSE\Plugins\ActuallyHardMode\PublicDecency.json',
    'McmRecorder\Actually Hard Mode - Public Decency.json', 'McmRecorder\Actually Hard Mode - Public Decency\0001_Devious Curses.json')
foreach ($relative in $assets) {
    $to = Join-Path $target $relative
    if (Test-Path -LiteralPath $to) {
        $saved = Join-Path $backup $relative
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($saved)) | Out-Null
        [IO.File]::Copy($to, $saved)
    }
    if ($relative -eq 'SKSE\Plugins\ActuallyHardMode\PublicDecency.json' -and (Test-Path -LiteralPath $to)) { continue }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
    [IO.File]::Copy((Join-Path $output $relative), $to, $true)
    if ((Get-FileHash -LiteralPath $to).Hash -ne (Get-FileHash -LiteralPath (Join-Path $output $relative)).Hash) { throw "Deployment hash mismatch: $relative" }
}
[IO.File]::Copy((Join-Path $PSScriptRoot 'README.md'), (Join-Path $target 'README.md'), $true)

# Back up each list beside the original before its first edit. Base mods and
# saves remain untouched. Lists here follow MO2's reversed priority convention.
$changes = @{}
$text = [IO.File]::ReadAllText($list)
if ($modRows -notcontains ('+' + $name)) {
    if ($modRows -contains ('-' + $name)) {
        $text = [regex]::Replace($text, '(?m)^-' + [regex]::Escape($name) + '\r?$', ('+' + $name))
    } else {
        $lineEnd = $text.IndexOf("`n")
        if (!$text.StartsWith('#') -or $lineEnd -lt 0) { throw 'Unexpected MO2 modlist header.' }
        $text = $text.Insert($lineEnd + 1, '+' + $name + "`r`n")
    }
    $changes[$list] = $text
}
$text = [IO.File]::ReadAllText($pluginList)
if ($pluginRows -notcontains ('*' + $plugin)) {
    if ($pluginRows -contains $plugin) {
        $text = [regex]::Replace($text, '(?m)^' + [regex]::Escape($plugin) + '\r?$', ('*' + $plugin))
    } else {
        $text = $text.TrimEnd("`r", "`n") + "`r`n*$plugin`r`n"
    }
    $changes[$pluginList] = $text
}
if ([IO.File]::ReadAllLines($loadorder) -notcontains $plugin) {
    $changes[$loadorder] = [IO.File]::ReadAllText($loadorder).TrimEnd("`r", "`n") + "`r`n$plugin`r`n"
}
if (@(Get-Process -Name ModOrganizer,SkyrimSE,skse64_loader -ErrorAction SilentlyContinue).Count) { throw 'MO2 or Skyrim opened during build; close it and rerun deployment.' }
foreach ($path in $changes.Keys) { [IO.File]::Copy($path, "$path.bak-AHM-PublicDecency-$stamp") }
foreach ($path in $changes.Keys) { [IO.File]::WriteAllText($path, $changes[$path], [Text.UTF8Encoding]::new($false)) }
Write-Host "Installed $($assets.Count) verified runtime files and README; enabled $name on NEF-ORD-Asha-Test."
Write-Host "Backed up $($changes.Count) changed profile lists beside their originals ($stamp)."
