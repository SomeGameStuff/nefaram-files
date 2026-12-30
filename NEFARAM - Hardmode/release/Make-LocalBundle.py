#!/usr/bin/env python3
"""Combine existing project build outputs for local MO2 installation, never upload."""
import argparse
import hashlib
import json
from pathlib import Path
import tempfile
import zipfile


MODULES = {
    'BuildOutput/Combat Gear': ('SKSE/Acheron/Settings.yaml',),
    'unsafe-rest/BuildOutput': (
        'AHM_UnsafeRest.esp', 'SEQ/AHM_UnsafeRest.seq', 'Scripts/AHM_RestController.pex',
        'Scripts/AHM_RestPlayer.pex', 'Scripts/AHM_StolenPurse.pex', 'Scripts/AHM_WatchEffect.pex'),
    'BuildOutput/Followers': (
        'AHM_FollowerTerms.esp', 'SEQ/AHM_FollowerTerms.seq', 'Scripts/AHM_FollowerTerms.pex',
        'SKSE/Plugins/DeviousFollowers/Dflow.json'),
    'BuildOutput/Experience': ('SKSE/Plugins/Experience.ini',),
    'BuildOutput/Interface': (
        'AHM_Interface.esp', 'SEQ/AHM_Interface.seq', 'Scripts/AHM_Interface.pex',
        'Scripts/AHM_InterfacePlayer.pex', 'Scripts/SkyrimCharacterSheetUI_Script.pex',
        'Interface/skyui/inventorylists.swf', 'Interface/map.swf', 'Interface/quest_journal.swf',
        'Interface/sleepwaitmenu.swf', 'Interface/tweenmenu.swf', 'Interface/skyhud/skyhud.txt',
        'MCM/Config/TrueHUD/settings.ini', 'MCM/Settings/TrueHUD.ini',
        'SKSE/Plugins/NeedsWidget_Custom.ini', 'SKSE/Plugins/STB_ActiveEffects.ini',
        'SKSE/Plugins/SkyrimCharacterSheet/SkyrimCharacterSheet_Input.json',
        'SKSE/Plugins/ActuallyHardMode/WeaponSupport.json'),
    'BuildOutput/Condition Cues': (
        'AHM_ConditionCues.esp', 'SEQ/AHM_ConditionCues.seq', 'Scripts/AHM_ConditionCues.pex',
        'Scripts/_sls_cumaddict.pex', 'SKSE/Plugins/NotificationFilter.ini'),
    'BuildOutput/Starting Conditions': ('Scripts/AHM_NewGameRules.pex', 'Scripts/SkyrimUnboundQuestScript.pex'),
    'BuildOutput/Public Decency': (
        'AHM_PublicDecency.esp', 'SEQ/AHM_PublicDecency.seq', 'Scripts/AHM_PublicDecency.pex',
        'Scripts/TIF_AHM_DecencyFine.pex', 'Scripts/TIF_AHM_DecencyWarning.pex',
        'McmRecorder/Actually Hard Mode - Public Decency.json',
        'McmRecorder/Actually Hard Mode - Public Decency/0001_Devious Curses.json',
        'SKSE/Plugins/ActuallyHardMode/PublicDecency.json'),
}
PRACTICE = (
    'Scripts/StaticSkillLevelingQuestScript.pex', 'Interface/levelupmenu.swf',
    'SKSE/Plugins/SkyrimUncapper.ini', 'MCM/Settings/StaticSkillLeveling.ini',
    'MCM/Config/StaticSkillLeveling/settings.ini')
COMBAT = ('SKSE/Plugins/SkyPatcher/race/Actually Hard Mode/AHM_Wolves.ini',
          'SKSE/Plugins/SkyPatcher/npc/Actually Hard Mode/AHM_Wolves.ini')


