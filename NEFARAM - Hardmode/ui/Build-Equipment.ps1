[CmdletBinding()]
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
. "$project\build\Environment.ps1"
$buildEnvironment = Get-AhmBuildEnvironment $project
$runtime = $buildEnvironment.Runtime
$mods = Join-Path $runtime 'mods'
$vanilla = $buildEnvironment.Vanilla
$output = Join-Path $project 'BuildOutput\Interface'
$scripts = Join-Path $output 'Scripts'
$compiler = $buildEnvironment.Compiler
$jar = Join-Path $runtime 'tools\ReSaver\target\ReSaver.jar'
$includes = @("$PSScriptRoot\Source", "$PSScriptRoot\build-stubs",
    "$mods\Skyrim Script Extender (SKSE64)\Scripts\Source", $vanilla,
    "$mods\powerofthree's Papyrus Extender\Source\scripts",
    "$mods\PapyrusUtil SE - Modders Scripting Utility Functions\Source\Scripts")
[IO.Directory]::CreateDirectory($scripts) | Out-Null
foreach ($name in @('AHM_InterfacePlayer', 'AHM_Interface')) {
    $result = & $compiler "$PSScriptRoot\Source\$name.psc" "-f=$vanilla\TESV_Papyrus_Flags.flg" "-i=$($includes -join ';')" "-o=$scripts" 2>&1
    if ($LASTEXITCODE -ne 0 -or ($result -join "`n") -notmatch '0 error\(s\), 0 warning\(s\)' -or !(Test-Path -LiteralPath "$scripts\$name.pex")) {
        $result | Write-Output
        throw "Compilation failed or produced warnings: $name"
    }
    Write-Host "$name`: 0 errors, 0 warnings."
}
& java -cp $jar "$PSScriptRoot\tests\WeaponSupportPexTests.java" "$scripts\AHM_InterfacePlayer.pex"
if ($LASTEXITCODE) { throw 'Weapon-support PEX tests failed' }
$relativeConfig = 'SKSE\Plugins\ActuallyHardMode\WeaponSupport.json'
$config = Join-Path $output $relativeConfig
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($config)) | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot\Config\WeaponSupport.json" -Destination $config
if (!$Deploy) { return }

# Reuse the already-enabled authored AHM interface mod. Never edit profile lists
# or other mods, and never launch/attach to the running game.
$ini = [IO.File]::ReadAllText((Join-Path $runtime 'ModOrganizer.ini'))
$match = [regex]::Match($ini, '(?m)^selected_profile=@ByteArray\(([^)]+)\)\s*$')
if (!$match.Success -or $match.Groups[1].Value -ne 'NEF-ORD-Asha-Test') { throw 'Expected NEF-ORD-Asha-Test profile' }
$profile = Join-Path $runtime 'profiles\NEF-ORD-Asha-Test'
$modName = '[NoDelete] Actually Hard Mode - Interface'
$modlist = [IO.File]::ReadAllLines((Join-Path $profile 'modlist.txt'))
$plugins = [IO.File]::ReadAllLines((Join-Path $profile 'plugins.txt'))
if ($modlist -cnotcontains ('+' + $modName) -or $plugins -cnotcontains '*AHM_Interface.esp') { throw 'AHM interface is not enabled' }
$target = Join-Path $mods $modName
if (!(Test-Path -LiteralPath (Join-Path $target 'AHM_Interface.esp'))) { throw 'Missing existing authored interface mod' }
$listHashes = @{}
foreach ($name in @('modlist.txt', 'plugins.txt', 'loadorder.txt')) {
    $path = Join-Path $profile $name
    if (Test-Path -LiteralPath $path) { $listHashes[$name] = (Get-FileHash -LiteralPath $path).Hash }
}
$backup = Join-Path $runtime ('__temp__\AHM-WeaponSupport-Backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
$manifest = @()
foreach ($relative in @('Scripts\AHM_InterfacePlayer.pex', 'Scripts\AHM_Interface.pex', $relativeConfig)) {
    $from = Join-Path $output $relative
    $to = Join-Path $target $relative
    $oldHash = $null
    if (Test-Path -LiteralPath $to) {
        $oldHash = (Get-FileHash -LiteralPath $to).Hash
        $saved = Join-Path $backup $relative
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($saved)) | Out-Null
        Copy-Item -LiteralPath $to -Destination $saved
    }
    # Preserve customized support/exclusion lists on subsequent deployments.
    if ($relative -eq $relativeConfig -and $oldHash) { continue }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
    Copy-Item -LiteralPath $from -Destination ($to + '.new')
    Move-Item -LiteralPath ($to + '.new') -Destination $to -Force
    $newHash = (Get-FileHash -LiteralPath $to).Hash
    if ($newHash -ne (Get-FileHash -LiteralPath $from).Hash) { throw "Deployment hash mismatch: $relative" }
    $manifest += [pscustomobject]@{ Path = $relative; PreviousSHA256 = $oldHash; SHA256 = $newHash }
}
foreach ($name in $listHashes.Keys) {
    if ((Get-FileHash -LiteralPath (Join-Path $profile $name)).Hash -ne $listHashes[$name]) { throw "Profile list changed during deploy: $name" }
}
[IO.Directory]::CreateDirectory($backup) | Out-Null
[pscustomobject]@{ Mod = $target; Profile = 'NEF-ORD-Asha-Test'; Lists = $listHashes; Files = $manifest } |
    ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $backup 'manifest.json') -Encoding utf8
Write-Host "Deployed $($manifest.Count) verified files. Profile lists unchanged."
Write-Host "Backup: $backup"
