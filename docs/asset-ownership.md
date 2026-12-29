# Ownership, dependencies, and local builds

Publish our authored add-ons by default. Third-party files, including modified
or compiled copies, may be included only after an exact-file permission review
covering the intended distribution and workflow. Record all authors and upstream
dependencies, official permission URLs, review dates, evidence, required credit
and conditions. Keep dependencies external whenever that review is unresolved.
Attribution alone is insufficient. Never describe permitted third-party files as
our original work or place all repository contents under a blanket license.

For a new asset, retain its original source art or a complete generation recipe,
record how it was created, and review the result. If ownership cannot be established,
exclude the file. A familiar filename, our filename prefix, or a missing hash match
against installed mods is not evidence of authorship.

## Documented permission exceptions

The maintainer approved narrow author-permitted exceptions on 29 December 2026.
This does not retroactively approve the old excluded assets or releases. The
[Hard Mode review](actually-hard-mode-release-guide.md#permissions-and-local-setup) records the first review;
no third-party runtime file was approved by it.

Keep reviewed grants in `ownership-policy.json` under `permissions`, separate
from `owned_files`. Each grant needs `author`, `mod`, `source_url` (official HTTPS
page), `checked_on` (ISO date), `evidence`, `credit`, `conditions`, and `scopes`.
For modified files in the current GitHub/AI-assisted workflow, scopes must include
`modification`, `redistribution`, `off-site-upload`, and `ai-assisted-modification`.
Retain the applicable permission statement and required notices/source. Check the
entire upstream chain; one patch author's grant cannot clear someone else's work.

Record an approved file under `permitted_files` using its exact repository path,
`kind: permitted-third-party`, reviewed `sha256`, provenance `evidence`, and a
`permission_ids` list naming every required grant. No entry may also be in
`owned_files`. Renaming or changing content requires another review. Permission
does not allow generated/local-only directory inputs, unsafe paths or embedded
archives through the public packager. Keep public runtime inputs in a separately
reviewed source-controlled runtime tree. The checker validates records and hashes;
it cannot establish authorship or interpret an unseen permission grant for us.

If a page requires asking first, is unreadable, forbids the intended upload, or
leaves a contributor's scope unresolved, do not bundle that file. Give official
dependency links and local setup/omission instructions instead. Do not contact
authors on the maintainer's behalf without an explicit request.

## Getting the originals

Download dependencies from their authors' original pages, or use your existing
legitimate installation. Do not obtain them from a reuploaded NEFARAM bundle.
Use the version pinned by each recipe's `base_sha256`; a version mismatch stops
the rebuild instead of silently applying an edit to a different mod.

| Project or family | Original dependency and rebuild route |
|---|---|
| Lola Expanded Addons, Outfit Grace | Custom Framework Lola Addon from its original author page; Submissive Lola Resubmission for the `vkj` adapter. Apply the relevant `LocalPatches` recipes to their supplied sources, then compile locally. |
| Maria Eden patches and translation | Original Maria Eden 2026-08 build. Obtain the original plugins, script sources, configs, and UI tables from its author. Rebuild from our sparse data/source recipes and translation maps. |
| Vampire Lord Appearance Slots bridge | [Humanoid Vampire Lords](https://www.nexusmods.com/skyrimspecialedition/mods/28384) plus our RaceMenu Appearance Slots. Apply the HNV source recipe, then compile locally. |
| SexLab Vampire Lord adapter | [SexLab Framework](https://www.loverslab.com/files/file/20058-sexlab-se-sex-animation-framework-v164c-010722/) with the source version matching the recipe. Compile the locally patched `sslActorLibrary` against the original framework. |
| Feral experience adapter | [Sex Grants Experience](https://www.nexusmods.com/skyrimspecialedition/mods/132720), version 1.8.0. Apply both experience source recipes and compile locally. Our original kinship sources remain in the repository. |
| Practical Defeat patch | Practical Defeat ReAnimated from its original author page. Apply the `PD_DefeatHandler` recipe to its original source and compile locally. |
| SPERG script patch | SPERG SSE Port from its original Nexus page. Extract the original script source locally, apply `SPEWeaponSpeedScript-OnMagicEffectApply.patch`, and compile against SPERG and vanilla sources. Full original/patched PSC and PEX files are no longer distributed. |
| Defeat Recovery | [Acheron v1.12.1 source](https://github.com/KrisV-777/Acheron/tree/v1.12.1), commit `ade7d95a1b3e7aa0ea8ad15616e81b77831e00b6`, and its pinned CommonLibSSE-NG dependency. Apply our native patch and quest-fragment recipe; build locally as described in its README. Neither the DLL nor a source archive vendoring Acheron is supplied. |
| Legacy Simple Slavery shim | Obtain Simple Slavery Plus Plus and Simple Slavery Rebuild from their authors. The existing shim builder copies your originals for local use. The copied plugins are excluded from the repository and releases. |
| Bodymorph legacy markings | The original source of the 24 legacy DDS files could not be established from retained project material. They have been excluded rather than assigned an invented credit. The distributed catalog is empty until original replacement art is made and reviewed. A local catalog must reference textures you legitimately obtained or created. |
| Feral markings | The documented original generated atlas, contact sheet, generator, and 32 generated stage/hand textures remain. Eight older textures without a retained recipe have been excluded. The distributed catalog references only the retained textures. |
| Local outfit asset fixes | Install the original outfits and optional author-provided textures, then perform any required aliases or mesh conversions locally. Do not upload copied textures, converted meshes, or downloaded archives from local staging. |

Recipes contain our edits and source-version hashes, not complete upstream files.
They do not grant permission to redistribute rebuilt output. For a portable
release, prefer an independently authored integration that calls the dependency's
API, or create original replacement art/code from scratch.

## Applying a local recipe

Python 3.10 or later is required for these utilities. From the repository root:

```powershell
python tools/apply-local-patch.py `
  "LolaOutfitGracePatch/LocalPatches/cfl_TaskOutfit.json" `
  --source "<original-mod>/Source/Scripts/cfl_TaskOutfit.psc" `
  --output "<repo-root>/artifacts/local-build/Source/Scripts/cfl_TaskOutfit.psc"
```

The recipe records the dependency name, original Data-relative path, original hash,
expected result hash, and original project target path. Supply the original file
yourself; the tool never downloads it. It rejects a wrong version, a different
existing output, and writes into an installed `mods` directory. Originals remain
unchanged. Compile reconstructed PSC files with the dependencies listed in the
project README. Keep reconstructed source, PEX files, plugins, and copied assets
in ignored local build folders. Old build entry points may expect those locally
reconstructed files at their former project paths; these paths remain ignored and
the packaging guard rejects them.

For Maria Eden data, apply the `json-edits` recipes against each matching original
JSON file. A recipe with no edits simply identifies a required original; obtain
that file from the dependency. UI table edits are retained in `Generate.ps1`.
Rebuild translated plugins from your original plugins and our map:

```powershell
dotnet run --project "Maria Eden English Translation/Generator" -- `
  --apply-map "<original-mod>/MariaBase.esm" `
  "<repo-root>/artifacts/local-build/MariaBase.esm" `
  "Maria Eden English Translation/translation-codex-final.json"
```

Repeat for the other five Maria plugins listed in its README. The generator's
`--validate` and `--validate-map` modes compare a local result with the original.
Extracted catalogs and translation review batches are local-only material.

## Checks before a commit or upload

```powershell
python tools/check-owned-files.py --staged
python tools/check-owned-files.py --archive "<package.zip>" --project "RaceMenu Appearance Slots"
```

The first command inspects the complete Git index, including unchanged tracked
files and force-added ignored files. The second inspects every ZIP member using
the indicated repository-relative project root. Known excluded content is blocked
by path, upstream script name, and recorded content hash. Every sensitive asset,
plugin, script source, and compiled script needs an exact reviewed entry in
`ownership-policy.json`. PSC hashes normalize CRLF to LF for portable checkouts;
binary hashes are exact. Nested archives are rejected instead of assumed clean.

When legitimately changing our own assets/code, review authorship again and update
the corresponding hash and evidence. Never automatically approve a new hash just
because a build produced it. Compile stubs are reviewed local declarations and
remain excluded from runtime packages. Source dependencies installed by package
managers are dependencies, not vendored project sources.

CI runs the index check. The NEFARAM packager checks actual selected input files
before staging and the complete ZIP before publishing. It refuses runtime folders
as package sources. Other builders or manual uploads must run the ZIP check too.
Passing this check is an inventory/provenance control, not proof that an unknown
contributor authored a file; human review of new content is still required.

## Existing uploads and historical copies

The cleanup inventory is in [ownership-audit.json](ownership-audit.json). It records
342 excluded files and 86 verified local rebuild recipes. Of the excluded assets,
32 are legacy textures whose provenance could not be established, not confirmed
instances of copying. A limited comparison against 2,059 installed overlay textures
found no exact matches; that result was not treated as ownership evidence.

[release-ownership-audit.json](release-ownership-audit.json) identifies the 15
published ZIPs that contain excluded textures or upstream-derived files. Those
downloads are withdrawn rather than replaced with incomplete runtime packages.
Unaffected original add-ons and configuration releases are retained. The source
repository now supplies instructions and our edit recipes for the affected work.

Deleting current files does not erase old commits, tags, branches, GitHub-generated
source archives for old refs, forks, downloads, or caches. A history rewrite and
coordination with existing clones are separate work. Never force-push or retag
history as part of a routine cleanup without explicit authorization.
