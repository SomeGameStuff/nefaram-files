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

## What to test

- **Start** · Check that **New** opens your setup room. Start twice outdoors and check that you have zero gold after departure. Try Whiterun jail once and finish the sentence without paying.
- **Survival** · Let hunger, thirst and withdrawal overlap. Check whether you can tell the sounds apart. Compare a rented bed with an exposed rest, and cancel one rest without passing time.
- **Display** · Turn on one display setting at a time. Check that the other two stay off, then reload and verify your settings.
- **Progression** · Discover a marker, finish an objective and complete a quest. If testing ORD Practice, use a skill and spend an attribute and perk on level-up.
- **Followers** · Compare one and two followers under an active Devious Followers agreement. Note the quoted base rate and actual debt change.

Report your NEFARAM profile, enabled add-ons, start type, and what happened before the problem. Include whether you could continue without a console command.

## Known gaps

The cue system can miss a second debuff during its cooldown. Keep **Magic → Active Effects** available as a fallback. Scripted trauma and other effects without an engine debuff flag need separate support. Reopening the rest menu immediately can combine two rest intervals in this build.

Independent follower contracts, a bandit captivity start, and permanent injury and treatment are still planned. The prisoner start is native Skyrim Unbound jail. The live MCM toggles and both start routes still need in-game verification. To roll back after a test, disable the playtest mods and return to the save you copied before installation.
