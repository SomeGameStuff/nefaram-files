# Public 0.3.0 permission review — 30 December 2026

The new Papyrus integrations are original scripts calling installed APIs. Unbound,
SGE and SL Survival implementations and Dear Diary/SkyUI movies are not shipped.
The native DLL incorporates CommonLibSSE-NG v4.39.3 and permissively licensed
native dependencies. Exact grants, dates, URLs, retained notice paths, required
conditions and DLL hashes are recorded under permissions/permitted_files in
ownership-policy.json. It is not labeled solely original code. The complete
notices are installed under Docs/ActuallyHardMode/Licenses. This is the supported
attribution-based exception; credit is accompanied by the actual permissive grant.

CommonLibSSE-NG v4.39.3 is pinned to its MIT-licensed tag. Later versions are not
approved by this review. The library was built locally with the supported MSVC
toolset; the verified prebuilt package was not linked. See native-ui/README.md.
Original native integration source is MIT-licensed separately from the repository.

The historical reviews below describe prior copied/derived implementations and
remain relevant to files still omitted. They do not imply that independently
authored API integrations require redistribution of dependency implementations.
ORD conversion remains incomplete for this installer, not inherently prohibited
by copyright. OStim routing is outside the current SexLab adapter's support.

## Historical review

# Public 0.2.0 review — 30 December 2026

The public runtime contains original AHM quest/alias/fragment scripts, original
Mutagen-generated records and original configuration/setup code. No new
third-party runtime redistribution exception was approved. The compiled
SkyrimCharacterSheetUI_Script replacement was separately reviewed: the short
independent implementation unregisters two menu hooks and ignores queued
callbacks. It contains API identifiers and our no-op behavior, without the
upstream procedural implementation. Its PSC and compiled output have exact
owned_files entries in ownership-policy.json. Matching filenames alone were
not used as ownership evidence.

The older review below still applies to omitted dependency-derived menus,
start/scene-XP/withdrawal files, ORD configurations and profile-specific output.
The public setup tool reads each player's installed settings and writes local
overrides in its own mod; their full config files are not uploaded. Local
recipes do not override an author's conditions for a user's intended workflow.
See Public/README-INSTALL.txt for exact public scope and remaining local work.

## Historical dependency review — 29 December 2026

> **0.2.0 public installer:** use [README-INSTALL](Public/README-INSTALL.txt)
> for the current public ZIP, setup and upgrade scope. The older local-build
> and profile-audit details below are historical development evidence, not a
> list of everything bundled. [Public Decency v2](public-decency/README.md)
> supersedes the old four-setting native guard defaults. The ZIP omits
> dependency-derived menu/start/scene-XP/withdrawal/ORD/Dragonsreach outputs.

# Permissions and local-only patches

Reviewed **29 December 2026** against the authors' pages and the installed build
inputs. The player reports that all currently installed Hard Mode features passed
their gameplay tests. This is permission review, not a new gameplay implementation.

The public package may contain our original add-on code and specifically reviewed
third-party files whose permissions cover the release. Credit alone is not a
permission grant. Where a grant is missing, restricted or unreadable, require the
original dependency and give local setup instructions instead of bundling it.
No third-party file was approved for a GitHub upload by this review.

## Script and menu review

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

## Local setup when files cannot be bundled

Install the dependencies from the linked author pages in the versions listed in
[BUILDING.md](BUILDING.md). Keep the installed originals unchanged. Build only for
your own setup, subject to the author's applicable terms; these instructions do
not grant modification or redistribution rights. Where an author requires prior
permission for your intended method, obtain it first or omit that feature.

The existing [build guide](BUILDING.md#build-without-changing-the-running-setup)
describes the version-checked local recipes. These are the affected outputs:

| Feature | Local output / setup | Consequence if omitted |
| --- | --- | --- |
| Zero-gold/spell and jail departure | `start/Build.ps1` builds `BuildOutput/Starting Conditions` against NEFARAM Start Patch. | Do not claim the enforced starting rules; choose your start manually. |
| Positive repeatable scene XP block | ORD section of `Build.ps1`, `BuildOutput/Experience/Scripts/SexExpCommon.pex`. | Experience's discovery/quest/kill settings alone do not block these direct awards. |
| Quiet SL Survival withdrawal text | Main build produces `BuildOutput/Condition Cues/Scripts/_sls_cumaddict.pex`. | Cue sounds still work, but withdrawal text may expose conditions. |
| ORD practice and normal level-up menu | ORD section of main build produces `BuildOutput/Practice`. | Do not install only the practice INI and assume the static allocator is retired. Stock NEFARAM omits this module. |
| Hidden Active Effects / menu clocks | Main build's `ui/Build-ActiveEffects.cjs` and `ui/Build-Clocks.cjs` recipes, documented under [UI](ui/README.md) and [clocks](ui/CLOCKS.md). | Hard Mode cannot promise those menu surfaces are hidden. |
| Character-sheet injection | Original compatibility replacement in `ui/Source/SkyrimCharacterSheetUI_Script.psc` plus local interface config. | Disabling the shortcut alone does not prove inventory/magic injection is gone. |

Existing working local overrides can remain in use. No gameplay changes or
permission-dependent rebuilds are needed just to read these instructions.

## Combine an already-built local installation

After your local build and any required permissions, run from the repository root:

```powershell
python 'NEFARAM - Hardmode/release/Make-LocalBundle.py' --profile ord
# For the stock NEFARAM template, use --profile stock instead.
```

This makes **one local-only MO2 ZIP** from an explicit list of project build
outputs. It keeps every existing plugin name and FormID, excludes source,
quarantined menu experiments, disassemblies and tools, and never changes installed
mods, profile lists or saves. It does not compile or download anything. Optional
wolf combat settings require `--combat`; they are not assumed tested or installed.
The default Dragonsreach choice is Strict; use `--dragonsreach four-only` for the
alternative, or `--dragonsreach none` to omit it. Never install both variants.

Install into a copied MO2 profile after closing Skyrim/MO2. Back up `modlist.txt`
and `plugins.txt` beside their originals before editing them. Disable the old
individual Hard Mode mod entries and the temporary Hard Mode Menu Test entry
**in that copied profile**, then enable the combined mod and its listed ESPs.
Keep external dependencies enabled. Give the bundle priority over their original
configs/scripts. Preserve custom `WeaponSupport.json` exceptions separately.
Do not continue an old save with any previously used AHM plugin missing. Follow
[rollback instructions](BUILDING.md#rollback-and-sharing) and use a copied save.

The archive contains local dependency-derived files and must **not** be uploaded.
A public runtime release needs a separate exact-file permission/provenance review
and a smoke test of the packaged install. This local archive is not evidence that
the third-party files have been cleared for redistribution.

## Adding a permitted file later

Record the author, official URL, date, grant evidence, scope, credits, conditions
and every upstream contributor. Scope must cover modification, redistribution,
off-site GitHub upload and the actual AI-assisted workflow where applicable.
Retain required notices/source. Add only the reviewed file's exact path/hash to
`permitted_files` in `ownership-policy.json`, referencing reviewed `permissions`
records. Record it as third-party work, never as our original work. No grant is
inferred from attribution, a download link or another patch using the same asset.
