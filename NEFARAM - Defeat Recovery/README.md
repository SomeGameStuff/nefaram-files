# NEFARAM - Defeat Recovery

> **Local build only where upstream files are involved.** Full upstream sources,
> compiled overrides, copied plugins, and unverified legacy textures are excluded
> from Git and release packages. The file lists and installation directions below
> describe local build output, not a complete bundled download. Obtain the original
> dependencies, then apply this project's `LocalPatches/*.json` recipes (if present)
> with `tools/apply-local-patch.py` and compile locally. See the
> [dependency and ownership guide](../docs/asset-ownership.md) for exact commands,
> exclusions, and alternatives. Do not redistribute reconstructed files.


When a bandit knocks you down, you stay down while your companions fight. A healing spell from a teammate can bring you back into the fight. Regeneration alone can't put you back on your feet in front of the attacker.

[Download the MO2 installer](https://github.com/SomeGameStuff/nefaram-files/releases/download/defeat-recovery-v1.0.0/NEFARAM-Defeat-Recovery-1.0.0.zip) Â· [Release and source archive](https://github.com/SomeGameStuff/nefaram-files/releases/tag/defeat-recovery-v1.0.0)

## Installation

The patch targets Skyrim SE 1.6.1170 with matching SKSE64 and [Acheron](https://www.nexusmods.com/skyrimspecialedition/mods/108159). It replaces Acheron's DLL with a modified build of **1.12.1** and overrides the default hostile consequence script. Keep Acheron and its requirements enabled. The local NEFARAM test profile had Acheron 1.11.3 assets with the 1.12.1 Recovery Guard DLL. Other setups still need testing.

1. Install the installer ZIP in MO2 and enable it below Acheron and any older Acheron Recovery Guard in the left pane.
2. Check that this mod wins both `SKSE/Plugins/Acheron.dll` and `Scripts/QF_AcheronDefaultCommon_0500592D.pex`. Other mods that replace those files may conflict.
3. Start through SKSE and load a save from before a defeat. To revert, disable this override and reload a save from before the encounter.

## What happens after a knockdown

When the attacker's combat group has multiple targets, Acheron waits for the outcome of the fight. This replaces the mid-combat blackout roll for that case. If no nearby teammate is fighting and an attacker remains, Acheron tries its usual consequence selection once, at least four seconds after the knockdown. A compatible event such as Practical Defeat can take over.

After a win, passive recovery requires at least eight seconds down and two seconds clear of threats. You stand at the health threshold set in Acheron's menu. A missing quest or stale combat flag has a 30-second fallback when nobody is fighting for you. Scripted rescues and valid teammate healing still work.

The default hostile quest uses Acheron's wake-up markers. A short first-person message describes the blackout and you wake with 20% health.

The native and Papyrus builds passed. Simulated checks covered a defender fighting, a defender falling, a win, a second attacker, a cell change, a missing quest and a quest already in control. In-game timing and animations still need testing. Look for `[defeat recovery]` in `SKSE/Acheron.log`.

## Source and credits

Based on [Acheron by KrisV-777](https://github.com/KrisV-777/Acheron/tree/v1.12.1), commit `ade7d95a1b3e7aa0ea8ad15616e81b77831e00b6`. The native patch includes the earlier houseCARL guard's protections for delayed rescues. The modified DLL links [CommonLibSSE-NG](https://github.com/alandtse/CommonLibSSE-NG) at `a898f469851c464d05137bb74b069dd234897643`.

The combined build is distributed under GPL-3.0-or-later with the CommonLibSSE-NG exceptions. See [GPL](Licenses/COPYING.txt), [exceptions](Licenses/EXCEPTIONS.md) and [Apache 2.0](Licenses/LICENSE) for the upstream Acheron code. The separate source archive includes the modified sources and pinned dependency archives.

To build from a fresh Acheron checkout, initialize the submodules recursively and apply `Acheron-v1.12.1.patch`. The release source archive already has the patch applied. Use Visual Studio 2022 and xmake 3.1.1 from the Acheron directory.

```powershell
xmake f -m release -a x64 --build_assets=n --build_papyrus=n --build_spriggit=n --auto_install=n
xmake build Acheron
```

Use `build/windows/x64/release/Acheron.dll`. Compile the quest fragment in `Source/Scripts` against Skyrim SE, SKSE and Acheron 1.12.1 sources. In the source archive the patched fragment is under `Acheron/dist/Source/Scripts`.
