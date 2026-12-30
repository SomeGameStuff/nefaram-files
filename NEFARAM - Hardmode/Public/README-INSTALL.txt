ACTUALLY HARD MODE 0.3.0: INSTALLATION AND SETTINGS

Actually Hard Mode makes NEFARAM less forgiving: companions cost more, resting
in unsafe places can interrupt your journey, passive sources of character XP
are reduced, and fights and public exposure have more consequences. Its optional
display changes replace exact status readouts with fewer numbers and more
condition cues.

This is a playtest release for NEFARAM on Skyrim 1.6.1170. The new starting
rules, scene-XP control and menu changes still need in-game testing. Use a copied
Mod Organizer 2 profile and save before a main playthrough.

INSTALL

1. Download Actually-Hard-Mode-MO2-0.3.0.zip from the release page (https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.3.0).
2. In Mod Organizer 2, use Install a new mod from an archive and select the ZIP.
3. Choose the modules you want. The installer describes their requirements.
   Combat armor stripping and Stronger and faster wolves are selected by
   default; untick either to leave it out.
4. Enable Actually Hard Mode after its dependencies in the left pane. Enable
   its selected AHM_*.esp plugins after their masters in the right pane.
5. Start Skyrim through SKSE in Mod Organizer 2. The selected rules apply in-game.

Choose the starting-conditions module before beginning an adventure. It does
not remove money or spells from an established character. Keep your existing
mods installed; this download adds Hard Mode rules to them.

WHAT EACH CHOICE CHANGES

- Unsafe rest
  What happens in your game: Sleeping or waiting in an unsafe place can lead to
  warnings, nearby encounters or recoverable purse theft. A paid follower can stand
  watch.
  Why it is included: Shelter and traveling companions become useful decisions.

- Follower prices
  What happens in your game: Devious Followers charges 150% of its base rate for an
  extra follower, and its discount is capped at 50%.
  Why it is included: Additional party members remain an expense. This does not add a
  separate wage system for every follower.

- Display and weapon support
  What happens in your game: Separate controls hide bars, the character sheet and
  widgets. A held weapon stays usable when undressed, but sheathing it without torso
  clothing or an approved support item returns it to inventory.
  Why it is included: Carrying and fighting with a weapon still work; keeping it
  equipped while sheathed needs support.

- Condition cues
  What happens in your game: Hunger, thirst, fatigue and other supported conditions use
  sound cues. Automatic needs and withdrawal reminders are quieter; explicitly requested
  addiction status remains available.
  Why it is included: Conditions still matter while exact reminders are reduced.

- Guard warnings and fines
  What happens in your game: An eligible guard who detects an exposed player on
  settlement streets warns them to cover up. Remaining exposed after the 15-second grace
  period can lead to an announced 100-gold nonviolent bounty.
  Why it is included: The player gets a warning and a chance to respond before the
  consequence.

- Adventuring XP settings
  What happens in your game: Discovering places, completing intermediate quest
  objectives and reading ordinary books give no character XP. Kill XP is halved and uses
  a 25% damage-contribution threshold. Existing quest-completion and location-clearing
  rewards are kept.
  Why it is included: Character levels depend more on completing adventures than
  collecting passive awards. This does not change how individual skills improve.

- Combat armor stripping
  What happens in your game: Acheron has a 3% armor-strip chance on an eligible
  unblocked hit. Stripped equipment is unequipped, stays in inventory and is not
  destroyed.
  Why it is included: Being hit can force an equipment decision without losing the item.

- Stronger and faster wolves
  What happens in your game: Wolves using the affected race have higher base health and
  bite damage and move 35% faster. Allied and summoned wolves using that race are
  affected too.
  Why it is included: Wolves become more dangerous to fight or flee.

- Zero-gold and zero-spell departure
  What happens in your game: A new character leaves the starting setup with no gold or
  regular learned spells. Powers and passive abilities remain. The default is a roadside
  start, with a Whiterun jail option.
  Why it is included: The first money and spells must be earned.

- Block positive SexLab scene XP
  What happens in your game: With Sex Grants Experience 1.8.0 and SexLab/PPLUS, scenes
  do not give positive character XP. Eligible, configured XP losses still use that mod's
  existing rules.
  Why it is included: Repeatable scenes should not replace adventuring as a source of
  levels. OStim scenes are not covered.

- Remove free Dragonsreach collars
  What happens in your game: The four leashing collars and two plain collars placed in
  Farengar's study are disabled. Items already in your inventory are not taken.
  Why it is included: The room no longer supplies that free starting gear.

- Hide Active Effects and menu clocks
  What happens in your game: The supported menus hide the Active Effects category/list
  and exact time/date readouts.
  Why it is included: The player relies less on exact status and clock information. This
  new menu implementation still needs rendering and input tests.


CHANGE A SETTING AFTER INSTALLATION

