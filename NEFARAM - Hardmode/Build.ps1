[CmdletBinding()]
param(
    [ValidateSet('NEF-ORD-Asha-Test','NEFARAM')] [string]$Profile = 'NEF-ORD-Asha-Test'
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\build\Environment.ps1"
$buildEnvironment = Get-AhmBuildEnvironment $PSScriptRoot
$runtime = $buildEnvironment.Runtime
$mods = $buildEnvironment.Mods
$settings = if ($Profile -eq 'NEFARAM') { 'SKSE Output' } else { '[NoDelete] ORD - SKSE Output' }
$output = Join-Path $PSScriptRoot 'BuildOutput'
$generator = Join-Path $PSScriptRoot 'unsafe-rest\Generator\UnsafeRest.csproj'
$compiler = $buildEnvironment.Compiler
$vanilla = $buildEnvironment.Vanilla
$skse = Join-Path $mods 'Skyrim Script Extender (SKSE64)\Scripts\Source'

function Verify-Input($path, $expected) {
    if ((Get-FileHash -LiteralPath $path).Hash -ne $expected) {
        throw "Unsupported input: $path"
    }
}

function Write-Overlay($module, $file, $content) {
    $path = Join-Path $output "$module\$file"
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path)) | Out-Null
    [IO.File]::WriteAllText($path, $content, [Text.UTF8Encoding]::new($false))
}

function Set-Ini($text, $changes) {
    foreach ($key in $changes.Keys) {
        $pattern = '(?m)^(' + [regex]::Escape($key) + '\s*=\s*)[^\r\n]*'
        if ([regex]::Matches($text, $pattern).Count -ne 1) { throw "Expected a single $key" }
        $text = [regex]::Replace($text, $pattern, ('${1}' + $changes[$key]))
    }
    return $text
}

function Compile-Override($folder, $module, $name) {
    $source = Join-Path $PSScriptRoot "$folder\Source"
    $target = Join-Path $output "$module\Scripts"
    [IO.Directory]::CreateDirectory($target) | Out-Null
    $includes = @($source, "$PSScriptRoot\$folder\build-stubs", $skse, $vanilla) | Where-Object { Test-Path -LiteralPath $_ }
    & $compiler "$source\$name.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$target"
    if ($LASTEXITCODE -ne 0 -or !(Test-Path "$target\$name.pex")) { throw "Compilation failed: $name" }
}

& "$PSScriptRoot\unsafe-rest\Build.ps1"
dotnet run --no-build --project $generator -- "$mods\PAH Diary Of Mine\paradise_halls_farengars_study.esp" "$mods\Synthesis Output\Synthesis_3.esp" "$PSScriptRoot\Dragonsreach"
if ($LASTEXITCODE) { throw 'Dragonsreach generation failed' }

$xp = "$mods\$settings\SKSE\Plugins\Experience.ini"
Verify-Input $xp '015EECDA1BD5E482350AC0C9859202175C26132034AE4C4AEEA3BBC93799FD19'
$text = [IO.File]::ReadAllText($xp)
$discovery = [regex]::Matches($text, '(?m)^iXPDisc\w+\s*=\s*\d+')
if ($discovery.Count -ne 39 -or $text -notmatch 'bEnableSkillXP = false') { throw 'Unexpected Experience configuration' }
$text = $text -replace '(?m)^(iXPDisc\w+\s*=\s*)\d+', '${1}0'
$text = Set-Ini $text @{ iXPQuestObjectives = 0; bEnableReading = 'false'; fKillingMult = '0.500000'; fDamageThreshold = '0.250000' }
Write-Overlay 'Experience' 'SKSE\Plugins\Experience.ini' $text
Write-Host 'Verified 39 zero discovery awards and objective, combat and reading settings.'

