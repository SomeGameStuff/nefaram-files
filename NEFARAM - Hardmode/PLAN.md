# NEFARAM Hardmode

> Design/reference document. [MODULES.md](MODULES.md) defines implemented scope; [PLAYTEST.md](PLAYTEST.md) covers the current build. Future mechanisms below are not release claims.

**Design proposal · 26 December 2026 · No runtime changes**

Leave Whiterun with two companions and a long road ahead. The second hire costs money immediately. Both keep costing money while you camp. You have to judge whether you can make the climb from your breathing, whether you can afford another spell from how the last one sounded, and whether you can reach the gate before the curfew from the light. Turning back, traveling alone and paying for a bed should all be sensible choices.

The first release should change five decisions. **Can I push on? Can I afford help? What should I practice? Where can I sleep? What will I risk losing?** Keep the existing combat damage balance until those decisions have been playtested.

## What players get

| Rule | Proposed default |
|---|---|
| Read your condition through play | No meters, persistent widgets, character status page, exact condition readouts or alternate check hotkeys. Preserve the controls needed to play. |
| Every voluntary recruit has a price | One Devious Followers (DF) agreement with a meaningful charge per extra follower. Paid contracts for anyone outside its coverage. No first follower exemption. |
| Rescuing someone is still worthwhile | Keep Damsels in Distress and Spoils of War. Rescue, friendship and relocation remain free. Joining your party is a separate paid decision. |
| Learn by doing | Discovering locations gives zero XP. Earn character levels from completed work and combat. Improve skills by using them, paying trainers and finding skill books. No flexible skill points. |
| No free leashing kit | Remove the four leashing collars and two simple blanks in Dragonsreach. Leave the crafting perk, recipe and other locations intact. |
| Unsafe rest | Sleeping and waiting outside protected shelter can attract predators, thieves or kidnappers. Pay a companion to keep watch or make camp. |
| Lasting defeat | Escape a captor, retrieve lost property, lift a curse or seek treatment. A confirmed predator defeat can cost a limb. |
| The world keeps its rules | Respect existing curfew, licenses, tolls, map access and fast travel settings. No new map requirements or marker changes. |

All prices below are **playtest values in septims**. See [Progression through practice](PROGRESSION.md) and [Technical notes and test plan](TECHNICAL.md) for the inspected settings and implementation details.

## 1. Playing without a status screen

**First test** — Press Tab and select the right-hand icon. The character status view must never appear, even briefly. Check the actual destination on this build with keyboard, mouse and controller. If that route also provides inventory or progression, open only the usable part and remove the status panel. Block the destination as well as the shortcut. Hiding an icon alone leaves other paths open.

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

## 2. Making a party a commitment

**Keep one DF leader.** DF already prices the other followers through a multiplier. Forcing every recruit into the leader slot risks replacing the agreement and resetting debt. Let DF handle the agreement, deals and consequences. The add-on owns the hiring charge, checks who is covered, and bills uncovered hires.

### Price card

* Charge **500 per new hire** in supplies and signing costs. Credit a verified up-front hire fee for that same recruitment up to 500. A 500-gold mercenary already meets the minimum. Never take the same money twice or put the fee in a companion inventory the player can loot.
* Set DF's **extra follower charge to 150%** and its **maximum discount to 50%** for this preset. The discount cap also affects the leader, so test solo DF balance carefully. Keep DF's own daily scaling, interest and consequences.
* For an uncovered recruit, use a wage of **at least 250 per day**, or the current DF base daily rate if higher. A second or later party member outside DF costs 150% of that wage. Count the DF-covered group first, then order external contracts by original join time. Freeze the quoted rate for each billing interval. Without a valid DF rate, start at 250 and test a separate late-game scale before shipping standalone support.
* Show terms before committing whenever a recruitment dialogue allows it. A scripted join starts a payable contract at the first safe opportunity. The charge accrues from the join, even if a framework reports it late. No charge for merely talking to, rescuing or befriending an NPC.

Example using a 250 daily base, without deals, interest or other modifiers. These are alternative party compositions, not cumulative charges across rows.

| Party | New signing costs if all join free | DF per day | External wages per day | Total per day |
|---|---:|---:|---:|---:|
| Traveling alone | 0 | 0 | 0 | 0 |
| One DF leader | 500 | 250 | 0 | 250 |
| Two DF-counted | 1,000 | 625 | 0 | 625 |
| Three DF-counted | 1,500 | 1,000 | 0 | 1,000 |
| One DF leader plus two independent companions | 1,500 | 250 | 750 | 1,000 |
| One independent companion | 500 | 0 | 250 | 250 |
| Two independent companions | 1,000 | 0 | 625 | 625 |