MCM means the in-game Mod Configuration menu. For file-based settings,
right-click the installed Actually Hard Mode mod in Mod Organizer 2 and choose
Open in Explorer. Paths below are relative to that mod's folder. Close Skyrim
before editing files and restart it afterwards.

- Bars, character-sheet access or widgets
  Where to do it: **MCM → Actually Hard Mode → Display**. The three switches are
  separate.

- Require support to sheath a weapon
  Where to do it: **MCM → Actually Hard Mode → Equipment → Require support to sheath**.

- Start in Whiterun jail instead of beside a road
  Where to do it: Before leaving the starting setup, use **MCM → Actually Hard Mode →
  New Game → Start in Whiterun jail**. Requires the starting-conditions and display
  modules.

- Add a belt/outfit exception to weapon support
  Where to do it: `SKSE/Plugins/ActuallyHardMode/WeaponSupport.json`: `supportingitems`
  lists approved support items; `unsupporteditems` lists exclusions. See [weapon
  support](ui/WEAPON-SUPPORT.md) for the item format.

- Change the guard fine, warning time or cooldown
  Where to do it: `SKSE/Plugins/ActuallyHardMode/PublicDecency.json`: `fine` defaults to
  `100`, `graceseconds` to `15.0`, and `cooldownhours` to `6.0`. The `enabled` value
  controls this guard module.

- Keep the two plain collars but remove the four leashing collars
  Where to do it: In `SKSE/Plugins/ActuallyHardMode/Dragonsreach.json`, set
  `includeblanks` to `0` before the references have been disabled in your save. It does
  not restore references already disabled.

- Restore menu clocks or the Active Effects list
  Where to do it: In `SKSE/Plugins/AHM_RuntimeUI.ini`, set `HideClocks=0` or
  `HideActiveEffects=0`. These controls are separate from the Display MCM switches.

- Change automatic notification filtering
  Where to do it: `SKSE/Plugins/NotificationFilter.ini`. This is a filter preset;
  combine any custom rules you still want from another preset. Translated notifications
  need matching rules.

- Leave Acheron's stripping settings or Experience's XP settings under your own control
  Where to do it: Reinstall the ZIP and deselect **Combat armor stripping** or
  **Adventuring XP settings**, then restart Skyrim. While selected, Hard Mode reapplies
  those settings on load and after closing MCM. Editing the dependency's settings alone
  will not override the preset permanently.

- Change wolf balance
  Where to do it: The two `AHM_Wolves.ini` files under
  `SKSE/Plugins/SkyPatcher/race/Actually Hard Mode/` and
  `SKSE/Plugins/SkyPatcher/npc/Actually Hard Mode/` control base health/bite and
  movement. Their defaults are `startingHealth=50`, `damageUnarmed=12` and
  `speedMultiplier=135`; these are record settings, not a guarantee that every wolf's
  final health is 50.


When reinstalling into an existing game, keep every AHM_*.esp already used by
the save. Deselecting a settings-only choice is different from removing a quest
plugin that the save depends on. Use the copied profile/save to test changes.

LEARNING SKILLS BY USING THEM

Version 0.3.0 does not change your skill-learning system. Character XP and
skill improvement are different things. Character XP increases your overall
level; skill improvement raises Archery, Smithing, Destruction and similar skills.
The Adventuring XP option changes the first of those.

Some setups use Static Skill Leveling Rewritten and Static SunHelm. In
those setups, you spend skill points at level-up instead of improving skills
through ordinary use. If that is how your game works now, this release leaves it
that way. If your setup already improves skills through use, this release does
not deliberately replace that system either.

The unfinished alternative would let shooting improve Archery, crafting improve
Smithing, and spellcasting improve its magic school, at a reduced practice rate.
It would also remove the screen for spending skill points at level-up. Getting
there requires three pieces to work together: restoring skill-gain rates,
stopping the script that turns those gains off again, and retiring the skill-point
allocation screen without breaking attribute/perk choices or existing saves.
That complete combination has not been finished and validated for this installer.

There is no supported player installation option or single MCM switch for
that conversion in 0.3.0. Changing the Uncapper INI alone is insufficient,
because the existing leveling script can turn skill gains off again. This is
unfinished compatibility work, not a restriction on the Ordinator perk mod.
Ordinator's perk trees are a separate system.