if ($Profile -eq 'NEF-ORD-Asha-Test') {
    $sexExp = "$mods\Sex Grants Experience"
    Verify-Input "$sexExp\Scripts\SexExpCommon.pex" 'AE8A683C225AD5F588B9ED07D0C184BA1BA44193F36EDBD269727A4BDE7BFC3E'
    $source = "$sexExp\Source\Scripts\SexExpCommon.psc"
    Verify-Input $source '453E0E0C6FAD2A62454F58A5CD4CFEB1F8DC334FC815BFD678A373BD6BA8D317'
    $patch = [IO.File]::ReadAllText($source).Replace('Experience.AddExperience(toGrant, true)', "If toGrant < 0`r`n        Experience.AddExperience(toGrant, False)`r`n    EndIf")
    $staging = Join-Path $PSScriptRoot 'progression\local-source'
    [IO.Directory]::CreateDirectory($staging) | Out-Null
    [IO.File]::WriteAllText("$staging\SexExpCommon.psc", $patch)
    $includes = @($staging, "$PSScriptRoot\progression\build-stubs", "$mods\Experience\Scripts\Source",
        "$mods\JContainers SE\scripts\source", "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts", $skse, $vanilla)
    $scripts = Join-Path $output 'Experience\Scripts'
    [IO.Directory]::CreateDirectory($scripts) | Out-Null
    & $compiler "$staging\SexExpCommon.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$scripts"
    if ($LASTEXITCODE) { throw 'Direct XP patch failed' }

    $ssl = "$mods\Static Skill Leveling Rewritten"
    Verify-Input "$mods\Static SunHelm\Scripts\StaticSkillLevelingQuestScript.pex" '86F5646EC0AD811F2BCD2952E710EFE0FA740B8565FD0ECD90CC72B43FCE5D23'
    Verify-Input "$ssl\Scripts\SSL_ReloadGameAlias.pex" '50A97172E99501D054642408CA7B35D262DDA65DD6A76F662F5DCA0AADC6BCAA'
    Verify-Input "$ssl\Scripts\StaticSkillLevelingMCMScript.pex" 'EB48FE378EA2BEC8A9DC462DAC9F90BEC423131CAEDB253373670C6BD91436A0'
    Verify-Input "$ssl\interface\levelupmenu.swf" 'E8C4D78F559C2055E1F2E0916E69099C183D31AF2BCE56454DA5BA307BBD8481'
    $uncapper = "$ssl\SKSE\Plugins\SkyrimUncapper.ini"
    Verify-Input $uncapper '68545B585B0DDAC75EF5E4433C09F69EAA35C2FB936A3D2CF97B5FC60FEC08C6'
    $text = [IO.File]::ReadAllText($uncapper)
    $section = [regex]::Match($text, '(?ms)^\[SkillExpGainMults\].*?(?=^\[)').Value
    $entries = [regex]::Matches($section, '(?m)^f\w+ = 0\.00$')
    if ($entries.Count -ne 18) { throw 'Unexpected skill multipliers' }
    $text = $text.Replace($section, $section.Replace(' = 0.00', ' = 0.75'))
    Write-Overlay 'Practice' 'SKSE\Plugins\SkyrimUncapper.ini' $text
    foreach ($file in @('MCM\Settings\StaticSkillLeveling.ini', 'MCM\Config\StaticSkillLeveling\settings.ini')) {
        $provider = if ($file -like 'MCM\Settings\*') { "$mods\$settings" } else { $ssl }
        $text = Set-Ini ([IO.File]::ReadAllText("$provider\$file")) @{ iSkillPointsPerLevel = 0; fSkillPointsLevelMultiplier = '0.000000' }
        Write-Overlay 'Practice' $file $text
    }
    Compile-Override 'progression' 'Practice' 'StaticSkillLevelingQuestScript'
    $archive = "$mods\SkyUI\SkyUI_SE.bsa"
    Verify-Input $archive '93CCA3F5D16317863B6BECA6DDCEC5B2A5FB5593D4FA8D1640C9A5166077C7E5'
    $interface = Join-Path $output 'Practice\Interface'
    [IO.Directory]::CreateDirectory($interface) | Out-Null
    dotnet run --no-build --project $generator -- $archive "$interface\levelupmenu.swf"
    if ($LASTEXITCODE) { throw 'SkyUI level-up movie extraction failed' }
    Write-Host 'Verified 18 practice multipliers, zero point allocation and SkyUI level-up movie.'
}

