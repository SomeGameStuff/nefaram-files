$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
. "$project\build\Environment.ps1"
$buildEnvironment = Get-AhmBuildEnvironment $project
$output = Join-Path $PSScriptRoot 'BuildOutput'
$scripts = Join-Path $output 'Scripts'
$vanilla = $buildEnvironment.Vanilla
$skse = Join-Path $buildEnvironment.Mods 'Skyrim Script Extender (SKSE64)\Scripts\Source'
$acheron = Join-Path $buildEnvironment.Mods 'Acheron - Death Alternative\Source\Scripts'
$po3 = Join-Path $buildEnvironment.Mods "powerofthree's Papyrus Extender\Source\scripts"
$compiler = $buildEnvironment.Compiler
New-Item -ItemType Directory -Force -Path $scripts | Out-Null
dotnet run --project (Join-Path $PSScriptRoot 'Generator\UnsafeRest.csproj') -- $output
if ($LASTEXITCODE -ne 0) { throw 'Plugin build failed' }
foreach ($name in @('AHM_RestController.psc', 'AHM_RestPlayer.psc', 'AHM_WatchEffect.psc', 'AHM_StolenPurse.psc')) {
    & $compiler (Join-Path $PSScriptRoot "Source\$name") "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$PSScriptRoot\Source;$PSScriptRoot\build-stubs;$skse;$acheron;$po3;$vanilla" "-o=$scripts"
    if ($LASTEXITCODE -ne 0) { throw "Papyrus compilation failed: $name" }
}