For mod authors continuing the work, the progression development notes (https://github.com/SomeGameStuff/nefaram-files/blob/publish/ahm-mo2-v0.3.0/NEFARAM%20-%20Hardmode/PROGRESSION.md#implementation-notes)
identify the affected settings, scripts and level-up behavior. The
independent compatibility script (https://github.com/SomeGameStuff/nefaram-files/blob/publish/ahm-mo2-v0.3.0/NEFARAM%20-%20Hardmode/progression/Source/StaticSkillLevelingQuestScript.psc)
is an implementation starting point, not a complete player installation.
The concrete places to work are:

- SKSE/Plugins/SkyrimUncapper.ini, in [SkillExpGainMults]: the affected setup
  sets all 18 skill multipliers to zero. Restoring them is only the first part.
- StaticSkillLevelingQuestScript, supplied by Static SunHelm: its reload
  behavior turns ordinary skill gains off again. The linked independent script
  is intended to replace that behavior while retaining compatible entry points.
- The Static Skill Leveling allowance settings and Interface/levelupmenu.swf:
  the allocation screen and its saved awards must be retired together while
  keeping normal attribute/perk choices. Existing pending points and reloads
  must be tested before calling the conversion complete.

Any completed compatibility files belong in a separate Mod Organizer 2 add-on
that takes priority over those providers. Do not edit the installed base mods
or remove their master plugins as a shortcut. These are development locations,
not a claim that a player can finish the conversion by editing one file.

OSTIM SCENE XP

SexLab and OStim are different scene frameworks. The Block positive SexLab
scene XP choice controls Sex Grants Experience's SexLab/PPLUS events. It does
not control that mod's OStim events. If you use OStim with Sex Grants Experience,
those scenes may still award character XP; the current installer does not offer
a tested selective block for them.

The reason is specific: the new adapter listens for SexLab scene events and
delegates eligible XP losses to the existing SexLab callback. An OStim version
needs its own event handling and tests so that blocking positive awards does not
also remove intended XP losses or interfere with scene tracking.

There is no OStim-specific Hard Mode setting to enable in this version. On a
fresh profile that does not need Sex Grants Experience, leaving that mod out
avoids its awards, but also removes its penalties. That is a different choice
from blocking only positive XP. Do not remove its plugin from an existing save
as an assumed fix. Setting No Match EXP to zero in its MCM is also not a
complete block: its tag configuration can still award XP.

For mod authors, the current scene-XP adapter (https://github.com/SomeGameStuff/nefaram-files/blob/publish/ahm-mo2-v0.3.0/NEFARAM%20-%20Hardmode/scene-xp/Source/AHM_SceneXP.psc)
shows the SexLab implementation that would need an OStim counterpart. It is
not presented as a ready-made OStim patch. Its awarding callback listens for
AnimationEnd; the dependency's OStim path instead uses OStim_End alongside
its own start, scene-change and orgasm tracking. That event path and the
positive/negative award checks are the specific work still needed.

REQUIREMENTS

Use the matching NEFARAM setup on Skyrim 1.6.1170 with SKSE64, SkyUI, MCM Helper,
PapyrusUtil and powerofthree's Papyrus Extender. Select only modules whose
dependencies are installed:

- Unsafe rest
  Additional dependencies: Audio Overhaul Skyrim, Acheron, Campfire, Devious Followers

- Follower prices
  Additional dependencies: Devious Followers

- Display and weapon support
  Additional dependencies: TrueHUD, SkyHUD, Needs Widget AIO, STB Active Effects, Skyrim
  Character Sheet – Show in UI

- Condition cues
  Additional dependencies: SunHelm, SL Survival, Notification Filter

- Guard warnings and fines
  Additional dependencies: Devious Curses NG, Advanced Nudity Detection, Fuz Ro D-oh

- Adventuring XP
  Additional dependencies: Experience

- Combat armor stripping
  Additional dependencies: Acheron

- Wolves
  Additional dependencies: SkyPatcher

- Starting conditions
  Additional dependencies: Skyrim Unbound Reborn and the matching NEFARAM start setup

- SexLab scene XP
  Additional dependencies: Sex Grants Experience 1.8.0, SexLab or PPLUS

- Dragonsreach collars
  Additional dependencies: Farengar's Study and Diary of Mine

- Menu clocks and Active Effects
  Additional dependencies: Address Library and the supported SkyUI/Dear Diary menus


These dependencies come from their authors. The download contains the Hard Mode
add-on and the notices required for its included software libraries.

UPGRADING AND ROLLING BACK

Use a copied profile and save. Replace only the old Hard Mode modules covered
by the new installation. Preserve custom weapon-support and public-decency
settings. If an existing save uses AHM_Dragonsreach.esp, keep that plugin even
though the new collar option uses a different implementation. Preserve any
existing skill-learning patch until you have a complete replacement.

If you previously used a separate Unbound starting-script patch or edited menu
files, test the new starting/menu options without those corresponding old
overrides in the copied profile. Otherwise you will be testing both versions
together. Do not disable an old combined mod until all files/plugins the save
still needs are supplied elsewhere.

For full rollback, restore the previous mod files/profile and a pre-install
save. Removing the mod alone does not undo saved quest state or restore disabled
collar references. Turn weapon support off in MCM and save before removing that
feature. The new release still needs in-game checks of departure, XP gains/losses,
menu reopening/search/controller use and guard dialogue.
