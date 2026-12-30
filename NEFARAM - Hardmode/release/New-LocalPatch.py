"""Build copy/insert recipes against installed PEX files."""
import argparse
import base64
import hashlib
import json
from pathlib import Path


def sha(data):
    return hashlib.sha256(data).hexdigest()


def release_metadata(data):
    if data[:4] != bytes.fromhex("FA57C0DE"):
        raise ValueError("Expected Skyrim PEX")
    pos = 16
    values = []
    for _ in range(3):
        size = int.from_bytes(data[pos:pos + 2], "big")
        pos += 2
        values.append(data[pos:pos + size])
        pos += size
    source = values[0].replace(b"\\", b"/").split(b"/")[-1]
    strings = b"".join(len(s).to_bytes(2, "big") + s for s in (source, b"NEFARAM", b"Build"))
    return data[:16] + strings + data[pos:]


def delta(source, target):
    width = 8
    positions = {}
    for i in range(len(source) - width + 1):
        positions.setdefault(source[i:i + width], []).append(i)

    operations = []
    literal = bytearray()
    i = 0
    while i < len(target):
        best_at, best_len = 0, 0
        for at in positions.get(target[i:i + width], ()):
            n = width
            limit = min(len(source) - at, len(target) - i)
            while n < limit and source[at + n] == target[i + n]:
                n += 1
            if n > best_len:
                best_at, best_len = at, n
            if i + n == len(target):
                break
        if best_len >= width:
            if literal:
                operations.append({"bytes": base64.b64encode(literal).decode("ascii")})
                literal.clear()
            operations.append({"offset": best_at, "length": best_len})
            i += best_len
        else:
            literal.append(target[i])
            i += 1
    if literal:
        operations.append({"bytes": base64.b64encode(literal).decode("ascii")})
    recovered = b"".join(
        base64.b64decode(op["bytes"]) if "bytes" in op
        else source[op["offset"]:op["offset"] + op["length"]]
        for op in operations
    )
    if recovered != target:
        raise ValueError("PEX patch failed to round trip")
    return operations


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("runtime", type=Path)
    parser.add_argument("build", type=Path)
    parser.add_argument("manifest", type=Path)
    args = parser.parse_args()
    specs = (
        ("Start", "NEFARAM Start Patch/Scripts/SkyrimUnboundQuestScript.pex",
         "Starting Conditions/Scripts/SkyrimUnboundQuestScript.pex"),
        ("QuietNotifications", "Sexlab Survival Patch/Scripts/_sls_cumaddict.pex",
         "Condition Cues/Scripts/_sls_cumaddict.pex"),
        ("AdventuringXp", "Sex Grants Experience/Scripts/SexExpCommon.pex",
         "Experience/Scripts/SexExpCommon.pex"),
    )
    manifest = {}
    for module, original, built in specs:
        source = (args.runtime / "mods" / original).read_bytes()
        target = release_metadata((args.build / built).read_bytes())
        manifest[module] = {
            "input": original, "output": Path(built).name,
            "input_sha256": sha(source), "output_sha256": sha(target),
            "output_length": len(target), "ops": delta(source, target),
        }
    args.manifest.write_text(json.dumps(manifest, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"Verified {len(manifest)} local PEX recipes.")


if __name__ == "__main__":
    main()
