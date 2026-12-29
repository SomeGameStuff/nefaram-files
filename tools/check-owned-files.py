#!/usr/bin/env python3
"""Fail closed on bundled dependencies and assets without reviewed provenance."""
import argparse
from datetime import date
import fnmatch
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import subprocess
import sys
import zipfile

RISKY = set('.dds .nif .hkx .wav .fuz .mp3 .ogg .flac .bsa .ba2 .dll .exe .swf .pex .psc .esp .esm .esl .seq .png .jpg .jpeg .webp .gif .tga .bmp .zip .7z .rar .bak .disabled'.split())
ARCHIVES = {'.zip', '.7z', '.rar', '.bsa', '.ba2'}
PERMISSION_SCOPES = {'modification', 'redistribution', 'off-site-upload', 'ai-assisted-modification'}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def fingerprint(name, data):
    # Git and Windows checkouts can disagree about source line endings.
    if PurePosixPath(name).suffix.lower() == '.psc':
        data = data.replace(b'\r\n', b'\n')
    return digest(data)


def permission_error(entry, policy):
    """Validate reviewed grants; this does not infer permission from a URL."""
    ids = entry.get('permission_ids')
    if not isinstance(ids, list) or not ids or any(not isinstance(item, str) for item in ids):
        return 'third-party file needs reviewed permission IDs for every upstream contributor'
    for permission_id in ids:
        grant = policy.get('permissions', {}).get(permission_id, {})
        fields = ('author', 'mod', 'source_url', 'checked_on', 'evidence', 'credit', 'conditions')
        if any(not isinstance(grant.get(field), str) or not grant[field].strip() for field in fields):
            return f'incomplete permission evidence: {permission_id}'
        if not grant['source_url'].startswith('https://'):
            return f'permission needs an official HTTPS source: {permission_id}'
        try:
            date.fromisoformat(grant['checked_on'])
        except ValueError:
            return f'invalid permission review date: {permission_id}'
        scopes = grant.get('scopes')
        if not isinstance(scopes, list) or any(not isinstance(scope, str) for scope in scopes):
            return f'invalid permission scopes: {permission_id}'
        if not PERMISSION_SCOPES.issubset(scopes):
            return f'permission does not cover this modified GitHub distribution: {permission_id}'
    return None


