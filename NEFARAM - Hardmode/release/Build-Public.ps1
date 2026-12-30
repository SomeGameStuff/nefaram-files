[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$repo = Split-Path -Parent $project
. "$project\build\Environment.ps1"
$environment = Get-AhmBuildEnvironment $project
$mods = $environment.Mods
$vanilla = $environment.Vanilla
$compiler = $environment.Compiler
$generator = "$project\unsafe-rest\Generator\UnsafeRest.csproj"
$runtime = "$project\Public\Modules"
$common = @("$mods\Skyrim Script Extender (SKSE64)\Scripts\Source", $vanilla,
    "$mods\powerofthree's Papyrus Extender\Source\scripts",
    "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts")
function Compile-Owned([string]$Folder, [string]$Module, [string[]]$Names, [string[]]$Extra = @()) {
    $target = Join-Path $runtime "$Module\Scripts"
    [IO.Directory]::CreateDirectory($target) | Out-Null
    $includes = @("$project\$Folder\Source", "$project\$Folder\build-stubs") + $Extra + $common
    $includes = @($includes | Where-Object { Test-Path -LiteralPath $_ })
    foreach ($name in $Names) {
        $result = & $compiler "$project\$Folder\Source\$name.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$target" 2>&1
        if ($LASTEXITCODE -ne 0 -or ($result -join "`n") -notmatch '0 error\(s\), 0 warning\(s\)') {
            $result | Write-Output
            throw "Compilation failed or warned: $name"
        }
        Write-Host "$name`: 0 errors, 0 warnings."
    }
}
& dotnet restore $generator --ignore-failed-sources --verbosity quiet
if ($LASTEXITCODE) { throw 'Generator restore failed.' }
& dotnet build $generator --no-restore --verbosity quiet
if ($LASTEXITCODE) { throw 'Generator build failed.' }
foreach ($entry in @(@('UnsafeRest',''),@('Followers','followers'),@('Interface','interface'),@('ConditionCues','condition-cues'),@('PublicDecency','public-decency'),@('Integrations','integrations'),@('SceneXP','scene-xp'))) {
    $target = Join-Path $runtime $entry[0]
    if ($entry[1]) { & dotnet run --no-build --project $generator -- $entry[1] $target }
    else { & dotnet run --no-build --project $generator -- $target }
    if ($LASTEXITCODE) { throw "Plugin generation failed: $($entry[0])" }
}
Compile-Owned 'unsafe-rest' 'UnsafeRest' @('AHM_RestController','AHM_RestPlayer','AHM_StolenPurse','AHM_WatchEffect') @("$mods\Acheron - Death Alternative\Source\Scripts")
Compile-Owned 'followers' 'Followers' @('AHM_FollowerTerms')
Compile-Owned 'ui' 'Interface' @('AHM_Interface','AHM_InterfacePlayer','SkyrimCharacterSheetUI_Script')
Compile-Owned 'condition-cues' 'ConditionCues' @('AHM_ConditionCues')
Compile-Owned 'public-decency' 'PublicDecency' @('AHM_PublicDecency','TIF_AHM_DecencyWarning','TIF_AHM_DecencyFine')
Compile-Owned 'integrations' 'Integrations' @('AHM_Integrations','AHM_StartModule','AHM_NewGameRules') @("$mods\Experience\Scripts\Source")
Compile-Owned 'scene-xp' 'SceneXP' @('AHM_SceneXP')
# PEX header user and machine strings are build metadata, never runtime behavior.
# The repository utility preserves the rest of each compiled file byte for byte.
$strip = Join-Path $repo 'dollform\build\Remove-PexBuildIdentity.ps1'
if (!(Test-Path -LiteralPath $strip)) { throw 'Missing PEX privacy utility.' }
foreach ($folder in Get-ChildItem -LiteralPath $runtime -Directory) {
    if (Test-Path -LiteralPath "$($folder.FullName)\Scripts") { & $strip -ScriptsRoot "$($folder.FullName)\Scripts" }
}
& java -cp "$($environment.Runtime)\tools\ReSaver\target\ReSaver.jar" "$project\ui\tests\WeaponSupportPexTests.java" "$runtime\Interface\Scripts\AHM_InterfacePlayer.pex"
if ($LASTEXITCODE) { throw 'Weapon support bytecode verification failed.' }
& java -cp "$($environment.Runtime)\tools\ReSaver\target\ReSaver.jar" "$project\release\IntegrationPexTests.java" $runtime
if ($LASTEXITCODE) { throw 'Integration API bytecode checks failed.' }
Write-Host 'Public runtime rebuilt from original project source. Run ownership checks before packaging.'
