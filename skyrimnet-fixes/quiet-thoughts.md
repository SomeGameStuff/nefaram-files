# Quiet Thoughts

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-quiet-thoughts)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Shares one 300-second cooldown across device thoughts and the two frequent Messageless Immersion events, with the two standalone triggers disabled to prevent double handling. This is additional to the three Messageless Immersion INI settings above.

## Requirements

Targets SkyrimNet 1.3.1 with the DD/UDNG bridge and [Messageless Immersion 0.7.5](https://github.com/johnsonjoe1/SkyrimNetMessagelessImmersion/releases/tag/valpha0.7.5).

## Setup and availability

The local overlay handles SkyrimNetDDUDNG_Event and the two frequent SNMI events with one player-thought trigger and cooldownSeconds: 300. The two standalone SNMI triggers must be disabled in the same overlay to prevent duplicate handling. This is additional to the Messageless Immersion INI edits in the guide. The complete reviewed overlay is not distributed with these notes.

## Test status

Log replay estimates fewer thought responses; it is not a live rate guarantee. A routine event can suppress an important one during the cooldown, and there is no queue.

## Rollback

Remove the three matching trigger overrides with Skyrim closed to restore the upstream triggers. Preserve later edits before replacing files.
