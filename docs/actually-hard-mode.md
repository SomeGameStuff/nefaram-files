# NEFARAM — Actually Hard Mode

**Community design proposal** · Skyrim Special Edition · December 2026

You reach Whiterun just before curfew. You have enough gold for a room or tomorrow’s wages. Your companion can stand watch if you camp outside, but the two of you still need to eat. You can hear your character breathing hard. Is it worth one more fight?

**Actually Hard Mode** is a proposed modular add-on for NEFARAM. The goal is to make preparation matter before a fight and give you something interesting to do after losing one. The first playtest keeps combat damage unchanged.

> **Planning stage.** There is no playable build yet. Prices, probabilities and progression rates are starting values for testing. The design includes optional captivity and limb-loss mechanics. Players can choose the modules they want.

## At a glance

| Rule | Proposed default |
|---|---|
| Read your condition through play | No meters, persistent widgets, character status page, exact condition readouts or alternate check hotkeys. Preserve the controls needed to play. |
| Every voluntary recruit has a price | One Devious Followers (DF) agreement with a meaningful charge per extra follower. Paid contracts for anyone outside its coverage. No first follower exemption. |
| Rescuing someone is still worthwhile | Keep Damsels in Distress and Spoils of War. Rescue, friendship and relocation remain free. Joining your party is a separate paid decision. |
| Learn by doing | Discovering locations gives zero XP. Earn character levels from completed work and combat. Improve skills by using them, paying trainers and finding skill books. No flexible skill points. |
| No free leashing kit | Remove the four leashing collars and two simple blanks in Dragonsreach. Leave the crafting perk, recipe and other locations intact. |
| Unsafe rest | Sleeping and waiting outside protected shelter can attract predators, thieves or kidnappers. Post a paid companion on watch or make camp. |
| Lasting defeat | Escape a captor, retrieve lost property, lift a curse or seek treatment. A confirmed predator defeat can cost a limb. |
| The world keeps its rules | Respect existing curfew, licenses, tolls, map access and fast travel settings. No new map requirements or marker changes. |

### Contents

