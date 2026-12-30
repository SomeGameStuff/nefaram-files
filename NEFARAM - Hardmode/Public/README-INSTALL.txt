ACTUALLY HARD MODE 0.2.0 - MO2 INSTALLER

For matching NEFARAM on Skyrim 1.6.1170. This is an add-on, not a complete modlist.
The ZIP includes original compiled modules and a guided MO2 installer. It does
not include third-party frameworks, menu movies, sounds, or copied mod settings.

NEW INSTALL
1. Make a copied MO2 profile and save. Install this ZIP with MO2's "Install a new
   mod from an archive" button. Choose the modules whose dependencies you use.
2. Enable the mod after the referenced dependencies in MO2's left pane. Enable
   its selected AHM_*.esp plugins after their masters in the right pane.
3. For the full supported settings, close MO2 and Skyrim. Open the installed
   mod folder (right click the mod -> Open in Explorer), then double-click
   Configure Actually Hard Mode.cmd. This uses your selected profile's existing
   winning settings and creates overrides only in this mod. No compilers or
   downloads are needed. It preserves unrelated settings. Read any reported
   missing-input error; unsupported inputs stop before writing anything.
4. Restart MO2 and Skyrim. Open MCM -> Actually Hard Mode for Bars, Status,
   Widgets and the Equipment weapon-support switch. Test on your copied save.

CONTENTS
- Unsafe rest: context-sensitive warnings/encounters, paid follower watch and
  recoverable purse theft. This is the implemented model, not every planned
  captivity or injury consequence.
- Follower terms: DF extra-follower rate 150% and discount cap 50%. Universal
  hire fees, external wage contracts and billing ledgers remain planned.
- Display and equipment: independent display switches, character-sheet injection
  suppression and torso/approved-belt support for sheathing weapons. Held weapons
  stay usable; unsupported sheathing returns them to inventory, never the ground.
- Condition cues: original scripts reference sounds in your installed mods.
  Setup adds passive-needs notification filters while preserving other filters.
- Public decency: an exposed player on settlement streets gets a guard warning,
  15 seconds to cover up, then an announced 100-gold nonviolent bounty. It needs
  a detected, eligible guard, confirmed speech, Advanced Nudity Detection and
  Fuz Ro D-oh. Missing Fuz disables enforcement. Indoors and mere city-parent
  outskirts are excluded. Per-hold bounty and normal jail rules remain native.
  Its scan supersedes the old native guard-nudity scan to avoid duplicate fines.
- Adventuring XP setup: no discovery/objective/generic reading XP; kill multiplier
  0.5 and contribution threshold 0.25. Quest and clearing settings are preserved.
- Combat Gear setup: optional 3% unblocked-hit armor unequip, no item destruction
  or drops. Other Acheron settings are preserved.
- Wolves: optional, off by default. WolfRace health 50, bite 12 and NPC movement
  multiplier 135. Requires SkyPatcher. These are balance experiments.

DEPENDENCIES
Use the matching NEFARAM installation, SKSE64, SkyUI, MCM Helper, PapyrusUtil and
powerofthree's Papyrus Extender. Module-specific dependencies:
Unsafe rest: Audio Overhaul Skyrim, Acheron, Campfire and Devious Followers.
Follower terms: Devious Followers. Display: TrueHUD, SkyHUD, Needs Widget AIO,
STB Active Effects and Skyrim Character Sheet - Show in UI. Cues: SunHelm,
SexLab Survival and Notification Filter. Public decency: Advanced Nudity
Detection, Devious Curses NG with matching DLL, and Fuz Ro D-oh - Silent Voice.
XP settings: Experience. Combat Gear: Acheron. Wolves: SkyPatcher.
Obtain dependencies from their original authors; none are bundled.

UPGRADING AN EXISTING AHM SAVE
Keep the same AHM plugin names/FormIDs. Save your custom WeaponSupport.json and
PublicDecency.json before replacing files. On a copied profile, replace the old
individual versions of the selected modules with this installer. Keep any older
AHM plugin used by the save that this public package does not replace, including
AHM_Dragonsreach.esp. Preserve existing legitimate local-only start/ORD/menu/XP
and withdrawal patches in a separate mod. Do not disable an entire old combined
mod unless every required plugin and local-only file remains provided elsewhere.
Do not enable duplicate old versions of the same included AHM modules. Give this
mod priority over older copies of its own scripts. Setup uses the selected
profile; use -Profile with its name in PowerShell if needed. It never edits
modlist.txt, plugins.txt, installed dependencies or saves.

LOCAL FEATURES NOT IN THIS PUBLIC ZIP
The enforced zero-gold/zero-spell roadside/jail departure, blocking direct Sex
Grants Experience awards, quieter SL Survival withdrawal-script messages, ORD
practice conversion, Dragonsreach collar removals, and Active Effects/menu-clock
edits still require local dependency integrations. Their current source/build
recipes and precise requirements are published at the 0.2.0 source tag.
The XP INI cannot block direct script awards. The display switches cannot promise
complete hidden-status coverage without the omitted menu integrations. Optional
recommended mods (AYOP Companions/joining requirements, Burdens Of Skyrim, ISL
DESTified and Unattuned) remain separate downloads. Follow their author pages.
This installer is complete for the public modules listed above, not the entire
private playtested profile or every design goal.

VALIDATION AND ROLLBACK
The release build checks compilation, generated startup quests/dialogue, weapon
support bytecode, installer file selection, setup behavior, ZIP contents and exact
ownership hashes. Earlier installed features were reported gameplay-tested on
29 December. This newly assembled installer and newer guard-dialogue behavior
still need a fresh loaded-world playtest; the release remains a prerelease.
Before removing weapon support, turn it off in MCM and save. For full rollback,
restore the prior mod files/profile and pre-install save; disabling plugins alone
does not undo persisted settings. Configuration reruns back up changed existing
overrides under AHM-Setup/Backups. Removing this mod restores original providers.

Source, changelog, dependency/local-build instructions:
https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.2.0
