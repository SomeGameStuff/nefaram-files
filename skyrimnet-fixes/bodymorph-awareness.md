# Bodymorph transformation awareness

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-bodymorph-awareness)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Gives nearby NPCs with line of sight current context for the five Bodymorph forms and their mastery tiers. It distinguishes a brief rehearsal from the ordinary form, recognizes the same player and discourages repeated or invented observations.

## Requirements

Requires SkyrimNet 1.3.1 template/API support and the matching local Bodymorph Alterations build with Dollform.esp and its supported form effects/globals.

## Setup and availability

The local character-bio submodule is 7160_living_alteration.prompt in the SkyrimNet overlay. It checks live form effects, line of sight and proximity, with separate wording for rehearsal and mastery tiers. It grants no mastery and changes no spells. These notes do not include the exact prompt or a standalone installer.

## Test status

Requires the matching local Bodymorph Alterations build and its live effects/globals. This is a prompt integration, not a standalone public mod; live dialogue still needs validation.

## Rollback

With Skyrim closed, remove only this character-bio overlay. Existing memories remain. Test dialogue before a transformation, during the form or rehearsal, and after the effects end.
