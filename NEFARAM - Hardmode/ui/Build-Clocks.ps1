[CmdletBinding()]
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
if (!$env:NEFARAM_ROOT) { throw 'Set NEFARAM_ROOT to your portable MO2 installation.' }
$runtime = (Resolve-Path -LiteralPath $env:NEFARAM_ROOT).Path
if (!(Test-Path -LiteralPath (Join-Path $runtime 'ModOrganizer.ini'))) { throw 'Invalid MO2 root.' }
$mods = Join-Path $runtime 'mods'
$output = Join-Path $project 'BuildOutput\Interface\Interface'
& node "$PSScriptRoot\Build-Clocks.cjs" $mods $output
if ($LASTEXITCODE) { throw 'Clock build or verification failed.' }
if (!$Deploy) { return }
$restartRequired = [bool](Get-Process SkyrimSE -ErrorAction SilentlyContinue)
if ($restartRequired) { Write-Host 'Skyrim is running: deployed movies require a full game restart.' }
$ini = [IO.File]::ReadAllText((Join-Path $runtime 'ModOrganizer.ini'))
if ($ini -notmatch '(?m)^selected_profile=@ByteArray\(NEF-ORD-Asha-Test\)\s*$') { throw 'Expected NEF-ORD-Asha-Test profile.' }
$profile = Join-Path $runtime 'profiles\NEF-ORD-Asha-Test'
$modName = '[NoDelete] Actually Hard Mode - Interface'
if ([IO.File]::ReadAllLines((Join-Path $profile 'modlist.txt')) -cnotcontains ('+' + $modName)) { throw 'Existing AHM Interface add-on must be enabled.' }
if ([IO.File]::ReadAllLines((Join-Path $profile 'plugins.txt')) -cnotcontains '*AHM_Interface.esp') { throw 'Existing AHM Interface plugin must be enabled.' }
$target = Join-Path $mods $modName
if (!(Test-Path -LiteralPath (Join-Path $target 'AHM_Interface.esp'))) { throw 'Missing authored AHM interface mod.' }
$listHashes = @{}
foreach ($name in @('modlist.txt','plugins.txt','loadorder.txt')) {
    $file = Join-Path $profile $name
    if (Test-Path -LiteralPath $file) { $listHashes[$name] = (Get-FileHash -LiteralPath $file).Hash }
}
$backup = Join-Path $runtime ('__temp__\AHM-Clock-Backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
[IO.Directory]::CreateDirectory($backup) | Out-Null
$manifest = @()
foreach ($name in @('sleepwaitmenu.swf','map.swf','tweenmenu.swf','quest_journal.swf')) {
    $from = Join-Path $output $name
    $to = Join-Path $target "Interface\$name"
    $oldHash = $null
    if (Test-Path -LiteralPath $to) {
        $oldHash = (Get-FileHash -LiteralPath $to).Hash
        Copy-Item -LiteralPath $to -Destination (Join-Path $backup $name)
    }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to)) | Out-Null
    Copy-Item -LiteralPath $from -Destination ($to + '.new')
    Move-Item -LiteralPath ($to + '.new') -Destination $to -Force
    $newHash = (Get-FileHash -LiteralPath $to).Hash
    if ($newHash -ne (Get-FileHash -LiteralPath $from).Hash) { throw "Deployment mismatch: $name" }
    $manifest += [pscustomobject]@{ Path = "Interface\$name"; PreviousSHA256 = $oldHash; SHA256 = $newHash }
}
foreach ($name in $listHashes.Keys) {
    if ((Get-FileHash -LiteralPath (Join-Path $profile $name)).Hash -ne $listHashes[$name]) { throw "Profile list changed during deployment: $name" }
}
[pscustomobject]@{ Mod = $target; Profile = 'NEF-ORD-Asha-Test'; RestartRequired = $restartRequired; Lists = $listHashes; Files = $manifest } |
    ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $backup 'manifest.json') -Encoding utf8
Write-Host "Deployed 4 verified clock movies. Profile lists unchanged. Backup/rollback manifest: $backup"
