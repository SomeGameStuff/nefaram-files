# Actually Hard Mode - Combat

Local wildlife playtest, 28 December 2026. Requires SkyPatcher with race and NPC patching enabled. This is separate from published Core 0.1.0.

The reported baseline was a level-1, untrained character easily killing a wolf with Campfire's Stone Hatchet. Inspection on NEF-ORD-Asha-Test found EncWolf at level 2 with 22 health, WolfRace starting health 12 and unarmed damage 5, and the hatchet at damage 7. The profile already selected Legendary. Blade and Blunt's level-based scaling starts Legendary at 0.50 outgoing / 3.00 incoming and increases difficulty later; it does not provide early-game relief.

## First balance pass

| Value | Before | Combat module |
| --- | ---: | ---: |
| WolfRace starting health | 12 | 50 |
| WolfRace unarmed damage | 5 | 12 |
| Wolf NPC movement multiplier | 100 | 135 (+35%) |
| Ordinary level-2 wolf health, expected with existing autocalculation | 22 | 60 |
| Level-6 ice wolf health, expected with existing autocalculation | 137 | 175 |

These are race base values and calculated health expectations, not measured in-game health or final hit damage. The health increase adds 38 to the race baseline; it does not multiply every variant's health or replace its level and health offset. The ordinary wolf has about 2.7 times its former health and 2.4 times its former base bite damage. At Legendary, a plain 12-damage bite would become 36 before attack, armor, perk and other modifiers.

A single wolf should be a dangerous fight for an untrained, lightly equipped level-1 character. Trading hits should fail. A prepared player can still win through blocking, spacing, equipment and practice. Packs should encourage escape or help. Improved equipment and learned skills must shorten fights.

The one exact race target was resolved before installation. The active order contained 94 NPC records naming WolfRace, including templates, summoned wolves and non-encounter helper records. Race changes also affect ice wolves, quest wolves and allied or summoned actors using WolfRace. Dogs and werewolves with different races are excluded. Actors with fixed non-autocalculated health may not gain the expected health. Wolf NPC movement is set to 135% of the normal rate using a separate race-filtered NPC INI. This is an absolute multiplier, not a stacking bonus; a custom wolf with a nonstandard base multiplier will also be set to 135. No attack-speed, aggression, attack-event, animation-asset, stagger, stamina, weapon or global difficulty values are changed. Existing winning race keywords and compatibility edits remain intact.

## Build and deployment

Run `& '.\combat\Build.ps1'` from the Hardmode project to stage both original INIs under BuildOutput/Combat. Add `-Deploy` to install and enable the separate [NoDelete] Actually Hard Mode - Combat mod on NEF-ORD-Asha-Test. The script requires MO2 and Skyrim to be closed, backs up modlist.txt beside the original before changing it, and changes no plugin lists. The main Build.ps1 also stages this module.

Restart Skyrim completely; loading a save alone does not reread SkyPatcher INIs. Use a rollback save and compare newly encountered wolves. Existing actors can retain saved stats; do not use console resurrection or forced resets as evidence of ordinary gameplay.

## Gameplay acceptance

1. Repeat the reported encounter at level 1 with no weapon perks, the Stone Hatchet, no follower, no poison and the same armor and needs. Record normal and power attacks to win and clean bites to defeat.
2. Check blocking and retreat. Winning should require deliberate play; repeated safe bites must not be negligible. Compare a normal wolf, ice wolf and pack pursuing a level-1 player on flat open ground, both running and sprinting. They should close distance during straight pursuit. Then test obstacles, water, cell transitions and cover; pathfinding and attack pauses still affect escape. This movement multiplier does not guarantee every pursuit succeeds or change attack speed.
3. Compare an iron or steel weapon and a practiced, perked combatant around levels 5 and 10. Check a bow and an available spell as well. Stronger gear and training should pay off.
4. Test two or three wolves, an ice wolf, a quest wolf, a summoned wolf and a dog. Check that existing defeat handling still completes and returns controls.
5. Compare bandits, bears and sabre cats before widening the patch. Their baseline records are not established by the wolf report. Tune outgoing threat and durability separately, and avoid inflating every enemy's health.

Static build validation checks both exact INI lines and staged hashes. Once deployed, check winning INIs, the exact race target, enabled race/NPC patching and computed post-SkyPatcher fields. Gameplay acceptance is pending. No claim is made that balance has been proven from record values.

To roll back, close the game and MO2, disable the Combat mod, then restart and return to the rollback save. Do not leave an INI backup inside SkyPatcher's scanned tree: even .ini.bak files can be read.
