"""Regression checks for narrowly scoped third-party distribution grants."""
import copy
import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('ownership', Path(__file__).with_name('check-owned-files.py'))
ownership = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ownership)


class PermissionTests(unittest.TestCase):
    def setUp(self):
        self.name = 'Example/Scripts/Upstream.pex'
        self.data = b'\xfa\x57\xc0\xdeexample'
        self.policy = {
            'blocked_paths': ['*/BuildOutput/*'], 'blocked_basenames': ['Upstream.pex'],
            'blocked_hashes': {ownership.digest(self.data): {}}, 'owned_files': {},
            'permissions': {'example': {
                'author': 'Example Author', 'mod': 'Example Mod',
                'source_url': 'https://example.com/author-permissions', 'checked_on': '2026-12-29',
                'evidence': 'Reviewed author grant, retained in the permission record.',
                'credit': 'Example Author — Example Mod', 'conditions': 'Credit and preserve notices.',
                'scopes': sorted(ownership.PERMISSION_SCOPES),
            }},
            'permitted_files': {self.name: {
                'kind': 'permitted-third-party', 'sha256': ownership.digest(self.data),
                'evidence': 'Reviewed modified script and upstream chain.', 'permission_ids': ['example'],
            }},
        }

    def check(self, name=None, data=None):
        return ownership.check_file(name or self.name, self.data if data is None else data, self.policy)

    def test_exact_reviewed_grant_can_allow_previously_blocked_content(self):
        self.assertIsNone(self.check())

    def test_renaming_does_not_transfer_the_grant(self):
        self.assertIsNotNone(self.check(name='Other/Scripts/Renamed.pex'))

    def test_changed_content_needs_review(self):
        self.assertIn('changed', self.check(data=self.data + b'changed'))

    def test_missing_grant_is_rejected(self):
        self.policy['permissions'].clear()
        self.assertIsNotNone(self.check())

    def test_each_scope_is_required(self):
        scopes = self.policy['permissions']['example']['scopes']
        for missing in ownership.PERMISSION_SCOPES:
            with self.subTest(missing=missing):
                self.policy['permissions']['example']['scopes'] = [x for x in scopes if x != missing]
                self.assertIsNotNone(self.check())

    def test_each_upstream_contributor_needs_a_grant(self):
        self.policy['permitted_files'][self.name]['permission_ids'].append('missing-contributor')
        self.assertIsNotNone(self.check())

    def test_required_evidence_fields(self):
        baseline = copy.deepcopy(self.policy)
        for field in ('author', 'mod', 'source_url', 'checked_on', 'evidence', 'credit', 'conditions'):
            with self.subTest(field=field):
                self.policy = copy.deepcopy(baseline)
                del self.policy['permissions']['example'][field]
                self.assertIsNotNone(self.check())

    def test_invalid_date_or_scope_type(self):
        self.policy['permissions']['example']['checked_on'] = 'yesterday'
        self.assertIsNotNone(self.check())
        self.policy['permissions']['example']['checked_on'] = '2026-12-29'
        self.policy['permissions']['example']['scopes'] = ['modification', {}]
        self.assertIsNotNone(self.check())

    def test_generated_output_paths_remain_blocked(self):
        name = 'Example/BuildOutput/Upstream.pex'
        self.policy['permitted_files'][name] = self.policy['permitted_files'][self.name]
        self.assertIn('local-only', self.check(name=name))

    def test_archive_and_unsafe_path_checks_still_apply(self):
        self.assertIsNotNone(self.check(data=b'PK\x03\x04archive'))
        self.assertIsNotNone(self.check(name='../Upstream.pex'))

    def test_existing_owned_file_path_still_works(self):
        self.policy['blocked_basenames'].clear()
        self.policy['blocked_hashes'].clear()
        entry = self.policy['permitted_files'].pop(self.name)
        entry['kind'] = 'authored-addon-or-patch'
        self.policy['owned_files'][self.name] = entry
        self.assertIsNone(self.check())

    def test_dual_ownership_is_rejected(self):
        self.policy['owned_files'][self.name] = self.policy['permitted_files'][self.name]
        self.assertIsNotNone(self.check())


if __name__ == '__main__':
    unittest.main()
