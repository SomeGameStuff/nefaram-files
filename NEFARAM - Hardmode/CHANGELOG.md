# Changes

## 0.3.0 — API integrations and one-ZIP install

* Removed all consumer .cmd/.ps1 launchers and separate setup commands.
* Original integration quest applies Acheron and Experience settings through
  their own APIs, preserving unrelated settings and avoiding config Save calls.
* Combat armor stripping and stronger/faster wolves are selected by default.
* Original Skyrim Unbound module uses before/after teleportation hooks and
  departure events for new-game zero-gold/zero-spell roadside/jail rules.
* Original SexLab event adapter blocks positive SGE awards and delegates eligible
  losses to the installed original callback. OStim remains unsupported.
* Original Notification Filter preset hides automatic withdrawal/addiction
  reminders while preserving the separate explicit-status prefix.
* Original reference-based Dragonsreach removal avoids copied cell/placement
  records. Includes four-only option through JSON.
* Original native menu integration uses existing Scaleform objects rather than
  distributing modified SkyUI/Dear Diary movies. Restricted to runtime 1.6.1170.
* CommonLibSSE-NG v4.39.3 and native dependency notices retained under permissive
  licenses; exact DLL permission/provenance record accompanies the release.
* ORD conversion was investigated but stays outside this installer because its
  zeroed practice rates and allocator require coordinated validation. Existing
  private practice patches are preserved.

New API integrations and native UI behavior require loaded-world testing.


## 0.2.0 — 30 December 2026

* One public MO2 ZIP with an eight-choice FOMOD installer and explicit dependencies.
* Current original scripts rebuilt with zero compiler warnings/errors; stable
  startup quests, aliases, plugin names/FormIDs and SEQ files.
* Independent display toggles and current torso/belt weapon support, including
  save initialization and optional IED integration. No weapon deletion/dropping.
* Current condition cues and original passive-needs filter rules.
* Public decency v2: detected settlement-street guard warning, 15-second grace,
  confirmed warning/fine subtitles, 100-gold nonviolent bounty and cooldown.
  Interior/outskirts/scene exclusions and Fuz Ro D-oh availability check.
  The old native guard-nudity scan is disabled to avoid two fine systems.
* Setup command preserves local winning settings while applying HUD defaults,
  DF discount cap, adventuring XP and optional Acheron unequip-only stripping.
* Optional WolfRace health/bite and NPC movement tuning, off by default.
* Source/recipes include newer zero-gold/zero-spell departure, Active Effects and
  clock edits, ORD integration and local notification fixes, with distribution
  boundaries and upgrade instructions. Dependency-derived runtime files remain
  excluded; these local-only features are not installed by the public ZIP.
* Original character-sheet compatibility no-op reviewed independently from the
  upstream script; no upstream implementation is copied into this replacement.
* Normalized PEX build identity, exact ownership hashes, final ZIP checks,
  all 256 module selections and synthetic-profile setup integration tests.

The consolidated installer and newer guard-dialogue behavior have not received
a fresh loaded-world test. Earlier installed-feature testing does not cover
every source change, optional module or design proposal.

## 0.1.0

Historical playtest. Former downloads were withdrawn during the ownership audit.
Its tag is retained; use 0.2.0 for the current public installer.
