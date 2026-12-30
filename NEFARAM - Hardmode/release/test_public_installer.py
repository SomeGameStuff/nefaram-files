"""Validate every public FOMOD choice and actual packaged payload boundaries."""
from pathlib import Path
import itertools,json,re,unittest,xml.etree.ElementTree as ET
from functools import lru_cache
PROJECT=Path(__file__).resolve().parents[1]
PUBLIC=PROJECT/'Public'
@lru_cache(maxsize=None)
def payload(source_text,destination_text):
    source=PUBLIC/source_text.replace('\\','/')
    destination=Path(destination_text.replace('\\','/'))
    if not source.exists():raise AssertionError(f'Missing input: {source}')
    result={}
    for file in (source.rglob('*') if source.is_dir() else [source]):
        if file.is_file():
            name=(destination/file.relative_to(source) if source.is_dir() else destination).as_posix().casefold()
            result[name]=file
    return result
def install_nodes(nodes):
    files={}
    for node in nodes:
        selected=payload(node.attrib['source'],node.attrib.get('destination',''))
        if files.keys() & selected.keys():raise AssertionError('Installer file collision')
        files.update(selected)
    return files
class InstallerTests(unittest.TestCase):
    def test_all_4096_choices_and_no_shells(self):
        root=ET.parse(PUBLIC/'fomod/ModuleConfig.xml').getroot()
        modules=root.findall('.//plugin');self.assertEqual(len(modules),12)
        for selected in itertools.product([False,True],repeat=12):
            nodes=list(root.find('requiredInstallFiles'))
            for enabled,module in zip(selected,modules):
                if enabled:nodes.extend(module.find('files'))
            installed=install_nodes(nodes)
            self.assertIn('ahm_integrations.esp',installed)
            for name,file in installed.items():
                self.assertNotIn('..',Path(name).parts)
                self.assertNotIn(file.suffix.lower(),{'.cmd','.bat','.ps1','.py','.exe','.psc','.java','.cs','.swf','.bsa','.zip','.pdb'})
                if name.endswith('.esp'):self.assertIn('seq/'+Path(name).stem+'.seq',installed)
                if name.endswith('.dll'):self.assertEqual(Path(name).name,'ahm_runtimeui.dll')
    def test_combat_and_wolves_are_default_on(self):
        root=ET.parse(PUBLIC/'fomod/ModuleConfig.xml').getroot()
        for module in ['CombatGear','Wolves']:
            found=[node for node in root.findall('.//plugin') if node.find('files/folder').attrib['source'].split('\\')[-1]==module]
            self.assertEqual(len(found),1)
            self.assertEqual(found[0].find('typeDescriptor/type').attrib['name'],'Recommended')
    def test_withdrawal_filter_preserves_requested_status(self):
        text=(PUBLIC/'Modules/ConditionCues/SKSE/Plugins/NotificationFilter.ini').read_text(encoding='utf-8')
        patterns=[re.compile(line.split('=',1)[1]) for line in text.splitlines() if line.startswith('HideRegex=')]
        hidden=lambda message:any(p.search(message) for p in patterns)
        for message in ["Cum Hunger: I'm hungry", "I've become more addicted to cum - cum addict", "I've become less addicted to cum - cum tolerant",'You could use a drink...']:
            self.assertTrue(hidden(message),message)
        for message in ['Cum Addict: cum addict','Cannot cast this spell.','Your left arm is injured.','Gold (10) Added','You are carrying too much to run.']:
            self.assertFalse(hidden(message),message)
    def test_all_module_json_is_valid(self):
        for file in PUBLIC.rglob('*.json'):json.loads(file.read_text(encoding='utf-8-sig'))
    def test_no_dependency_implementations(self):
        names={f.name.lower() for f in PUBLIC.rglob('*') if f.is_file()}
        self.assertFalse(names.intersection({'skyrimunboundquestscript.pex','sexexpcommon.pex','_sls_cumaddict.pex','staticskilllevelingquestscript.pex','levelupmenu.swf'}))
if __name__=='__main__':unittest.main()
