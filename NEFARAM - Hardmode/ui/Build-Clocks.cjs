// Original local edit recipe. Build against your own matching installed movies.
// Generated dependency-derived SWFs stay local and must not be redistributed.
const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const specs = [
    { file: 'sleepwaitmenu.swf', provider: 'Dear Diary Dark Mode (warm text)', hash: '53e657e2fdf2ddcc226b36f73465688feb84edc9bd75b7f3a491bd0b6aef314b', field: 'CurrentTime', count: 1 },
    { file: 'map.swf', provider: 'Dear Diary Dark Mode (warm text)', hash: 'b56a422838ee9f8ccc1919d48ad7d5aedf083c7337e1cc3054ccc171eb0cf1a6', field: 'DateText', count: 1 },
    { file: 'tweenmenu.swf', provider: 'Dear Diary Dark Mode (warm text)', hash: '61955b121b796bac7263deffa4543d771de0070b1c693efbcfe46f3f3c619fde', field: 'DateText', count: 1 },
    { file: 'quest_journal.swf', provider: 'Dear Diary DM and Paper Difficulty Persistence Fixes', hash: '05659447475f6e587e72285fcb2463dc01d8c70c3bc83f4ab7b53e6b29480974', field: 'DateText', count: 2 }
];
const hash = b => crypto.createHash('sha256').update(b).digest('hex');
function reader(data, at) {
    let bit = at * 8;
    return { read(n) { let v = 0; while (n--) { assert(bit < data.length * 8); v = v * 2 + ((data[bit >> 3] >> (7 - (bit++ & 7))) & 1); } return v; }, end() { return Math.ceil(bit / 8); } };
}
function matrixEnd(data, at) {
    const r = reader(data, at);
    if (r.read(1)) { const n = r.read(5); r.read(n); r.read(n); }
    if (r.read(1)) { const n = r.read(5); r.read(n); r.read(n); }
    const n = r.read(5); r.read(n); r.read(n); return r.end();
}
function color(data, at) {
    const r = reader(data, at), add = r.read(1), mult = r.read(1), n = r.read(4);
    const signed = () => { const v = r.read(n); return n && v >= 2 ** (n - 1) ? v - 2 ** n : v; };
    const mul = mult ? Array.from({ length: 4 }, signed) : [256, 256, 256, 256];
    const plus = add ? Array.from({ length: 4 }, signed) : [0, 0, 0, 0];
    return { mul, plus, end: r.end() };
}
function transparentColor() {
    // CXFORMWITHALPHA: no additions; RGB multiplier 1, alpha multiplier 0.
    let bits = '01' + '1010';
    for (const v of [256, 256, 256, 0]) bits += v.toString(2).padStart(10, '0');
    bits = bits.padEnd(Math.ceil(bits.length / 8) * 8, '0');
    return Buffer.from(bits.match(/.{8}/g).map(s => parseInt(s, 2)));
}
function tags(data, start, end) {
    const found = []; let p = start;
    while (p < end) {
        const at = p, header = data.readUInt16LE(p); p += 2;
        let length = header & 63;
        if (length === 63) { length = data.readUInt32LE(p); p += 4; }
        const next = p + length; assert(next <= end, 'Tag outside container');
        found.push({ at, code: header >> 6, start: p, end: next }); p = next;
    }
    assert.equal(p, end); return found;
}
function placement(data, tag) {
    if (![26, 70].includes(tag.code)) return null;
    let p = tag.start; const flags = data[p++], flags2 = tag.code === 70 ? data[p++] : 0;
    const depth = data.readUInt16LE(p); p += 2;
    if ((flags2 & 8) || ((flags2 & 16) && (flags & 2))) { while (data[p++]); }
    let id = null;
    if (flags & 2) { id = data.readUInt16LE(p); p += 2; }
    if (flags & 4) p = matrixEnd(data, p);
    const cxAt = p; if (flags & 8) p = color(data, p).end;
    const cxEnd = p; if (flags & 16) p += 2;
    let name = '';
    if (flags & 32) { const start = p; while (data[p++]); name = data.toString('utf8', start, p - 1); }
    assert(p <= tag.end, 'Placement outside tag');
    return { flags, depth, id, name, cxAt, cxEnd };
}
function header(code, length) {
    const b = Buffer.alloc(6); b.writeUInt16LE((code << 6) | 63); b.writeUInt32LE(length, 2); return b;
}
function frameStart(data) { return 8 + Math.ceil((5 + 4 * (data[8] >> 3)) / 8) + 4; }
function patchContainer(data, start, end, spec, edits, parents = []) {
    return Buffer.concat(tags(data, start, end).map(t => {
        if (t.code === 39) {
            const payload = Buffer.concat([data.subarray(t.start, t.start + 4), patchContainer(data, t.start + 4, t.end, spec, edits, [...parents, data.readUInt16LE(t.start)])]);
            // Keep original tag headers too when no descendant changed.
            if (payload.equals(data.subarray(t.start, t.end))) return data.subarray(t.at, t.end);
            return Buffer.concat([header(t.code, payload.length), payload]);
        }
        const p = placement(data, t);
        if (!p || p.name !== spec.field) return data.subarray(t.at, t.end);
        assert(p.flags & 2, 'Clock placement must define a character');
        assert(!(p.flags & 8), 'Unexpected existing clock color transform');
        const before = Buffer.from(data.subarray(t.start, p.cxAt)); before[0] |= 8;
        const payload = Buffer.concat([before, transparentColor(), data.subarray(p.cxEnd, t.end)]);
        edits.push({ parents, depth: p.depth, id: p.id, name: p.name });
        return Buffer.concat([header(t.code, payload.length), payload]);
    }));
}
function verifyContainer(original, output, aStart, aEnd, bStart, bEnd, spec, counts, parents = []) {
    const a = tags(original, aStart, aEnd), b = tags(output, bStart, bEnd); assert.equal(b.length, a.length);
    for (let i = 0; i < a.length; i++) {
        const x = a[i], y = b[i]; assert.equal(y.code, x.code);
        if (x.code === 39) {
            assert.deepEqual(output.subarray(y.start, y.start + 4), original.subarray(x.start, x.start + 4));
            verifyContainer(original, output, x.start + 4, x.end, y.start + 4, y.end, spec, counts, [...parents, original.readUInt16LE(x.start)]); continue;
        }
        const p = placement(original, x), q = placement(output, y);
        if (p?.name === spec.field) {
            assert.equal(q.name, p.name); assert.equal(q.id, p.id); assert.equal(q.depth, p.depth);
            assert.equal(q.flags, p.flags | 8);
            const c = color(output, q.cxAt); assert.deepEqual(c.mul, [256, 256, 256, 0]); assert.deepEqual(c.plus, [0, 0, 0, 0]);
            // All possible source alpha values, including newly assigned HTML text, vanish.
            for (let alpha = 0; alpha <= 255; alpha++) assert.equal(alpha * c.mul[3] / 256 + c.plus[3], 0);
            const restored = Buffer.concat([output.subarray(y.start, q.cxAt), output.subarray(q.cxEnd, y.end)]);
            restored[0] &= ~8; assert.deepEqual(restored, original.subarray(x.start, x.end)); counts.fields++;
            // No subsequent timeline placement at this depth can restore its transform.
            assert.equal(a.filter(t => { const v = placement(original, t); return v?.depth === p.depth; }).length, 1);
        } else {
            assert.deepEqual(output.subarray(y.at, y.end), original.subarray(x.at, x.end), 'Unrelated tag changed');
            if ([12, 59].includes(x.code)) counts.actionTags++;
            if (p?.name) counts.controls++;
        }
    }
}
function build(mods, destination) {
    const products = [];
    for (const spec of specs) {
        const input = path.join(mods, spec.provider, 'Interface', spec.file), target = path.join(destination, spec.file);
        assert.notEqual(path.resolve(input).toLowerCase(), path.resolve(target).toLowerCase());
        const bytes = fs.readFileSync(input); assert.equal(hash(bytes), spec.hash, 'Unsupported dependency: ' + input);
        const signature = bytes.toString('ascii', 0, 3);
        assert(['CWS', 'FWS'].includes(signature));
        const original = signature === 'CWS' ? Buffer.concat([bytes.subarray(0, 8), zlib.inflateSync(bytes.subarray(8))]) : Buffer.from(bytes);
        assert.equal(original.length, original.readUInt32LE(4));
        const start = frameStart(original), edits = [];
        const output = Buffer.concat([original.subarray(0, start), patchContainer(original, start, original.length, spec, edits)]);
        output.writeUInt32LE(output.length, 4); assert.equal(edits.length, spec.count, 'Unexpected clock count: ' + spec.file);
        const counts = { fields: 0, actionTags: 0, controls: 0 };
        verifyContainer(original, output, start, original.length, frameStart(output), output.length, spec, counts);
        assert.equal(counts.fields, spec.count);
        if (spec.file === 'sleepwaitmenu.swf') {
            // Preserve duration display, slider, both input modes and wait/sleep states.
            for (const token of ['HoursSlider', 'HoursText', 'AcceptGamepadButton', 'CancelGamepadButton', 'AcceptMouseButton', 'CancelMouseButton', '$Wait how long?', '$Rest how long?', 'SetCurrentTime']) assert(output.includes(Buffer.from(token)));
        }
        const compressed = Buffer.concat([output.subarray(0, 8), zlib.deflateSync(output.subarray(8))]);
        compressed.write('CWS', 0, 'ascii');
        assert.deepEqual(zlib.inflateSync(compressed.subarray(8)), output.subarray(8));
        products.push({ spec, target, bytes: compressed, counts, edits });
    }
    // Finish every dependency and preservation check before writing any output.
    fs.mkdirSync(destination, { recursive: true });
    for (const p of products) { fs.writeFileSync(p.target, p.bytes); console.log(`${p.spec.file}: ${p.counts.fields} invisible clock fields; ${p.counts.actionTags} action tags and ${p.counts.controls} other named controls preserved.`); }
    console.log('Built 4 local clock overrides; 5 fields and 1280 alpha cases verified.');
}
module.exports = { build, specs };
if (require.main === module) {
    const [mods, destination] = process.argv.slice(2);
    assert(mods && destination, 'Usage: node Build-Clocks.cjs <MO2 mods directory> <local output Interface directory>');
    build(mods, destination);
}
