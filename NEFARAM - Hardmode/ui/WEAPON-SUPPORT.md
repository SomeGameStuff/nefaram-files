# Weapon support

The local AHM Interface module now includes a player-only rule, enabled by
default. Open **MCM â†’ Actually Hard Mode â†’ Equipment â†’ Require support to
sheath** to disable or re-enable it. Existing saves initialize the rule when
loaded after a full game restart; no new plugin or quest is needed.

With torso clothing or armor equipped, weapons behave normally. Without it,
equipping a weapon draws it after leaving the inventory or favorites menu.
Sheathing returns weapons in either hand to inventory. Removing torso clothing
while weapons are sheathed also unequips them; weapons already held remain
usable. The rule handles Weapon forms, including bows, crossbows and staves.
It does not change shields, arrows, spells, fists, item weight, ownership or
the ability to carry weapons in inventory. It never drops, deletes or locks
an item against later equipping.

Automatic support means an actually worn armor item in biped slot 32. Boots,
jewelry and gloves alone do not qualify. Custom outfits may need an explicit
exception: a skimpy item occupying slot 32 still counts until excluded, and a
belt in another slot counts only when approved. Locked devices are not removed.

The optional IED integration uses the installed native API's actor block owned
by `AHM_Interface.esp`. While unsupported it hides **all additional IED displays
on the player**, including inventory weapons and custom clutter. This does not
edit IED presets or other mods' blocks. Supported clothing or disabling the
rule removes only AHM's block. The weapon held by the engine remains usable.
Native animation/rendering behavior still needs the playtest below.

## Belt, harness and outfit exceptions

Edit `SKSE/Plugins/ActuallyHardMode/WeaponSupport.json` in the installed AHM
Interface mod, then restart and reload. This is standard PapyrusUtil form-list
JSON. Entries use a plugin-local hexadecimal FormID followed by the plugin:

```json
{
  "formList": {
    "supportingitems": ["0x000800|YourBeltMod.esp"],
    "unsupporteditems": []
  }
}
```

The above is an illustrative entry; the shipped lists are empty. An approved
item must be equipped and be an Armor form. Carrying a belt is insufficient.
Exclusions take precedence over both torso support and the approved list.
Configuration is read when the save loads or the MCM toggle changes. The scoped
deployment script preserves an existing installed exception list.

## Build and deployment

From this directory run `./Build-Equipment.ps1` to compile both original AHM
scripts, execute compiled-bytecode tests, and stage the two PEX files plus
configuration under `../BuildOutput/Interface`. Add `-Deploy` to update only
these files in the existing enabled `[NoDelete] Actually Hard Mode - Interface`
mod for `NEF-ORD-Asha-Test`. The normal project `../Build.ps1` also stages the
default configuration. The scoped build avoids regenerating unrelated modules.

Dependencies are the existing AHM interface module, SKSE, PapyrusUtil and
powerofthree's Papyrus Extender. IED is optional; its compile-only declaration
stub is never deployed. The test runner requires the locally installed Java
and ReSaver parser. Source/build work belongs in the project repository.

The deployment backs up replaced runtime files to
`<MO2 root>/__temp__/AHM-WeaponSupport-Backups/<timestamp>` and records old
and new hashes in `manifest.json`. Profile lists remain untouched. To roll back,
first disable the Equipment toggle and save so AHM releases its persistent IED
block, then exit and restore the backed-up scripts. The extra JSON can remain
or be removed after exiting. Do not edit the save file directly.

## Validation and pending engine checks

On 28 December 2026 both scripts compiled with **0 errors and 0 warnings**.
`tests/WeaponSupportPexTests.java` executes the actual player-alias PEX against
isolated native mocks. It covers menu-deferred draws, ordinary sheathing,
outfit stripping, held weapons, draw grace/timeout, both hand slots, identical
dual-wielded forms, explicit support/exclusion precedence, ten scene safety
conditions, toggle/reload behavior and isolation of IED blocks.

These tests do not run the game's scheduler, save migration, animations or DLLs.
After restarting the game, check on a copied save:

1. Load with a sheathed sword and no torso clothing. The weapon becomes
   unequipped. Put clothing on and confirm normal equip/draw/sheath behavior.
2. Undress and equip through inventory, favorites and a hotkey. Leave the menu:
   the weapon draws. Sheath it: it returns to inventory with its enchantment,
   tempering and ownership intact. Repeat in first and third person.
3. Remove clothing once while sheathed and once while holding a weapon. Test
   distinct and identical dual-wielded weapons, a left-hand staff, a bow and a
   crossbow, plus an ordinary outfit from this profile.
4. Verify no inventory weapon display floats on the naked body. Re-dress or
   disable the toggle and verify IED displays return, with other presets intact.
   Check Simple Dual Sheath, quivers, bound weapons and custom IED attachments.
5. Enter/leave a scripted scene, defeat, furniture and a mount. No forced draw
   or unequip during the sequence. Recheck afterward. Test Burdens rejecting
   a weapon and confirm no repeated draw/equip loop.
6. Disable, save, restart and reload: it stays disabled. Enable and repeat the
   restart. Verify the new Equipment page and existing Display/New Game pages.

If an animation or rendering conflict occurs, use the Equipment toggle to
release AHM's block and pause the rule while preserving the existing AHM setup.

## Inventory equip correction

The first in-game report used Campfire's Stone Hatchet from inventory. The
original rule could cancel its queued draw while the inventory disabled controls
or while the engine had not yet populated the hand slot. Regression tests
reproduce those failure paths against the original PEX.

The corrected alias retains equip intent across menu/control transitions and
temporarily empty hands. It also recognizes newly equipped weapons when polling
beats event delivery, then calls the native draw operation after menus and control
locks clear. A delayed draw has one retry and a four-second grace period. Real
scripted scenes still cancel automatic drawing; ordinary sheathing and stripping
still return unsupported sheathed weapons to inventory. Existing equipped items
are snapshotted on loading so they are not mistaken for a new selection.

Additional compiled-PEX cases cover menu controls, delayed hand assignment,
delayed equip events, recovery on the second draw request and cancelled equips.
The specific Stone Hatchet inventory path still requires an engine retest after
restarting Skyrim. Native mocks cannot establish animation/rendering success.
