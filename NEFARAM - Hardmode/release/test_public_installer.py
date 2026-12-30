"""Exercise actual FOMOD selection and local setup using synthetic MO2 profiles."""
import hashlib
import itertools
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET

PROJECT = Path(__file__).resolve().parents[1]
PUBLIC = PROJECT / 'Public'

def selected_files(nodes):
    files = {}
    for node in nodes:
        source = PUBLIC / node.attrib['source'].replace('\\', '/')
        destination = Path(node.attrib.get('destination', '').replace('\\', '/'))
        if not source.exists(): raise AssertionError(f'Missing installer input: {source}')
        candidates = list(source.rglob('*')) if source.is_dir() else [source]
        for file in candidates:
            if not file.is_file(): continue
            target = destination / file.relative_to(source) if source.is_dir() else destination
            key = target.as_posix().casefold()
            if key in files: raise AssertionError(f'Installer collision: {target}')
            files[key] = file
    return files

class InstallerTests(unittest.TestCase):
    def test_all_256_module_combinations(self):
        root = ET.parse(PUBLIC / 'fomod/ModuleConfig.xml').getroot()
        self.assertEqual(root.attrib['{http://www.w3.org/2001/XMLSchema-instance}noNamespaceSchemaLocation'], 'http://qconsulting.ca/fo3/ModConfig5.0.xsd')
        modules = root.findall('.//plugin')
        self.assertEqual(len(modules), 8)
        for flags in itertools.product([False, True], repeat=len(modules)):
            nodes = list(root.find('requiredInstallFiles'))
            for enabled, module in zip(flags, modules):
                if enabled: nodes.extend(module.find('files'))
            installed = selected_files(nodes)
            self.assertIn('ahm-setup/configure-installedsettings.ps1', installed)
            for target, source in installed.items():
                self.assertNotIn('..', Path(target).parts)
                self.assertNotIn(source.suffix.lower(), {'.psc','.swf','.dll','.bsa','.zip','.java','.cs'})
            for target in installed:
                if target.endswith('.esp'):
                    self.assertIn('seq/' + Path(target).stem + '.seq', installed)
        wolves = modules[-1]
        self.assertEqual(wolves.find('typeDescriptor/type').attrib['name'], 'Optional')

class SetupTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix='ahm-public-test-')
        self.root = Path(self.temporary.name)
        self.mod = self.root/'mods/Actually Hard Mode'
        self.base = self.root/'mods/Base'
        self.high = self.root/'mods/High'
        self.profile = self.root/'profiles/Test'
        self.profile.mkdir(parents=True)
        self.mod.mkdir(parents=True)
        shutil.copytree(PUBLIC/'AHM-Setup', self.mod/'AHM-Setup')
        (self.root/'ModOrganizer.ini').write_text('selected_profile=@ByteArray(Test)\n')
        (self.profile/'modlist.txt').write_text('# priority\n+Actually Hard Mode\n+High\n+Base\n')
        for name in ['AHM_FollowerTerms.esp','AHM_ConditionCues.esp','AHM_Interface.esp']:
            (self.mod/name).write_bytes(b'synthetic test marker')
        for name in ['Experience','CombatGear']:
            (self.mod/f'AHM-Setup/{name}.enabled').write_text('enabled')
        def put(relative, text, provider=None):
            file = (provider or self.base)/relative
            file.parent.mkdir(parents=True, exist_ok=True); file.write_text(text)
        experience = '[General]\nbEnableReading = true\nbEnableSkillXP = false\n[Exploring]\n'
        experience += ''.join(f'iXPDiscSynthetic{i} = 20\n' for i in range(39))
        experience += '[Questing]\niXPQuestObjectives = 10\niXPQuestMain = 70\n[Killing]\nfKillingMult = 1.0\nfDamageThreshold = 0.1\n; retained owner=high\n'
        put('SKSE/Plugins/Experience.ini', experience, self.high)
        put('SKSE/Plugins/Experience.ini', experience.replace('owner=high','owner=low'))
        put('SKSE/Acheron/Settings.yaml','fStripChance: 10\nfStripDestroy: 20\nbStripDrop: true\nUnrelatedSetting: 74\n')
        put('SKSE/Plugins/DeviousFollowers/Dflow.json','{"_dfdiscountlimit": 0.9, "unrelated": 17}\n')
        put('SKSE/Plugins/NotificationFilter.ini','[Main]\nFilterType=All\n[Filters]\nKeep this original filter\n')
        keys = 'bHideActivateButton bHideStealthMeter bHideEnemyHealth bHideEnemyMarker bHideQuest bHideLocations uPersistentMeter fHealth fMagica fStamina fChargeMeter fCrosshair fCompass fCompassMarker fStealthMeter fLevelUpMeter'.split()
        put('Interface/skyhud/skyhud.txt',''.join(f'{key}=1\n' for key in keys)+'; keep HUD comment\n')
        for relative in ['MCM/Config/TrueHUD/settings.ini','MCM/Settings/TrueHUD.ini']:
            put(relative,'[General]\nbEnableActorInfoBars=1\nbEnableBossBars=1\nbEnablePlayerWidget=1\nExtraSetting=42\n')
        put('SKSE/Plugins/NeedsWidget_Custom.ini','bShowWidget=1\nOtherWidget=9\n')
        put('SKSE/Plugins/STB_ActiveEffects.ini','[Main]\nSetAeffVisible=true\nSetHelpVisible=true\n[Other]\nSetAeffVisible=true\nPreserve=true\n')
        put('SKSE/Plugins/SkyrimCharacterSheet/SkyrimCharacterSheet_Input.json','{"open_key_combination":[42],"inventory_open_key_combination":[43],"inventory_enabled":true,"preserve":12}')
        self.original = self.snapshot(self.base) | {f'high/{k}':v for k,v in self.snapshot(self.high).items()}
        self.lists = (self.profile/'modlist.txt').read_bytes()

    def tearDown(self): self.temporary.cleanup()

    @staticmethod
    def snapshot(root):
        return {f.relative_to(root).as_posix():hashlib.sha256(f.read_bytes()).hexdigest() for f in root.rglob('*') if f.is_file()}

    def run_setup(self, preview=False):
        shell = shutil.which('pwsh') or shutil.which('powershell')
        self.assertIsNotNone(shell)
        script = self.mod/'AHM-Setup/Configure-InstalledSettings.ps1'
        # Tests touch synthetic fixtures only. Hide real process state from the
        # fixture so a user's running game never needs to be closed for tests.
        command = "function Get-Process { [CmdletBinding()] param([string[]]$Name) @() }; & '"+str(script).replace("'","''")+"'"
        if preview: command += ' -Preview'
        return subprocess.run([shell,'-NoProfile','-Command',command], capture_output=True, text=True,
                              creationflags=0x08000000 if os.name=='nt' else 0)

    def test_preview_is_read_only(self):
        before=self.snapshot(self.mod)
        result=self.run_setup(True)
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertEqual(self.snapshot(self.mod),before)

    def test_setup_preserves_unrelated_values_and_inputs(self):
        result=self.run_setup()
        self.assertEqual(result.returncode,0,result.stderr)
        xp=(self.mod/'SKSE/Plugins/Experience.ini').read_text()
        self.assertIn('owner=high',xp); self.assertNotIn('owner=low',xp)
        self.assertIn('iXPQuestMain = 70',xp)
        self.assertIn('fKillingMult = 0.500000',xp)
        self.assertNotRegex(xp,r'iXPDisc\w+\s*=\s*[1-9]')
        armor=(self.mod/'SKSE/Acheron/Settings.yaml').read_text()
        self.assertIn('UnrelatedSetting: 74',armor)
        self.assertIn('fStripDestroy: 0',armor)
        self.assertIn('bStripDrop: false',armor)
        self.assertIn('ExtraSetting=42',(self.mod/'MCM/Settings/TrueHUD.ini').read_text())
        self.assertIn('[Other]\nSetAeffVisible=true',(self.mod/'SKSE/Plugins/STB_ActiveEffects.ini').read_text())
        self.assertEqual(self.original,self.snapshot(self.base)|{f'high/{k}':v for k,v in self.snapshot(self.high).items()})
        self.assertEqual((self.profile/'modlist.txt').read_bytes(),self.lists)
        before=self.snapshot(self.mod)
        result=self.run_setup()
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertEqual(self.snapshot(self.mod),before)

    def test_unsupported_input_fails_before_writing(self):
        xp=self.high/'SKSE/Plugins/Experience.ini'
        xp.write_text(xp.read_text().replace('fKillingMult','UnsupportedKey'))
        before=self.snapshot(self.mod)
        result=self.run_setup()
        self.assertNotEqual(result.returncode,0)
        self.assertEqual(self.snapshot(self.mod),before)

    def test_existing_override_is_backed_up(self):
        old=self.mod/'SKSE/Acheron/Settings.yaml';old.parent.mkdir(parents=True)
        old.write_text('old settings\n')
        result=self.run_setup()
        self.assertEqual(result.returncode,0,result.stderr)
        backups=list((self.mod/'AHM-Setup/Backups').rglob('Settings.yaml'))
        self.assertEqual(len(backups),1)
        self.assertEqual(backups[0].read_text(),'old settings\n')

if __name__=='__main__': unittest.main()
