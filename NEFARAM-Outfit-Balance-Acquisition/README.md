# NEFARAM Outfit Balance and Acquisition

Companion to [NEFARAM Outfit Distribution](../NEFARAM-Outfit-Distribution), published 2026-12-08. **4,544 armor records balanced; 4,115 ordinary pieces available through 127 reusable pattern books; 19 enchanted pieces stocked directly at specialist merchants.** Colors and accessories count as separate pieces.

[Download the MO2 ZIPs](https://github.com/SomeGameStuff/nefaram-files/releases/tag/outfit-configs-v2026.12.08) · [Where to find everything](WHERE-TO-FIND.md) · [Exact dependencies](requirements.json) · [Browse the payload](runtime)

## Requirements and installation

1. Install [SkyPatcher](https://www.nexusmods.com/skyrimspecialedition/mods/106659) and its requirements separately. The INIs use the documented 8.0.1 grammar. Armor, container and constructibleObject patching must be enabled.
2. Install every original master named for the three ESL-flagged plugins in [requirements.json](requirements.json), including TAWOBA and its merchant plugin where listed. These are **hard dependencies**: do not enable a plugin with missing masters. The full addon is intended for the matching NEFARAM outfit collection; smaller modlists need a tailored patch, not just removal of individual INI lines.
3. Install **NEFARAM-Outfit-Balance-Acquisition-2026.12.08.zip** as a new MO2 mod and enable it after competing loose configuration. From the repository, select the contents of **runtime/** as the Data directory.
4. Enable NEFARAM_OutfitAccess_01.esp, NEFARAM_OutfitAccess_02.esp and NEFARAM_OutfitAccess_03.esp after their masters and after any competing override of the repaired TAWOBA merchant list. All three are ESL-flagged and consume light slots.
5. Restart Skyrim. Existing merchant inventories may need their normal restock/reset.

No original outfit meshes, textures, framework DLLs, saves or BodySlide output are included.

## Acquisition and balance

Buy Patterns: books from Radiant Raiment (Solitude), Warmaiden's (Whiterun), Grelka (Riften), Tolfdir (College of Winterhold) or Ri'saad's Khajiit caravan. Carry a book to unlock its recipes; store it to hide them. Each book unlocks at most 80 recipes. Clothing uses a tanning rack; armor uses a forge. Materials, coin for specialist supplies and base Smithing gates are required. Books are reusable. Original tempering remains intact; 3,372 old ungated forge/tanning recipes are suppressed.

Armor rating, weight and base prices are budgeted against the installed vanilla material tiers and equipment slots. Decorative accessory slots provide zero armor, and clothing provides zero armor. Enchantment effects are preserved; enchanted pieces cost 1,500–4,000 base gold and do not enter automatic NPC pools. Scripted/quest pieces retain their author's acquisition; unnamed, invisible and nonplayable utility records are not exposed as generic stock.

Higher-priority comment-only INIs retire the old exhaustive **NEFARAM World Wardrobe** SPID, CID and SkyPatcher injections. If using that older setup, keep its catalogue plugins loaded for saved-form references. The suppressing files do not require World Wardrobe to be installed on a fresh matching setup. Previously acquired items in a save are not removed.

## TAWOBA list repair

The original merchant list 000812:TAWOBA Sold by Merchants.esp held 492 entries. A serialized override routes through nine original level bands and equal-sized nested lists, preserving the eligible item multiset and uniform probabilities. The largest replacement list has 79 entries. The 255-entry concern is a limit inside one leveled list, not a blanket total-outfit or crafting-menu cap.

## Verification and reuse

Serialized recipe/book links, all 8,230 book/Smithing conditions, material costs, all intended merchant entries, modeled SkyPatcher values, every repaired list probability band and deployed file hashes passed validation. Native startup also passed. No save was loaded; merchant interaction, crafting and appearance have not been playtested in a loaded world. This is a prerelease. [Validation summary](VALIDATION.json).

Use or adapt these patches/configurations for your own setup and link back for requirements and updates. They require the original mods; their assets are not redistributed.
