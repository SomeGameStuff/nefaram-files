[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PackageTool,
    [string]$RuntimeRoot = $env:NEFARAM_ROOT,
    [string]$PythonExe = 'python',
    [string]$Version = '0.1.0'
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$repo = Split-Path -Parent $project
$build = Join-Path $project 'BuildOutput'
$output = Join-Path $repo 'artifacts'
$coreName = 'Actually-Hard-Mode-Core'
$addonsName = 'Actually-Hard-Mode-Local-Addons'
[IO.Directory]::CreateDirectory($output) | Out-Null

foreach ($name in @($coreName, $addonsName)) {
    if (Test-Path -LiteralPath (Join-Path $output "$name-$Version.zip")) { throw "Release archive already exists: $name $Version" }
}
$staging = Join-Path $output ('_ahm-playtest-' + [guid]::NewGuid().ToString('N'))
$core = Join-Path $staging $coreName
$extras = Join-Path $staging $addonsName
[IO.Directory]::CreateDirectory($core) | Out-Null
[IO.Directory]::CreateDirectory($extras) | Out-Null

function Copy-Asset($provider, $folder, $asset) {
    $target = Join-Path $folder $asset
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
    [IO.File]::Copy((Join-Path $provider $asset), $target)
}

$modules = [ordered]@{
    'unsafe-rest\BuildOutput' = @('AHM_UnsafeRest.esp', 'SEQ\AHM_UnsafeRest.seq', 'Scripts\AHM_RestController.pex',
        'Scripts\AHM_RestPlayer.pex', 'Scripts\AHM_StolenPurse.pex', 'Scripts\AHM_WatchEffect.pex')
    'Dragonsreach\Strict' = @('AHM_Dragonsreach.esp')
    'BuildOutput\Followers' = @('AHM_FollowerTerms.esp', 'SEQ\AHM_FollowerTerms.seq', 'Scripts\AHM_FollowerTerms.pex')
    'BuildOutput\Experience' = @('SKSE\Plugins\Experience.ini')
    'BuildOutput\Public Decency' = @('AHM_PublicDecency.esp', 'SEQ\AHM_PublicDecency.seq', 'Scripts\AHM_PublicDecency.pex',
        'McmRecorder\Actually Hard Mode - Public Decency.json',
        'McmRecorder\Actually Hard Mode - Public Decency\0001_Devious Curses.json')
    'BuildOutput\Condition Cues' = @('AHM_ConditionCues.esp', 'SEQ\AHM_ConditionCues.seq', 'Scripts\AHM_ConditionCues.pex')
    'BuildOutput\Interface' = @('AHM_Interface.esp', 'SEQ\AHM_Interface.seq', 'Scripts\AHM_Interface.pex',
        'Scripts\AHM_InterfacePlayer.pex', 'Scripts\SkyrimCharacterSheetUI_Script.pex', 'Interface\skyhud\skyhud.txt',
        'MCM\Config\TrueHUD\settings.ini', 'MCM\Settings\TrueHUD.ini', 'SKSE\Plugins\NeedsWidget_Custom.ini',
        'SKSE\Plugins\STB_ActiveEffects.ini', 'SKSE\Plugins\SkyrimCharacterSheet\SkyrimCharacterSheet_Input.json')
}
foreach ($entry in $modules.GetEnumerator()) {
    foreach ($asset in $entry.Value) { Copy-Asset (Join-Path $project $entry.Key) $core $asset }
}
[IO.File]::Copy((Join-Path $project 'PLAYTEST.md'), (Join-Path $core 'README.md'))

Copy-Asset (Join-Path $build 'Starting Conditions') (Join-Path $extras 'Seed\Start') 'Scripts\AHM_NewGameRules.pex'
$practice = Join-Path $extras 'Seed\Practice'
foreach ($asset in @('Scripts\StaticSkillLevelingQuestScript.pex','SKSE\Plugins\SkyrimUncapper.ini',
    'MCM\Settings\StaticSkillLeveling.ini','MCM\Config\StaticSkillLeveling\settings.ini')) {
    Copy-Asset (Join-Path $build 'Practice') $practice $asset
}
[IO.File]::Copy((Join-Path $PSScriptRoot 'Local-Addons.md'), (Join-Path $extras 'README.md'))
Copy-Asset $PSScriptRoot $extras 'Prepare-LocalAddons.ps1'

& $PythonExe -B (Join-Path $PSScriptRoot 'New-LocalPatch.py') $RuntimeRoot $build (Join-Path $extras 'local-addons.json')
if ($LASTEXITCODE -ne 0) { throw 'Failed to generate local dependency recipes' }

$stripIdentity = Join-Path $repo 'dollform\build\Remove-PexBuildIdentity.ps1'
foreach ($path in @("$core\Scripts","$extras\Seed\Start\Scripts","$practice\Scripts")) {
    & $stripIdentity -ScriptsRoot $path
}
& $PackageTool -ProjectPath $core -Version $Version -OutputDir $output
Compress-Archive -Path (Join-Path $extras '*') -DestinationPath (Join-Path $output "$addonsName-$Version.zip")

$stageFull = (Resolve-Path -LiteralPath $staging).Path
$outputFull = (Resolve-Path -LiteralPath $output).Path.TrimEnd('\') + '\'
if ($stageFull.StartsWith($outputFull, [StringComparison]::OrdinalIgnoreCase)) {
    Remove-Item -LiteralPath $stageFull -Recurse -Force
}
Write-Host "Created the core and local-addons ZIPs in $output."
