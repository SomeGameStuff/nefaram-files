// Original local edit recipe; requires the user's matching Dear Diary movie.
// Never distribute the generated third-party movie with Actually Hard Mode.
const fs = require('node:fs');
const path = require('node:path');
const zlib = require('node:zlib');
const crypto = require('node:crypto');
const assert = require('node:assert/strict');
const inputHash = '9f88a181d5f09a3a1ccf2bc68e590b53168ec37bdd6d077c390854964c056344';
const libraryHash = '8d4a544d9ef51902824c50942754d876271e380f0305552f3a117a174e97ecdd';
const mainRanges = [[23104, 23735], [28445, 28510], [28546, 28754]];
const concat = (...parts) => Buffer.concat(parts);
function u16(n) { const b = Buffer.alloc(2); b.writeUInt16LE(n); return b; }
function action(op, data = Buffer.alloc(0)) { return op < 128 ? Buffer.from([op]) : concat(Buffer.from([op]), u16(data.length), data); }
function push(...values) {
    return action(0x96, concat(...values.map(v => {
        if (typeof v === 'string') return concat(Buffer.from([0]), Buffer.from(v + '\0'));
        if (typeof v === 'boolean') return Buffer.from([5, +v]);
        if (v && v.reg !== undefined) return Buffer.from([4, v.reg]);
        const b = Buffer.alloc(5); b[0] = 7; b.writeInt32LE(v, 1); return b;
    })));
}
const reg = n => ({ reg: n });
function branch(op, displacement) { const b = Buffer.alloc(2); b.writeInt16LE(displacement); return action(op, b); }
function magicPredicate() {
    // This icon-art marker belongs to MagicMenu in the supported installed movie.
    // Resolve it at call time so the shared component retains other menus' behavior.
    return concat(push('_root'), action(0x1c), push('Menu_mc'), action(0x4e),
        push('_categoryListIconArt'), action(0x4e), push(9), action(0x4e),
        push('mag_activeeffects'), action(0x49));
}
function filterGuard(register) {
    // if (entry.filterFlag & 256) return false; otherwise run the original matcher.
    const rejectEffect = concat(push(reg(register), 'filterFlag'), action(0x4e), push(256), action(0x60), action(0x12),
        branch(0x9d, 6), push(false), action(0x3e));
    return concat(magicPredicate(), action(0x12), branch(0x9d, rejectEffect.length), rejectEffect);
}
function scanActions(data, start, end, nodes = [], functions = []) {
    for (let p = start; p < end;) {
        const at = p, op = data[p++];
        const size = op >= 128 ? data.readUInt16LE(p) : 0;
        if (op >= 128) p += 2;
        const body = p, next = p + size;
        assert(next <= end, 'Action outside its container');
        const node = { at, op, body, next }; nodes.push(node);
        if (op === 0x8e || op === 0x9b) {
            while (data[p++]);
            const count = data.readUInt16LE(p); p += 2;
            if (op === 0x8e) p += 3;
            for (let i = 0; i < count; i++) {
                if (op === 0x8e) p++;
                while (data[p++]);
            }
            const sizeAt = p, codeStart = p + 2, codeEnd = codeStart + data.readUInt16LE(p);
            assert.equal(codeStart, next, 'Unexpected function action layout');
            assert(codeEnd <= end, 'Function outside its container');
            functions.push({ sizeAt, codeStart, codeEnd });
            scanActions(data, codeStart, codeEnd, nodes, functions);
            p = codeEnd;
        } else p = next;
    }
    return { nodes, functions };
}
function swfTags(data) {
    const frameEnd = 8 + Math.ceil((5 + 4 * (data[8] >> 3)) / 8) + 4;
    const tags = [];
    for (let p = frameEnd; p < data.length;) {
        const at = p, header = data.readUInt16LE(p); p += 2;
        let length = header & 63;
        if (length === 63) { length = data.readUInt32LE(p); p += 4; }
        const end = p + length; assert(end <= data.length);
        tags.push({ at, code: header >> 6, start: p, end }); p = end;
    }
    return { frameEnd, tags };
}
function patch(data, ranges = mainRanges) {
    const categoryAt = ranges[0][0] + 131, skipAt = ranges[0][0] + 324;
    const edits = [{ at: categoryAt, bytes: null }, { at: ranges[1][0], bytes: filterGuard(1) }, { at: ranges[2][0], bytes: filterGuard(7) }];
    const categoryTest = concat(push(reg(2), reg(3), reg(13)), action(0x47), action(0x4e), push(256), action(0x49));
    const prefix = concat(magicPredicate(), action(0x12), branch(0x9d, categoryTest.length + 5));
    edits[0].bytes = concat(prefix, categoryTest, branch(0x9d, 0));
    const mapped = (p, instruction = false) => p + edits.reduce((n, e) => n + ((e.at < p || (instruction && e.at === p)) ? e.bytes.length : 0), 0);
    const branchAt = mapped(categoryAt) + prefix.length + categoryTest.length;
    edits[0].bytes = concat(prefix, categoryTest, branch(0x9d, mapped(skipAt) - branchAt - 5));
    const { frameEnd, tags } = swfTags(data);
    const chunks = [Buffer.from(data.subarray(0, frameEnd))];
    let changedTags = 0;
    for (const tag of tags) {
        const selected = edits.filter(e => e.at >= tag.start && e.at < tag.end);
        if (!selected.length) { chunks.push(data.subarray(tag.at, tag.end)); continue; }
        assert([12, 59].includes(tag.code));
        assert.equal(tag.start - tag.at, 6, 'Expected long tag header');
        const { nodes, functions } = scanActions(data, tag.start + (tag.code === 59 ? 2 : 0), tag.end);
        for (const e of selected) assert(nodes.some(n => n.at === e.at), 'Edit is not on an instruction boundary');
        const segments = []; let p = tag.start;
        for (const e of selected) { segments.push(data.subarray(p, e.at), e.bytes); p = e.at; }
        segments.push(data.subarray(p, tag.end)); const payload = concat(...segments);
        const offset = old => mapped(old, true) - mapped(tag.start);
        for (const node of nodes) {
            if (node.op === 0x99 || node.op === 0x9d) {
                const target = node.next + data.readInt16LE(node.body);
                const delta = mapped(target) - mapped(node.next);
                payload.writeInt16LE(delta, offset(node.body));
            }
        }
        for (const fn of functions) payload.writeUInt16LE(mapped(fn.codeEnd) - mapped(fn.codeStart), offset(fn.sizeAt));
        const header = Buffer.alloc(6); header.writeUInt16LE((tag.code << 6) | 63); header.writeUInt32LE(payload.length, 2);
        chunks.push(header, payload); changedTags++;
    }
    assert.equal(changedTags, 2);
    const output = concat(...chunks); output.writeUInt32LE(output.length, 4);
    // Validate every touched action stream and branch after relocation.
    for (const tag of swfTags(output).tags.filter(t => [12, 59].includes(t.code))) {
        const { nodes, functions } = scanActions(output, tag.start + (tag.code === 59 ? 2 : 0), tag.end);
        const boundaries = new Set([...nodes.map(n => n.at), tag.end, ...functions.map(f => f.codeEnd)]);
        for (const node of nodes.filter(n => n.op === 0x99 || n.op === 0x9d))
            assert(boundaries.has(node.next + output.readInt16LE(node.body)), 'Branch misses an instruction boundary');
    }
    return { output, mapped };
}
// Small AVM1 interpreter exercises the actual patched category builder and matchers.
function run(data, start, end, registers, pool, root = {}) {
    const stack = []; let p = start, steps = 0;
    while (p < end) {
        assert(++steps < 10000, 'Action loop did not terminate');
        const op = data[p++], size = op >= 128 ? data.readUInt16LE(p) : 0;
        if (op >= 128) p += 2;
        let q = p; p += size;
        const pop = () => stack.pop();
        if (op === 0x96) {
            while (q < p) {
                const type = data[q++];
                if (type === 0) { const at = q; while (data[q++]); stack.push(data.toString('utf8', at, q - 1)); }
                else if (type === 3) stack.push(undefined);
                else if (type === 4) stack.push(registers[data[q++]]);
                else if (type === 5) stack.push(!!data[q++]);
                else if (type === 6) { const b = concat(data.subarray(q + 4, q + 8), data.subarray(q, q + 4)); stack.push(b.readDoubleLE()); q += 8; }
                else if (type === 7) { stack.push(data.readInt32LE(q)); q += 4; }
                else if (type === 8) stack.push(pool[data[q++]]);
                else if (type === 9) { stack.push(pool[data.readUInt16LE(q)]); q += 2; }
                else throw Error('Unsupported push ' + type);
            }
        } else if (op === 0x87) registers[data[q]] = stack.at(-1);
        else if (op === 0x1c) { const name = pop(); assert.equal(name, '_root'); stack.push(root); }
        else if (op === 0x17) pop();
        else if (op === 0x4c) stack.push(stack.at(-1));
        else if (op === 0x12) stack.push(!pop());
        else if (op === 0x50) stack.push(pop() + 1);
        else if (op === 0x4e) { const key = pop(), obj = pop(); stack.push(obj?.[key]); }
        else if (op === 0x4f) { const value = pop(), key = pop(), obj = pop(); obj[key] = value; }
        else if ([0x47, 0x48, 0x49, 0x60, 0x65].includes(op)) {
            const b = pop(), a = pop(); stack.push(op === 0x47 ? a + b : op === 0x48 ? a < b : op === 0x49 ? a == b : op === 0x60 ? a & b : a >>> b);
        } else if (op === 0x9d) { if (pop()) p += data.readInt16LE(q); }
        else if (op === 0x99) p += data.readInt16LE(q);
        else if (op === 0x3e) return pop();
        else if (op === 0x43) { const count = pop(), obj = {}; for (let i = 0; i < count; i++) { const v = pop(); obj[pop()] = v; } stack.push(obj); }
        else if (op === 0x52) { const name = pop(), obj = pop(), count = pop(), args = []; for (let i = 0; i < count; i++) args.push(pop()); stack.push(obj[name](...args)); }
        else throw Error('Unsupported test action ' + op.toString(16));
    }
    assert.equal(stack.length, 0, 'Function left values on stack');
}
function pools(data) {
    const found = [];
    for (const tag of swfTags(data).tags.filter(t => [12, 59].includes(t.code))) {
        const { nodes } = scanActions(data, tag.start + (tag.code === 59 ? 2 : 0), tag.end);
        for (const n of nodes.filter(n => n.op === 0x88)) {
            let p = n.body + 2, values = [];
            for (let i = 0; i < data.readUInt16LE(n.body); i++) { const at = p; while (data[p++]); values.push(data.toString('utf8', at, p - 1)); }
            found.push({ at: n.at, values });
        }
    }
    return found;
}
function verify(original, output, mapped, ranges = mainRanges, magic = true) {
    const poolFor = at => pools(original).filter(p => p.at < at).at(-1).values;
    let cases = 0;
    const categories = [511, 32768, 1, 2, 4, 8, 16, 32, 64, 128, 256];
    const root = { Menu_mc: { _categoryListIconArt: magic ? [...Array(9), 'mag_activeeffects'] : ['cat_favorites', 'inv_all'] } };
    function categoryResult(data, start, end) {
        const entries = [], categoryList = { clearList() { entries.length = 0; }, __get__entryList() { return entries; }, InvalidateData() {} };
        run(data, start, end, { 1: { categoryList, _bTabbed: false }, 2: categories.flatMap(f => ['category-' + f, f, true]) }, poolFor(ranges[0][0]), root);
        return entries;
    }
    const [categoryStart, categoryEnd] = ranges[0];
    const before = categoryResult(original, categoryStart, categoryEnd), after = categoryResult(output, mapped(categoryStart), mapped(categoryEnd));
    assert.deepEqual(after, magic ? before.filter(e => e.flag !== 256) : before); cases++;
    for (const [start, end, register] of [[...ranges[1], 1], [...ranges[2], 7]]) {
        for (const entry of [undefined, {}, ...[0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 257, 32769].map(filterFlag => ({ filterFlag }))]) {
            for (const flag of [1, 2, 4, 8, 16, 32, 64, 128, 256, 511, -1]) {
                const registers = { [register]: entry, 2: flag };
                const expected = magic && (entry?.filterFlag & 256) ? false : run(original, start, end, { ...registers }, poolFor(start), root);
                assert.equal(run(output, mapped(start), mapped(end), { ...registers }, poolFor(start), root), expected); cases++;
            }
        }
    }
    return cases;
}
const [input, destination] = process.argv.slice(2);
assert(input && destination, 'Usage: node Build-MagicMenu.cjs <installed magicmenu.swf> <local output.swf>');
assert.notEqual(path.resolve(input).toLowerCase(), path.resolve(destination).toLowerCase(), 'Input must stay untouched');
function readDependency(filename, hash) {
    const bytes = fs.readFileSync(filename);
    assert.equal(crypto.createHash('sha256').update(bytes).digest('hex'), hash, 'Unsupported dependency: ' + filename);
    assert.equal(bytes.subarray(0, 3).toString(), 'CWS');
    const data = concat(bytes.subarray(0, 8), zlib.inflateSync(bytes.subarray(8)));
    assert.equal(data.length, data.readUInt32LE(4)); return data;
}

