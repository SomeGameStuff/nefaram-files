# Device Bargains

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-device-bargains)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Adds confirmed gold, favor, free or intimacy bargains for device removal, including an exact named item or a selected batch. An intimacy offer covers at most four eligible devices. Protected items stay excluded, and the script verifies the agreed removals before payment or an optional scene request.

## Requirements

Requires SkyrimNet and the DD/UDNG bridge with NPC unequip permission enabled for the player. The reviewed local build targets bridge content 0.12.0.

## Setup and availability

Install the locally built scripts and prompt as a separate higher-priority add-on. If also using Collar Agreements, its compatible player-alias script must win. Verify the named helper, devices and terms in the confirmation. Protected devices remain excluded; no automatic follow-up bargain is queued. This page does not supply the reconstructed dependency alias or a complete public installer.

## Test status

Requires the DD/UDNG bridge and its player-unequip permission. Keep it enabled beneath Collar Agreements. The new handoff delay is an attempted UI-race mitigation and still needs live confirmation and cancellation tests.

## Rollback

Finish or cancel any pending attempt before changing the mod. With Skyrim closed, restore the matching original stack; use a pre-test save for a clean rollback.