$terms = Join-Path $output 'Followers'
Compile-Override 'followers' 'Followers' 'AHM_FollowerTerms'
dotnet run --no-build --project $generator -- followers $terms
if ($LASTEXITCODE) { throw 'DF terms generation failed' }
$file = 'SKSE\Plugins\DeviousFollowers\Dflow.json'
$df = [IO.File]::ReadAllText("$mods\$settings\$file")
if ([regex]::Matches($df, '"_dfdiscountlimit"\s*:\s*0\.9').Count -ne 1) { throw 'Unexpected DF discount setting' }
Write-Overlay 'Followers' $file ($df -replace '"_dfdiscountlimit"\s*:\s*0\.9', '"_dfdiscountlimit" : 0.5')

Verify-Input "$mods\Skyrim Character Sheet - Show in UI\Scripts\SkyrimCharacterSheetUI_Script.pex" '39042DC19C39978FA8530461A6209F2EF7DE17FD54D355604A6708F175E65E8F'
Compile-Override 'ui' 'Interface' 'SkyrimCharacterSheetUI_Script'
$file = 'SKSE\Plugins\SkyrimCharacterSheet\SkyrimCharacterSheet_Input.json'
$sheet = [IO.File]::ReadAllText("$mods\$settings\$file") | ConvertFrom-Json
$sheet.open_key_combination = @()
$sheet.inventory_open_key_combination = @()
$sheet.inventory_enabled = $false
Write-Overlay 'Interface' $file ($sheet | ConvertTo-Json -Depth 8)

$file = 'Interface\skyhud\skyhud.txt'
$text = [IO.File]::ReadAllText("$mods\NEFARAM Patches\$file")
$text = Set-Ini $text @{
    bHideActivateButton = 0; bHideStealthMeter = 1; bHideEnemyHealth = 1; bHideEnemyMarker = 1
    bHideQuest = 1; bHideLocations = 1; uPersistentMeter = 2; fHealth = 0; fMagica = 0; fStamina = 0; fChargeMeter = 0
    fCrosshair = 0; fCompass = 0; fCompassMarker = 0; fStealthMeter = 0; fLevelUpMeter = 0
}
Write-Overlay 'Interface' $file $text
$trueHud = "$mods\TrueHUD - HUD Additions"
$flags = @('bEnableActorInfoBars','bEnableBossBars','bEnablePlayerWidget','bEnableFloatingText','bEnableFloatingCombatText')
foreach ($file in @('MCM\Config\TrueHUD\settings.ini', 'MCM\Settings\TrueHUD.ini')) {
    $provider = if ($file -like 'MCM\Settings\*') { "$mods\$settings" } else { $trueHud }
    $text = [IO.File]::ReadAllText("$provider\$file")
    foreach ($key in $flags) {
        if ($text -match "(?m)^$key\s*=") {
            $text = Set-Ini $text @{ $key = 0 }
        } else {
            $text = $text.Replace('[General]', "[General]`r`n$key = 0")
        }
    }
    Write-Overlay 'Interface' $file $text
}

$file = 'SKSE\Plugins\NeedsWidget_Custom.ini'
$text = Set-Ini ([IO.File]::ReadAllText("$mods\$settings\$file")) @{ bShowWidget = 0 }
Write-Overlay 'Interface' $file $text

