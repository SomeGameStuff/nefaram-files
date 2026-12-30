[CmdletBinding()]
param(
    [ValidateSet('NEF-ORD-Asha-Test','NEFARAM')] [string]$Profile = 'NEF-ORD-Asha-Test',
    [string]$RuntimeRoot = $env:NEFARAM_ROOT,
    [string]$SettingsPath,
    [switch]$Deploy
)
$ErrorActionPreference = 'Stop'
$runtime = (Resolve-Path -LiteralPath $RuntimeRoot).Path
if (!(Test-Path -LiteralPath (Join-Path $runtime 'ModOrganizer.ini'))) { throw 'RuntimeRoot must be the NEFARAM MO2 instance.' }
if (!$SettingsPath) {
    $provider = if ($Profile -eq 'NEFARAM') { 'SKSE Output' } else { '[NoDelete] ORD - SKSE Output' }
    $SettingsPath = Join-Path $runtime "mods\$provider\SKSE\Acheron\Settings.yaml"
}
# Read the personal config locally. Never bundle this full dependency config as source.
$original = [IO.File]::ReadAllText($SettingsPath)
$values = [ordered]@{ fStripChance = '3'; fStripDestroy = '0'; bStripDrop = 'false' }
$text = $original
foreach ($key in $values.Keys) {
    $pattern = '(?m)^' + [regex]::Escape($key) + ':\s*[^\r\n]*'
    if ([regex]::Matches($text, $pattern).Count -ne 1) { throw "Expected exactly one Acheron setting: $key" }
    $text = [regex]::Replace($text, $pattern, ($key + ': ' + $values[$key]))
}
# Check that every other setting and the original line endings are preserved.
$otherLines = { param($value) @($value -split '\r?\n' | Where-Object { $_ -notmatch '^(fStripChance|fStripDestroy|bStripDrop):' }) -join "`n" }
if ((& $otherLines $original) -cne (& $otherLines $text)) { throw 'Unrelated Acheron settings changed.' }
$project = Split-Path -Parent $PSScriptRoot
$relative = 'SKSE\Acheron\Settings.yaml'
$stage = Join-Path $project "BuildOutput\Combat Gear\$relative"
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($stage)) | Out-Null
[IO.File]::WriteAllText($stage, $text, [Text.UTF8Encoding]::new($false))
Write-Host 'Staged Combat Gear: strip chance 3%, destruction 0%, dropping false; other Acheron settings preserved.'
if (!$Deploy) { return }
if ($Profile -ne 'NEF-ORD-Asha-Test') { throw 'Deployment is limited to NEF-ORD-Asha-Test.' }
if (@(Get-Process | Where-Object ProcessName -Match '^(ModOrganizer|SkyrimSE|skse64_loader)$').Count) {
    throw 'Close MO2 and Skyrim before deploying or editing the profile.'
}
$name = '[NoDelete] Actually Hard Mode - Combat Gear'
$destination = Join-Path $runtime "mods\$name"
$installed = Join-Path $destination $relative
$list = Join-Path $runtime "profiles\$Profile\modlist.txt"
$content = [IO.File]::ReadAllText($list)
if (!$content.StartsWith('#') -or $content.IndexOf("`n") -lt 0) { throw 'Unexpected MO2 modlist header.' }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
if (Test-Path -LiteralPath $installed) {
    $backup = Join-Path $project "backups\Combat-Gear-$stamp\$relative"
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($backup)) | Out-Null
    [IO.File]::Copy($installed, $backup)
}
[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($installed)) | Out-Null
[IO.File]::Copy($stage, $installed, $true)
[IO.File]::Copy((Join-Path $PSScriptRoot 'README.md'), (Join-Path $destination 'README.md'), $true)
if ((Get-FileHash -LiteralPath $stage).Hash -ne (Get-FileHash -LiteralPath $installed).Hash) { throw 'Installed config hash mismatch.' }
# MO2 lists highest priority first. Move only this add-on to the top.
$rows = @($content -split '\r?\n' | Where-Object { $_ -ne ('+' + $name) -and $_ -ne ('-' + $name) })
$updated = (@($rows[0], ('+' + $name)) + @($rows | Select-Object -Skip 1)) -join "`r`n"
if ($updated -cne $content) {
    [IO.File]::Copy($list, "$list.bak-AHM-Combat-Gear-$stamp")
    [IO.File]::WriteAllText($list, $updated, [Text.UTF8Encoding]::new($false))
    Write-Host "Backed up profile list: $list.bak-AHM-Combat-Gear-$stamp"
}
Write-Host "Installed and enabled $name on $Profile. Restart Skyrim completely."
