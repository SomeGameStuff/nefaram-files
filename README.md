# NEFARAM Local Mods

> **Distribution policy:** This repository defaults to our authored work and edit/build
> recipes. Upstream files and locally rebuilt derivatives remain external dependencies
> unless an exact-file author-permission review clears their intended distribution.
> Some patches previously supplied as ready-to-install overrides now require a local
> build. Read [ownership, dependencies, and rebuild instructions](docs/asset-ownership.md)
> before installing or publishing. File inventories below describe local build output
> where a project has a `LocalPatches` folder.


**[Open the NEFARAM 18 add-on guide](https://somegamestuff.github.io/nefaram-files/)** · Browse by type, compare your MO2 profile and download installer groups. [Get the offline ZIP](https://somegamestuff.github.io/nefaram-files/NEFARAM-18-Addons-Guide.zip)

Source and packaged files for local NEFARAM add-on mods.

For **Actually Hard Mode**, see the [release guide](docs/actually-hard-mode-release-guide.md),
including recommended companion mods (AYOP Companions + joining requirements,
Burdens Of Skyrim, ISL DESTified and Unattuned), the permission review and current
installation boundaries.

Source of record: use this repository at `<repo-root>` for source edits, commits, tags, and GitHub releases. Treat `<mo2-root>` as an installed MO2 runtime/reference tree, not the release source.

| Mod | Folder | Purpose | Source | Build | Install |
| --- | --- | --- | --- | --- | --- |
| RaceMenu Appearance Slots | `RaceMenu Appearance Slots` | Stores two player-authored RaceMenu appearance slots and toggles between them. | `Source/Scripts` plus `RMAppSlots.esp`. | Compile the Papyrus sources against RaceMenu, SkyUI, PapyrusUtil, and PO3 Papyrus Extender sources; current `.pex` files are included. | Copy the folder to MO2 `mods`, enable it, and enable `RMAppSlots.esp`. |
| RaceMenu Appearance Slots - Vampire Lord Bridge | `RaceMenu Appearance Slots - Vampire Lord Bridge` | Applies Appearance Slots slot 2 on Vampire Lord transform and slot 1 on revert. | `Source/Scripts/HNVVampLord.psc`. | Compile the loose-script override against Humanoid Vampire Lords and RaceMenu Appearance Slots sources. | Copy to MO2 `mods` and place after Humanoid Vampire Lords so `Scripts/HNVVampLord.pex` wins. |
| Spatial Storage Rings | `Spatial Storage Rings Work` | Adds storage rings that open one shared container with tiered item limits. | `Spatial Storage Rings/Source/Scripts`, `SSEEdit Scripts`, and `ssr-mutagen-build`. | Run `Spatial Storage Rings/Build-CompilePapyrus.ps1` for Papyrus; rebuild the ESP with the Mutagen project or SSEEdit script if plugin records change. | Copy `Spatial Storage Rings Work/Spatial Storage Rings` to MO2 `mods` and enable `Spatial Storage Rings.esp`. |
| SexLab Humanoid Vampire Lord Female Player Patch | `SexLab Humanoid Vampire Lord Female Player Patch` | Makes the female player in Vampire Lord race classify as a humanoid female in SexLab. | `Scripts/Source/sslActorLibrary.psc`. | Compile the patched `sslActorLibrary.psc` against SexLab Framework sources. | Copy to MO2 `mods` and place after SexLab Framework so `Scripts/sslActorLibrary.pex` wins. |
| SPERG Script Lag Patch | `SPERG-Script-Lag-Patch` | Reduces Papyrus backlog from SPERG weapon-speed updates triggered by unrelated magic effects. | `SPEWeaponSpeedScript.psc` and `SPEWeaponSpeedScript-OnMagicEffectApply.patch`. | Compile `SPEWeaponSpeedScript.psc` against SPERG and vanilla sources. | Copy to MO2 `mods` and place after SPERG so the loose `scripts/SPEWeaponSpeedScript.pex` overrides the BSA copy. |
| Lola Expanded Addons | `lola-expanded-addons` | Merged pluginless Lola integrations for forced tasks, body potion routines, fertility, milk economy, and configuration. | `Source/Scripts`, `SKSE/Plugins/LolaExpandedAddons`, and `tools/generate-hair-pool.mjs`. | Compile the Papyrus overrides against Submissive Lola, Custom Framework Lola Addon, PapyrusUtil, and integration mod sources; rerun the hair-pool generator when changing hair data. | Copy to MO2 `mods`, enable it, and keep the older separate Lola addon mods disabled. |
| Bodymorph Alterations | `dollform` | Adds self-cast Alteration bodymorph transformation powers, progression, SlaveTats overlays, and MCM repair tools. | `Source/Scripts`, `Dollform.esp`, SlaveTats metadata/textures, and notes. | Compile Papyrus sources against SkyUI, RaceMenu/NiOverride, PapyrusUtil, PO3 Papyrus Extender, SlaveTats, and vanilla sources; edit plugin records in xEdit/CK if forms change. | Copy to MO2 as `Bodymorph Alterations`, enable `Dollform.esp`, and run `bat BodymorphStartMCM` once on existing saves if the MCM is missing. |
| NEFARAM - Defeat Recovery | `NEFARAM - Defeat Recovery` | Keeps the player down while companions fight and gives the default Acheron blackout an injured wake-up. | Native patch and Papyrus fragment. | Acheron 1.12.1, MSVC 2022, xmake 3.1.1 and the Papyrus compiler. | Install the [MO2 ZIP](https://github.com/SomeGameStuff/nefaram-files/releases/tag/defeat-recovery-v1.0.0) below Acheron and older recovery guards. |
| MCM Recorder Hard Mode | `MCM Recorder Hard Mode` | Documents what the bundled `HARD MODE (FEMALE ONLY)` MCM Recorder preset changes. | Local recorder JSONs under `mods/SKSE Output/McmRecorder/HARD MODE (FEMALE ONLY)`. | No build; documentation only. | Play the preset with MCM Recorder after the normal NEFARAM MCM recorder if you want the harder configuration. |
| Armor Economy Patcher | `NEFARAM Armor Economy Patcher` | Audits and conservatively fixes extreme gold-value/crafting-cost mismatches in added armor and clothing. | Local C# Synthesis/Mutagen project with separate audit/build JSON settings. | Build the solution with .NET 8; run its `--self-test` mode, then use the direct MO2 launcher. | `NEFARAM Armor Economy Audit` reports only; `NEFARAM Armor Economy Build` regenerates the standalone `[NoDelete] NEFARAM Armor Economy Patch` mod while excluding VIGILANT. |
| MO2 Mod Group Installer | `tools/ModGroupInstaller` | Windows tool for installing shared mod groups into a portable MO2 instance from a simple manifest. | C#/.NET WinForms app plus example manifests in `examples`. | Run `dotnet build tools/ModGroupInstaller/ModGroupInstaller.csproj -c Release`. | Run the built exe, choose the MO2 root and manifest, or use CLI `--mo2` and `--manifest`. |
| MO2 Mod List Compare | `tools/ModListCompare` | Compares another MO2 `modlist.txt` against the local NEFARAM install and drafts installer manifests for missing mods. | Python script plus generated comparison output in `out`. | Run `python tools/ModListCompare/compare_modlists.py --source-modlist <local-download>\modlist.txt --mo2-root <mo2-root>`. | Review `out/missing.md`, then feed selected `out/manifests/*.mods.txt` files to the Mod Group Installer. |

Each listed folder has a README with purpose, source, build, and install notes.

## Mod research

[NEFARAM Discord mod recommendations August to November 2026](docs/nefaram-discord-mods-2026-11.md) lists mods, patches, presets, tools, and guides shared in the mod suggestions and modding channels, with community feedback and source links.

## Outfit distribution and acquisition

[Download the current outfit configurations](https://github.com/SomeGameStuff/nefaram-files/releases/tag/outfit-configs-v2026.12.08): NPC outfit rules and Workshop packs, plus the optional balance/crafting/merchant addon. Original outfit mods and frameworks are separate requirements.

- [NPC distribution configs and requirements](NEFARAM-Outfit-Distribution)
- [Balance, crafting and merchant access](NEFARAM-Outfit-Balance-Acquisition)
