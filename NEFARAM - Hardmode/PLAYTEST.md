# Actually Hard Mode 0.1.0 playtest

**Target** · Portable NEFARAM on Skyrim 1.6.1170. The integration was checked on `NEF-ORD-Asha-Test`. Use a separate MO2 test profile and a copied save. This is a prerelease and the full gameplay pass is pending.

[Download the playtest files](https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.1.0)

## What’s in the playtest

| Module | What changes |
| --- | --- |
| Unsafe rest | Sleeping and waiting outside protected shelter can cause warnings or encounters with nearby actors. A paid Devious Followers leader can take watch. A failed theft can leave a recoverable purse. |
| Follower terms | Devious Followers charges 150% of its base rate per extra follower and caps discounts at 50%. |
| Dragonsreach | Six free collar placements are disabled. The room data is carried forward from NEFARAM’s Synthesis output. |
| Experience | Discovery and intermediate objectives give zero XP. Generic reading XP is disabled. Kill XP is reduced and requires more contribution. |
| Condition feedback | SunHelm’s stomach rumble and dry-throat sounds report hunger and thirst. Withdrawal has a quiet inhale. Other flagged harmful effects may play a short general alert. |
| Display | The bars, character sheet, Needs Widget and STB Active Effects start hidden. **MCM → Actually Hard Mode → Display** can restore bars, status or widgets independently. |
| Starting conditions | The optional start patch gives you zero gold at departure. The default is a random outdoor roadside start. With **Start in Whiterun jail** enabled before departure, Skyrim Unbound uses its native jail start instead. |
| Practice | The optional ORD overlay restores skill gains through use, retains attribute and perk choices and retires static skill allocation. |

## Install in MO2

1. Make a test profile from your NEFARAM setup and use a copied save. For a fresh run, make sure the test profile has the **matching** `NEFARAM_Start.ess` and `NEFARAM_Start.skse` from your own profile. Keep the two files together.
2. Install `Actually-Hard-Mode-Core-0.1.0.zip` as a mod. Enable it and give it priority over the original SKSE and interface output mods. Enable its five light plugins. Put `AHM_Dragonsreach.esp` after the NEFARAM Synthesis output. If your own patch changes the Dragonsreach cell header, check the conflict before you enable that plugin.
3. To get the original low-health heartbeat, disable **Silent Heartbeat** in the test profile. The display and cue mods use audio already installed with Skyrim, SunHelm and Devious Devices.
4. For the zero-gold start and the other optional local patches, extract `Actually-Hard-Mode-Local-Addons-0.1.0.zip` and follow its README. It builds MO2-ready archives from the dependency files on your machine. Install the archives above their source mods in priority.
5. Launch SKSE. For the starting rules, choose **New**, finish character creation, and start the adventure. The start patch never clears the gold of an established save. Choose **New Game → Start in Whiterun jail** in the Hard Mode MCM before departing if you want the prisoner start. That route starts with a five-gold bounty and zero gold in your purse. It uses the usual sentence and return of property.

## Recommended gameplay add-ons

### Earned Companions membership

For Companions membership that has to be earned, install these two mods separately:

