# Technical notes and test plan

[Design](PLAN.md) · [Progression](PROGRESSION.md)

## Evidence and boundaries

Local inspection on 26 December 2026 used houseCARL on **NEF-ORD-Asha-Test** in the portable NEFARAM instance. The stock **NEFARAM** profile lists and selected loose assets were checked separately. The test profile includes personal additions. Build against the stock list first. Use plugin-local IDs, never runtime prefixes. Nothing here is an observation of a running save.

* The stock and ORD `McmRecorder/HARD MODE (FEMALE ONLY)` folders matched on seven step files, 26 actions. The older five-file repo write-up differs. Current steps cover SexLab Survival, DF, SLHH Expansion, SLSF Fame Comments, Devious Curses, Devious Lore and SunHelm. Both 0007 files matter. Check playback completion in game. SunHelm's `$ToggleFT` is labeled Disable Fast Travel.
* Normal setup includes pausing DF. The hard recording unpauses it and sets the license base price to 1,000. It does not set the extra follower percentage. Current survival steps include 21:00–06:00 curfew, tolls, licenses, stash tracking, compass mechanics, trauma and sleep deprivation. Respect the existing preset's character restriction. Keep independent add-on modules usable without replaying it. Never silently run the preset.
* ORD uses `[NoDelete] ORD - SKSE Output` where stock uses `SKSE Output`. Read the winners at build time. The installed NEFARAM Utils configuration can route New through a prepared save. A new game test must include this path. Check for existing aliases, stored points, MCM values and registered events.

## UI implementation

| Layer | Local evidence | Implementation and failure check |
|---|---|---|
| Tab and character view | Dear Diary Dark Mode (warm text) supplies Tween, Inventory and Magic movies. Dear Diary Dark - The Unofficial Patches supplies Stats. Skyrim Character Sheet provides a tween hint. | Trace menu names, selected clip, command and events on Tab-right before choosing a hook. Disable the status action and hit target, preserve inventory and skill access, and test controller focus. The icon's exact runtime destination remains unverified. |
| Sheet shortcuts | `SkyrimCharacterSheet_Input.json` has open and inventory bindings of 10, inventory enabled. The key reminder shows 9. The UI add-on's quest registers Inventory and Magic and loads `_root.ChrSheet` from `charactersheet_inject.swf`. | Disable the supported bindings and inventory integration, test remapping, hide the hint and prevent the injected movie from opening. Do not swallow the number key globally. |
| Resource bars | NEFARAM Patches supplies HUDMenu and SkyHUD text. TrueHUD player widget and actor info bars are enabled. | Suppress both vanilla and TrueHUD paths, including boss overrides, mount, transformed and bleedout views. Test the vanilla bars do not reappear when TrueHUD is off. |
| Widgets | NeedsWidget_Custom has `bShowWidget=1`. STB Active Effects, Follower Panel, Detection Meter, Oxygen Meter 2, Casting Bar, Compass Navigation Overhaul, moreHUD and Contextual Crosshair are present. | Start with provider settings. Audit SkyUI effects, SunHelm, clock, durability, lock-on, moreHUD tooltips, quest trackers, XP and skill notifications. Test each provider independently. Preserve mod logic behind any display. |
| Alternate reports | Local key reminder lists U for Hide HUD, G for Survival Menu and minus for STB Active Effects. Notification history, MCM and multiple mod menus exist. | Suppress check-only actions and condition data before logging. Keep survival actions, quest notifications, financial dialogue and recovery tools. Check Magic → Active Effects, Favorites, inventory comparisons, crafting, training, sleep, journal, level-up, shrines, self-inspect powers and mod status tabs. |

Prefer a generated loose settings overlay plus narrowly targeted interface changes. Use a local patch against the matching winning movie where provider settings cannot remove a view. If a native menu guard is necessary, prototype it against the supported runtime before committing to a DLL. Prefer blocking a specific menu action or clip, never a global Show/Hide UI toggle. Test for one-frame leaks, invisible clickable controls, broken focus and menus that never release the player. Scope any script work to menu events and state transitions. No per-frame Papyrus loop.

For each provider record its winning version, configuration key or hook, how to trigger a leak, and pass/fail after an actual reload. Audit both keyboard and controller. A maintenance mode may restore controls for recovery, with an explicit warning that challenge rules are suspended. Keep diagnostics out of normal play.

