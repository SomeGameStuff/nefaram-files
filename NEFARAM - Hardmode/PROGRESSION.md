# Progression through practice

> Design/reference document. [MODULES.md](MODULES.md) defines implemented scope; [PLAYTEST.md](PLAYTEST.md) covers the current build. Future mechanisms below are not release claims.

[Back to the full plan](PLAN.md) · Proposed core module

**Keep character levels and skill ranks separate.** Walking past Bleak Falls Barrow marks it on your map. It gives no XP. Shooting bandits inside improves Archery. Clearing the barrow and completing a quest advance your character level. At level-up you choose an attribute and spend a perk point if you meet its requirements. You cannot spend the trip on Enchanting unless you practiced it, found an appropriate skill book or paid a trainer.

This is the first experiment to run with the party rules. A player who pays followers to clear a dungeon can still complete a quest, but the follower's sword swings should never train the player's weapon skill.

## What changes

| Source | Current local configuration | First playtest |
|---|---|---|
| Discovery | 39 configured categories, 10–30 character XP each | Zero every `iXPDisc*` key, including default. Keep map discovery. Fail validation if an update introduces a nonzero category. |
| Objectives and quests | 10 per objective, 20 misc, 40 side, 70 main | Zero intermediate objective XP. Keep completion payouts and other quest-type values initially. Check actual delivery through Experience Quests Tweak. |
| Clearing a location | Examples include 40 for a cave, 60 for a fort, 100 for a Nordic ruin | Keep clear awards initially. Test reset, radiant and repeat clears before adding a once-only restriction. |
| Combat | Killing enabled, multiplier 1.0, damage threshold 0.10 | Start at 0.5 multiplier. Test a 0.25 contribution threshold with melee, poisons, summons and support play. Keep quest and clear rewards available to pacifists. |
| Reading | Enabled with multiplier 2.0 | Disable generic book XP. Keep individual skill books as intentional skill rewards. Verify this combination in game. |
| Using a skill | Normal use suppressed | Restore engine skill gains for successful use. Start at 0.75× the profile's normal practice rate, then tune by skill. Give **no character XP** for increasing skills. |
| Leveling | 10 flexible skill points, cost 1 at all four tiers, up to 5 ranks per skill per level | Zero flexible points and no distribution screen. Keep existing perk and attribute choices. No bonus points on sleep, load or multiple queued level-ups. |
| Training | Multiple modded routes need a baseline | Keep paid tutors and authored skill rewards. Do not add new free training. Test training limits, followers who train, gold retrieval and repeated dialogue awards. |

Use practice for competency, completed work for perks. This retains a reason to adventure without making crafting or repeatedly sneaking in town a route to character levels. Keep the skill cap at the existing effective 100 for the first test. A new skill ceiling tied to character level would make discovery or questing a prerequisite to learning again.

### Control the remaining shortcuts

* First try ordinary use under the installed perk overhaul. Benchmark smithing cheap items, crafting expensive potions, spamming noncombat spells, crouching near a stationary NPC and repeated trading. If a specific skill runs away, lower that skill's rate before changing the entire curve.
* Keep practice worthwhile for healers, tanks, thieves and crafters. Test healing **actual** damage, blocking hits, opening locks and a paid training session. Verify Hand to Hand's remapped skills by observing the ranks that really advance on each profile.
* Audit direct character XP grants separately. The installed Sex Grants Experience calls `Experience.AddExperience` directly. Check positive awards, losses and meter requests. Disable or cap repeatable positive grants that substitute for adventuring, using supported settings first. Check quest-start, courier and repeatable misc rewards the same way. Never turn off every direct grant without identifying the quest rewards it would cost.
* Keep sleep valuable through recovery, needs and fatigue. Test an exhausted character for learning deadlocks. Do not globally restore rested or standing-stone bonuses on top of replacements until their current benefits are measured.
* First tune one full playthrough segment without a practice cap. If a no-risk loop still dominates, trial diminishing returns on that activity only. Do not create a second per-hit XP engine or require kills for all progression.

## Implementation notes

The two profile outputs checked on 2026-12-26 match byte-for-byte on `Experience.ini` and `StaticSkillLeveling.ini`. Observed versions are Experience 3.7.3, Skyrim Skill Uncapper 2.2.3, Static Skill Leveling Rewritten 1.0 and Static SunHelm 1.0. Profile configuration and plugin records cannot establish saved MCM state.

The winning compiled scripts confirm two reset paths. `SSL_ReloadGameAlias.OnPlayerLoadGame` calls the owning quest's `OnGameReload`. The MCM script writes allowance, multiplier and cost globals on initialization and settings changes. The test must include a full reload and an MCM edit, even if the first level-up works perfectly.

