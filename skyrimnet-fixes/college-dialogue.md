# College Dialogue

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-college-dialogue)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Scopes the player biography by character name and live race, gives Tolfdir current spell/form context, and asks Enthir to state concrete terms without treating curiosity as acceptance. It changes prompt context, not rewards or quest stages.

## Requirements

Targets SkyrimNet 1.3.1 and the matching character-profile/template layout. Form lessons also depend on the supported Bodymorph spell/effect names.

## Setup and availability

The local build produces four overlay files: the player profile, Tolfdir profile, lesson submodule and Enthir bargain submodule. Install them in a separate prompt overlay only after reviewing existing profile-editor changes. Generated character profiles and the complete builder are not distributed with these public notes.

## Test status

Four generated overlay files, built against the local profiles. Offline template checks are not a live model test. Preserve any newer profile-editor changes before replacing an overlay.

## Rollback

With Skyrim closed, remove only those four overlay files. Preserve other profile edits. Earlier conversation memories remain available.
