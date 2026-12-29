# Actually Hard Mode — release guide

Actually Hard Mode is a modular NEFARAM add-on for Skyrim 1.6.1170. The maintainer
reported on **29 December 2026** that all currently installed Hard Mode features
passed gameplay testing. This does not include planned features, absent optional
modules or a newly assembled package that has not had its own install test.

The [historical v0.1.0 release](https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.1.0)
has no attached release assets as of this review. A consolidated install is in
preparation. This guide and the policy update do not publish a new runtime or
source/build kit. Do not install the old tag's automatic source archive as an MO2
mod or assume it contains the current tested follow-up work.

## Recommended companion mods

These are optional additions recommended for an Actually Hard Mode playthrough.
Install them separately from their authors; their files are not bundled here.

| Mod | Why it fits |
| --- | --- |
| [At Your Own Pace — Companions](https://www.nexusmods.com/skyrimspecialedition/mods/52704) + [TS — Companions joining requirements](https://www.nexusmods.com/skyrimspecialedition/mods/139318) | Make joining and progressing through the Companions something to earn. Select AYOP's **Companions** module and load the joining-requirements plugin after it. The latter normally requires 40 in a qualifying combat/armor skill or Smithing. |
| [Burdens Of Skyrim](https://www.nexusmods.com/skyrimspecialedition/mods/15297) | Build strength through using equipment before handling heavier weapons and armor. Turn **Enable Weight Check Hotkey** off in its MCM to avoid the U-key conflict with NEFARAM's HUD control. |
| [Immersive Spell Learning — DESTified (ISL)](https://www.nexusmods.com/skyrimspecialedition/mods/45514) | Study spell tomes over time instead of instantly learning a spell by consuming the book. Your magical skill and study conditions affect learning; SunHelm integration adds fatigue from studying. This is the **DESTified** version used in our setup. |
| [Unattuned — Immersive Spell Failure](https://www.nexusmods.com/skyrimspecialedition/mods/82319) | Make successfully casting a spell depend on the spell's difficulty and your skill, with school-specific failure consequences. It complements ISL: learning a spell takes study, and casting it reliably takes competence. |

Follow each author's requirements and installation notes. Unattuned uses
powerofthree's Papyrus Extender, SkyUI and SKSE, with KID for broad spell support
and SPID for NPC support. The additions are recommendations, not a claim that every
configuration or spell overhaul has been tested. The older module inventory's
enabled/disabled states are a dated audit snapshot, not installation instructions.

## Permissions and local setup

| Dependency / credit | What the author page says | Hard Mode decision |
| --- | --- | --- |
| [Skyrim Unbound Reborn](https://www.nexusmods.com/skyrimspecialedition/mods/27962), chinagreenelvis / lilebonymace | Credited modifications and uploads allowed; AI-assisted modification and forks require asking first. | Exclude rebuilt `SkyrimUnboundQuestScript.pex`. Our actual input is also the **NEFARAM Start Patch**, whose additional edits need their own permission evidence. Keep starting-rules instructions below. |
| [Sex Grants Experience](https://www.nexusmods.com/skyrimspecialedition/mods/132720), zeelok | The permissions page was hidden by the research browser's adult-content setting. The mod description was available through houseCARL, but that does not establish redistribution permission. | **Unverified**, not a refusal by the author. Exclude rebuilt `SexExpCommon.pex`; document local setup. |
| [SexLab Survival Patch](https://github.com/crajjjj/SLSurvival), crajjjj; original SexLab Survival by Monoman1; merged RustyOldSword repack work | Official repository identifies this contributor chain and requires the original mod. No explicit redistribution grant was established from its displayed README/root. | **Unverified**. Exclude modified `_sls_cumaddict.pex`; an accessible public repository alone is not permission. |
| [Static SunHelm](https://www.nexusmods.com/skyrimspecialedition/mods/110009), Discrepancy | General modification/asset use allowed; uploads to other sites prohibited; AI-assisted modification and forks require asking first. | Do not bundle its files. The Hard Mode `StaticSkillLevelingQuestScript.psc` is a separately authored compatibility replacement, not copied by the build from the upstream PSC. Review that source's provenance separately before any public binary release; sharing a filename is not proof of copied code. |
| [Static Skill Leveling Rewritten](https://www.nexusmods.com/skyrimspecialedition/mods/89940), RookMeister / noyou | General modification and credited off-site upload allowed; AI-assisted modification and forks require asking first. | Do not ship copied configs/menu files under this general grant. Keep ORD Practice setup local. |
| [Skyrim Character Sheet — Show in UI](https://www.nexusmods.com/skyrimspecialedition/mods/159065), shazdeh2 | General modification and credited uploads allowed; AI-assisted modification and forks require asking first. | The short Hard Mode `SkyrimCharacterSheetUI_Script.psc` is a separate no-op compatibility replacement. Review its own provenance rather than assuming every same-named script is upstream-derived. Copied dependency files remain excluded. |
| [Dear Diary Dark Mode](https://www.nexusmods.com/skyrimspecialedition/mods/60837), uranreactor | Credited modifications, uploads and asset use allowed; third-party assets need their authors' permissions; AI-assisted modification and forks require asking first. | Exclude modified `inventorylists.swf`, `map.swf`, `sleepwaitmenu.swf` and `tweenmenu.swf`. Keep the Active Effects/clock build instructions local. |
| [Dear Diary DM and Paper Difficulty Persistence Fixes](https://www.nexusmods.com/skyrimspecialedition/mods/107216), xcal68; original uranreactor | Custom notes open the author's own changes but require respecting the complete original permission chain. | This does not clear the Dear Diary/SkyUI dependencies. Exclude modified `quest_journal.swf`. |
| [SkyUI](https://www.nexusmods.com/skyrimspecialedition/mods/12604), SkyUI Team | Credited modifications/asset use allowed; off-site upload prohibited; third-party assets need separate permission; AI-assisted modification and forks require asking first. | Exclude the extracted, unchanged `levelupmenu.swf` from GitHub. Users obtain it from their own matching installation. |

The Nexus sections were read in the live browser, including custom author notes.
The Nexus GraphQL metadata service supplied names/authors; it exposes no permission
fields and was not treated as a permission source. The browser did not change
content preferences or contact authors. An unresolved review is not permission.
Full copied configuration templates and the Synthesis-dependent Dragonsreach
output also remain local; this review does not approve them by implication.

## Instructions for files left out of the public download

Keep original mods as dependencies, obtained from their authors. Keep existing
working local overrides intact. No permission-dependent rebuild is required just
to continue playing the already-tested local setup. No upstream file is uploaded
with this documentation update.

| Feature | Instructions / current boundary |
| --- | --- |
| Starting gold, spells and jail departure | Requires the version-matched NEFARAM Start Patch/Unbound integration. A future build kit must rebuild it against the user's original, subject to the author's terms. Without that integration, select a start manually; do not claim enforced zero-gold/spell departure. |
| Blocking repeatable positive scene XP | Requires the local Sex Grants Experience patch. The Experience INI settings alone do not stop direct script awards. Omit the claim if the local patch is absent. |
| Quiet withdrawal text | Cue sounds are an independent add-on. Without the local SL Survival notification patch, automatic withdrawal text may remain visible. |
| ORD practice | Requires both the compatibility bridge and the matching level-up/menu/config setup. An Uncapper INI alone does not retire the upstream static allocator. Stock NEFARAM does not use this ORD module. |
| Active Effects and menu clocks | Require local Dear Diary/SkyUI menu changes; disabling a shortcut does not prove every status view is hidden. Keep those menu files out of GitHub until the upstream chain and actual workflow are cleared. |
| Dragonsreach/config templates | Preserve each user's current winning configuration and matching generated patch. The local cell-context output is profile-dependent and is not approved for redistribution by this review. |

When current reproducible source is ready for publication, its README must list
the exact supported dependency versions and the build/install steps for these
omitted files. A public page requiring prior permission is not cleared by a local
recipe; obtain the relevant permission for the intended workflow or omit the
feature. Credits and instructions do not themselves grant rights.

For a combined local mod, keep every AHM plugin's existing name/FormIDs. Use a
copied profile/save, close MO2 and Skyrim before installation, and back up profile
lists beside their originals before editing. Disable the old individual AHM
entries and temporary Menu Test entry in the copied profile before enabling the
combined mod; keep external dependencies enabled. Preserve custom weapon-support
exceptions. Smoke-test the packaged setup before treating it as the tested release.

The source build output currently differs from the installed playtested setup,
including extra Public Decency files. The local development bundle helper does
not establish that those outputs are gameplay-equivalent. No combined runtime
archive is published with this guide.

See [ownership and permission exceptions](asset-ownership.md) for the exact-file
review process. Permission-restricted, unverified and original compatibility
replacement files are recorded separately; an override filename alone does not
establish that someone else's code has been copied.
