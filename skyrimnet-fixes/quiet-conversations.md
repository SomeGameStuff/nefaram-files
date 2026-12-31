# Quiet Conversations and Sleep Filter

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-quiet-conversations)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

The conversation settings reduce the nearby cast and use strict speaker selection. Sleep Filter excludes marked sleeping NPCs and recognized bed occupants from AI conversations. It needs SPID and the enabled ANQ_SkyrimNetSleep.esp. The same project records the SeverActions Extras and Daegon outfit-patch selections.

## Requirements

Targets SkyrimNet 1.3.1, SeverActions 4.9.2 Legacy and SPID 7.3.3. Conversation settings are listed in step 2 of the guide.

## Setup and availability

Sleep Filter needs its separate enabled ANQ_SkyrimNetSleep.esp, script, SPID rule and prompt/filter files. It marks sleeping NPCs without a Papyrus polling loop. Bed occupants can also be excluded while awake. The custom filter build is not distributed here; the public setup alone does not install it. Optional SeverActions Extras and the Daegon outfit patch come from the official SeverActions installer choices in the guide.

## Test status

Installed in the test profile. The filter can miss custom sleep animations and does not stop already queued or forced dialogue. Test sleep, waking and ordinary conversation on a copied save.

## Rollback

To remove the custom filter, close Skyrim, disable its mod and plugin, and return to a pre-install save. Restore only the conversation-setting values you changed if you want the earlier conversation range.
