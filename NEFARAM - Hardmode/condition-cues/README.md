# Condition cues

Actually Hard Mode uses short sounds when conditions change. SunHelm supplies the stomach rumble, dry throat sounds and yawns for hunger, thirst and fatigue. When SunHelm's own sounds are off, the cue quest uses the same assets. SunHelm's existing cold visual runs when enabled. If it is turned off, the cue quest uses Skyrim Survival Mode's shiver sound.

SL Survival withdrawal plays a short inhale. The cue quest follows the active withdrawal stages, including the mild craving before the penalties start. Other engine effects flagged as hostile or detrimental use a quiet fallback sound. Public Core 0.1.0 left Magic → Active Effects available to identify a condition. The local UI correction now blocks that view to follow the hidden-condition rule; condition cues can still miss overlapping or unflagged effects.

The cue quest lowers its own playback volume, spaces cues apart and waits for playable scenes. It disables SunHelm's automatic text messages when the player loads. The local SL Survival override silences the automatic addiction and withdrawal messages. It preserves the explicitly requested status check and other SL Survival messages.

## Build and verify

Run `./Build.ps1` from the project root. The build reads the installed Sexlab Survival Patch PEX, checks it against the supported version, and replaces three calls in two notification functions. No source scripts or sound assets from other mods are included in the runtime output.

Playtest the three conditions on a copied save. Let each worsen in ordinary gameplay and check for the expected sound and absence of automatic text. Then combine all three. Check that sounds are distinguishable, spaced apart, and audible in first and third person. Check cold with SunHelm's visual effects on and off, and repeat after loading the save.

## Quiet passive reminders

The local notification-filter overlay also hides passive thirst, hunger, fatigue,
cold, ambient temperature and stress reminders, including "You could use a drink...".
It preserves the existing NEFARAM filters and uses anchored message patterns.
Sound/visual cues and survival effects continue to run. Action failures, errors,
item messages and injury warnings remain available.

Build only this overlay with `./condition-cues/Build-Notifications.ps1`; use
`-Profile NEFARAM` for the stock template. Set `NEFARAM_ROOT` first. Add `-Deploy`
for the existing enabled Asha test Condition Cues add-on with MO2 and Skyrim closed.
Restart Skyrim after deployment. The main build also stages this overlay.
Generated `BuildOutput/Condition Cues/SKSE/Plugins/NotificationFilter.ini` merges the
installed profile-template filter and stays local/ignored. Only the original rule
fragment, build recipe and checks belong in source. Requires Notification Filter.
To roll back, restore the deployment backup or remove this add-on's filter INI
when the manifest records no previous file; the original provider then wins.