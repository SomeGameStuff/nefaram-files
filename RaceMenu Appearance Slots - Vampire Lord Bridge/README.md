# RaceMenu Appearance Slots - Vampire Lord Bridge

> **Local build only where upstream files are involved.** Full upstream sources,
> compiled overrides, copied plugins, and unverified legacy textures are excluded
> from Git and release packages. The file lists and installation directions below
> describe local build output, not a complete bundled download. Obtain the original
> dependencies, then apply this project's `LocalPatches/*.json` recipes (if present)
> with `tools/apply-local-patch.py` and compile locally. See the
> [dependency and ownership guide](../docs/asset-ownership.md) for exact commands,
> exclusions, and alternatives. Do not redistribute reconstructed files.


Loose-script patch for Humanoid Vampire Lords.

## Behavior

- Keeps Humanoid Vampire Lords' existing gear behavior.
- Captures the current mortal RaceMenu Appearance Slots state before entering Vampire Lord form.
- Applies RaceMenu Appearance Slots Slot 2 after entering Vampire Lord form.
- Restores the captured mortal snapshot after reverting from Vampire Lord form. If no snapshot exists yet, Slot 1 is used as a fallback.
- If `RMAppSlots.esp` is disabled or missing, the bridge silently skips appearance changes.

## Requirements

- `[NoDelete] 010 Humanoid Vampire Lords - reinstall if changing race`
- `RaceMenu Appearance Slots`
- `RMAppSlots.esp` enabled

## Setup

1. Save a fallback mortal look to RaceMenu Appearance Slots Slot 1.
2. Save your Vampire Lord look to RaceMenu Appearance Slots Slot 2.
3. Transform into Vampire Lord and revert normally.

This patch controls the runtime values supported by RaceMenu Appearance Slots, including its RaceMenu/CharGen preset save path, tracked body morphs, hair color, and scale.

## Load Order

Place this mod after Humanoid Vampire Lords so its loose `Scripts/HNVVampLord.pex` wins.
