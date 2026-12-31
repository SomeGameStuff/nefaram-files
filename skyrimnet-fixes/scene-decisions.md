# Scene Decisions

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-scene-decisions)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Guides the bridge toward a supported scene action after both adults accept a specific immediate offer, preserving the agreed method and roles. An undress-only request, future plan or refusal should not start a scene. The project also provides a specific action and animation-tag setting.

## Requirements

Targets SkyrimNet 1.3.1 and [SkyrimNet SexLab bridge 0.37.10](https://github.com/GoodProvider/SkyrimNet_SexLab/releases/tag/0.37.10).

## Setup and availability

The local integration contains a dialogue prompt, one supported action definition and a matching scene/animation-tag setting. The prompt distinguishes an immediate mutual agreement from a future plan, refusal or undress-only request. The normal bridge confirmation still applies. These notes do not include the exact overlay or a complete installer.

## Test status

Local prompt/action/scene configuration. Model decisions, bridge confirmation and actual animation selection require live testing; a prompt cannot guarantee the selected action.

## Rollback

With Skyrim closed, remove the two project overlay files and its scene setting. Restart and check ordinary bridge actions. A prompt alone cannot guarantee model action choice or animation availability.