def collect(project, profile, dragonsreach, combat):
    specs = {module: list(files) for module, files in MODULES.items()}
    if profile == 'ord':
        specs['BuildOutput/Experience'].append('Scripts/SexExpCommon.pex')
        specs['BuildOutput/Practice'] = list(PRACTICE)
    if dragonsreach != 'none':
        variant = 'Strict' if dragonsreach == 'strict' else 'FourOnly'
        specs[f'Dragonsreach/{variant}'] = ['AHM_Dragonsreach.esp']
    if combat:
        specs['BuildOutput/Combat'] = list(COMBAT)
    files = {}
    names = set()
    for module, paths in specs.items():
        for name in paths:
            source = (project / module / name).resolve()
            if not source.is_relative_to(project) or not source.is_file():
                raise ValueError(f'Missing or non-project build input: {module}/{name}; see BUILDING.md')
            if name.casefold() in names:
                raise ValueError(f'Conflicting archive path: {name}')
            names.add(name.casefold())
            files[name] = (source.read_bytes(), source.relative_to(project).as_posix())
    return files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profile', choices=['stock', 'ord'], required=True,
                        help='Must match the template used for the existing build outputs.')
    parser.add_argument('--dragonsreach', choices=['strict', 'four-only', 'none'], default='strict')
    parser.add_argument('--combat', action='store_true', help='Include optional wolf settings.')
    parser.add_argument('--output', type=Path, help='New local-only ZIP path; never overwrites.')
    args = parser.parse_args()
    project = Path(__file__).resolve().parents[1]
    files = collect(project, args.profile, args.dragonsreach, args.combat)
    output = (args.output or project.parent / 'artifacts' /
              f'Actually-Hard-Mode-{args.profile.upper()}-Local.zip').resolve()
    if output.suffix.lower() != '.zip':
        raise ValueError('Output must be a ZIP file.')
    if output.exists():
        raise ValueError(f'Output already exists; choose another --output path: {output.name}')
    plugins = sorted(name for name in files if Path(name).suffix.lower() in {'.esp', '.esm', '.esl'})
    manifest = {
        'distribution': 'local-only-do-not-upload', 'profile_template': args.profile,
        'dragonsreach': args.dragonsreach, 'optional_combat': args.combat, 'plugins': plugins,
        'files': [{'path': name, 'source': source, 'sha256': hashlib.sha256(data).hexdigest()}
                  for name, (data, source) in sorted(files.items())],
    }
    readme = (
        'ACTUALLY HARD MODE — LOCAL INSTALLATION ONLY\n\n'
        'Contains locally built dependency-derived files without public redistribution clearance.\n'
        'Do not upload this archive. It is not a public runtime release.\n\n'
        'Use a copied MO2 profile and save. Close Skyrim and MO2 before installation.\n'
        'Back up profile lists beside the originals before editing. Disable the old individual\n'
        'Actually Hard Mode entries and temporary Menu Test entry in the copied profile.\n'
        'Enable this combined mod after its dependencies and enable the ESPs listed below.\n'
        'Keep external dependencies installed. Preserve custom WeaponSupport.json exceptions.\n'
        'Keep every AHM plugin required by an existing save. Do not run the full stock\n'
        'hard-mode MCM recorder automatically. Turn off weapon support and save before\n'
        'removing that feature. Full rollback needs the pre-install save and prior files.\n\n'
        'The selected profile template must match your build; this helper does not convert it.\n'
        'For permissions, feature limits and build inputs see the project PERMISSIONS.md\n'
        'and BUILDING.md. Smoke-test this combined install before using your main save.\n\n'
        'Plugins:\n' + ''.join(f'  {name}\n' for name in plugins))
    output.parent.mkdir(parents=True, exist_ok=True)
    # Verify the entire temporary archive before creating the requested destination.
    with tempfile.TemporaryFile() as temporary:
        with zipfile.ZipFile(temporary, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
            for name, (data, _) in sorted(files.items()):
                archive.writestr(name, data)
            archive.writestr('ActuallyHardMode.local-only.json', json.dumps(manifest, indent=2) + '\n')
            archive.writestr('README.txt', readme)
        temporary.seek(0)
        with zipfile.ZipFile(temporary) as archive:
            expected = set(files) | {'ActuallyHardMode.local-only.json', 'README.txt'}
            if set(archive.namelist()) != expected or archive.testzip() is not None:
                raise ValueError('Local bundle archive verification failed.')
            for name, (data, _) in files.items():
                if archive.read(name) != data:
                    raise ValueError(f'Archive content mismatch: {name}')
        temporary.seek(0)
        with output.open('xb') as target:
            while chunk := temporary.read(1024 * 1024):
                target.write(chunk)
    print(f'Local bundle: {len(files)} runtime files, {len(plugins)} plugins; ZIP contents verified.')
    print(output)


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError) as exc:
        raise SystemExit(f'Local bundle not created: {exc}')
