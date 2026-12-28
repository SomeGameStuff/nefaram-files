import importlib.util
import hashlib
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'tools' / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


guard = load('guard', 'check-owned-files.py')
patcher = load('patcher', 'apply-local-patch.py')


class OwnershipTests(unittest.TestCase):
    def setUp(self):
        self.policy = {'blocked_paths': ['artifacts/*'], 'blocked_basenames': ['upstream.pex', 'upstream.psc'], 'blocked_hashes': {}, 'owned_files': {}}

    def test_unknown_assets_and_embedded_archives_fail_closed(self):
        for name in ['Mod/new.dds', 'Mod/new.dll', 'Mod/download.zip']:
            self.assertIsNotNone(guard.check_file(name, b'unknown', self.policy))
        self.assertIsNotNone(guard.check_file('Mod/renamed.txt', b'DDS texture', self.policy))
        self.assertIsNotNone(guard.check_file('Mod/renamed.dat', b'PK\x03\x04archive', self.policy))

    def test_known_copied_content_cannot_be_renamed(self):
        data = b'upstream texture'
        self.policy['blocked_hashes'][guard.digest(data)] = {'former_path': 'old.dds'}
        self.assertIn('excluded content', guard.check_file('Mod/renamed.txt', data, self.policy))

    def test_authored_asset_is_bound_to_its_path_and_reviewed_hash(self):
        data = b'our original texture'
        self.policy['owned_files']['Mod/ours.dds'] = {'sha256': guard.digest(data), 'evidence': 'our retained source art'}
        self.assertIsNone(guard.check_file('Mod/ours.dds', data, self.policy))
        self.assertIsNotNone(guard.check_file('Mod/ours.dds', b'different', self.policy))
        self.assertIsNotNone(guard.check_file('Mod/copy.dds', data, self.policy))

    def test_upstream_script_and_local_build_paths_are_blocked(self):
        self.assertIsNotNone(guard.check_file('Other/Scripts/UPSTREAM.PEX', b'compiled', self.policy))
        self.assertIsNotNone(guard.check_file('artifacts/local-build/ours.txt', b'data', self.policy))

    def test_traversal_and_drive_paths_are_blocked(self):
        for name in ['../stolen.dds', '/absolute.dds', 'M/../../escape.txt', chr(90) + ':/file.txt']:
            self.assertIsNotNone(guard.check_file(name, b'data', self.policy))

    def test_reviewed_stub_has_exact_hash_and_line_ending_portability(self):
        data = b'Scriptname Upstream\n'
        name = 'Mod/build-stubs/upstream.psc'
        self.policy['owned_files'][name] = {'kind': 'compile-stub', 'sha256': guard.digest(data), 'evidence': 'local declarations'}
        self.assertIsNone(guard.check_file(name, data.replace(b'\n', b'\r\n'), self.policy))
        self.assertIsNotNone(guard.check_file(name, b'copied implementation', self.policy))

    def test_recipe_rejects_wrong_version_and_verifies_result(self):
        base = b'original\n'
        result = b'changed\n'
        recipe = {'kind': 'text-edits', 'base_encoding': 'utf-8', 'base_sha256': guard.digest(base),
                  'result_sha256': guard.digest(result), 'edits': [{'start': 0, 'end': 8, 'text': 'changed'}]}
        self.assertEqual(patcher.apply(recipe, base), result)
        with self.assertRaises(ValueError):
            patcher.apply(recipe, b'another version\n')
        recipe['edits'][0]['text'] = 'tampered'
        with self.assertRaises(ValueError):
            patcher.apply(recipe, base)

    def test_sparse_json_recipe_changes_only_specified_field(self):
        base = b'{"untouched": "dependency", "setting": 1}'
        target = b'{"setting":2,"untouched":"dependency"}'
        recipe = {'kind':'json-edits', 'base_encoding':'utf-8', 'base_sha256':guard.digest(base),
                  'result_sha256':guard.digest(target), 'edits':[{'op':'set', 'path':['setting'], 'value':2}]}
        import json
        self.assertEqual(json.loads(patcher.apply(recipe, base)), json.loads(target))


if __name__ == '__main__':
    unittest.main()
