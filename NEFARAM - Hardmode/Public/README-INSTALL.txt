ACTUALLY HARD MODE 0.3.0 - ONE MO2 ZIP

Install Actually-Hard-Mode-MO2-0.3.0.zip through MO2's archive installer. Choose
modules, enable this mod after its dependencies, and enable its AHM_*.esp plugins
after their masters. Start Skyrim through SKSE/MO2. There is no .cmd file, shell
command, compiler, separate patch builder or full MCM Recorder import to run.
Framework dependencies must already be installed from their authors.

DEFAULTS
Acheron combat stripping and wolf tuning are selected by default. Combat Gear
sets Acheron's own runtime settings to a 3% strip chance, 0% destruction, and
no dropping. Other Acheron settings stay intact. Wolves use SkyPatcher: WolfRace
health 50, bite 12, NPC speed multiplier 135. You can deselect either at install.
The other available public modules are recommended when dependencies are active.

WHAT IS INCLUDED
Unsafe rest, paid DF watch, recoverable purse theft, DF extra-follower rate 150%
and discount cap 50%, independent Bars/Status/Widgets switches, current torso or
approved-belt weapon sheathing rules, original character-sheet no-op, condition
cues, and the original public-decency warning/grace/fine system from 0.2.0.

New independent integrations:
- Starting conditions use Skyrim Unbound's module hook and departure events.
  Zero gold and regular spells; powers/abilities stay. The existing roadside
  selection and optional native Whiterun jail route are used. No Unbound script
  replacement is shipped. Install BEFORE beginning an adventure. Established
  characters are never retroactively stripped; existing starts are not migrated.
- Experience settings use its public Papyrus API: zero discovery/objective/book
  awards, no skill-to-character XP, kill multiplier 0.5 and contribution 0.25.
  Other Experience settings are retained. Settings reapply on load/MCM closure.
- Sex Grants Experience 1.8.0 with SexLab/PPLUS uses an event-routing adapter.
  Positive end-of-scene awards are suppressed; configured victim losses invoke
  the original callback with its cooldown, orgasm and loss-cap behavior. Original
  scripts/config remain installed. Initialization/re-registration needs gameplay
  testing, including a save loaded during a scene. OStim is NOT covered.
- Withdrawal reminders use original Notification Filter rules, without a copied
  SL Survival script. The automatic hunger/addiction-change prefixes are hidden;
  explicit status output uses a different prefix and remains. Translations or
  changed messages need matching rules. This is an AHM filter preset; merge any
  custom NotificationFilter.ini from another mod if you need its extra rules.
- Dragonsreach removal uses a script resolving six known placed references:
  four leashing collars plus two blanks. No cell/placement records are copied.
  Inventory items are untouched. Set includeblanks to 0 in the module JSON for
  four-only. Disabled-reference state persists; restore a prior save to undo it.
- Menu rules use an original SKSE DLL and installed Scaleform objects to filter
  Active Effects entries/categories and hide named time/date fields in supported
  Magic, sleep/wait, map, Tab and journal menus. No Dear Diary/SkyUI movies are
  distributed. Address Library and Skyrim 1.6.1170 are required. First-frame,
  search/All, controller and rendering checks are still pending in the engine.

REMAINING LIMITS
ORD practice conversion is NOT in this ZIP. The independently authored bridge
source exists, but the zeroed Uncapper rates and static allocation menu require
a coordinated supported setup that this new installer has not validated. Keep
your legitimate working local practice integration. This release also does not
claim OStim award blocking, universal follower wage contracts, every planned
defeat consequence, or comprehensive hidden-status coverage across arbitrary mods.

DEPENDENCIES
Matching NEFARAM on Skyrim 1.6.1170, SKSE64, SkyUI, MCM Helper, PapyrusUtil and
powerofthree's Papyrus Extender. By selected module: Audio Overhaul Skyrim,
Acheron, Campfire, Devious Followers, TrueHUD, SkyHUD, matching Needs Widget/STB/
Character Sheet providers, SunHelm, SL Survival, Notification Filter, Devious
Curses NG, Advanced Nudity Detection, Fuz Ro D-oh, Experience, Skyrim Unbound,
Sex Grants Experience 1.8.0/SexLab, Farengar's Study/Diary of Mine, SkyPatcher,
and Address Library. FOMOD gates plugin-dependent choices where possible;
DLL-only dependencies still need checking against this list.

UPGRADING / LOCAL FILES
Use a copied profile and save. Keep every plugin your save used, including old
AHM_Dragonsreach.esp even though this version can disable the same references by
script. Replace matching old AHM script modules; preserve custom WeaponSupport
and PublicDecency JSONs, existing ORD practice and other local integrations not
replaced. Do not remove a combined old mod until all still-needed files/plugins
are provided elsewhere. Keep patched Unbound scripts out of a NEW test of the
independent starting module, or you will be testing both implementations.
Disable old local movie overrides when testing the new runtime menu integration.
Do not blindly remove your existing legitimate, working local patches.

VALIDATION / STATUS
This is a prerelease. Compilation, generated record round trips, binary checks,
installer choice tests, notification rules, ownership and packaging are checked.
The newer runtime API integrations have NOT been accepted in a loaded-world
gameplay test. Native build success is not proof of DLL loading or UI behavior.
Test departure, positive/negative XP, guard speech, menus and settings on a copied
save before a main playthrough. Log: SKSE/AHM_RuntimeUI.log beside SKSE logs.

ROLLBACK
Disable weapon support in MCM and save before removing that rule. Restore prior
mod files and a pre-install save for complete rollback; removing plugins does
not undo persisted globals, disabled references or quest state. Acheron/Experience
runtime settings reapply from their own configuration after restarting without
this module. Do not call SaveSettings on their behalf; base configs are untouched.

THIRD-PARTY CREDITS
The native integration uses CommonLibSSE-NG v4.39.3 (Ryan McKenzie, Alan Tse and
contributors), spdlog, fmt and Microsoft DirectX libraries under their retained
permissive notices. Full notices are installed under Docs/ActuallyHardMode/Licenses.
Other mods remain separate dependencies; their assets/scripts are not bundled.

https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.3.0