1. [At Your Own Pace](https://www.nexusmods.com/skyrimspecialedition/mods/52704), **Companions module only** (3.0.4CP).
2. [TS - At your Own Pace - Companions joining requirements](https://www.nexusmods.com/skyrimspecialedition/mods/139318) (1.0), loaded after the AYOP Companions plugin.

Kodlak requires **40 in at least one** of One-Handed, Two-Handed, Archery, Block, Light Armor, Heavy Armor or Smithing. **Completing Dragon Rising bypasses the skill gate**; this exception is present in the plugin even though its Nexus description only mentions skills. Smithing alone also qualifies.

AYOP also slows advancement within the Companions. Its default radiant-job thresholds are 10, 25 and 40, adjustable in its MCM. This is a recommended addition to Actually Hard Mode, not a bundled file or a hard dependency of the Core plugins. Download both mods from their authors.

AYOP requires USSEP, already included in NEFARAM. The joining mod needs Backported Extended ESL Support only on Skyrim versions older than 1.6.1130; NEFARAM's 1.6.1170 does not need it for this mod. Load AYOP after existing Companions quest/objective patches, let its scripts win, and load `Companions_Joining_Requirement_AYOP.esp` after `At Your Own Pace - Companions.esp`. Check conflicts with other Companions overhauls before combining them.

Prefer a fresh run and keep a rollback save. The joining gate does not undo existing membership. On `NEF-ORD-Asha-Test`, both plugins, their masters, the admission conditions and AYOP's winning scripts were checked on 28 December 2026; dialogue and quest progression still need in-game testing.

### Strength for heavier equipment

[Burdens Of Skyrim](https://www.nexusmods.com/skyrimspecialedition/mods/15297) **1.5** makes heavier weapons and armor something you grow into through use. Weapon use builds weapon strength; taking hits and traveling in armor build armor strength. Its MCM controls growth, an allowance for using slightly heavier gear with penalties, optional strength degradation and optional scaling of growth by character body weight. It requires SKSE64 and SkyUI, already present in NEFARAM.

**The author strongly recommends a fresh save.** Installing it into an established game can unequip equipment and prevent using it until strength catches up. Keep the original save for rollback. It is a separate recommended download, not bundled into Core or required by the AHM plugins.

For Actually Hard Mode, turn **Enable Weight Check Hotkey** off in Burdens' MCM: its default U key overlaps NEFARAM's HUD control. The local test profile includes a separate `AHM_BurdensDefaults.esp` light patch that disables this hotkey by default; its reproducible source is in [burdens](burdens/README.md). Public Core 0.1.0 does not include that patch. Burdens still exposes numeric strength in its MCM and equipment-rejection notifications, so this is not yet a fully hidden-information integration.

On `NEF-ORD-Asha-Test`, the plugin's master, three scripts and winning hotkey override were checked on 28 December 2026. Strength growth, existing-save behavior, custom-weight equipment and interaction with scripted outfits and Devious Devices still need in-game testing. The original Burdens files are unchanged.

## What to test

- **Start** · Check that **New** opens your setup room. Start twice outdoors and check that you have zero gold after departure. Try Whiterun jail once and finish the sentence without paying.
- **Survival** · Let hunger, thirst and withdrawal overlap. Check whether you can tell the sounds apart. Compare a rented bed with an exposed rest, and cancel one rest without passing time.
- **Display** · Turn on one display setting at a time. Check that the other two stay off, then reload and verify your settings.
- **Progression** · Discover a marker, finish an objective and complete a quest. If testing ORD Practice, use a skill and spend an attribute and perk on level-up.
- **Companions (recommended mods)** · Before joining, try Kodlak with all seven qualifying skills below 40 and Dragon Rising incomplete: he should refuse. Raise one qualifying skill to 40 and retry: the joining dialogue should become available. Check the Dragon Rising bypass separately. These are pending gameplay tests.
- **Burdens (recommended mod)** · On a fresh test run, compare light equipment with gear above the allowed strength plus allowance. Exercise weapons and travel in armor, then check growth through play. Confirm the weight-check hotkey is off. Check scripted outfits and locked devices for unwanted unequip attempts. Gameplay compatibility is pending.
- **Followers** · Compare one and two followers under an active Devious Followers agreement. Note the quoted base rate and actual debt change.

Report your NEFARAM profile, enabled add-ons, start type, and what happened before the problem. Include whether you could continue without a console command.

## Known gaps

The cue system can miss a second debuff during its cooldown. Keep **Magic → Active Effects** available as a fallback. Scripted trauma and other effects without an engine debuff flag need separate support. Reopening the rest menu immediately can combine two rest intervals in this build.

Independent follower contracts, a bandit captivity start, and permanent injury and treatment are still planned. The prisoner start is native Skyrim Unbound jail. The live MCM toggles and both start routes still need in-game verification. To roll back after a test, disable the playtest mods and return to the save you copied before installation.
