# Collar Agreements

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-collar-agreements)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Records a confirmed service collar and supports voluntary orders, release and the Faralda tuition advance. Right Ctrl + End confirms a negotiated deal or opens the service menu. The current advance is 3000 gold, with 250 per full service day and 50 for a verified NPC-issued order; explicit refusal adds 50.

## Requirements

Requires the matching Agreements build, Device Bargains, SkyrimNet DD/UDNG, SkyMessage, PapyrusUtil, SKSE, Devious Devices NG and ZaZ.

## Setup and availability

Keep Device Bargains and the original bridge enabled. The local Collar Agreements player-alias override must win over both. Right Ctrl+End confirms a negotiated deal or opens the active-service menu. NPC equipment permissions in the DD/UD bridge MCM still apply. This is a local prototype; neither the dependency override nor a complete public build package is distributed with these notes.

## Test status

Requires Device Bargains, the DD/UDNG bridge and the matching Agreements build for the advance ledger. Its player-alias override must win over Device Bargains and the original bridge. It does not start Submissive Lola or automatically rewrite an old deal.

## Rollback

Restore matched Agreements and Collar Agreements builds with Skyrim closed and use a pre-test save. Use the project's in-game release or end-service options to resolve service before making equipment changes.
