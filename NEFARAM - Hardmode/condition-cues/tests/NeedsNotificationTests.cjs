const fs = require('node:fs');
const assert = require('node:assert/strict');
const config = fs.readFileSync(process.argv[2], 'utf8');
const base = fs.readFileSync(process.argv[3], 'utf8').trimEnd();
assert.ok(config.startsWith(base), 'Existing notification filters must be preserved');
const extra = config.slice(base.length);
const patterns = [...extra.matchAll(/^HideRegex=(.+)$/gm)].map(m => new RegExp(m[1].trim()));
assert.equal(patterns.length, 6);
const hidden = text => patterns.some(p => p.test(text));
const hide = ['You could use a drink...', 'I could use a drink...', 'You are thirsty.',
    'I am feeling hungry.', 'You are exhausted.', 'Your thirst is quenched.',
    'The air is chilly.', 'The air is Warm.', 'The heat warms you.',
    'You are still feeling a little stressed...'];
const keep = ['You need a pickaxe to use this.', 'This lock cannot be picked. It requires a key to open.',
    'You cannot hold that without a hand.', 'UD ERROR - check console', 'Gold (437) Removed',
    'You are bleeding heavily - heal yourself before it is too late.', 'Autosaving...',
    'You need to stand in water to refill your bottles.'];
for (const text of hide) assert.ok(hidden(text), `Reminder leaked: ${text}`);
for (const text of keep) assert.ok(!hidden(text), `Action/error message hidden: ${text}`);
console.log(`Verified ${hide.length} quiet reminders, ${keep.length} retained action/error messages and original filter preservation.`);
