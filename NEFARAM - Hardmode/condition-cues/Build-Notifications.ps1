[CmdletBinding()]
param(
    [ValidateSet('NEF-ORD-Asha-Test','NEFARAM')][string]$Profile = 'NEF-ORD-Asha-Test',
    [switch]$Deploy
)
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
if (!$env:NEFARAM_ROOT) { throw 'Set NEFARAM_ROOT to the portable MO2 folder.' }
$runtime = (Resolve-Path -LiteralPath $env:NEFARAM_ROOT).Path
if (!(Test-Path -LiteralPath (Join-Path $runtime 'ModOrganizer.ini'))) { throw 'Not a portable MO2 root.' }
$settings = if ($Profile -eq 'NEFARAM') { 'SKSE Output' } else { '[NoDelete] ORD - SKSE Output' }
$relative = 'SKSE\Plugins\NotificationFilter.ini'
$basePath = Join-Path $runtime "mods\$settings\$relative"
$base = [IO.File]::ReadAllText($basePath)
if ([regex]::Matches($base, '(?m)^\[Filters\]\s*$').Count -ne 1 -or $base -notmatch '(?m)^FilterType=All\s*$') {
    throw 'Expected one Filters section and FilterType=All in the existing notification filter.'
}
$sections = [regex]::Matches($base, '(?m)^\[([^\]]+)\]')
if ($sections[-1].Groups[1].Value -ne 'Filters') { throw 'Filters must be the final INI section.' }
$rules = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Config\NeedsNotifications.txt'))
$merged = $base.TrimEnd() + "`r`n`r`n; Actually Hard Mode: quiet passive conditions`r`n" + $rules
$output = Join-Path $project "BuildOutput\Condition Cues\$relative"
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($output)) | Out-Null
[IO.File]::WriteAllText($output, $merged, [Text.UTF8Encoding]::new($false))
& node (Join-Path $PSScriptRoot 'tests\NeedsNotificationTests.cjs') $output $basePath
if ($LASTEXITCODE) { throw 'Notification filtering checks failed.' }
if (!$Deploy) { return }
if ($Profile -ne 'NEF-ORD-Asha-Test') { throw 'Scoped deploy supports only the existing Asha test installation.' }
if (Get-Process ModOrganizer,SkyrimSE -ErrorAction SilentlyContinue) { throw 'Close Skyrim and MO2 before deployment.' }
$ini = [IO.File]::ReadAllText((Join-Path $runtime 'ModOrganizer.ini'))
if ($ini -notmatch '(?m)^selected_profile=@ByteArray\(NEF-ORD-Asha-Test\)\s*$') { throw 'Expected active Asha test profile.' }
$profilePath = Join-Path $runtime "profiles\$Profile"
$modName = '[NoDelete] Actually Hard Mode - Condition Cues'
$modlist = [IO.File]::ReadAllLines((Join-Path $profilePath 'modlist.txt'))
$plugins = [IO.File]::ReadAllLines((Join-Path $profilePath 'plugins.txt'))
if ($modlist -cnotcontains ('+' + $modName) -or $plugins -cnotcontains '*AHM_ConditionCues.esp' -or
    $modlist -cnotcontains '+Notification Filter - Remove unwanted notifications') { throw 'Expected enabled AHM cues and Notification Filter.' }
$listHashes = @{}
foreach ($name in @('modlist.txt','plugins.txt','loadorder.txt')) {
    $listHashes[$name] = (Get-FileHash -LiteralPath (Join-Path $profilePath $name)).Hash
}
$target = Join-Path $runtime "mods\$modName\$relative"
if (!(Test-Path -LiteralPath (Join-Path $runtime "mods\$modName\AHM_ConditionCues.esp"))) { throw 'Missing existing authored AHM mod.' }
$backup = Join-Path $runtime ('__temp__\AHM-QuietNeeds-Backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
[IO.Directory]::CreateDirectory($backup) | Out-Null
$previous = $null
if (Test-Path -LiteralPath $target) {
    $previous = (Get-FileHash -LiteralPath $target).Hash
    Copy-Item -LiteralPath $target -Destination (Join-Path $backup 'NotificationFilter.ini')
}
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
Copy-Item -LiteralPath $output -Destination ($target + '.new')
Move-Item -LiteralPath ($target + '.new') -Destination $target -Force
$hash = (Get-FileHash -LiteralPath $target).Hash
if ($hash -ne (Get-FileHash -LiteralPath $output).Hash) { throw 'Deployment hash mismatch.' }
foreach ($name in $listHashes.Keys) {
    if ((Get-FileHash -LiteralPath (Join-Path $profilePath $name)).Hash -ne $listHashes[$name]) { throw "Profile list changed: $name" }
}
@{ Path = $target; PreviousSHA256 = $previous; SHA256 = $hash; Lists = $listHashes } |
    ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $backup 'manifest.json') -Encoding utf8
Write-Host 'Deployed quiet condition filter to the existing AHM cues add-on. Profile lists unchanged.'
Write-Host "Rollback manifest: $backup\manifest.json"
