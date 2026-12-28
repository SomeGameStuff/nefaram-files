# Practical Defeat Humanoid Robbery Only

> **Local build only where upstream files are involved.** Full upstream sources,
> compiled overrides, copied plugins, and unverified legacy textures are excluded
> from Git and release packages. The file lists and installation directions below
> describe local build output, not a complete bundled download. Obtain the original
> dependencies, then apply this project's `LocalPatches/*.json` recipes (if present)
> with `tools/apply-local-patch.py` and compile locally. See the
> [dependency and ownership guide](../docs/asset-ownership.md) for exact commands,
> exclusions, and alternatives. Do not redistribute reconstructed files.


Editable source project for the MO2 patch mod:

`<mo2-root>\mods\NEFARAM - Practical Defeat Humanoid Robbery Only`

Purpose:
- Keep robbery enabled for normal NPC aggressors.
- Skip Practical Defeat robbery when the first aggressor is not a robbery-capable humanoid.
- Disable Yamete Kudasai's separate Acheron creature-robbery consequence.
- Reject creature, animal, undead, skeleton, and draugr aggressors.

Runtime files:
- `Scripts\PD_DefeatHandler.pex` overrides Practical Defeat ReAnimated.
- `SKSE\Acheron\Consequences\Hostile\YK_RobbedCreature.yaml` shadows Yamete
  Kudasai's creature-robbery definition and prevents Acheron from registering it.
- Yamete Kudasai's human robbery definition is not overridden.

Compile command:

```powershell
& '<game-install>\Papyrus Compiler\PapyrusCompiler.exe' `
  '<repo-root>\practical-defeat-humanoid-robbery-only\Source\Scripts\PD_DefeatHandler.psc' `
  -f='<mo2-root>\__temp__\skyrim-scripts-source\Source\Scripts\TESV_Papyrus_Flags.flg' `
  -i='<repo-root>\practical-defeat-humanoid-robbery-only\build-stubs;<repo-root>\practical-defeat-humanoid-robbery-only\Source\Scripts;<mo2-root>\mods\SKSE\Scripts\Source;<mo2-root>\__temp__\skyrim-scripts-source\Source\Scripts' `
  -o='<mo2-root>\mods\NEFARAM - Practical Defeat Humanoid Robbery Only\Scripts'
```

The `build-stubs` files are compile-only signatures. Do not package them into the MO2 runtime mod.
