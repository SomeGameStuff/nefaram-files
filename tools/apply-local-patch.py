#!/usr/bin/env python3
"""Apply our edit-only recipe to an original file obtained by the user."""
import argparse
import hashlib
import json
from pathlib import Path


def sha(data):
    return hashlib.sha256(data).hexdigest()


def normalize(text):
    return text.lstrip('\ufeff').replace('\r\n', '\n').replace('\r', '\n')


def apply(recipe, data):
    if sha(data) != recipe['base_sha256']:
        raise ValueError('Original hash differs from the pinned dependency. Obtain the specified version; do not apply this recipe to another version.')
    text = normalize(data.decode(recipe['base_encoding']))
    if recipe['kind'] == 'text-edits':
        previous = len(text) + 1
        for edit in reversed(recipe['edits']):
            start, end = edit['start'], edit['end']
            if not 0 <= start <= end <= len(text) or end > previous:
                raise ValueError('Overlapping or invalid patch offsets')
            text = text[:start] + edit['text'] + text[end:]
            previous = start
        result = text.encode('utf-8')
        if sha(result) != recipe['result_sha256']:
            raise ValueError('Reconstructed source differs from the reviewed result')
        return result
    if recipe['kind'] == 'json-edits':
        document = json.loads(text)
        for edit in recipe['edits']:
            parent = document
            keys = edit['path']
            for key in keys[:-1]:
                parent = parent[key]
            if edit['op'] == 'move':
                original = document
                for key in edit['from'][:-1]:
                    original = original[key]
                parent[keys[-1]] = original.pop(edit['from'][-1])
            elif edit['op'] == 'remove':
                del parent[keys[-1]]
            else:
                parent[keys[-1]] = edit['value']
        canonical = json.dumps(document, sort_keys=True, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
        if sha(canonical) != recipe['result_sha256']:
            raise ValueError('Reconstructed JSON differs from the reviewed result')
        return (json.dumps(document, indent=4, ensure_ascii=False) + '\n').encode('utf-8')
    raise ValueError('Unknown recipe kind')


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('recipe', type=Path)
    ap.add_argument('--source', required=True, type=Path)
    ap.add_argument('--output', required=True, type=Path, help='fresh local build file, never an installed mod')
    args = ap.parse_args()
    recipe = json.loads(args.recipe.read_text(encoding='utf-8-sig'))
    source, output = args.source.resolve(), args.output.resolve()
    if output == source or any(part.lower() == 'mods' for part in output.parts):
        raise ValueError('Write into a separate local build directory, never an installed mod or the original file')
    data = apply(recipe, source.read_bytes())
    if output.exists():
        if output.read_bytes() != data:
            raise ValueError('Output already exists with different contents; use a fresh output path')
    else:
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(data)
    print(f'Verified local build: {output.name}. Keep it out of Git and releases.')


if __name__ == '__main__':
    main()
