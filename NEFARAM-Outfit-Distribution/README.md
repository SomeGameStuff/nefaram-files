# NEFARAM Outfit Distribution

Reusable Outfit Distributor SKSE configuration, published 2026-12-08. **132 Workshop packs, 1,761 outfit variants, 319 automatic variants and 45 faction/level rules.** The catalogue includes color/accessory combinations; these are not counts of distinct outfit mods.

[Download the MO2 ZIPs](https://github.com/SomeGameStuff/nefaram-files/releases/tag/outfit-configs-v2026.12.08) · [Browse the rules](runtime/SKSE/Plugins/OutfitDist/NEFARAM/NEFARAM_Curated.json) · [Browse outfit packs](runtime/SKSE/Plugins/OutfitDist/WorkshopOutfits/NEFARAM) · [Dependency manifest](requirements.json)

## Requirements and installation

1. Install [Outfit Distributor SKSE](https://www.nexusmods.com/skyrimspecialedition/mods/181328) and its requirements separately. Tested with its 4.1.6 Nexus package on Skyrim 1.6.1170. The author's unchanged DLL identifies itself as 4.1.2.
2. Install the original outfit mods, compatible body setup and BodySlide output. This package contains JSON configuration only, with no outfit assets or framework DLL. Exact plugin filenames and form IDs matter; see [requirements.json](requirements.json) for each pack's plugins and the rule/exclusion form dependencies.
3. Install **NEFARAM-Outfit-Distribution-2026.12.08.zip** as a new MO2 mod, then enable it. If installing from this repository instead, select the contents of **runtime/** as the Data directory; SKSE must be at the mod root.
4. Restart Skyrim. Open the framework's native Workshop (default F8) to inspect the catalogue.

This is a snapshot of a NEFARAM setup that includes 60 acquired Sleepo request entries plus the existing installed outfit collection. A different modlist needs adaptation. For a subset, keep the packs for outfits you own and edit the rule's workshopOutfits arrays to remove IDs from deleted packs; remove rules with no remaining choices. Review non-vanilla faction/race exclusions for your own load order. No automatic missing-dependency fallback is assumed.

## Distribution policy

Automatic rules target female, non-unique adult NPCs in matching factions and level bands. Combat pools cover bandits, warlocks, vampires, Forsworn, civil-war factions, Thalmor and other suitable groups. Tier thresholds are levels 10, 20, 30 and 40; lower-tier sets remain possible. Civilian rules match equivalent original vanilla clothing outfits and retain a 60% vanilla chance. Level-filtered rules omit vanillaChance because the tested parser ignores it there.

Named/unique NPCs, children, followers, marriage partners and selected slave/scene factions are excluded. Persistent outfit selection and respect for later runtime changes are configured. Existing device/framework items are protected through keepItemsFrom. Specialist costumes, seasonal sets and lingerie remain manual Workshop choices. Incomplete or pairing-review combinations are excluded from automatic pools.

The separate [Balance and Acquisition addon](../NEFARAM-Outfit-Balance-Acquisition) provides pattern-book crafting, specialist merchant access and numeric balance. These JSON files alone change NPC outfits; they add no crafting recipes or merchant stock.

## Verification and removal

All pack IDs and rule references were checked, record/mesh/slot checks passed, and a native startup test parsed all 1,761 outfits and 45 rules without warnings. No save was loaded. NPC appearance, clipping, physics and encounter coverage still require a loaded-world test; this is marked as a prerelease. [Validation summary](VALIDATION.json).

Existing assignments may persist in the SKSE co-save. Use the framework's documented restore/reset controls and retain save backups when removing it; disabling JSON files alone does not establish that prior assignments were reverted.

## Reuse

Use or adapt these configurations for your own setup; please link back to this folder so others can find updates and requirements. Original outfit assets and framework software remain separate downloads under their authors' terms.
