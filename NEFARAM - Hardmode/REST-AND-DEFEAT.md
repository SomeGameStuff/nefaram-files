# Unsafe rest and lasting defeat

> Design/reference document. [MODULES.md](MODULES.md) defines implemented scope; [PLAYTEST.md](PLAYTEST.md) covers the current build. Future mechanisms below are not release claims.

[Main plan](PLAN.md) · Proposed rules and implementation notes · 26 December 2026

**The best reason to pay a companion might be to sleep through the night.** You can camp outside Whiterun after curfew, pay someone to stand watch, risk the road alone or look for shelter. If a wolf pack finds you, you may get a warning, fight it off or run. If you lose, the next quest might be getting to a healer with one usable hand.

## Where can I risk a night?

Roll against actual elapsed game hours for both sleeping and waiting. These are initial tuning values for an unguarded player. The percentages are developer information. Players get situational clues, never a risk meter.

| Location | Sleeping, hourly | Sleeping, 8 hours | Waiting, 8 hours |
|---|---:|---:|---:|
| Paid room during rental, owned home, explicitly protected shelter | 0% | 0% | 0% |
| Guarded settlement outdoors, legally accessible stable | 0.5% | 3.9% | 2.0% |
| Proper tent and lit fire away from a hostile site | 1.5% | 11.4% | 5.8% |
| Open wilderness, roadside, exposed bedroll | 4% | 27.9% | 14.9% |
| Occupied ruin, bandit territory or predator den | 8% | 48.7% | 27.9% |

* Use `1 − (1 − hourly risk)^hours`. Waiting halves the hourly rate because you are awake. A cleared site drops to wilderness risk until it repopulates. A tent inside an occupied fort does not turn it into a safe camp. An indoor cell or an available bed alone proves nothing.
* Assign **one** awake, healthy, present and willing paid follower to watch. Halve hourly risk again and turn a would-be abduction into a warning encounter. The watcher gets no rest credit where the framework supports that. No stacking guards, no remote guard and no fee on top of existing wages. A traveling companion who is not on watch can still help in the ensuing fight.
* Use rental or ownership evidence, location keywords, encounter state, Campfire references and curated exceptions. Validate placed tents and fire distance. Never give a follower's unrelated home automatic protection. Unknown custom interiors get conservative warnings only until classified.
* Safe means no **add-on** event. Never interfere with scripted awakenings, evictions, curfew enforcement, vanilla kidnappings, Solstheim sleepwalking, dream quests or other mods' scenes. Do not add map purchase requirements, pins or navigation changes.

### What happens

| Eligible area | Proposed outcome weights |
|---|---|
| Settlement or stable | 70% disturbance or warning, 30% attempted theft. No kidnapping or spawned monsters. |
| Wilderness | 25% warning, 20% attempted theft, 35% predator encounter, 20% bandit encounter. Use local ecology. |
| Bandit territory | 15% warning, 20% theft attempt, 50% ambush, 15% attempted kidnapping. |
| Creature den | 20% warning, 80% matching predator encounter. No bandit abductions. |
| Ruin with undead or constructs | 30% warning, 70% corresponding patrol. No animal maiming or human kidnapping from those patrols. |

Select one compatible outcome. Redirect unavailable choices to a warning. Waiting, active watch and an existing protection period replace kidnapping with a warning or confrontation. The bandit example gives about **7.3%** chance of a kidnapping attempt in eight hours of unguarded sleep, before other exclusions. It is never a 15% chance every hour.

* **Warning.** A snapping branch, a horse reacting or the watcher's shout buys a short chance to move. No pop-up revealing hidden stats.
* **Theft.** Wake to someone making off with a small coin purse or supplies. Catch them or follow a trail to a recoverable stash. Protect quest items, devices, keys, essential cures and the last means of getting home. Never steal the same belongings again during a subsequent defeat.
* **Attack.** Prefer suitable existing hostiles. Otherwise use a small capped encounter from the region at a validated reachable point outside melee range. No spawning in locked rooms, on top of the bed, or beyond impassable terrain. Give back movement and combat controls before hostility. Escape or victory ends it.
* **Kidnapping.** A failed watch can lead to a bandit demand, surrender or a fight. Losing or surrendering transfers control to one compatible capture quest. As an optional harsher variant, sleeping alone in an occupied bandit hideout can lead directly to waking in custody. That route needs a tested noncombat quest entry, not a fabricated death. No direct capture when awake, guarded, traveling with an able defender or already in recovery.