1. **Character level.** Generate a version-checked local overlay for `SKSE/Plugins/Experience.ini`. Keep `bEnableSkillXP=false` to prevent skill gains feeding character XP. Set discovery and objective values to zero, `bEnableReading=false`, `fKillingMult=0.5` and trial `fDamageThreshold=0.25`. Inspect `iMeterMode` and direct meter requests as part of the HUD audit. Check results against actual character XP deltas, including a full restart.
2. **Practice, first blocker.** The winning `SKSE/Plugins/SkyrimUncapper.ini` comes from Static Skill Leveling Rewritten. It enables skill gain multipliers and sets all 18 `[SkillExpGainMults]` entries to 0.00. Generate a higher-priority copy locally that changes those 18 only. Preserve all attribute, perk, legendary and skill-cap settings. Use 1.0 for the initial correctness check, then 0.75 for balance.
3. **Practice, second blocker.** Static SunHelm supplies the winning `Scripts/StaticSkillLevelingQuestScript.pex`. Its source calls `DisableSkillsLeveling()` from `OnGameReload()` and writes zero to the use multiplier for actor value IDs 6 through 23. Its level-up handlers also temporarily change SunHelm fatigue and apply stored rank changes on close. Changing either INI alone cannot fix this. Check existing save registrations for `LevelUp Menu` and `SSL_SkillsDistributionCompleted`. Build an original, signature-compatible bridge or a local patch against the user's matching source. Suppress the zeroing and static award paths together, including already-registered callbacks. Keep the rest of SunHelm functional.
4. **Restore real rates.** Launch a fresh process with the patch installed before loading a copied start save. Check the actual skill use multipliers on init, load and after leveling. Preserve the winning profile's per-skill values. For example, ORD currently has 6.3 for One-Handed, 9.5 for Sneak and 900 for Enchanting in the records. Never write 1.0 to all actor values. If initialization still zeros them, identify the last writer and recover only verified values from a matching profile. Reject unsupported profiles rather than guessing the rates.
5. **Retire the allocator.** Keep `StaticSkillLeveling.esp` present. Both `DISCO_StaticSunHelmRewritten.esp` and `_NEFARAM_StaticSkill.esp` require it. The former wins quest `000D7E`. The latter supplies the 10/1/5 globals and touches other effects. Reconcile those globals with `MCM/Settings/StaticSkillLeveling.ini` after presets. Set the per-level allowance and multiplier to zero. A cap of zero means unlimited. Skip the allocation screen and its award callback even with banked points. Test a compatible underlying level-up movie from the user's installation or a local UI patch. Keep attribute selection, perk assignment and menu exit intact. Confirm the original alias and MCM cannot re-enable the allocator.
6. **Compatibility.** Inspect `SSL_Vanilla+USSEP.esp`, the two No XP Modifiers patches, the lockpick game settings, skill books, training and fatigue effects. Leave unrelated fixes in place. Check Adamant/Hand to Hand stock and ORD separately. Do not remove a master, ship third-party movies or replace another user's full configuration blindly.

**Save policy.** Target the packaged NEFARAM start save first, including its existing script registrations. Offer progression as a new-run option initially. Decline migration while an allocation screen, pending award or stored points exist until a tested migration preserves them. Never silently erase earned ranks or grant them twice. If a compatible skip of the allocator proves impossible, keep the zero-discovery module independently installable and label practice mode experimental.

## Pass criteria

Record XP, base skill ranks, fractional skill progress, attribute gains and unspent perks in a development log only. Start each comparison from the same copied save.

| Test | Required result |
|---|---|
| Visit ten new markers including a ruin, city and dragon lair without fighting or finishing quests | Exactly zero discovery XP and zero spendable skill points. Log any unrelated quest grants separately. |
| Read ordinary books, then a first-time skill book | No generic character XP. The skill book still gives its intended rank once. |
| Fight with one weapon, cast a valid spell and craft an item | Each appropriate skill advances. Unused skills stay put. Skill gains alone grant no level XP. |
| Let a companion do all the damage, then run the same encounter solo | No personal weapon practice from the follower's hits. Character payouts match the configured sources. Verify threshold exceptions before promising them. |
| Complete a quest, clear a fort, return after reset | Character XP comes from the expected events. No XP merely for entering again. Measure repeatability. |
| Level while exhausted, after sleeping, and with multiple pending levels | Exactly the configured attributes and perks per level. No free skill ranks, status leak, frozen menu or altered fatigue after exit. |
| Restart, reload twice, use trainer, test a remapped skill and a legendary reset if available | Practice persists with the intended multipliers, paid training works and no banked awards leak through. |

**Balance target.** After one quest and one small dungeon, a player should see evidence that the skills they practiced improved and should still need to choose a specialty. Compare a combatant, a thief and a support caster at levels 1, 10 and 25. If whole builds stall, adjust practice speed or completion XP independently. Keep discovery at zero.
