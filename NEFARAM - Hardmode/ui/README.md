# Display settings

Open **MCM â†’ Actually Hard Mode â†’ Display**. Each control starts off and is saved independently.

| Setting | When enabled |
| --- | --- |
| Bars | TrueHUD shows player resources, nearby actor bars, and boss bars. |
| Status | **Open character sheet** opens Skyrim Character Sheet after the pause menu closes. |
| Widgets | Needs Widget AIO and STB Active Effects show their HUD widgets. |

The installation overlays default visibility settings for TrueHUD, Needs Widget, and STB Active Effects. SkyHUD keeps the original three resource meters hidden. The Bars toggle shows the separate TrueHUD meters at runtime. The character sheet opens through the MCM action. The local Magic menu patch removes the Active Effects category and rejects effect entries in both list matchers, including search and All. Spell, power and shout selection remain available. The Status toggle controls the separate character sheet; it does not restore Active Effects.

This build targets TrueHUD 1.1.10 with the Inventory Injector patch, Needs Widget AIO 3.0, STB Active Effects 1.4 and Skyrim Character Sheet 1.1.4 on NEF-ORD-Asha-Test. A UI mod replacement can change its menu names or movie functions. Check the matching providers before rebuilding for another profile.

For a smoke test, start with all three off. Toggle one at a time, return to gameplay and verify the other two stay off. Open and close the character sheet. Change cells and reload with Widgets on, then switch everything off and verify the dashboard is hidden again.

## Local Active Effects block (28 December 2026)

The current local patch removes the Active Effects category and excludes its records from Magic's normal and partitioned list filters. It identifies Magic through the supported movie's `_root.Menu_mc._categoryListIconArt[9]` marker (`mag_activeeffects`). Other menu contexts retain the original category and filter behavior, including inventory categories whose flags overlap effect flags.

This version changes only `Interface/skyui/inventorylists.swf`, built locally from the matching installed Dear Diary library. It leaves `magicmenu.swf`, all import URLs, imported symbols, and the original UI dependencies untouched. The earlier private-import design remains quarantined after a MagicMenu creation crash; see [the investigation](MENU-CRASH.md).

Build from the project with `node ui/Build-ActiveEffects.cjs "<MO2 root>/mods/Dear Diary Dark Mode (warm text)/Interface/magicmenu.swf" "BuildOutput/Interface/Interface/skyui/inventorylists.swf"`, or use `Build.ps1`. The recipe verifies both dependency hashes, checks relocated AVM1 branches and function lengths, verifies unchanged import tags, and runs 618 Magic/non-Magic cases. Keep generated third-party dependency output ignored and excluded from public Core/release archives; distribute only the original recipe.

Install the generated library into `Interface/skyui/inventorylists.swf` in the existing Actually Hard Mode - Interface add-on. Restart MO2 and Skyrim fully after deployment. Rollback: rename only that override to `inventorylists.swf.mohidden`, allowing the original Dear Diary library to win. Keep the earlier `magicmenu.swf` and private `ahm_inventorylists.swf` overrides quarantined.

Validation: static checks pass; live gameplay verification is pending. An isolated copied-profile launch was prepared, then canceled at the user's request before menu verification. The user will test. Check Magic via Tab and its hotkey, the former Active Effects tab position, search and All, repeated close/reopen, and inventory/barter. Spell, power and shout selection should remain available. If a crash recurs, roll back this single library override and inspect the new crash report before further changes. Other mods' condition readouts require their separate audit.
## Weapon support

The local Interface module also enforces held weapons when undressed. The rule starts enabled; control it under **MCM â†’ Actually Hard Mode â†’ Equipment**. See [weapon support](WEAPON-SUPPORT.md) for behavior, belt exceptions, build/deployment and playtests. The existing player alias initializes it on loading a save after relaunch; no new plugin or profile-list change is required.

## Hidden clocks

The local Interface build hides exact clock/calendar fields in sleep/wait, Tab, map and journal while preserving duration controls. See [hidden menu clocks](CLOCKS.md) for dependencies, build/deployment, checks and rollback. In-game checks remain pending.