### Time and event handling

1. Record rest type, start time, location, companions and exclusions when rest starts. Process actual elapsed time on stop. Use the sleep events and verify the wait-menu plus game-clock path on this runtime. Deduplicate overlapping menu and sleep callbacks. A canceled rest, carriage, scripted fade or ordinary passage of time is not a rest.
2. Persist a random survival threshold and accumulate `−hours × ln(1 − rate)` against it. Split an interval when protection changes. Crossing the threshold consumes one event. Store it before starting the encounter. Reopening the menu for eight one-hour waits gives the same first-event risk as an uninterrupted wait. A zero-risk interval never adds exposure.
3. First release triggers at wake or wait completion. Do not claim it interrupted an eight-hour rest at hour two, undo healing, or rewind wages. Only add mid-rest interruption after proving a safe cancel path. Discard the event if another mod owns the wake-up or the location changes unexpectedly.
4. One event per rest. Afterward grant six hours without another rest event. After a defeat grant 24 hours and protect any longer forced recovery. Exclude scripted sleep, restricted controls, jail, detention, forced scenes, active defeat and quest-specific protected rests. No accumulating rolls during those periods.

## Losing should start a story

Use Acheron as the one defeat controller. Practical Defeat (PD), a compatible capture quest or an original consequence can own an episode. No second death controller. Select at most one major lasting outcome and one property custodian. No kidnap → robbery → limb loss → second kidnapping chain.

| Winner | Story and choices | End condition |
|---|---|---|
| Human bandits | **Taken alive.** Stay with the actual gang. Work off a ransom, steal the boss's key, arrange a buyout or escape with nothing and return. A paid companion can arrange help if still free. | Freedom and property recovery are separate objectives. No second inventory sweep. |
| Road gang or hired thieves | **The stolen pack.** Find the fence through an innkeeper, buy back the pack, steal it or confront the buyer. | Retrieve one persistent stash. If the cell resets or fence dies, move the recovery clue to a fallback contact. |
| Predatory animal | **Dragged from the trail.** Wake sheltered with a wound, rarely a missing hand, forearm or foot. A healer offers treatment, credit or a favor. | Treatment or recovery quest. Animals never take money or assign human captivity. |
| Spiders or chaurus | **Cocooned.** Escape a nest by cutting loose, drawing help or following a survivor's trail. | Reach daylight. Provide a hands-free escape and a fallback exit. No separate limb roll. |
| Undead or necromancer | **A debt to the dead.** Regeneration suffers until you return a token to a shrine, pay a priest or do a small service. | One removable curse. No stacking or penalty to essential interactions. |
| Guards, scripted bosses, uncertain winner | Preserve the existing lawful or authored outcome. | Never substitute a random predator, kidnapping or dungeon relocation. |

Aim for a short escape in 5–15 minutes, a property or treatment quest spanning one or two outings, and rare extended stories as opt-in content. Use chosen recovery work as the source of duration. No mandatory idle countdown. No repeatable character XP for deliberately losing and redoing the same recovery.

### Bandit Captivity first

The repo's `NEFARAM - Bandit Captivity` already has an Acheron human-bandit consequence, local captors, tasks, a persistent evidence chest, a pickpocketable key, escape detection and an MCM recovery path. Its MO2 entry is disabled in the inspected test profile. It currently ignores followers and has an opening scene with additional dependencies. Test an independent chores/escape entry and the existing dependency path separately before recommending this for distribution.

