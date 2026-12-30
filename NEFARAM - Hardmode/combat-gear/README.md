# Actually Hard Mode - Combat Gear

Acheron combat stripping preset, 29 December 2026. Unblocked enemy hits have a 3% chance to unequip an eligible armor/clothing item. Items stay in inventory: dropping is disabled and destruction is 0%. Acheron owns eligible-slot and no-strip handling. This is independent of the optional wolf balance module.

The local build reads the selected profile's existing Acheron Settings.yaml and changes only `fStripChance: 3`, `fStripDestroy: 0` and `bStripDrop: false`. All other settings, including stripping slots and exposed-defeat chance, are preserved. The inspected Asha input has exposed-defeat chance 0. This is an armor/clothing feature, not weapon disarming.

Run `& '.\combat-gear\Build.ps1'` from the Hardmode project to stage under `BuildOutput/Combat Gear`. Use `-Profile NEFARAM` for its SKSE Output template or `-SettingsPath` for a verified current winning config. Full generated personal configs stay local and are not public package inputs. Rebuild against the current winner if other Acheron settings have changed.

Add `-Deploy` to install the separate `[NoDelete] Actually Hard Mode - Combat Gear` mod on NEF-ORD-Asha-Test. MO2 and Skyrim must be closed. Existing add-on config and profile changes are backed up; base mods and plugin lists are untouched. Restart Skyrim completely, then confirm Acheron MCM shows strip chance 3%, destroy chance 0%, and Drop stripped items off. MCM changes or a later winning config can supersede these defaults.

Validation: build checks the three unique setting keys, preservation of unrelated settings and installed hashes. Gameplay acceptance: compare blocked/unblocked hits with eligible armor; when stripping occurs the item must remain in inventory, be re-equippable, and produce no ground item or destruction. Check quest/protected items with Acheron's own exclusions. Gameplay acceptance remains pending. Disable this add-on with MO2 and Skyrim closed and restart to restore the lower-priority config.
