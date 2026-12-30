# Hidden menu clocks

The local Actually Hard Mode Interface add-on hides the exact current time in
sleep/wait, the Tab menu, world/local map and journal. The journal's save-list
calendar date field is hidden too, so selecting a recent save cannot supply a
second clock. Combined time/date fields disappear together. Play duration remains
available; it is not the time of day in the world.

The wait/sleep hour selector, duration text, accept/cancel buttons, keyboard,
mouse and controller handling remain intact. Choose a duration and use the sky,
lighting and NPC routines to judge the time afterwards. There is no clock toggle;
the existing Bars, Status and Widgets controls do not restore these fields.

## Build and install

Set `NEFARAM_ROOT` to the portable MO2 root and run from this project:

```powershell
& './ui/Build-Clocks.ps1'
& './ui/Build-Clocks.ps1' -Deploy
```

The first command stages and verifies four movies in
`BuildOutput/Interface/Interface`. The second also deploys them to the existing
enabled `[NoDelete] Actually Hard Mode - Interface` add-on on
`NEF-ORD-Asha-Test`. If Skyrim is running, restart it fully before testing. It backs up replaced files and records
previous hashes/absence in `__temp__/AHM-Clock-Backups/<timestamp>/manifest.json`.
No profile lists or saves are edited. Elsewhere, install the four built movies
with higher MO2 priority than their dependency providers and verify the winners.

Inputs are the user's own matching Dear Diary Dark Mode (warm text) sleep/wait,
map and Tab movies, plus the winning **Dear Diary DM and Paper Difficulty
Persistence Fixes** journal. Exact SHA-256 checks reject unsupported versions.
The journal's existing fixes and the separate AHM Magic movie patch are preserved.
Generated movies are local dependency output, ignored by Git and excluded from
releases. Share only this original recipe, never the generated movies.

## Validation and playtest

The builder verifies five named placements, 1,280 source-alpha cases, unchanged
AVM1 action tags, unchanged unrelated tags and controls, preserved wait/sleep
prompts and input buttons, unchanged timeline depth/identity, no later placement
that restores a clock's transform, and compressed round-trip integrity. It adds
a zero-alpha color transform to each clock placement, effective at first render;
normal text and HTML updates retain that transform. It does not change game time,
rest events, animation timing, menu access or progression.

In-game rendering/input checks remain required:

1. Open waiting outdoors by keyboard and controller. Check that no clock flashes
   during opening/closing, changing duration, completing or cancelling a wait.
2. Repeat at a bed for sleep. Duration still displays and rest events still run.
3. Open Tab, map/local map, journal tabs and save/load selection; exact current
   time/calendar fields stay hidden. Quest text, save choices and map controls work.
4. Reload and repeat. Check existing Magic menu filtering and MCM display toggles.

This covers the matching installed vanilla/SkyUI/Dear Diary menu surfaces. Third
party clock widgets or mod-specific time readouts need their own compatibility
audit; this recipe does not promise to filter arbitrary MCM or dialogue text.

## Rollback

Close Skyrim. Restore each previous movie from the deployment backup if its
manifest has a previous hash. If the previous hash is null, remove only that
newly added named movie from the AHM Interface add-on. The original provider then
wins again. Do not remove the add-on's existing Magic movie or other contents.
