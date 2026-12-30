function Get-AhmBuildEnvironment([string]$ProjectRoot) {
    if (!$env:NEFARAM_ROOT) { throw 'Set NEFARAM_ROOT to your portable NEFARAM MO2 folder. See BUILDING.md.' }
    $runtime = (Resolve-Path -LiteralPath $env:NEFARAM_ROOT).Path
    if (!(Test-Path -LiteralPath (Join-Path $runtime 'ModOrganizer.ini'))) { throw 'NEFARAM_ROOT is not a portable MO2 installation.' }
    if (!$env:NEFARAM_PAPYRUS_COMPILER -or !(Test-Path -LiteralPath $env:NEFARAM_PAPYRUS_COMPILER -PathType Leaf)) {
        throw 'Set NEFARAM_PAPYRUS_COMPILER to PapyrusCompiler.exe from your Creation Kit installation.'
    }
    $vanilla = if ($env:NEFARAM_VANILLA_SOURCE) { $env:NEFARAM_VANILLA_SOURCE } else { Join-Path $ProjectRoot '..\tools\vanilla-source\Source\Scripts' }
    if (!(Test-Path -LiteralPath (Join-Path $vanilla 'TESV_Papyrus_Flags.flg'))) { throw 'Set NEFARAM_VANILLA_SOURCE to your vanilla script source folder, including TESV_Papyrus_Flags.flg.' }
    [pscustomobject]@{ Runtime = $runtime; Mods = (Join-Path $runtime 'mods'); Compiler = $env:NEFARAM_PAPYRUS_COMPILER; Vanilla = $vanilla }
}
