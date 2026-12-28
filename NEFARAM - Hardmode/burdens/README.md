# Burdens Of Skyrim defaults

Optional local compatibility patch for Burdens Of Skyrim 1.5 on Actually Hard Mode's NEF-ORD-Asha-Test profile. It sets `_JSW_BoS_EnableHotkey` (`005389:BurdensOfSkyrim.esp`) to zero, avoiding the default U-key collision with NEFARAM's HUD control and the extra strength-status shortcut. Original Burdens files are unchanged. All strength limits, growth, degradation and body-weight options retain the author's defaults.

Regenerate with houseCARL `housecarl_apply`, passing `ops` as the absolute path to `defaults.json` prefixed with `@`, and `patch` as `AHM_BurdensDefaults.esp`. Then call `housecarl_esl_flag` with `source="AHM_BurdensDefaults.esp"`. Enable its separate MO2 mod and load this light patch after `BurdensOfSkyrim.esp`. The only override must be global `005389:BurdensOfSkyrim.esp`, `Data = 0`.

The public recommendation can achieve the same setting through MCM: turn **Enable Weight Check Hotkey** off. Existing saves can retain a previously saved value; check the MCM after loading. This patch does not hide the numeric MCM strength values or the mod's equipment-rejection notifications. It is separate from the published Core 0.1.0 archive.

The author strongly recommends a fresh save because initial strength restrictions can unequip existing gear. Gameplay with NEFARAM's custom equipment, scripted outfits and Devious Devices still needs testing.