def check_file(name, data, policy):
    name = name.replace('\\', '/')
    path = PurePosixPath(name)
    if path.is_absolute() or '..' in path.parts or ':' in name:
        return 'unsafe or non-portable package path'
    lower = name.lower()
    if any(fnmatch.fnmatchcase(lower, pat.lower()) for pat in policy['blocked_paths']):
        return 'dependency, generated derivative, or local-only directory'
    owned = policy['owned_files'].get(name, {})
    permitted = policy.get('permitted_files', {}).get(name, {})
    if owned and permitted:
        return 'file cannot be both our own work and permitted third-party work'
    entry = owned or permitted
    sha = fingerprint(name, data)
    approved_permission = False
    if permitted:
        if permitted.get('kind') != 'permitted-third-party':
            return 'third-party entry must identify its permitted-third-party kind'
        reason = permission_error(permitted, policy)
        if reason:
            return reason
        if not permitted.get('evidence') or permitted.get('sha256') != sha:
            return 'third-party content changed since permission review'
        approved_permission = True
    approved_stub = entry.get('kind') == 'compile-stub' and entry.get('sha256') == fingerprint(name, data)
    if path.name.lower() in {n.lower() for n in policy['blocked_basenames']} and not (approved_stub or approved_permission):
        return 'upstream script override; distribute its local build recipe instead'
    if sha in policy['blocked_hashes'] and not approved_permission:
        return 'known excluded content (renaming does not establish ownership)'
    ext = path.suffix.lower()
    archive_magic = data.startswith((b'PK\x03\x04', b'7z\xbc\xaf\x27\x1c', b'Rar!', b'BSA\x00', b'BTDX'))
    if ext in ARCHIVES or archive_magic:
        return 'embedded archive; publish reviewed authored files separately'
    binary_asset = data.startswith((b'DDS ', b'Gamebryo File Format', b'NetImmerse File Format', b'TES4', b'MZ',
                                    b'\xfa\x57\xc0\xde', b'\xde\xc0\x57\xfa', b'\x89PNG\r\n', b'OggS', b'RIFF', b'\xff\xd8\xff'))
    if ext in RISKY or binary_asset:
        if not entry:
            return 'no reviewed ownership/provenance entry'
        if not entry.get('evidence') or entry.get('sha256') != sha:
            return 'content changed since ownership review; review provenance and update its hash'
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--repo', type=Path, default=Path(__file__).resolve().parents[1])
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument('--staged', action='store_true', help='check the complete Git index (default)')
    mode.add_argument('--paths-stdin', action='store_true', help='JSON array of actual package input files')
    mode.add_argument('--archive', type=Path, help='inspect every member of a ZIP before upload')
    ap.add_argument('--project', default='', help='repo-relative project root for ZIP member paths')
    args = ap.parse_args()
    root = args.repo.resolve()
    policy_path = root / 'ownership-policy.json'
    policy = json.loads(policy_path.read_text(encoding='utf-8-sig'))
    failures = []
    checked = 0

    def visit(name, data):
        nonlocal checked
        checked += 1
        reason = check_file(name, data, policy)
        if reason:
            failures.append(f'{name}: {reason}')

    if args.archive:
        with zipfile.ZipFile(args.archive) as archive:
            for member in archive.infolist():
                if not member.is_dir():
                    visit(str(PurePosixPath(args.project) / member.filename), archive.read(member))
    elif args.paths_stdin:
        for item in json.load(sys.stdin):
            path = Path(item)
            if not path.is_absolute():
                path = root / path
            path = path.resolve()
            if not path.is_relative_to(root):
                failures.append(f'{path.name}: package input is outside the source repository')
                continue
            visit(path.relative_to(root).as_posix(), path.read_bytes())
    else:
        # Read policy and bytes from the index as well: unstaged changes must not
        # make a commit appear to pass or fail against different file contents.
        policy = json.loads(subprocess.check_output(['git', 'show', ':ownership-policy.json'], cwd=root))
        records = subprocess.check_output(['git', 'ls-files', '--stage', '-z'], cwd=root).split(b'\0')
        parsed = []
        for record in filter(None, records):
            meta, raw_name = record.split(b'\t', 1)
            mode_bits, oid, stage = meta.split()
            name = raw_name.decode('utf-8')
            if stage != b'0' or mode_bits == b'160000':
                failures.append(f'{name}: unresolved merge or vendored submodule')
                continue
            if mode_bits == b'120000':
                failures.append(f'{name}: tracked symlinks require a separate review')
                continue
            parsed.append((name, oid))
        # Batch objects so Windows does not launch one Git process per asset.
        blobs = subprocess.check_output(['git', 'cat-file', '--batch'], input=b''.join(oid+b'\n' for _, oid in parsed), cwd=root)
        stream = io.BytesIO(blobs)
        for name, oid in parsed:
            header = stream.readline().split()
            if len(header) != 3 or header[1] != b'blob':
                raise ValueError(f'Cannot read staged file: {name}')
            data = stream.read(int(header[2]))
            if stream.read(1) != b'\n':
                raise ValueError('Invalid Git batch output')
            visit(name, data)
    print(f'Ownership check: {checked} files; {len(failures)} failures.')
    for failure in failures[:25]:
        print(f'  {failure}', file=sys.stderr)
    if len(failures) > 25:
        print(f'  ... {len(failures) - 25} additional failures', file=sys.stderr)
    return 1 if failures else 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError, zipfile.BadZipFile) as exc:
        print(f'Ownership check could not complete: {exc}', file=sys.stderr)
        sys.exit(2)
