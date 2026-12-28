$ErrorActionPreference = 'Stop'
$root = 'C:\Games\nefaram\mods'
$startPatch = "$root\NEFARAM Start Patch"
$unbound = "$root\Skyrim Unbound Reborn\Scripts\Source"
$skse = "$root\Skyrim Script Extender (SKSE64)\Scripts\Source"
$vanilla = Join-Path $PSScriptRoot '..\..\tools\vanilla-source\Source\Scripts'
$source = Join-Path $PSScriptRoot 'Source'
$output = Join-Path $PSScriptRoot '..\BuildOutput\Starting Conditions\Scripts'
$generated = Join-Path $PSScriptRoot 'local-source'
$compiler = 'C:\Games\steamapps\common\Skyrim Special Edition\Papyrus Compiler\PapyrusCompiler.exe'
$upstream = "$startPatch\Scripts\Source\SkyrimUnboundQuestScript.psc"

if ((Get-FileHash -LiteralPath "$startPatch\Scripts\SkyrimUnboundQuestScript.pex").Hash -ne '9A04883289B0D9EC1ECFB6BDDD8FFA88419546BE3B2589A03C6AD76ADD548F28' -or
    (Get-FileHash -LiteralPath $upstream).Hash -ne 'E943273EB4E3909DAF1F190A82620B8BF73840BF903AF6F94351201D164BD7B7') {
    throw 'Unsupported NEFARAM Start Patch script'
}

$text = [IO.File]::ReadAllText($upstream) -replace '\r\n', [string][char]10
function Replace-Once([string]$before, [string]$after) {
    if ([regex]::Matches($script:text, [regex]::Escape($before)).Count -ne 1) {
        throw "Expected exactly one start hook: $before"
    }
    $script:text = $script:text.Replace($before,$after)
}
$tab = [string][char]9
$nl = [string][char]10
Replace-Once ($tab + 'Inventory.BeforeGivingStuffFirstTime()') ($tab + 'Inventory.ChoiceGold = 0' + $nl + $tab + 'Inventory.BeforeGivingStuffFirstTime()')
Replace-Once (('endwhile', '', ($tab + 'Autosave()'), '', ($tab + 'Game.FadeOutGame(true, true, 0.0, 13.0)')) -join $nl) (('endwhile', '', ($tab + 'AHM_NewGameRules.ClearStartingGold(PlayerRef, Gold001)'), ($tab + 'AHM_NewGameRules.ChooseDeparture(Locations, PlayerRef)'), ($tab + 'Autosave()'), '', ($tab + 'Game.FadeOutGame(true, true, 0.0, 13.0)')) -join $nl)
Replace-Once ((($tab + 'EnableControlsAndStuff()'), ($tab + 'SetStage(100)')) -join $nl) ((($tab + 'AHM_NewGameRules.ClearStartingGold(PlayerRef, Gold001)'), ($tab + 'EnableControlsAndStuff()'), ($tab + 'SetStage(100)')) -join $nl)

[IO.Directory]::CreateDirectory($generated) | Out-Null
[IO.Directory]::CreateDirectory($output) | Out-Null
[IO.File]::WriteAllText("$generated\SkyrimUnboundQuestScript.psc", $text, [Text.UTF8Encoding]::new($false))
$includes = @($generated, $source, "$PSScriptRoot\build-stubs", $unbound, $skse,
    "$root\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts",
    "$root\powerofthree's Papyrus Extender\Source\scripts", $vanilla)
foreach ($file in @("$source\AHM_NewGameRules.psc", "$generated\SkyrimUnboundQuestScript.psc")) {
    & $compiler $file "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$output"
    if ($LASTEXITCODE -ne 0) { throw "Start script compilation failed: $file" }
}
Write-Host 'Built version-checked zero-gold Unbound starting rules.'
