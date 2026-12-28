# Condition cues

Actually Hard Mode uses short sounds when conditions change. SunHelm supplies the stomach rumble, dry throat sounds and yawns for hunger, thirst and fatigue. When SunHelm's own sounds are off, the cue quest uses the same assets. SunHelm's existing cold visual runs when enabled. If it is turned off, the cue quest uses Skyrim Survival Mode's shiver sound.

SL Survival withdrawal plays a short inhale. The cue quest follows the active withdrawal stages, including the mild craving before the penalties start. Other engine effects flagged as hostile or detrimental use a quiet fallback sound. Magic → Active Effects remains available to identify a condition.

The cue quest lowers its own playback volume, spaces cues apart and waits for playable scenes. It disables SunHelm's automatic text messages when the player loads. The local SL Survival override silences the automatic addiction and withdrawal messages. It preserves the explicitly requested status check and other SL Survival messages.

## Build and verify

Run `./Build.ps1` from the project root. The build reads the installed Sexlab Survival Patch PEX, checks it against the supported version, and replaces three calls in two notification functions. No source scripts or sound assets from other mods are included in the runtime output.

Playtest the three conditions on a copied save. Let each worsen in ordinary gameplay and check for the expected sound and absence of automatic text. Then combine all three. Check that sounds are distinguishable, spaced apart, and audible in first and third person. Check cold with SunHelm's visual effects on and off, and repeat after loading the save.
