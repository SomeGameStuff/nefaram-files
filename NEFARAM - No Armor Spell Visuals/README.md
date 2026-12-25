# NEFARAM - No Armor Spell Visuals

An ESL-flagged patch for the NEFARAM load order that removes the lingering body shader and hit art from Oakflesh, Stoneflesh, Ironflesh, Ebonyflesh, and Dragonhide. The spells retain their armor bonuses. Normal casting effects and sounds remain.

## Requirements and installation

The included plugin requires `Skyrim.esm`, `Update.esm`, `Immersive Sounds - Compendium.esp`, and `MysticismMagic.esp`. Install the ESP as an MO2 mod and enable it. Load it after other plugins that change the five armor-spell magic effects.

This plugin was built against the NEF-ORD-Asha-Test load order. It contains full overrides of five magic-effect records, based on that profile's winning records; using it in a different load order can overwrite other mods' changes to those records. Check for conflicts in xEdit or rebuild it against your own load order. This does not cover unrelated armor spells added by other mods.

## Rebuilding

`operations.json` is the houseCARL operation list used to build the patch: it clears `HitShader` and `HitEffectArt` on the five vanilla magic effects. With houseCARL pointed at the target MO2 instance, apply the operations as a new patch against that profile's winners, then ESL-flag the resulting patch. Load it after those winners and verify the five records. Rebuilding against a different load order may produce different masters.

The installed patch's records were checked in the NEF-ORD-Asha-Test load order; an in-game visual test has not yet been performed.
