# End key, OmniSight capture budget and logging

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-omnisight)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Text input is now End, replacing F1 to avoid the profiler shortcut conflict. OmniSight uses one concurrent capture, a 120-second cooldown, longer location refresh intervals and a 12-per-hour cap. General and actor image limits are 768 and 1024. Logging is set to info.

## Requirements

Targets the existing user settings for SkyrimNet 1.3.1. These configuration changes can be merged manually; they are not a native-code patch.

## Setup and availability

With Skyrim closed, back up the winning user configuration files under SKSE/Plugins/SkyrimNet/config. Merge only the fields in the table below into the matching existing sections. Use a separate settings add-on or generated output layer. Preserve your provider settings and all unrelated values. Recheck names when upgrading SkyrimNet.

## Test status

The linked notes provide the exact fields and manual setup. Saved settings and MO2 winners were verified; in-game key behavior, capture limits and hitch improvement still need testing. This does not make framebuffer readback asynchronous.

## Rollback

With Skyrim closed, restore your matching user-configuration backups, keeping any later edits you want. Smaller output images do not make framebuffer readback asynchronous; measure capture frequency and gameplay after restarting.

## Exact configuration fields

Dotted paths describe nested YAML keys. Merge values into existing sections rather than adding dotted top-level keys.

| File | Field | Value |
|---|---|---|
| `Hotkey.yaml` | `textInput` | `35 (End)` |
| `SkyrimNet.yaml` | `logging.logLevel` | `info` |
| `OmniSight.yaml` | `omnisight.worker.check_interval_seconds` | `10` |
| `OmniSight.yaml` | `omnisight.worker.max_concurrent_captures` | `1` |
| `OmniSight.yaml` | `omnisight.worker.cooldown_between_captures_seconds` | `120` |
| `OmniSight.yaml` | `omnisight.capture.subjects.locations.refresh_interval_minutes` | `120` |
| `OmniSight.yaml` | `omnisight.capture.subjects.locations.wilderness_refresh_interval_minutes` | `30` |
| `OmniSight.yaml` | `omnisight.capture.subjects.scene.capture_on_hotkey_enabled` | `false` |
| `OmniSight.yaml` | `omnisight.capture.subjects.items.capture_worn_items_on_actor_capture` | `false` |
| `OmniSight.yaml` | `omnisight.image.max_resolution` | `768` |
| `OmniSight.yaml` | `omnisight.image.actor_max_resolution` | `1024` |
| `OmniSight.yaml` | `omnisight.limits.max_screenshots_per_hour` | `12` |

End uses Windows virtual-key code 35. Test it separately from Right Ctrl+End, the collar-menu shortcut. Voice/text input no longer requests an extra scene capture with these settings; manual capture and actor/location/item vision remain available. Provider credentials and biographies are unrelated to these edits.
