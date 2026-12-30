# Module inventory — 0.2.0

Install [the public MO2 ZIP](Public/README-INSTALL.txt) through its FOMOD installer.
The setup command runs after installation, with MO2/Skyrim closed. It reads the
selected profile's winning settings and writes overrides only inside this mod.
Frameworks, sounds, copied menus and full dependency configs are not distributed.

| Public choice | Included behavior | Requirements / limits |
| --- | --- | --- |
| Unsafe rest | Context warnings/nearby encounters, DF-paid watch, recoverable purse theft | Matching Audio Overhaul Skyrim, Acheron, Campfire and DF; no complete captivity/injury system |
| Follower prices | DF extra follower rate 150%, discount cap 50% | DF; run setup for its config override; universal hire fees/contracts remain planned |
| Display and weapon support | Separate Bars/Status/Widgets toggles, independent character-sheet no-op, torso/approved-belt sheathing support and optional IED handling | TrueHUD, SkyUI, MCM Helper, PapyrusUtil, PO3, SkyHUD and matching widget/sheet providers; setup applies HUD config; no complete status-coverage claim |
| Condition cues | Original SunHelm/withdrawal/harmful-effect cue integration and passive-needs filters | Existing dependency sounds, SunHelm, SL Survival, Notification Filter; run setup; local withdrawal-script silencing omitted |
| Guard warnings/fines | Detected settlement-street guard warns, allows 15 seconds, then announces a 100-gold hold bounty; safety checks and cooldown | AND, Devious Curses NG, Fuz Ro D-oh, PO3/PapyrusUtil; v2 replaces the old native guard-nudity scan; new dialogue needs gameplay testing |
| Adventuring XP | Setup zeros 39 discovery awards and objective/ordinary-reading XP; kill multiplier 0.5, threshold 0.25 | Experience; preserves other quest/clear settings; does not block direct script awards or change ORD allocation |
| Combat Gear | Setup selects Acheron 3% unblocked-hit armor unequip, no destruction/dropping | Acheron; preserves other settings |
| Wolves (optional, off by default) | WolfRace health 50/bite 12; wolf NPC movement multiplier 135 | SkyPatcher; balance experiment, not assumed gameplay-tested |

| Local integration, not in the public runtime ZIP | Current source/recipe |
| --- | --- |
| Zero-gold/zero-regular-spell roadside or native-jail new-game departure | start/Build.ps1 and start/Source; matching Unbound/NEFARAM Start Patch required |
| Direct positive repeatable Sex Grants Experience awards blocked | ORD main-build source recipe; dependency script output stays local |
| SL Survival automatic withdrawal-script messages silenced | condition-cues/Build recipe; dependency PEX output stays local |
| ORD use-based practice with flexible allocation retired | progression compatibility source and main-build recipe; matching local menus/configs required |
| Active Effects category/search/All exclusion and hidden menu clocks | ui/Build-ActiveEffects.cjs, ui/Build-Clocks.cjs; matching local Dear Diary/SkyUI movies required |
| Dragonsreach collar/blank removal | unsafe-rest/Generator/Dragonsreach.cs; profile-specific output stays local |
| Burdens U-key fix and companion recommendations | Install author mods separately; disable Burdens Weight Check Hotkey manually |
| Full MCM Recorder Hard Mode preset | Separate existing recorder; never autorun by this installer |

Universal follower wage contracts, predator-specific limb loss, bandit-captivity
starts and comprehensive hidden-status coverage remain design work. Existing
defeat, captivity, guard-help, device and SkyrimNet patches in a personal profile
are independent mods. The rest prototype is superseded developer work.

On 29 December the maintainer reported that then-installed features passed
gameplay tests. This does not validate every newer source change, optional
module or this newly assembled installer. Public 0.2.0 remains a prerelease.
Keep all plugin identities needed by an existing save, including local-only
AHM_Dragonsreach.esp if previously used. See installation/upgrade instructions.
