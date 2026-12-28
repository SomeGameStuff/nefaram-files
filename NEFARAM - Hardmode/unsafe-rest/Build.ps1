$ErrorActionPreference = 'Stop'
$output = Join-Path $PSScriptRoot 'BuildOutput'
$scripts = Join-Path $output 'Scripts'
$vanilla = Join-Path $PSScriptRoot '..\..\tools\vanilla-source\Source\Scripts'
$skse = 'C:\games\nefaram\mods\Skyrim Script Extender (SKSE64)\Scripts\Source'
$acheron = 'C:\games\nefaram\mods\Acheron - Death Alternative\Source\Scripts'
$po3 = "C:\games\nefaram\mods\powerofthree's Papyrus Extender\Source\scripts"
$compiler = 'C:\games\steamapps\common\Skyrim Special Edition\Papyrus Compiler\PapyrusCompiler.exe'
New-Item -ItemType Directory -Force -Path $scripts | Out-Null
dotnet run --project (Join-Path $PSScriptRoot 'Generator\UnsafeRest.csproj') -- $output
if ($LASTEXITCODE -ne 0) { throw 'Plugin build failed' }
foreach ($name in @('AHM_RestController.psc', 'AHM_RestPlayer.psc', 'AHM_WatchEffect.psc', 'AHM_StolenPurse.psc')) {
    & $compiler (Join-Path $PSScriptRoot "Source\$name") "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$PSScriptRoot\Source;$PSScriptRoot\build-stubs;$skse;$acheron;$po3;$vanilla" "-o=$scripts"
    if ($LASTEXITCODE -ne 0) { throw "Papyrus compilation failed: $name" }
}
