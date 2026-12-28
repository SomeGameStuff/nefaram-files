# Lola Outfit Zone Grace Patch

> **Local build only where upstream files are involved.** Full upstream sources,
> compiled overrides, copied plugins, and unverified legacy textures are excluded
> from Git and release packages. The file lists and installation directions below
> describe local build output, not a complete bundled download. Obtain the original
> dependencies, then apply this project's `LocalPatches/*.json` recipes (if present)
> with `tools/apply-local-patch.py` and compile locally. See the
> [dependency and ownership guide](../docs/asset-ownership.md) for exact commands,
> exclusions, and alternatives. Do not redistribute reconstructed files.


Standalone loose-script override for `cfl_TaskOutfit` from `cfl_LolaAddon_`.

## Runtime Mod

MO2 mod name:

`[NoDelete] 611 Lola Outfit Zone Grace Patch`

Install/enable this above:

`[NoDelete] 610 Lola Vampire Lord Outfit Task Patch`

## Behavior

On Lola outfit-task location changes:

- reset `WarnedForViolation` to `0`
- clamp the first post-location-change outfit check to at least 30 seconds

This prevents stale warnings from causing immediate punishment/zaps before the player has time to change outfits after entering a new zone.

## Build Notes

Compiled `Source/Scripts/cfl_TaskOutfit.psc` with the Skyrim Papyrus compiler.

Compile-only stubs in `build-stubs/` are not runtime files and should not be copied into the MO2 mod.

Runtime files:

- `Scripts/cfl_TaskOutfit.pex`
- `Source/Scripts/cfl_TaskOutfit.psc` for source tracking only