## Follower implementation

**Observed DF 2.14.6 and Nether's Follower Framework (NFF) 2.8.5**

* `DeviousFollowers.esp` quest `000D62` (`_DFlow`) binds `QF__Gift_09000D62`, leader alias ID 1 (`_DMaster`) and `DebtPerFollower` to global `024F7B` (`_DflowDebtPerFollower`). Winning plugin value **0**. MCM default **20%**, slider 0–1,000%, step 5. Neither establishes a live save's value.
* `_dtick.CheckForNewFollowers` refreshes the count. Its NFF extension checks alias slots 0–9, skipping an ignore faction and the dog companion race. A nonpositive count can fall back to the vanilla global. `QuickStartNewAgreement` exits if the leader alias is already filled. A count change alone does not prove a second actor has a separate contract.
* In `DebtInc`, the pre-discount rate is `D × max(1, 1 + (max(playerCount, dfCount) − 1) × P/100)`. D is DF's daily base and P is the extra follower percentage. DF then uses elapsed time, deals, adjustments and interest. A single update caps elapsed time at one day. Current Dflow export has low/high values 250/12,000 and discount limit 0.9. The proposed 50% cap is 0.5 internally. The MCM slider uses percent. Validate the leader's burden at high levels before raising the base.
* NFF's exported `hiring_cost` is 0. Its controller also contains weekly and partial payment logic. Check actual settings, hireling agreements and transfers. Avoid creating an overlapping payable interval. Never infer payment from a decrease in the player's gold alone.
* Damsels 2.3 and Spoils of War 2.2 grant `PotentialFollowerFaction` in several fragments, including `damsel0_Saved`, `SavedFinale`, `AnkaHelpMe`, `RelocationFinish`, `damsel1_FreeBitch` and both sold branches. Eligibility is not a hire. Preserve rescue quest `00081A`, tracking `000A76`, cure `000A77` in `Damsels in Distress.esp` and both quests `000810`, `0008D1` in `Spoils of War.esp`.

### Contract processing

Use a small player-alias quest, versioned per-save state and a configuration file for prices and supported integrations. Store actor references and stable contract IDs. Never identify recruits by display name, race alone, current distance or party count alone.

1. **Observe.** At join, dismissal, load, wait/sleep end, travel, leader change and a low-frequency reconciliation while contracts exist, union vanilla follower aliases, NFF aliases and verified custom-framework states. Compare identities so a same-count swap is detectable. Validate event support per provider. Check actual followers already present when the module is enabled and quote existing hires before activation.
2. **Classify.** Distinguish optional recruit, temporary escort, independent pet, departed actor and uncertain state. Confirm transitions after framework updates settle. Prioritize Inigo, Lucien, Remiel, Kaidan, Auri, Serana, Katana and other stock companion plugins. Test nonstandard recruited combatants and retainers. For unknown actors, log the gap and develop an adapter. Never charge an NPC merely because they joined the player's team during a quest.
3. **Assign one payer per interval.** Track expected identities, active DF leader, actual DF count, rates, exclusions, pause state and NFF contracts. DF owns its billed group. The add-on charges the remainder. Credit verified third-party wages for the same interval against the external minimum. If DF's aggregate count disagrees, hold the disputed interval pending reconciliation. Resolve count ambiguity before charging. Do not post speculative corrections to DF debt or restart its quest.
4. **Settle.** Store join time, fee credit, billed-through time, outstanding fractions, provider, separation reason and last transaction with each contract. Close old intervals before changing rates or membership. Queue one serialized settlement, revalidate before withdrawing gold, and persist enough state to recover from interruption. Repeated callbacks at the same game time must be harmless. Never use real-world time. Respect DF gold control, credits and scripted confiscation. Defer physical collection if another system owns the wallet.
5. **Test long skips.** Compare a single long trip with equivalent short waits. If DF truly drops whole days, charge external base wages only for verified uncovered time, excluding forced time skips. Do not infer a gap solely from debt deltas that could include payments or deals. If ownership cannot be verified, document it as a blocker for full coverage. Short joins still pay a minimum signing fee.
6. **Recover.** Provide rescan, suspend and safe settlement operations without clearing DF state. Never reset another mod's factions, aliases, agreements or AI packages to repair billing. Preserve prior settings and restore only add-on-owned changes. If a third-party companion cannot be safely dismissed, use the financial consequence in the [design](PLAN.md).