function encode(data) {
    const result = concat(data.subarray(0, 8), zlib.deflateSync(data.subarray(8)));
    assert.deepEqual(zlib.inflateSync(result.subarray(8)), data.subarray(8)); return result;
}
const original = readDependency(input, inputHash);
const libraryInput = path.join(path.dirname(input), 'skyui', 'inventorylists.swf');
const library = readDependency(libraryInput, libraryHash);
const ranges = mainRanges.map(([start, end]) => {
    const body = original.subarray(start, end), at = library.indexOf(body);
    assert(at >= 0 && library.indexOf(body, at + 1) === -1, 'Expected one matching imported function');
    return [at, at + body.length];
});
const { output, mapped } = patch(library, ranges);
const count = verify(library, output, mapped, ranges, true) + verify(library, output, mapped, ranges, false);
const originalImports = swfTags(library).tags.filter(t => [57, 71].includes(t.code)).map(t => library.subarray(t.at, t.end).toString('hex'));
const patchedImports = swfTags(output).tags.filter(t => [57, 71].includes(t.code)).map(t => output.subarray(t.at, t.end).toString('hex'));
assert.deepEqual(patchedImports, originalImports, 'Imports changed');
assert.notEqual(path.resolve(libraryInput).toLowerCase(), path.resolve(destination).toLowerCase(), 'Shared original must stay untouched');
fs.mkdirSync(path.dirname(path.resolve(destination)), { recursive: true });
fs.writeFileSync(destination, encode(output));
console.log('Verified ' + count + ' Magic and non-Magic AVM1 cases; original imports unchanged. Built ' + destination);