* Add a wary lookout, a ransom offer and a way to earn the key without both hands. A missing limb can block lockpicking. Do not send the player to a task the framework blocks.
* Give one present, free companion the option to fetch aid. Do not forcibly move custom followers, rewrite their packages or break a DF agreement. Suspend add-on charges for involuntary separation. Retain amounts already earned and test independent DF billing during custody.
* Protect the chest from resets. If the boss dies, the exit is blocked or a quest fails to start, keep an alternate key and recovery contact available. The existing emergency return remains available.
* Inspect actual outcome priority. The project's Version 2 YAML declares priority 1 while the installed PD human and creature YAML files use Version 1 and priority 30. Verify priority semantics and eligibility in game before assigning relative weights. Do not overwrite the whole Acheron weights file.

## A predator can take a limb

**Recommended starting rule.** One 8% roll per eligible player defeat by a confirmed wolf, bear, sabre cat or other explicitly approved biting predator. No roll for an ordinary hit, knockdown, follower defeat, scripted loss, surrender, uncertain mixed fight, undead, constructs, humanoids, tiny creatures or animals merely nearby. Test custom races by allowlist. Do not classify all nonhumans as predators.

1. Capture the actual assailant or winning group when a supported consequence begins. The Acheron victim callback alone cannot establish the winner. If ownership or the cause is unclear, skip. Store an episode ID, roll, selected limb and phase in the save so retries cannot reroll it.
2. Check all four limbs before selecting, and again after PD has finished. If any limb was already missing, changed this episode, or a second system has claimed a major outcome, skip. No player amputation during transformation, mount use, quest restraint conflicts or a mandatory traversal sequence. One missing limb maximum from this feature. Grant seven game days of protection after treatment.
3. Start with **60% hand, 25% forearm, 15% foot**, picking a viable side and preferring the non-weapon hand. Missing a hand can still disable a bow or two-handed weapon. Make a one-handed fallback available. Enable foot loss only after verifying a safe exit with no required jump, mount or combat. Otherwise move its share to hand loss. No full upper-limb or double loss in the default preset.
4. Resolve after combat and conflicting animations end, in a safe recovery location. Verify a working immediate stabilization method before applying the change. Let the actual framework update abilities, equipment and animation. Apply a tested small heal to stop bleeding and verify it stopped. If bleeding cannot be safely prevented or stopped, use a temporary wound instead. Never leave the character dying under a fade, in a menu or without controls.
5. **Treatment.** A rescuer can escort the player to a compatible priest. Offer immediate restoration for a proposed 1,000 gold, treatment on credit with a single capped debt, or a noncombat favor payable after treatment. Examples include delivering a sealed letter or collecting temple donations. An empty purse, no companion and no lockpicks must still permit recovery. Restore function before demanding work that needs it.
6. Test a separate strict economy option for temple and potion pricing. Keep pre-owned potions usable as preparation. For fresh stock, try a regrowth potion base value of 1,500 with limited availability. Match displayed and collected temple fees. If that changes healing for other actors or unrelated injuries, keep the native prices and offer a separate rescue obligation for this quest instead. No surprise extra charge for ordinary healing.

### What is already installed