## Public decency integration

The original `public-decency` module has one start-enabled player-alias quest.
It reads native Devious Curses MCM values before setting only `consEnable=true`,
`consGuardScanNude=100.0`, `consFineForNudity=100`, `consGuardNormal=false`, then
calls the native update once. Migration version 1 persists per character; later
MCM edits survive reload. Native fine code adds nonviolent hold crime gold even
when the player has no money. No replacement bounty or arrest logic is added.
No complete dependency JSON or script is overridden. A manual original recorder
preset repairs drift after setup/imports. See [public decency](public-decency/README.md)
for shared-toggle behavior, native exceptions and pending gameplay checks.

## Dragonsreach record manifest

All six placed references belong to `paradise_halls_farengars_study.esp` in `WhiterunDragonsreach`. Match both expected base and cell at build time.

| Local REFR IDs | Expected base in DiaryOfMine.esm | Variant |
|---|---|---|
| `000D67`, `000D68`, `000D69`, `000D71` | `BC5FC8` • DOMMagicCollarOfLeashing | Both |
| `000D65`, `000D66` | `C815DA` • DOMSimpleCollarOfLeashing | Strict default |

Generate one of two mutually exclusive override-only patches from repo source. Mark matched references Initially Disabled. Keep base items and every other reference unchanged. Check enable parents, ownership, links and conflicts again before shipping. No deleted references or room-wide reset. Test existing saves separately because a saved change can persist.

Winning recipe `C866DC:DiaryOfMine.esm` is supplied here by `_NEFARAM_PEGI18_Pahe.esp`. It uses a simple collar, Bleeding Crown and Trama Root at a forge with Devious Creations. All three ingredient types are placed in the study. Leave the recipe intact. The ORD test profile also has a World Wardrobe leveled-list reference. Do not add that personal plugin as a stock dependency or promise worldwide removal.

## Acceptance tests

| Case | Pass condition |
|---|---|
| Tab-right, 9, G, minus, U, rebind, controller, Magic, inventory and status MCMs | No condition panel, exact values, timed bars or alternate check route. No lost controls. |
| Heal, poison, sprint, cast, dive, ride, transform, target a boss, sneak and reload | No HUD reappears. A player can perceive danger through ordinary cues before irreversible harm. |
| Skills, perks and a ten-marker walk | Pass all [progression checks](PROGRESSION.md#pass-criteria), including reload and exhausted level-up. |
| Rescue, decline, relocate, recruit both finale actors, try Spoils and direct NFF hire | Quests progress. Only actual hires cost money, once each. |
| Hire one, two and three at fixed D with no discounts or interest | Measured daily totals match the price card within rounding. Check DF membership, rates and payments separately. |
| Mix NFF and custom, swap same count, force escort then retain, add a pet | Every optional actor has exactly one ongoing charge. No mandatory quest charges. |
| Wait, travel, send away, dismiss, rehire, lose leader, die, reload and cross midnight | No duplicate fee, disappearing arrears, pause exploit or permanent phantom follower. |
| Start broke, default during combat, enter captivity, recover solo | No lost quest actor, stuck scene, mandatory negative balance loop or seizure of essential gear. |
| Visit Dragonsreach before and after patch, return after cell reset, test each variant | Four or six placements absent as chosen. Other objects and earned crafting still work. |
| Reapply recorder, restart MO2 and load two different saves | Detect setting drift. No account crosses saves. Verify winners and no repeated script errors or accumulating updates. |

**Balance run.** On the same route and level, compare a solo character, a DF pair, a trio and a mixed party. Record gross loot actually sold, fees, debt, supplies, net gold, time, useful skill gains, deaths and missed cues. Repeat at levels 1, 10 and 25. An ordinary successful solo trip should pay for food and shelter. A duo should require a worthwhile job. A trio should lose money on routine errands. Reduce fees if successful work cannot fund recovery. Increase marginal cost before globally reducing loot.

**Distribution.** Build from the project repo only. Supply a versioned compatibility manifest, original files, local generation steps for dependent assets, optional modules, documented load priority, rollback instructions and a test report. Verify assets against the matching profile with houseCARL. Exclude installed third-party archives, saves, personal presets, generated load-order outputs, compile stubs and logs. Use a copied pre-install save for rollback of progression and contract state. No mid-save uninstall promise.
