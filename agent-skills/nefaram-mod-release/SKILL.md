---
name: nefaram-mod-release
description: Prepare NEFARAM MO2 mod releases, write player-facing release notes and installation guides, and verify or publish GitHub releases. Use for release packaging, publishing, or improving existing release documentation.
---

# NEFARAM Mod Release

## Release writing

When drafting or revising public notes and guides, read
[writing for players](references/release-writing.md). Describe the gameplay
change, why it exists, and where the player can configure or obtain it. Write
for someone who has not seen the chat or the maintainer's private installation.
Explain unfinished features separately from external dependencies and unsupported
frameworks; identify the actual behavior, affected users and available next step.

For a wording-only request, update the public release body and relevant guide.
Keep runtime archives, checksums and historical tags intact unless an artifact
change is part of the request. Verify the published text and guide links. Keep
developer build logs, tool counts and implementation detail in technical docs
unless they change a player's decision.

## Workflow

1. Identify the project folder and runtime mod folder.
   - Always treat `<repo-root>` as the source of record for source, commits, tags, and GitHub releases.
   - Prefer `<repo-root>\<Project Name>` as the project source path.
   - Use `<mo2-root>\mods\<MO2 Mod Name>` only as an installed runtime reference when inspecting an installed MO2 mod. Do not publish from `<mo2-root>`.
   - Check git state before packaging. Do not include unrelated dirty changes in commits or release notes.

2. Verify release readiness.
   - Apply the authored-file and documented-permission rules in `docs/asset-ownership.md`.
   - Default to original files and external dependencies. The maintainer permits narrowly reviewed third-party exceptions: record all upstream grants, official permission URLs/dates, scope (including off-site upload and AI-assisted work), credits/conditions and exact paths/hashes in `ownership-policy.json`. Follow `docs/asset-ownership.md`. If a required grant is restricted or unresolved, ship dependency links and local setup/omission instructions instead. Attribution alone is insufficient.
   - Run `python tools/check-owned-files.py --staged` before publishing source.
   - Review every selected package input and every final ZIP member. The bundled packager performs both checks and fails closed on unreviewed content, changed asset hashes, dependency output, and nested archives.
   - Python 3.10+ is required; set `NEFARAM_PYTHON` or pass `-Python` when Python is not on PATH.
   - Never package from an installed runtime folder. Keep downloaded dependencies and locally reconstructed overrides out of distributable packages.
   - Confirm compiled `.pex` files exist for changed Papyrus sources.
   - Confirm runtime config files are present under `SKSE\Plugins\...` when applicable.
   - Exclude compile-only material such as `build-stubs`, `vanilla-source`, logs, temporary dumps, and local tooling.
   - Exclude `Source\Scripts` by default unless the user explicitly wants a source package.

3. Resolve this skill's directory from the loaded `SKILL.md` path, then package with the bundled script:

```powershell
$skillDir = "<directory-containing-this-SKILL.md>"
& (Join-Path $skillDir "scripts\package-nefaram-mod.ps1") `
  -ProjectPath "<repo-root>\lola-expanded-addons" `
  -Version "1.2.3"
```

Useful options:

```powershell
# Include Source\Scripts in the archive.
-IncludeSource

# Publish with GitHub CLI. Requires gh installed and authenticated.
-Publish -Repo "owner/repo" -Tag "lola-expanded-addons-v1.2.3" -Title "Lola Expanded Addons v1.2.3"

# Create draft or prerelease.
-Draft
-Prerelease
```

4. Publish only when GitHub setup is clear.
   - Use `gh auth status` to verify authentication.
   - Use `gh repo view <owner/repo>` to verify access.
   - If repo/tag naming is ambiguous, ask before publishing.
   - Prefer draft releases for first-time setup or uncertain release notes.

5. Report results.
   - Give the ZIP path and, if published, the GitHub release URL.
   - Mention excluded source/build folders when relevant.
   - Mention any uncommitted repo changes not included in the release.

## Defaults

- Output directory: `<repo-root>\artifacts`
- Archive name: `<ProjectFolder>-<Version>.zip`
- Git tag default: `<ProjectFolder>-v<Version>`
- Runtime package excludes: `.git`, `.github`, `Source`, `build-stubs`, `vanilla-source`, `tools`, `logs`, `__temp__`, `*.log`, `*.tmp`, `*.bak`, `*.psc`

## GitHub Setup

If publishing is requested but unavailable:

```powershell
winget install GitHub.cli
gh auth login
gh repo create owner/repo --private --source "<repo-root>" --remote origin
```

Do not create public repos or push releases without explicit user intent.
