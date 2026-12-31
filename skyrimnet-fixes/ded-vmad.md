# DeD Empty VMAD Compatibility

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-ded-vmad)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Adds the missing empty alias count in DeD 0.6.6’s SkyrimNet_BakaIntegration.esp, allowing Mutagen to parse it. The other records remain unchanged. The separate whole-file override must win over DeD; remove or rebuild it when updating DeD.

## Requirements

Requires [Delectatio et Dominium 0.6.6](https://github.com/regalrascal/Delectatio-et-Dominium/releases/tag/v0.6.6), specifically its original SkyrimNet_BakaIntegration.esp. This is a parsing repair for that exact release.

## Setup and availability

Use a reviewed local build as a separate MO2 whole-file override with higher priority than DeD. It supplies the same plugin filename; do not add a renamed duplicate. No patched dependency plugin or standalone rebuild tool is distributed with these notes. If the original parse error blocks a patcher and you do not have that build, omit DeD.

## Test status

The parsing repair passed the original integrity sweep. The modified dependency plugin is a local build, not a download supplied here.

## Rollback

Disable the separate override with Skyrim closed. Remove or rebuild it when changing DeD versions.