| Player rules | For builders and playtesters |
| --- | --- |
| [Playing without a status screen](#playing-without-a-status-screen) | [Build and release order](#build-and-release-order) |
| [Hiring and paying followers](#hiring-and-paying-followers) | [Compatibility and implementation](#compatibility-and-implementation) |
| [Learning by doing](#learning-by-doing) | [Progression implementation](#progression-implementation) |
| [Dragonsreach](#dragonsreach) | [Rest and defeat implementation](#rest-and-defeat-implementation) |
| [Sleeping and waiting](#sleeping-and-waiting) | [Acceptance tests](#acceptance-tests) |
| [Defeat and recovery quests](#defeat-and-recovery-quests) | [Progression tests](#progression-tests) |
| [Predator attacks and limb loss](#predator-attacks-and-limb-loss) | [Rest and defeat tests](#rest-and-defeat-tests) |
| [Optional additions](#optional-additions) | [What to report](#what-to-report) |

## Playing without a status screen

**First test.** Press Tab and select the right-hand icon. The character status view must never appear, even briefly. Check the actual destination on this build with keyboard, mouse and controller. If that route also provides inventory or progression, open only the usable part and remove the status panel. Block the destination as well as the shortcut. Hiding an icon alone leaves other paths open.

| Surface | Remove | Keep |
|---|---|---|
| World HUD | Health, magicka, stamina, charge, breath, shout cooldown, effects, needs, clock, equipment, casting, follower, target and boss bars, damage numbers, detection eye, compass, floating markers, crosshair and lock-on indicator | Scene, dialogue and subtitles, contextual action text such as “Open”, timed input prompts and required quest choices. Controls for aim, lock-on and switching targets still work. |
| Tab, sheets and menus | Character Sheet, inventory and magic injection, current and maximum attributes, active conditions, resistances, actor totals, buff timers, percentages, fill graphics and colored threshold badges | Item names, quantities, intrinsic properties, spell cost, equipped markers, gold, prices, recipes, trading and crafting. Do not display comparisons calculated from current condition. |
| Leveling | Live resource values, status summaries, the static skill allocation screen and progress widgets outside leveling | Choose an attribute by name, allocate earned perks, read prerequisites and use custom skill trees. Show only progression information required to spend perks. |
| Survival and mod interfaces | Needs checks, inspect-self powers, active-effect lists, summary notifications, log copies, live MCM readouts and hotkeys that restore hidden widgets | Drink, eat, wash, build a fire, treat injuries, use a cure, manage gear, negotiate DF terms and view money owed. Keep settings and emergency recovery reachable. |
| Map and journal | Live player-condition panels and HUD navigation aids | Journal text and quest selection. Leave all existing map access rules, player pins and map markers untouched. |

The rule covers **ordinary gameplay routes**, including controller bindings and reopening menus after a save. Console commands, external tools and deliberate edits to the installation are outside scope. A mod-specific status page that still reveals condition is a compatibility bug. Do not claim complete coverage until the supported build passes the audit.

### How to make uncertainty fair

* Injury should change how a fight feels. Test existing hit reactions, breathing and low-health feedback first. Add a faint irregular heartbeat under serious injury only if existing cues are insufficient.
* Fatigue should be audible after exertion. A failing sprint and a character struggling to catch their breath teach more than an exhaustion popup. Low magicka can produce a wavering casting sound or a weaker hand glow while readying a spell.
* Use shivering, visible breath, yawning, a dry cough or stomach sounds for exposure and needs. Prefer existing survival animations. Avoid adding a new penalty merely to communicate an old one.
* Never play a countable sequence for a resource percentage. Use broad overlapping bands, delayed recovery and a cooldown to prevent chatter. Prioritize immediate danger, suppress extra cues in dialogue and scripted scenes, and test multiple simultaneous conditions.
* Offer a quiet alternative using diegetic hand or posture cues and optional controller vibration. No forced blur, flashing, camera shake or hidden input changes. If a dangerous state has no perceptible warning, fix its cues before hiding its last warning.

## Hiring and paying followers

**Keep one DF leader.** DF already prices the other followers through a multiplier. Forcing every recruit into the leader slot risks replacing the agreement and resetting debt. Let DF handle the agreement, deals and consequences. The add-on owns the hiring charge, checks who is covered, and bills uncovered hires.

### Prices in septims

* Charge **500 per new hire** in supplies and signing costs. Credit a verified up-front hire fee for that same recruitment up to 500. A 500-gold mercenary already meets the minimum. Never take the same money twice or put the fee in a companion inventory the player can loot.
* Set DF's **extra follower charge to 150%** and its **maximum discount to 50%** for this preset. The discount cap also affects the leader, so test single-follower DF balance carefully. Keep DF's own daily scaling, interest and consequences.
* For an uncovered recruit, use a wage of **at least 250 per day**, or the current DF base daily rate if higher. A second or later party member outside DF costs 150% of that wage. Count the DF-covered group first, then order external contracts by original join time. Freeze the quoted rate for each billing interval. Without a valid DF rate, start at 250 and test a separate late-game scale before shipping standalone support.
* Show terms before committing whenever a recruitment dialogue allows it. A scripted join starts a payable contract at the first safe opportunity. The charge accrues from the join, even if a framework reports it late. No charge for merely talking to, rescuing or befriending an NPC.

Example using a 250 daily base, without deals, interest or other modifiers. These are alternative party compositions, not cumulative charges across rows.

| Party | New signing costs if all join free | DF per day | External wages per day | Total per day |
|---|---:|---:|---:|---:|
| Traveling alone | 0 | 0 | 0 | 0 |
| One DF leader | 500 | 250 | 0 | 250 |
| Two DF-counted | 1,000 | 625 | 0 | 625 |
| Three DF-counted | 1,500 | 1,000 | 0 | 1,000 |
| Four DF-counted | 2,000 | 1,375 | 0 | 1,375 |
| One DF leader plus two independent companions | 1,500 | 250 | 750 | 1,000 |
| One independent companion | 500 | 0 | 250 | 250 |
| Two independent companions | 1,000 | 0 | 625 | 625 |

### Who pays and when

| Situation | Rule |
|---|---|
| Housecarl, friend, spouse, mercenary, rescued Damsel, Nether's Follower Framework (NFF) recruit or imported follower | Same terms. Being available as a follower is free. An accepted hire starts the contract. |
| Custom companion or DF exclusion | Respect the exclusion and the companion's own AI. Charge external wages when the actor is an optional party member outside the actual DF bill. Never force-import a custom follower. |
| Waiting, sandboxing, dismissed and rehired | Waiting and remote assignments remain on payroll. True dismissal stops future accrual. Rehiring within 24 game hours resumes the old account, including arrears, without another signing fee. A new contract later incurs a new fee. |
| Forced escort, tutorial actor, scripted party member | Exempt only while the quest requires them. Start billing when they become voluntarily retained. Test Serana across the transition. Never break a scene to collect. |
| Persistent optional combat pet or commanded permanent ally | Paid support contract if outside DF. Include permanent combat retainers from other systems. Ordinary mounts, temporary summons, incidental allies, noncombat dependents and NPCs simply sharing a faction are exempt. |
| DF paused or broken | During confirmed forced captivity or mandatory scenes suspend the add-on's affected charges. Do not undo a DF safety pause. A voluntary pause, exclusion or missing agreement routes voluntary hires to wages once confirmed. |
| Death or departure | Close the interval once. Keep earned arrears. A downed, unloaded or temporarily missing actor is not dismissed. |

**Collection.** Prorate external wages by elapsed game time, retain fractional balances and collect once per game day or on departure. A short dungeon run still incurs the signing cost and earned wages. Waiting, sleeping, travel, midnight and reloading must not reset the bill. Give a plain financial receipt through dialogue or a ledger, never a HUD widget.

**Default.** If broke, decline an optional hire before joining when possible. If a script already committed it, record the shortfall. After 24 controllable game hours in arrears, block supported new hires and offer settlement or release. A supported unpaid independent recruit leaves at the next safe stop through their framework. For actors without a safe dismissal route, retain collectible debt and garnish available gold at safe settlements until paid. No confiscation of quest items, forced teleportation or dismissal of a DF leader. No compounding add-on interest. Going solo must remain a viable recovery path.

### Damsels in Distress

Preserve both plugins, quest starts, location clues, rescue rewards and all relationship changes. Check the finale that can unlock **two** recruits and the paths that restore eligibility after relocation. The first can go home for free. Taking both costs 1,000 up front before any verified credits, plus their ongoing contract charges. This works even if another mod provides the actual recruitment dialogue. Consider a separate no-recruitment option only if there is demand. Stopping the quest is unnecessary for this design.

## Learning by doing

**Keep character levels and skill ranks separate.** Walking past Bleak Falls Barrow marks it on your map. It gives no XP. Shooting bandits inside improves Archery. Clearing the barrow and completing a quest advance your character level. At level-up you choose an attribute and spend a perk point if you meet its requirements. You cannot spend the trip on Enchanting unless you practiced it, found an appropriate skill book or paid a trainer.

This is the first experiment to run with the party rules. A player who pays followers to clear a dungeon can still complete a quest, but the follower's sword swings should never train the player's weapon skill.

### How XP works

| Source | Inspected configuration | First playtest |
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

## Dragonsreach

Remove the four free **Steel Slave Collars of Leashing** from Farengar's study. Also remove the two plain collars by default because the room provides both types of ingredient required to upgrade them. Offer a four-only variant. Preserve the ingredients, spellbooks, whip, other locations, already owned items and the Devious Creations recipe. Earning the perk and sourcing the blank elsewhere should still pay off.

## Sleeping and waiting

**A companion on watch may be worth more than a second sword in a fight.** You can camp outside Whiterun after curfew, pay someone to stand watch, risk the road alone or look for shelter. If a wolf pack finds you, you may get a warning, fight it off or run. If you lose, the next quest might be getting to a healer with one usable hand.

### Where can I risk a night?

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
* **Kidnapping.** An unguarded camp can lead to a bandit demand, surrender or a fight. Losing or surrendering transfers control to one compatible capture quest. As an optional harsher variant, sleeping alone in an occupied bandit hideout can lead directly to waking in custody. That route needs a tested noncombat quest entry, not a fabricated death. No direct capture when awake, guarded, traveling with an able defender or already in recovery.

## Defeat and recovery quests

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

### Bandit Captivity

A separate project called `NEFARAM - Bandit Captivity` already has an Acheron human-bandit consequence, local captors, tasks, a persistent evidence chest, a pickpocketable key, escape detection and an MCM recovery path. It is not enabled in the test setup. It currently ignores followers and has an opening scene with additional dependencies. Test an independent chores/escape entry and the existing dependency path separately before recommending this for distribution.

* Add a wary lookout, a ransom offer and a way to earn the key without both hands. A missing limb can block lockpicking. Do not send the player to a task the framework blocks.
* Give one present, free companion the option to fetch aid. Do not forcibly move custom followers, rewrite their packages or break a DF agreement. Suspend add-on charges for involuntary separation. Retain amounts already earned and test independent DF billing during custody.
* Protect the chest from resets. If the boss dies, the exit is blocked or a quest fails to start, keep an alternate key and recovery contact available. The existing emergency return remains available.

## Predator attacks and limb loss

**Recommended starting rule.** One 8% roll per eligible player defeat by a confirmed wolf, bear, sabre cat or other explicitly approved biting predator. No roll for an ordinary hit, knockdown, follower defeat, scripted loss, surrender, uncertain mixed fight, undead, constructs, humanoids, tiny creatures or animals merely nearby. Test custom races by allowlist. Do not classify all nonhumans as predators.

1. Capture the actual assailant or winning group when a supported consequence begins. The Acheron victim callback alone cannot establish the winner. If ownership or the cause is unclear, skip. Store an episode ID, roll, selected limb and phase in the save so retries cannot reroll it.
2. Check all four limbs before selecting, and again after PD has finished. If any limb was already missing, changed this episode, or a second system has claimed a major outcome, skip. No player amputation during transformation, mount use, quest restraint conflicts or a mandatory traversal sequence. One missing limb maximum from this feature. Grant seven game days of protection after treatment.
3. Start with **60% hand, 25% forearm, 15% foot**, picking a viable side and preferring the non-weapon hand. Missing a hand can still disable a bow or two-handed weapon. Make a one-handed fallback available. Enable foot loss only after verifying a safe exit with no required jump, mount or combat. Otherwise move its share to hand loss. No full upper-limb or double loss in the default preset.
4. Resolve after combat and conflicting animations end, in a safe recovery location. Verify a working immediate stabilization method before applying the change. Let the actual framework update abilities, equipment and animation. Apply a tested small heal to stop bleeding and verify it stopped. If bleeding cannot be safely prevented or stopped, use a temporary wound instead. Never leave the character dying under a fade, in a menu or without controls.
5. **Treatment.** A rescuer can escort the player to a compatible priest. Offer immediate restoration for a proposed 1,000 gold, treatment on credit with a single capped debt, or a noncombat favor payable after treatment. Examples include delivering a sealed letter or collecting temple donations. An empty purse, no companion and no lockpicks must still permit recovery. Restore function before demanding work that needs it.
6. Test a separate strict economy option for temple and potion pricing. Keep pre-owned potions usable as preparation. For fresh stock, try a regrowth potion base value of 1,500 with limited availability. Match displayed and collected temple fees. If that changes healing for other actors or unrelated injuries, keep the native prices and offer a separate rescue obligation for this quest instead. No surprise extra charge for ordinary healing.

## Optional additions

| Priority | Rule to prototype | Player decision and guardrail |
|---|---|---|
| First playtest | **Travel costs per seat.** Charge the base carriage or ferry fare for each voluntary passenger. | Walk and risk a late arrival or pay for the party. Quote the total first. Credit any existing passenger surcharge and exempt forced escorts. |
| Next | **Healing takes time.** Test existing animated potion use, toxicity and unpaused menus, then close any instant-use bypass through favorites or hotkeys. | Create space before healing. Keep emergency cures usable. Avoid a second toxicity system. |
| Optional | **Pack animals earn their keep.** Charge for stabling or feed when a mount is used for portable storage. | A horse still helps with distance. Test against existing stable charges and never strand quest inventory. |

Ship these separately from the core rules. Test travel pricing first. Avoid global damage multipliers, broader random punishments and save restrictions during the first balance pass.

### Other mods worth evaluating

* **[Simple Capture](https://www.loverslab.com/files/file/45404-simple-capture/)** is the first optional short escape to test. The [mirrored author description](https://schaken-mods.com/forums/topic/297199-simple-capture/) describes a random hideout and escape, PD support, no inventory custody and no follower management. PD's installed script looks for `krBandit`, absent in the test load order. Verify DD NG 0.4.2+ first. Local metadata says 0.4.0 while the archive name says 0.4.4. Never let both capture quests take custody.
* **[Project AHO](https://www.nexusmods.com/skyrimspecialedition/mods/15996)** is a candidate for a rare, one-time story involving a hidden settlement and a substantial quest line. [Start when You want](https://www.nexusmods.com/skyrimspecialedition/mods/21386) shows a way to delay its normal opening. Neither link establishes an Acheron integration. Test a separate opt-in story using the normal entry, full follower and property return, and any location conflicts. No raw quest-stage jumps or automatic repeat.
* **[Sands of Time Sleeping Encounters](https://www.nexusmods.com/skyrimspecialedition/mods/8257)** is a reference for ambushes during sleep. Verify wait support and compatibility before considering it as an alternative. Avoid running two rest encounter systems.
* PD also checks `_KR_KidnapQuest`, absent locally. Its [Riekling quest resource](https://schaken-mods.com/forums/topic/2010-kidnapped-by-rieklings-quest-resource/) emphasizes a scripted rescue, so prioritize playable escape routes. Existing Simple Slavery integrations already offer longer outcomes. Audit those before adding another auction or capture framework.

These candidates still need compatibility testing. Keep optional dependencies separate from the stock add-on.

## Build and release order

1. **Prove the UI and leveling together.** Trace Tab-right, remove the sheet and all routes back to it, then hide the bars. Demonstrate no discovery XP, persistent practice gains and normal use of inventory, Magic, perks and required prompts on a copied start save. Build the small Dragonsreach patch alongside this.
2. **Prove the economy.** Log roster changes without charging first. Compare the observed DF bill against the table for one, two and three followers and mixed parties. Then enable signing fees, external wages, defaults and recovery.
3. **Test unsafe rest and defeat.** Log the rest rolls first, then test attacks and one bandit escape chain. Enable predator limb loss only after stabilization and the free treatment route pass. Keep third-party quests optional.
4. **Close the gaps.** Audit custom companions, both Damsels plugins, pets, status menus and alternate HUD providers. Test a fresh NEFARAM start and an existing disposable save on the stock and Ordinator (ORD) profiles. Publish a supported-companion list and known gaps.
5. **Balance and share.** Run matched solo, duo and trio journeys, adjusting one variable per pass. Package UI, Dragonsreach, progression, contracts, unsafe rest and defeat as separate options. Ship installation, recovery, compatibility, price examples, version history and test results with a repo-built MO2 archive.

**Release criterion.** A player can complete a normal adventure without a readable condition screen, voluntary companions always have a demonstrable cost, skills grow through practice, and a broke solo player can recover. An unsupported route stays documented as a gap until verified. See [the test matrix](#acceptance-tests) for concrete cases.

---

## Compatibility and implementation

The sections below record what was found in the installed files and what still needs testing. The goal is a separate Mod Organizer 2 (MO2) add-on that leaves base mods untouched.

### Baseline

The file audit covered a modified Ordinator profile using houseCARL, plus the stock NEFARAM profile lists and selected files. Build against the stock list first. Use plugin-local form IDs. Verify saved settings in game because they can override file defaults.

* The stock and ORD `McmRecorder/HARD MODE (FEMALE ONLY)` folders matched on seven step files, 26 actions. Current steps cover SexLab Survival, DF, SLHH Expansion, SLSF Fame Comments, Devious Curses, Devious Lore and SunHelm. Both 0007 files matter. Check playback completion in game. SunHelm's `$ToggleFT` is labeled Disable Fast Travel.
* Normal setup includes pausing DF. The hard recording unpauses it and sets the license base price to 1,000. It does not set the extra follower percentage. Current survival steps include 21:00–06:00 curfew, tolls, licenses, stash tracking, compass mechanics, trauma and sleep deprivation. Respect the existing preset's character restriction. Keep independent add-on modules usable without replaying it. Never silently run the preset.
* The two profiles use different SKSE output folders. Check which files win before generating an overlay. The installed NEFARAM Utils configuration can route New through a prepared save. A new game test must include this path. Check for existing aliases, stored points, MCM values and registered events.

### UI implementation

| Layer | Local evidence | Implementation and failure check |
|---|---|---|
| Tab and character view | Dear Diary Dark Mode (warm text) supplies Tween, Inventory and Magic movies. Dear Diary Dark - The Unofficial Patches supplies Stats. Skyrim Character Sheet provides a tween hint. | Trace menu names, selected clip, command and events on Tab-right before choosing a hook. Disable the status action and hit target, preserve inventory and skill access, and test controller focus. The icon's exact runtime destination remains unverified. |
| Sheet shortcuts | `SkyrimCharacterSheet_Input.json` has open and inventory bindings of 10, inventory enabled. The key reminder shows 9. The UI add-on's quest registers Inventory and Magic and loads `_root.ChrSheet` from `charactersheet_inject.swf`. | Disable the supported bindings and inventory integration, test remapping, hide the hint and prevent the injected movie from opening. Do not swallow the number key globally. |
| Resource bars | NEFARAM Patches supplies HUDMenu and SkyHUD text. TrueHUD player widget and actor info bars are enabled. | Suppress both vanilla and TrueHUD paths, including boss overrides, mount, transformed and bleedout views. Test the vanilla bars do not reappear when TrueHUD is off. |
| Widgets | NeedsWidget_Custom has `bShowWidget=1`. STB Active Effects, Follower Panel, Detection Meter, Oxygen Meter 2, Casting Bar, Compass Navigation Overhaul, moreHUD and Contextual Crosshair are present. | Start with provider settings. Audit SkyUI effects, SunHelm, clock, durability, lock-on, moreHUD tooltips, quest trackers, XP and skill notifications. Test each provider independently. Preserve mod logic behind any display. |
| Alternate reports | Local key reminder lists U for Hide HUD, G for Survival Menu and minus for STB Active Effects. Notification history, MCM and multiple mod menus exist. | Suppress check-only actions and condition data before logging. Keep survival actions, quest notifications, financial dialogue and recovery tools. Check Magic → Active Effects, Favorites, inventory comparisons, crafting, training, sleep, journal, level-up, shrines, self-inspect powers and mod status tabs. |

Prefer a generated loose settings overlay plus narrowly targeted interface changes. Use a local patch against the matching winning movie where provider settings cannot remove a view. If a native menu guard is necessary, prototype it against the supported runtime before committing to a DLL. Prefer blocking a specific menu action or clip, never a global Show/Hide UI toggle. Test for one-frame leaks, invisible clickable controls, broken focus and menus that never release the player. Scope any script work to menu events and state transitions. No per-frame Papyrus loop.

For each provider record its winning version, configuration key or hook, how to trigger a leak, and pass/fail after an actual reload. Audit both keyboard and controller. A maintenance mode may restore controls for recovery, with an explicit warning that challenge rules are suspended. Keep diagnostics out of normal play.

### Follower implementation

**Observed DF 2.14.6 and Nether's Follower Framework (NFF) 2.8.5**

* `DeviousFollowers.esp` quest `000D62` (`_DFlow`) binds `QF__Gift_09000D62`, leader alias ID 1 (`_DMaster`) and `DebtPerFollower` to global `024F7B` (`_DflowDebtPerFollower`). Winning plugin value **0**. MCM default **20%**, slider 0–1,000%, step 5. Neither establishes a live save's value.
* `_dtick.CheckForNewFollowers` refreshes the count. Its NFF extension checks alias slots 0–9, skipping an ignore faction and the dog companion race. A nonpositive count can fall back to the vanilla global. `QuickStartNewAgreement` exits if the leader alias is already filled. A count change alone does not prove a second actor has a separate contract.
* In `DebtInc`, the pre-discount rate is `D × max(1, 1 + (max(playerCount, dfCount) − 1) × P/100)`. D is DF's daily base and P is the extra follower percentage. DF then uses elapsed time, deals, adjustments and interest. A single update caps elapsed time at one day. Current Dflow export has low/high values 250/12,000 and discount limit 0.9. The proposed 50% cap is 0.5 internally. The MCM slider uses percent. Validate the leader's burden at high levels before raising the base.
* NFF's exported `hiring_cost` is 0. Its controller also contains weekly and partial payment logic. Check actual settings, hireling agreements and transfers. Avoid creating an overlapping payable interval. Never infer payment from a decrease in the player's gold alone.
* Damsels 2.3 and Spoils of War 2.2 grant `PotentialFollowerFaction` in several fragments, including `damsel0_Saved`, `SavedFinale`, `AnkaHelpMe`, `RelocationFinish`, `damsel1_FreeBitch` and both sold branches. Eligibility is not a hire. Preserve rescue quest `00081A`, tracking `000A76`, cure `000A77` in `Damsels in Distress.esp` and both quests `000810`, `0008D1` in `Spoils of War.esp`.

#### Contract processing

Use a small player-alias quest, versioned per-save state and a configuration file for prices and supported integrations. Store actor references and stable contract IDs. Never identify recruits by display name, race alone, current distance or party count alone.

1. **Observe.** At join, dismissal, load, wait/sleep end, travel, leader change and a low-frequency reconciliation while contracts exist, union vanilla follower aliases, NFF aliases and verified custom-framework states. Compare identities so a same-count swap is detectable. Validate event support per provider. Check actual followers already present when the module is enabled and quote existing hires before activation.
2. **Classify.** Distinguish optional recruit, temporary escort, independent pet, departed actor and uncertain state. Confirm transitions after framework updates settle. Prioritize Inigo, Lucien, Remiel, Kaidan, Auri, Serana, Katana and other stock companion plugins. Test nonstandard recruited combatants and retainers. For unknown actors, log the gap and develop an adapter. Never charge an NPC merely because they joined the player's team during a quest.
3. **Assign one payer per interval.** Track expected identities, active DF leader, actual DF count, rates, exclusions, pause state and NFF contracts. DF owns its billed group. The add-on charges the remainder. Credit verified third-party wages for the same interval against the external minimum. If DF's aggregate count disagrees, hold the disputed interval pending reconciliation. Resolve count ambiguity before charging. Do not post speculative corrections to DF debt or restart its quest.
4. **Settle.** Store join time, fee credit, billed-through time, outstanding fractions, provider, separation reason and last transaction with each contract. Close old intervals before changing rates or membership. Queue one serialized settlement, revalidate before withdrawing gold, and persist enough state to recover from interruption. Repeated callbacks at the same game time must be harmless. Never use real-world time. Respect DF gold control, credits and scripted confiscation. Defer physical collection if another system owns the wallet.
5. **Test long skips.** Compare a single long trip with equivalent short waits. If DF truly drops whole days, charge external base wages only for verified uncovered time, excluding forced time skips. Do not infer a gap solely from debt deltas that could include payments or deals. If ownership cannot be verified, document it as a blocker for full coverage. Short joins still pay a minimum signing fee.
6. **Recover.** Provide rescan, suspend and safe settlement operations without clearing DF state. Never reset another mod's factions, aliases, agreements or AI packages to repair billing. Preserve prior settings and restore only add-on-owned changes. If a third-party companion cannot be safely dismissed, use the financial consequence under [Hiring and paying followers](#hiring-and-paying-followers).

### Dragonsreach record manifest

All six placed references belong to `paradise_halls_farengars_study.esp` in `WhiterunDragonsreach`. Match both expected base and cell at build time.

| Local REFR IDs | Expected base in DiaryOfMine.esm | Variant |
|---|---|---|
| `000D67`, `000D68`, `000D69`, `000D71` | `BC5FC8` • DOMMagicCollarOfLeashing | Both |
| `000D65`, `000D66` | `C815DA` • DOMSimpleCollarOfLeashing | Strict default |

Generate one of two mutually exclusive override-only patches from repo source. Mark matched references Initially Disabled. Keep base items and every other reference unchanged. Check enable parents, ownership, links and conflicts again before shipping. No deleted references or room-wide reset. Test existing saves separately because a saved change can persist.

Winning recipe `C866DC:DiaryOfMine.esm` is supplied here by `_NEFARAM_PEGI18_Pahe.esp`. It uses a simple collar, Bleeding Crown and Trama Root at a forge with Devious Creations. All three ingredient types are placed in the study. Leave the recipe intact. An optional World Wardrobe leveled list also references this item. Keep the stock patch independent of that plugin. The scope is the study alone.

## Progression implementation

The two profile outputs checked on 2026-12-26 match byte-for-byte on `Experience.ini` and `StaticSkillLeveling.ini`. Observed versions are Experience 3.7.3, Skyrim Skill Uncapper 2.2.3, Static Skill Leveling Rewritten 1.0 and Static SunHelm 1.0. Profile configuration and plugin records cannot establish saved MCM state.

The winning compiled scripts confirm two reset paths. `SSL_ReloadGameAlias.OnPlayerLoadGame` calls the owning quest's `OnGameReload`. The MCM script writes allowance, multiplier and cost globals on initialization and settings changes. The test must include a full reload and an MCM edit, even if the first level-up works perfectly.

1. **Character level.** Generate a version-checked local overlay for `SKSE/Plugins/Experience.ini`. Keep `bEnableSkillXP=false` to prevent skill gains feeding character XP. Set discovery and objective values to zero, `bEnableReading=false`, `fKillingMult=0.5` and trial `fDamageThreshold=0.25`. Inspect `iMeterMode` and direct meter requests as part of the HUD audit. Check results against actual character XP deltas, including a full restart.
2. **Practice, first blocker.** The winning `SKSE/Plugins/SkyrimUncapper.ini` comes from Static Skill Leveling Rewritten. It enables skill gain multipliers and sets all 18 `[SkillExpGainMults]` entries to 0.00. Generate a higher-priority copy locally that changes those 18 only. Preserve all attribute, perk, legendary and skill-cap settings. Use 1.0 for the initial correctness check, then 0.75 for balance.
3. **Practice, second blocker.** Static SunHelm supplies the winning `Scripts/StaticSkillLevelingQuestScript.pex`. Its source calls `DisableSkillsLeveling()` from `OnGameReload()` and writes zero to the use multiplier for actor value IDs 6 through 23. Its level-up handlers also temporarily change SunHelm fatigue and apply stored rank changes on close. Changing either INI alone cannot fix this. Check existing save registrations for `LevelUp Menu` and `SSL_SkillsDistributionCompleted`. Build an original, signature-compatible bridge or a local patch against the user's matching source. Suppress the zeroing and static award paths together, including already-registered callbacks. Keep the rest of SunHelm functional.
4. **Restore real rates.** Launch a fresh process with the patch installed before loading a copied start save. Check the actual skill use multipliers on init, load and after leveling. Preserve the winning profile's per-skill values. For example, ORD currently has 6.3 for One-Handed, 9.5 for Sneak and 900 for Enchanting in the records. Never write 1.0 to all actor values. If initialization still zeros them, identify the last writer and recover only verified values from a matching profile. Reject unsupported profiles rather than guessing the rates.
5. **Retire the allocator.** Keep `StaticSkillLeveling.esp` present. Both `DISCO_StaticSunHelmRewritten.esp` and `_NEFARAM_StaticSkill.esp` require it. The former wins quest `000D7E`. The latter supplies the 10/1/5 globals and touches other effects. Reconcile those globals with `MCM/Settings/StaticSkillLeveling.ini` after presets. Set the per-level allowance and multiplier to zero. A cap of zero means unlimited. Skip the allocation screen and its award callback even with banked points. Test a compatible underlying level-up movie from the user's installation or a local UI patch. Keep attribute selection, perk assignment and menu exit intact. Confirm the original alias and MCM cannot re-enable the allocator.
6. **Compatibility.** Inspect `SSL_Vanilla+USSEP.esp`, the two No XP Modifiers patches, the lockpick game settings, skill books, training and fatigue effects. Leave unrelated fixes in place. Check Adamant/Hand to Hand stock and ORD separately. Do not remove a master, ship third-party movies or replace another user's full configuration blindly.

**Save policy.** Target the packaged NEFARAM start save first, including its existing script registrations. Offer progression as a new-run option initially. Decline migration while an allocation screen, pending award or stored points exist until a tested migration preserves them. Never silently erase earned ranks or grant them twice. If a compatible skip of the allocator proves impossible, keep the zero-discovery module independently installable and label practice mode experimental.

## Rest and defeat implementation

### Time and event handling

1. Record rest type, start time, location, companions and exclusions when rest starts. Process actual elapsed time on stop. Use the sleep events and verify the wait-menu plus game-clock path on this runtime. Deduplicate overlapping menu and sleep callbacks. A canceled rest, carriage, scripted fade or ordinary passage of time is not a rest.
2. Persist a random survival threshold and accumulate `−hours × ln(1 − rate)` against it. Split an interval when protection changes. Crossing the threshold consumes one event. Store it before starting the encounter. Reopening the menu for eight one-hour waits gives the same first-event risk as an uninterrupted wait. A zero-risk interval never adds exposure.
3. First release triggers at wake or wait completion. Do not claim it interrupted an eight-hour rest at hour two, undo healing, or rewind wages. Only add mid-rest interruption after proving a safe cancel path. Discard the event if another mod owns the wake-up or the location changes unexpectedly.
4. One event per rest. Afterward grant six hours without another rest event. After a defeat grant 24 hours and protect any longer forced recovery. Exclude scripted sleep, restricted controls, jail, detention, forced scenes, active defeat and quest-specific protected rests. No accumulating rolls during those periods.

### Acheron outcome selection

Inspect actual outcome priority. The project's Version 2 YAML declares priority 1 while the installed PD human and creature YAML files use Version 1 and priority 30. Verify priority semantics and eligibility in game before assigning relative weights. Do not overwrite the whole Acheron weights file.

### Installed integrations

| Finding | Design implication |
|---|---|
| Acheron 1.11.3 and PD Reanimated 0.5.1 are active. Both inspected weight exports give 50 each to Acheron Default, PD and PD Creatures, with the listed Yamete outcomes at zero. | These are relative weights among eligible outcomes. `OnActorDefeated(akVictim)` and `OnActorRescued(akVictim)` have no killer argument. Resolve identity through the winning quest, never the closest actor. |
| `PD_RemoteRelease.PrepChances` can arm an amputation when restraints do not win and the framework is present. `OnFinish` applies it. Both exported configs show `ampweight≈0.20`, arms 0.5 each, legs 0. | This is not a universal 20% chance. Use a dedicated mutually exclusive predator outcome. To guarantee predator-only losses, suppress the overlapping PD branch via a verified integration or compatible preset, preserve prior settings and audit other callers. Refuse the extra roll if exclusivity cannot be proved. Do not add a second global post-defeat roll. |
| Amputator Framework Reborn 1.14.1 supplies `AmputatorNG.dll`, `AmputatorNG.GetLimbRank` and `_AMP_Main.SetLimbState` on quest `000801:Amputator.esm`. | The setter indexes left arm, right arm, left leg, right leg as 0–3. Rank −1 is intact, 0 hand/foot, 1 forearm/lower leg, 2 upper limb. **PD uses a different index order.** Translate by named limb, check native reads and verify the change event. Never edit factions or body meshes directly. |
| `AmputatorNG.ini` enables up to 60 seconds of bleeding, healing stops it by default, and MCM can override settings. Dismembering Framework is also installed. | Check effective settings. Suppress duplicate injury systems. Test no-gore and normal configurations, first-person camera, movement, equipment, device cleanup, all four sides and regrowth on reload. |
| Temple Healing dialogue `000802:Amputator NG - Temple Healing.esp` and the INI show 100 gold. The INI describes a 60-gold Potion of Regrowth. `Amputator.esm.ini` adds `00EAA9:Amputator.esm` to an apothecary list. | Check actual vendor price, stock, treatment of nearby followers and whether the priest restores every limb. No removal of pre-existing injuries by a generic rescue call. Verify editor/debug access stays available for recovery. |

## Acceptance tests

| Case | Pass condition |
|---|---|
| Tab-right, 9, G, minus, U, rebind, controller, Magic, inventory and status MCMs | No condition panel, exact values, timed bars or alternate check route. No lost controls. |
| Heal, poison, sprint, cast, dive, ride, transform, target a boss, sneak and reload | No HUD reappears. A player can perceive danger through ordinary cues before irreversible harm. |
| Skills, perks and a ten-marker walk | Pass all [progression checks](#progression-tests), including reload and exhausted level-up. |
| Rescue, decline, relocate, recruit both finale actors, try Spoils and direct NFF hire | Quests progress. Only actual hires cost money, once each. |
| Hire one, two and three at fixed D with no discounts or interest | Measured daily totals match the price card within rounding. Check DF membership, rates and payments separately. |
| Mix NFF and custom, swap same count, force escort then retain, add a pet | Every optional actor has exactly one ongoing charge. No mandatory quest charges. |
| Wait, travel, send away, dismiss, rehire, lose leader, die, reload and cross midnight | No duplicate fee, disappearing arrears, pause exploit or permanent phantom follower. |
| Start broke, default during combat, enter captivity, recover solo | No lost quest actor, stuck scene, mandatory negative balance loop or seizure of essential gear. |
| Visit Dragonsreach before and after patch, return after cell reset, test each variant | Four or six placements absent as chosen. Other objects and earned crafting still work. |
| Reapply recorder, restart MO2 and load two different saves | Detect setting drift. No account crosses saves. Verify winners and no repeated script errors or accumulating updates. |

**Balance run.** On the same route and level, compare a solo character, a DF pair, a trio and a mixed party. Record gross loot actually sold, fees, debt, supplies, net gold, time, useful skill gains, deaths and missed cues. Repeat at levels 1, 10 and 25. An ordinary successful solo trip should pay for food and shelter. A duo should require a worthwhile job. A trio should lose money on routine errands. Reduce fees if successful work cannot fund recovery. Increase marginal cost before globally reducing loot.

**Distribution.** Build from the project repo only. Supply a versioned compatibility manifest, original files, local generation steps for dependent assets, optional modules, documented load priority, rollback instructions and a test report. Verify assets against the matching profile with houseCARL. Exclude installed third-party archives, saves, personal presets, generated load-order outputs, compile stubs and logs. Use a copied pre-install save for rollback of progression and contract state. No mid-save uninstall promise.

## Progression tests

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

## Rest and defeat tests

1. Log exposure and candidate encounters on a copied save first. Compare eight one-hour waits with one eight-hour wait, canceled rests, overnight shelter expiration, camps, unsafe interiors and paid watches. Verify exactly one event and no hidden clock rewinds.
2. Prove warning and ambush paths before kidnapping. Confirm other scripted awakenings always win. Test victory, retreat, surrender, defeat and save/reload at each transition. No stranded actors, duplicate spawns, duplicate wages or second confiscation.
3. Test the existing bandit quest with and without companions, boss death, a failed scene, returning later for evidence, no gold, active DF debt and a broken lockpick route. Add an optional third-party branch only after baseline recovery passes.
4. Force each predator outcome in development, then repeat with every exclusion. Verify one change per episode, no bleed-out, safe travel and a full cure on both profiles. Track actual frequency per eligible loss. Log 100 forced eligible episodes for logic and use a larger simulated sample for probability checks.
5. Test a no-money, solo, no-map, one-hand recovery with no status overlays. If completion requires console commands, a specific random item, a paid follower or unblocked lockpicking, keep that outcome disabled.

## What to report

For each playtest, include the NEFARAM version, enabled modules, character level, party members, location, what happened and whether you could recover without the console. Describe the last action before a problem and whether it happens again after reloading.

The most useful feedback is about decisions. Was there a warning you could act on? Did a hired companion earn their keep? Did an escape or injury give you a new goal, or just add time before you could play again?

[Back to the overview](#at-a-glance)