$file = 'SKSE\Plugins\STB_ActiveEffects.ini'
$text = [IO.File]::ReadAllText("$mods\STB Active Effects\$file")
$main = [regex]::Match($text, '(?ms)^\[Main\].*?(?=^\[)').Value
if (!$main) { throw 'STB Active Effects main settings missing' }
$text = $text.Replace($main, (Set-Ini $main @{ SetAeffVisible = 'false'; SetHelpVisible = 'false' }))
Write-Overlay 'Interface' $file $text

$interfaceOutput = Join-Path $output 'Interface'
$interfaceSource = Join-Path $PSScriptRoot 'ui\Source'
$interfaceScripts = Join-Path $interfaceOutput 'Scripts'
$interfaceIncludes = @($interfaceSource, "$PSScriptRoot\ui\build-stubs", $skse, $vanilla,
    "$mods\powerofthree's Papyrus Extender\Source\scripts",
    "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts")
foreach ($script in @('AHM_Interface', 'AHM_InterfacePlayer')) {
    & $compiler "$interfaceSource\$script.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($interfaceIncludes -join ';')" "-o=$interfaceScripts"
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath "$interfaceScripts\$script.pex")) { throw "Compilation failed: $script" }
}
dotnet run --no-build --project $generator -- interface $interfaceOutput
if ($LASTEXITCODE) { throw 'Display MCM plugin generation failed' }

$weaponConfig = Join-Path $interfaceOutput 'SKSE\Plugins\ActuallyHardMode\WeaponSupport.json'
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($weaponConfig)) | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot\ui\Config\WeaponSupport.json" -Destination $weaponConfig
Write-Host 'Built the display MCM, weapon support rule and default HUD overrides.'
# Local-only dependency edit. The generated movie is ignored and excluded from Core.
# Preserve original Magic imports; scope the existing shared list component to Magic.
& node "$PSScriptRoot\ui\Build-ActiveEffects.cjs" "$mods\Dear Diary Dark Mode (warm text)\Interface\magicmenu.swf" "$interfaceOutput\Interface\skyui\inventorylists.swf"
if ($LASTEXITCODE) { throw 'Scoped Active Effects patch failed' }
& node "$PSScriptRoot\ui\Build-Clocks.cjs" $mods "$interfaceOutput\Interface"
if ($LASTEXITCODE) { throw 'Local menu clock patch failed' }

$cues = Join-Path $output 'Condition Cues'
$source = Join-Path $PSScriptRoot 'condition-cues\Source'
$scripts = Join-Path $cues 'Scripts'
$includes = @($source, $skse, $vanilla,
    "$mods\powerofthree's Papyrus Extender\Source\scripts",
    "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts")
[IO.Directory]::CreateDirectory($scripts) | Out-Null
& $compiler "$source\AHM_ConditionCues.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$scripts"
if ($LASTEXITCODE) { throw 'Condition cue compilation failed' }
dotnet run --no-build --project $generator -- condition-cues $cues
if ($LASTEXITCODE) { throw 'Condition cue plugin generation failed' }

$withdrawal = "$mods\Sexlab Survival Patch\Scripts\_sls_cumaddict.pex"
Verify-Input $withdrawal '6878A65C7F0B2F4D52F2B72D4A55611DC01679D93CA664EA199E8796AC04DB03'
$reSaver = Join-Path $runtime 'tools\ReSaver\target\ReSaver.jar'
& java -cp $reSaver "$PSScriptRoot\condition-cues\Build\MuteWithdrawalNotifications.java" $withdrawal "$scripts\_sls_cumaddict.pex"
if ($LASTEXITCODE) { throw 'SL Survival notification patch failed' }
& "$PSScriptRoot\condition-cues\Build-Notifications.ps1" -Profile $Profile

& "$PSScriptRoot\start\Build.ps1"

& "$PSScriptRoot\combat\Build.ps1"

& "$PSScriptRoot\combat-gear\Build.ps1" -Profile $Profile -RuntimeRoot $runtime

& "$PSScriptRoot\public-decency\Build.ps1"
