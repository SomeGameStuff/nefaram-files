# Agreements

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-agreements)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Records confirmed terms, checks supported objectives and tracks settlement separately from an NPC’s generated promises. The current prototype includes advances and service balances, verified duties, free-lesson refunds, carriage fares, passage and encounter/grievance records. Right Ctrl + Home opens its journal.

## Requirements

The prototype targets SkyrimNet 1.3.1, SKSE, PapyrusUtil, SkyMessage, SeverActions 4.9.2 economy and the matching local Collar Agreements stack. Specialized travel and encounter hooks additionally depend on the exact supported upstream mods.

## Setup and availability

A complete local build adds an ESL-flagged startup plugin, scripts and its prompt layer. Right Ctrl+Home opens the journal. Objectives and payment must be confirmed and verified; conversation alone does not authorize a transfer. This prototype is not a portable public mod package, and these notes do not contain its scripts or dependency overrides.

## Test status

Local prototype with a new ESL-flagged plugin. Recent payment and travel paths have simulated tests and still need live validation. Confirm actual terms and transfers; generated dialogue alone does not prove completion.

## Rollback

Keep a pre-install save. To remove it, close Skyrim, disable the Agreements mod and its plugin, and use that earlier save. Restore Agreements and Collar Agreements together when reverting matched builds.
