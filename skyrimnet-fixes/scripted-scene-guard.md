# Scripted Scene Guard

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-scripted-scene-guard)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Defers generated SexLab-bridge replies while SexLab Survival owns a begging transaction with the player and its current client. Survival’s native success, refusal and reward dialogue keeps control. It does not grant a missed reward or rewrite old memories.

## Requirements

Requires [SkyrimNet SexLab bridge 0.37.10](https://github.com/GoodProvider/SkyrimNet_SexLab/releases/tag/0.37.10). The guarded branch applies when SexLab Survival owns the player/client begging transaction.

## Setup and availability

The reviewed local build supplies a helper and a version-specific bridge-utility override in a separate higher-priority MO2 mod. It adds no ESP. Normal bridge narration remains for unrelated scenes. This page does not distribute the modified dependency script or provide a complete public build package.

## Test status

Built for SexLab bridge 0.37.10. Offline bytecode checks passed; live playtesting is still needed. The rebuilt dependency script stays local.

## Rollback

Disable the separate guard mod with Skyrim closed. Existing memories and previously missed rewards are unchanged.
