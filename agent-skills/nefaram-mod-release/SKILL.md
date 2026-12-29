---
name: nefaram-mod-release
description: Package NEFARAM Skyrim MO2 mod project folders into release ZIPs and optionally publish them as GitHub Releases. Use when asked to package a local NEFARAM mod project, create a distributable archive, tag a release, upload artifacts with gh, or set up or verify GitHub release publishing for these mods.
---

# NEFARAM Mod Release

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
