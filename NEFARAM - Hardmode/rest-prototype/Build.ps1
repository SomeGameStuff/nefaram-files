$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
. "$project\build\Environment.ps1"
$buildEnvironment = Get-AhmBuildEnvironment $project
$output = Join-Path $PSScriptRoot 'BuildOutput'
$scripts = Join-Path $output 'Scripts'
$vanilla = $buildEnvironment.Vanilla
$skse = Join-Path $buildEnvironment.Mods 'Skyrim Script Extender (SKSE64)\Scripts\Source'
$compiler = $buildEnvironment.Compiler
New-Item -ItemType Directory -Force -Path $scripts | Out-Null
dotnet run --project (Join-Path $PSScriptRoot 'Generator\RestProbe.csproj') -- (Join-Path $output 'AHM_RestProbe.esp')
if ($LASTEXITCODE -ne 0) { throw 'Plugin build failed' }
foreach ($name in @('AHM_RestProbe.psc', 'AHM_RestProbePlayer.psc')) {
    & $compiler (Join-Path $PSScriptRoot "Source\$name") "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$PSScriptRoot\Source;$skse;$vanilla" "-o=$scripts"
    if ($LASTEXITCODE -ne 0) { throw "Papyrus compilation failed: $name" }
}