| Finding | Design implication |
|---|---|
| Acheron 1.11.3 and PD Reanimated 0.5.1 are active. Both inspected weight exports give 50 each to Acheron Default, PD and PD Creatures, with the listed Yamete outcomes at zero. | These are relative weights among eligible outcomes. `OnActorDefeated(akVictim)` and `OnActorRescued(akVictim)` have no killer argument. Resolve identity through the winning quest, never the closest actor. |
| `PD_RemoteRelease.PrepChances` can arm an amputation when restraints do not win and the framework is present. `OnFinish` applies it. Both exported configs show `ampweight≈0.20`, arms 0.5 each, legs 0. | This is not a universal 20% chance. Use a dedicated mutually exclusive predator outcome. To guarantee predator-only losses, suppress the overlapping PD branch via a verified integration or compatible preset, preserve prior settings and audit other callers. Refuse the extra roll if exclusivity cannot be proved. Do not add a second global post-defeat roll. |
| Amputator Framework Reborn 1.14.1 supplies `AmputatorNG.dll`, `AmputatorNG.GetLimbRank` and `_AMP_Main.SetLimbState` on quest `000801:Amputator.esm`. | The setter indexes left arm, right arm, left leg, right leg as 0–3. Rank −1 is intact, 0 hand/foot, 1 forearm/lower leg, 2 upper limb. **PD uses a different index order.** Translate by named limb, check native reads and verify the change event. Never edit factions or body meshes directly. |
| `AmputatorNG.ini` enables up to 60 seconds of bleeding, healing stops it by default, and MCM can override settings. Dismembering Framework is also installed. | Check effective settings. Suppress duplicate injury systems. Test no-gore and normal configurations, first-person camera, movement, equipment, device cleanup, all four sides and regrowth on reload. |
| Temple Healing dialogue `000802:Amputator NG - Temple Healing.esp` and the INI show 100 gold. The INI describes a 60-gold Potion of Regrowth. `Amputator.esm.ini` adds `00EAA9:Amputator.esm` to an apothecary list. | Check actual vendor price, stock, treatment of nearby followers and whether the priest restores every limb. No removal of pre-existing injuries by a generic rescue call. Verify editor/debug access stays available for recovery. |

## Additional mods worth evaluating

* **[Simple Capture](https://www.loverslab.com/files/file/45404-simple-capture/)** is the first optional short escape to test. The [mirrored author description](https://schaken-mods.com/forums/topic/297199-simple-capture/) describes a random hideout and escape, PD support, no inventory custody and no follower management. PD's installed script looks for `krBandit`, absent in the test load order. Verify DD NG 0.4.2+ first. Local metadata says 0.4.0 while the archive name says 0.4.4. Never let both capture quests take custody.
* **[Project AHO](https://www.nexusmods.com/skyrimspecialedition/mods/15996)** is a candidate for a rare, one-time story involving a hidden settlement and a substantial quest line. [Start when You want](https://www.nexusmods.com/skyrimspecialedition/mods/21386) shows a way to delay its normal opening. Neither link establishes an Acheron integration. Test a separate opt-in story using the normal entry, full follower and property return, and any location conflicts. No raw quest-stage jumps or automatic repeat.
* **[Sands of Time Sleeping Encounters](https://www.nexusmods.com/skyrimspecialedition/mods/8257)** is a reference for ambushes during sleep. Verify wait support and compatibility before considering it as an alternative. Avoid running two rest encounter systems.
* PD also checks `_KR_KidnapQuest`, absent locally. Its [Riekling quest resource](https://schaken-mods.com/forums/topic/2010-kidnapped-by-rieklings-quest-resource/) emphasizes a scripted rescue, so prioritize playable escape routes. Existing Simple Slavery integrations already offer longer outcomes. Audit those before adding another auction or capture framework.

No third-party download or compatibility test has been performed. Keep optional dependencies separate from the stock add-on.

## Build and acceptance

1. Log exposure and candidate encounters on a copied save first. Compare eight one-hour waits with one eight-hour wait, canceled rests, overnight shelter expiration, camps, unsafe interiors and paid watches. Verify exactly one event and no hidden clock rewinds.
2. Prove warning and ambush paths before kidnapping. Confirm other scripted awakenings always win. Test victory, retreat, surrender, defeat and save/reload at each transition. No stranded actors, duplicate spawns, duplicate wages or second confiscation.
3. Test the existing bandit quest with and without companions, boss death, a failed scene, returning later for evidence, no gold, active DF debt and a broken lockpick route. Add an optional third-party branch only after baseline recovery passes.
4. Force each predator outcome in development, then repeat with every exclusion. Verify one change per episode, no bleed-out, safe travel and a full cure on both profiles. Track actual frequency per eligible loss. Log 100 forced eligible episodes for logic and use a larger simulated sample for probability checks.
5. Test a no-money, solo, no-map, one-hand recovery with no status overlays. If completion requires console commands, a specific random item, a paid follower or unblocked lockpicking, keep that outcome disabled.
