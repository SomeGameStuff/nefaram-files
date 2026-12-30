[CmdletBinding()]
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$files = [ordered]@{
    'SKSE\Plugins\SkyPatcher\race\Actually Hard Mode\AHM_Wolves.ini' = 'filterByRaces=Skyrim.esm|1320A:startingHealth=50:damageUnarmed=12'
    'SKSE\Plugins\SkyPatcher\npc\Actually Hard Mode\AHM_Wolves.ini' = 'filterByRaces=Skyrim.esm|1320A:speedMultiplier=135'
}
$stage = Join-Path (Split-Path -Parent $PSScriptRoot) 'BuildOutput\Combat'
foreach ($relative in $files.Keys) {
    $source = Join-Path $PSScriptRoot "Runtime\$relative"
    $text = [IO.File]::ReadAllText($source)
    $lines = @($text -split '\r?\n' | Where-Object { $_.Trim() -and !$_.TrimStart().StartsWith(';') })
    if ($lines.Count -ne 1 -or $lines[0] -ne $files[$relative]) {
        throw "Unexpected wolf balance configuration: $relative"
    }
    $stagedFile = Join-Path $stage $relative
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($stagedFile)) | Out-Null
    [IO.File]::Copy($source, $stagedFile, $true)
}
Write-Host 'Staged Combat: 2 original INIs, WolfRace health=50 and bite=12; wolf NPC movement multiplier=135.'
if (!$Deploy) { return }
$running = @(Get-Process | Where-Object { $_.ProcessName -match '^(ModOrganizer|SkyrimSE|skse64_loader)$' })
if ($running.Count) { throw 'Close MO2 and Skyrim before deploying or editing the profile.' }
if (!$env:NEFARAM_ROOT) { throw 'Set NEFARAM_ROOT to your portable NEFARAM folder before deployment.' }
$runtime = (Resolve-Path -LiteralPath $env:NEFARAM_ROOT).Path
$name = '[NoDelete] Actually Hard Mode - Combat'
$destination = Join-Path $runtime "mods\$name"
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
foreach ($relative in $files.Keys) {
    $installedFile = Join-Path $destination $relative
    if (Test-Path -LiteralPath $installedFile) {
        $backup = Join-Path (Split-Path -Parent $PSScriptRoot) "backups\Combat-$stamp\$relative"
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($backup)) | Out-Null
        [IO.File]::Copy($installedFile, $backup)
    }
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($installedFile)) | Out-Null
    [IO.File]::Copy((Join-Path $stage $relative), $installedFile, $true)
    if ((Get-FileHash -LiteralPath (Join-Path $PSScriptRoot "Runtime\$relative")).Hash -ne (Get-FileHash -LiteralPath $installedFile).Hash) {
        throw "Installed INI hash mismatch: $relative"
    }
}
[IO.File]::WriteAllText((Join-Path $destination 'README.md'), [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'README.md')), [Text.UTF8Encoding]::new($false))
$list = Join-Path $runtime 'profiles\NEF-ORD-Asha-Test\modlist.txt'
$content = [IO.File]::ReadAllText($list)
$enabled = '+' + $name
$disabled = '-' + $name
$rows = @($content -split '\r?\n')
if ($rows -notcontains $enabled) {
    [IO.File]::Copy($list, "$list.bak-AHM-Combat-$stamp")
    if ($rows -contains $disabled) {
        $content = ($rows | ForEach-Object { if ($_ -eq $disabled) { $enabled } else { $_ } }) -join "`r`n"
    } else {
        $firstEnd = $content.IndexOf("`n")
        if (!$content.StartsWith('#') -or $firstEnd -lt 0) { throw 'Unexpected MO2 modlist header.' }
        $content = $content.Insert($firstEnd + 1, $enabled + "`r`n")
    }
    [IO.File]::WriteAllText($list, $content, [Text.UTF8Encoding]::new($false))
    Write-Host "Backed up profile list: $list.bak-AHM-Combat-$stamp"
}
Write-Host "Installed and enabled $name on NEF-ORD-Asha-Test; restart Skyrim completely."
