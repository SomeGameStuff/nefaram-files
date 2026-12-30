[CmdletBinding()]
param([string]$Mo2Root, [string]$Profile, [switch]$Preview)
$ErrorActionPreference = 'Stop'
$install = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot))
if (!(Test-Path -LiteralPath "$PSScriptRoot\Package.json")) { throw 'Run the setup supplied with the installed Actually Hard Mode mod.' }
if (!$Mo2Root) { $Mo2Root = Split-Path -Parent (Split-Path -Parent $install) }
$Mo2Root = (Resolve-Path -LiteralPath $Mo2Root).Path
$mods = [IO.Path]::GetFullPath((Join-Path $Mo2Root 'mods')).TrimEnd('\') + '\'
if (!$install.StartsWith($mods, [StringComparison]::OrdinalIgnoreCase) -or !(Test-Path -LiteralPath "$Mo2Root\ModOrganizer.ini")) {
    throw 'Install the ZIP into portable MO2 first. This tool writes only into its own installed mod.'
}
if (!$Profile) {
    $ini = [IO.File]::ReadAllText("$Mo2Root\ModOrganizer.ini")
    $match = [regex]::Match($ini, '(?m)^selected_profile=@ByteArray\(([^)]+)\)\s*$')
    if (!$match.Success) { throw 'Cannot detect the MO2 profile. Supply -Profile with its name.' }
    $Profile = $match.Groups[1].Value
}
if ($Profile -match '[\\/:]' -or $Profile -in @('.', '..')) { throw 'Invalid profile name.' }
$rows = [IO.File]::ReadAllLines((Join-Path $Mo2Root "profiles\$Profile\modlist.txt"))
$providers = @()
foreach ($row in $rows) {
    if (!$row.StartsWith('+')) { continue }
    $name = $row.Substring(1)
    if ($name -match '[\\/:]' -or $name -in @('.', '..')) { throw 'Invalid mod directory in the profile.' }
    $folder = [IO.Path]::GetFullPath((Join-Path $mods $name))
    if ($folder -ine $install) { $providers += $folder }
}
# MO2's highest priority mod is first in modlist.txt. Overwrite wins over mods.
$providers = @((Join-Path $Mo2Root 'overwrite')) + $providers
function Read-Winner([string]$Relative) {
    foreach ($folder in $providers) {
        $candidate = Join-Path $folder $Relative
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return [IO.File]::ReadAllText($candidate) }
    }
    throw "Required setting file is missing: $Relative. Check the module's dependencies and selected profile."
}
function Set-Value([string]$Text, [string]$Key, [string]$Value) {
    $pattern = '(?m)^(' + [regex]::Escape($Key) + '\s*=\s*)[^\r\n]*'
    if ([regex]::Matches($Text, $pattern).Count -ne 1) { throw "Expected exactly one setting named $Key. Unsupported dependency configuration; no files written." }
    return [regex]::Replace($Text, $pattern, ('${1}' + $Value))
}
$planned = [ordered]@{}
function Plan-Ini([string]$Relative, [System.Collections.IDictionary]$Values) {
    $text = Read-Winner $Relative
    foreach ($key in $Values.Keys) { $text = Set-Value $text $key ([string]$Values[$key]) }
    $planned[$Relative] = $text
}
if (Test-Path -LiteralPath "$install\AHM_Interface.esp") {
    Plan-Ini 'Interface\skyhud\skyhud.txt' @{
        bHideActivateButton=0; bHideStealthMeter=1; bHideEnemyHealth=1; bHideEnemyMarker=1
        bHideQuest=1; bHideLocations=1; uPersistentMeter=2; fHealth=0; fMagica=0; fStamina=0
        fChargeMeter=0; fCrosshair=0; fCompass=0; fCompassMarker=0; fStealthMeter=0; fLevelUpMeter=0
    }
    foreach ($relative in @('MCM\Config\TrueHUD\settings.ini', 'MCM\Settings\TrueHUD.ini')) {
        $text = Read-Winner $relative
        foreach ($key in @('bEnableActorInfoBars','bEnableBossBars','bEnablePlayerWidget','bEnableFloatingText','bEnableFloatingCombatText')) {
            if ($text -match ('(?m)^' + $key + '\s*=')) { $text = Set-Value $text $key '0' }
        }
        $planned[$relative] = $text
    }
    Plan-Ini 'SKSE\Plugins\NeedsWidget_Custom.ini' @{ bShowWidget=0 }
    $relative = 'SKSE\Plugins\STB_ActiveEffects.ini'
    $text = Read-Winner $relative
    $sections = [regex]::Matches($text, '(?ms)^\[Main\][ \t]*\r?\n.*?(?=^\[|\z)')
    if ($sections.Count -ne 1) { throw 'Expected exactly one STB Main section.' }
    $main = $sections[0].Value
    $replacement = Set-Value (Set-Value $main 'SetAeffVisible' 'false') 'SetHelpVisible' 'false'
    $planned[$relative] = $text.Replace($main, $replacement)
    $relative = 'SKSE\Plugins\SkyrimCharacterSheet\SkyrimCharacterSheet_Input.json'
    $sheet = (Read-Winner $relative) | ConvertFrom-Json
    foreach ($property in @('open_key_combination','inventory_open_key_combination','inventory_enabled')) {
        if (!$sheet.PSObject.Properties[$property]) { throw "Unsupported character sheet config: $property missing." }
    }
    $sheet.open_key_combination = @(); $sheet.inventory_open_key_combination = @(); $sheet.inventory_enabled = $false
    $planned[$relative] = $sheet | ConvertTo-Json -Depth 20
}
if (Test-Path -LiteralPath "$install\AHM_FollowerTerms.esp") {
    $relative = 'SKSE\Plugins\DeviousFollowers\Dflow.json'
    $text = Read-Winner $relative
    $pattern = '"_dfdiscountlimit"\s*:\s*[0-9.]+'
    if ([regex]::Matches($text, $pattern).Count -ne 1) { throw 'Unsupported Devious Followers discount configuration.' }
    $planned[$relative] = [regex]::Replace($text, $pattern, '"_dfdiscountlimit" : 0.5')
}
if (Test-Path -LiteralPath "$PSScriptRoot\Experience.enabled") {
    $relative = 'SKSE\Plugins\Experience.ini'
    $text = Read-Winner $relative
    if ([regex]::Matches($text, '(?m)^iXPDisc\w+\s*=\s*\d+').Count -ne 39) { throw 'Expected the supported Experience configuration with 39 discovery categories.' }
    $text = $text -replace '(?m)^(iXPDisc\w+\s*=\s*)\d+', '${1}0'
    foreach ($pair in @(@('bEnableReading','false'),@('bEnableSkillXP','false'),@('iXPQuestObjectives','0'),@('fKillingMult','0.500000'),@('fDamageThreshold','0.250000'))) {
        $text = Set-Value $text $pair[0] $pair[1]
    }
    $planned[$relative] = $text
}
if (Test-Path -LiteralPath "$install\AHM_ConditionCues.esp") {
    $relative = 'SKSE\Plugins\NotificationFilter.ini'
    $text = Read-Winner $relative
    if ($text -notmatch '(?m)^FilterType=All\s*$' -or [regex]::Matches($text, '(?m)^\[Filters\]\s*$').Count -ne 1) { throw 'Unsupported Notification Filter configuration.' }
    $sections = [regex]::Matches($text, '(?m)^\[([^\]]+)\]')
    if ($sections[-1].Groups[1].Value -ne 'Filters') { throw 'Expected Filters as the final INI section.' }
    $rules = [IO.File]::ReadAllText("$PSScriptRoot\NeedsNotifications.txt")
    $marker = '; Actually Hard Mode public settings'
    $index = $text.IndexOf($marker)
    if ($index -ge 0) { $text = $text.Substring(0, $index) }
    $planned[$relative] = $text.TrimEnd() + "`r`n`r`n$marker`r`n" + $rules
}
if (Test-Path -LiteralPath "$PSScriptRoot\CombatGear.enabled") {
    $relative = 'SKSE\Acheron\Settings.yaml'
    $text = Read-Winner $relative
    foreach ($pair in @(@('fStripChance','3'),@('fStripDestroy','0'),@('bStripDrop','false'))) {
        $pattern = '(?m)^' + $pair[0] + ':\s*[^\r\n]*'
        if ([regex]::Matches($text, $pattern).Count -ne 1) { throw "Unsupported Acheron configuration: $($pair[0])." }
        $text = [regex]::Replace($text, $pattern, ($pair[0] + ': ' + $pair[1]))
    }
    $planned[$relative] = $text
}
Write-Host "Actually Hard Mode: $($planned.Count) setting files prepared for profile $Profile."
if ($Preview) { $planned.Keys | ForEach-Object { Write-Host "  $_" }; Write-Host 'Preview only: no files changed.'; return }
if (@(Get-Process -Name ModOrganizer,SkyrimSE,skse64_loader -ErrorAction SilentlyContinue).Count) { throw 'Close MO2 and Skyrim, then run setup again. Preview works while they are open.' }
$backup = Join-Path $PSScriptRoot ('Backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
foreach ($relative in $planned.Keys) {
    $target = Join-Path $install $relative
    $content = $planned[$relative]
    if ((Test-Path -LiteralPath $target) -and [IO.File]::ReadAllText($target) -ceq $content) { continue }
    if (Test-Path -LiteralPath $target) {
        $saved = Join-Path $backup $relative
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($saved)) | Out-Null
        [IO.File]::Copy($target, $saved)
    }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
    [IO.File]::WriteAllText($target, $content, [Text.UTF8Encoding]::new($false))
}
Write-Host 'Setup complete. Enable Actually Hard Mode after its dependencies and launch Skyrim through MO2.'
Write-Host 'Base mods, profile lists and saves were not edited. Restart Skyrim completely.'