### Who pays and when

| Situation | Rule |
|---|---|
| Housecarl, friend, spouse, mercenary, rescued Damsel, NFF recruit or imported follower | Same terms. Being available as a follower is free. An accepted hire starts the contract. |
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

## 3. Learning by doing

Passing ten map markers should yield **zero character XP and zero flexible skill points**. Keep Experience for character levels, with quests and cleared locations doing most of the work. Turn off discovery, generic reading and intermediate objective XP. Trial half-strength kill XP. Keep attribute and perk choices at level-up.

Replace the ten skill points per level with use-based improvement. Try 75% of the installed profile's normal practice rate, plus trainers and genuine skill books. A follower can help finish a fort, but the player must actually practice to improve Archery. Smithing can improve Smithing without granting character levels. [The progression module](PROGRESSION.md) covers both systems that currently suppress practice, how to retire the allocator safely and tests for alternate XP sources.

## 4. Dragonsreach

Remove the four free **Steel Slave Collars of Leashing** from Farengar's study. Also remove the two plain collars by default because the room provides both types of ingredient required to upgrade them. Offer a four-only variant. Preserve the ingredients, spellbooks, whip, other locations, already owned items and the Devious Creations recipe. Earning the perk and sourcing the blank elsewhere should still pay off.

## 5. Unsafe rest and lasting defeat

A full night in a rented room is safe from hardmode encounters. Eight hours on open ground give roughly a **28%** chance of trouble, falling to **11%** in a prepared camp. Waiting costs half the hourly risk of sleeping. Assign one paid companion to stand watch to halve the hourly risk again and prevent surprise capture. Repeated short waits carry the same cumulative first-event risk as a long wait.

Bandits can attempt a kidnapping. Fight, surrender, escape custody, arrange a ransom or return later for stolen property. A confirmed biting predator has an **8%** chance to take one limb on an eligible defeat. Stabilize the player first, prevent a second roll from Practical Defeat, and provide a quest or treatment on credit if they are broke. No stacking of major outcomes.

Start with the existing Bandit Captivity project and Amputator Framework Reborn. See [Unsafe rest and lasting defeat](REST-AND-DEFEAT.md) for event tables, additional quest mods, treatment choices, implementation details and tests.

## 6. Other difficulty ideas, in order

| Priority | Rule to prototype | Player decision and guardrail |
|---|---|---|
| First playtest | **Travel costs per seat.** Charge the base carriage or ferry fare for each voluntary passenger. | Walk and risk a late arrival or pay for the party. Quote the total first. Credit any existing passenger surcharge and exempt forced escorts. |
| Next | **Healing takes time.** Test existing animated potion use, toxicity and unpaused menus, then close any instant-use bypass through favorites or hotkeys. | Create space before healing. Keep emergency cures usable. Avoid a second toxicity system. |
| Optional | **Pack animals earn their keep.** Charge for stabling or feed when a mount is used for portable storage. | A horse still helps with distance. Test against existing stable charges and never strand quest inventory. |

Ship these separately from the core rules. Test travel pricing first. Avoid global damage multipliers, broader random punishments and save restrictions during the first balance pass.

## 7. Build and release order

1. **Prove the UI and leveling together.** Trace Tab-right, remove the sheet and all routes back to it, then hide the bars. Demonstrate no discovery XP, persistent practice gains and normal use of inventory, Magic, perks and required prompts on a copied start save. Build the small Dragonsreach patch alongside this.
2. **Prove the economy.** Log roster changes without charging first. Compare the observed DF bill against the table for one, two and three followers and mixed parties. Then enable signing fees, external wages, defaults and recovery.
3. **Test unsafe rest and defeat.** Log the rest rolls first, then test attacks and one bandit escape chain. Enable predator limb loss only after stabilization and the free treatment route pass. Keep third-party quests optional.
4. **Close the gaps.** Audit custom companions, both Damsels plugins, pets, status menus and alternate HUD providers. Test a fresh NEFARAM start and an existing disposable save on the stock and ORD profiles. Publish a supported-companion list and known gaps.
5. **Balance and share.** Run matched solo, duo and trio journeys, adjusting one variable per pass. Package UI, Dragonsreach, progression, contracts, unsafe rest and defeat as separate options. Ship installation, recovery, compatibility, price examples, version history and test results with a repo-built MO2 archive.

**Release criterion.** A player can complete a normal adventure without a readable condition screen, voluntary companions always have a demonstrable cost, skills grow through practice, and a broke solo player can recover. An unsupported route stays documented as a gap until verified. See [the test matrix](TECHNICAL.md#acceptance-tests) for concrete cases.
