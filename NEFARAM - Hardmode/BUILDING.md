# Public 0.3.0 maintainer build

Players install the one ZIP through MO2 and launch the game; no shell setup is
required. Developer source includes Build-Public.ps1, native-ui/CMakeLists.txt,
test_public_installer.py and IntegrationPexTests.java. The build writes only
project Public outputs; it never deploys or edits profile lists. Source recipes
for older private integrations remain outside the runtime archive.

After any build, review original-code provenance and exact binary hashes, retain
the native dependency notices, run the full staged ownership/privacy checks and
validate every archive member. Package-Public.py excludes launchers, developer
tools, SWFs and dependency archives. Compiler/core tests are not an engine test.

## Historical maintainer and local build details

# Public installer build

Players use the ZIP and setup command; these are maintainer build instructions.
Set the three NEFARAM environment variables documented below, then run:

```powershell
& './release/Build-Public.ps1'
python './release/test_public_installer.py'
python './release/Package-Public.py'
```

Build-Public compiles only original scripts and generates original plugin
records into Public/Modules. It never reconstructs upstream files or deploys.
Review changed source/runtime provenance and exact ownership hashes before
packaging; builds do not approve their own new hashes. Package-Public checks
every input and final ZIP member. No third-party runtime exception is used.

## Historical full local-development build

> **0.2.0 public installer:** use [README-INSTALL](Public/README-INSTALL.txt)
> for the current public ZIP, setup and upgrade scope. The older local-build
> and profile-audit details below are historical development evidence, not a
> list of everything bundled. [Public Decency v2](public-decency/README.md)
> supersedes the old four-setting native guard defaults. The ZIP omits
> dependency-derived menu/start/scene-XP/withdrawal/ORD/Dragonsreach outputs.

# Build and install current Actually Hard Mode

This project source is **not an MO2 runtime archive**. Build against your own
matching NEFARAM dependencies; do not copy the source tree into `mods`. The
historical release retains its withdrawn 0.1.0 downloads; use the 0.2.0 public installer.
Read [permissions and local setup](PERMISSIONS.md) before rebuilding dependency
files. The local bundle helper can combine existing outputs without rebuilding.

## Tools and inputs

Use Windows PowerShell 7, .NET SDK 9 or a newer SDK able to target .NET 9, Java 17+
(the installed ReSaver parser is used), Node.js 18+, the Skyrim Creation Kit
Papyrus compiler and vanilla script sources. Python 3.10+ is needed for source-kit
packaging/prototype tests, not the main Papyrus build. The first build may need
NuGet for Mutagen.Bethesda 0.54.0. No compiler, vanilla source, ReSaver, NuGet tree
or mod dependency is redistributed.

Set these for your current PowerShell session using your actual locations:

```powershell
$env:NEFARAM_ROOT = (Resolve-Path '<portable MO2 folder>').Path
$env:NEFARAM_PAPYRUS_COMPILER = '<PapyrusCompiler.exe>'
$env:NEFARAM_VANILLA_SOURCE = '<vanilla Source/Scripts folder>'
```

`NEFARAM_ROOT` must contain `ModOrganizer.ini` and `mods`. Vanilla source must
include `TESV_Papyrus_Flags.flg`. A full repo checkout can alternatively use
`tools/vanilla-source/Source/Scripts`. The compiler is normally in the Creation
Kit installation, which may differ from the portable game's location.

The stock template reads `SKSE Output`; ORD reads `[NoDelete] ORD - SKSE Output`,
Static Skill Leveling Rewritten and Static SunHelm. Both require matching installed
SkyUI, TrueHUD, MCM Helper, PapyrusUtil, powerofthree's Papyrus Extender, Skyrim
Unbound Reborn with NEFARAM Start Patch, SexLab Survival Patch, SunHelm, Devious
Followers and Devious Curses NG 0.9.0.1 with its matching DLL. The reviewed native
DLL is Devious Curses SLO patch 3. Campfire and Acheron supply rest integration.
Advanced Nudity Detection supplies exposed-outfit classification; IED is optional
for weapon appearance blocking. Dear Diary Dark Mode (warm text) supplies the
local movie input. Hash checks reject unsupported script/movie/config inputs.

## Build without changing the running setup

From the extracted kit or repository root:

```powershell
& './NEFARAM - Hardmode/Build.ps1' -Profile NEF-ORD-Asha-Test
& './NEFARAM - Hardmode/ui/Build-Equipment.ps1'
```

`NEF-ORD-Asha-Test` selects the **ORD build template**. For stock NEFARAM use
`-Profile NEFARAM` on the main build; it does not generate ORD Practice or the
ORD direct-XP override. An actual MO2 profile can have another name. The scoped
equipment build also executes actual PEX against native mocks; it does not run
Skyrim's renderer, scheduler or saves.

The main build compiles original scripts, generates new quest plugins/SEQ,
checks 39 discovery awards and 18 ORD practice multipliers, rebuilds local
dependency-derived overrides, validates the Magic movie recipe and stages the
optional Combat/public-decency modules. It writes local project output only.
It never runs a recorder preset, deploys a mod or edits a save/profile.
`BuildOutput`, `Dragonsreach` and `local-source` output stays ignored/local.

## Install selected modules

Close Skyrim and MO2. Back up profile lists before editing. Make a test profile
and copied save; for a fresh run keep your matching NEFARAM start ESS/SKSE pair.
Install each selected output folder as a separate MO2 mod. Copy its runtime
contents only: never `Source`, `build-stubs`, tool code, logs or the project.
Enable each listed ESP and let the mod win over its original config/script
providers. Local dependency-derived output is for your own installation only.

| Output folder, relative to this project | Enable |
| --- | --- |
| `unsafe-rest/BuildOutput` | `AHM_UnsafeRest.esp` |
| `BuildOutput/Followers` | `AHM_FollowerTerms.esp` |
| `BuildOutput/Experience` | no plugin |
| `BuildOutput/Practice` | no plugin; ORD only |
| `BuildOutput/Interface` | `AHM_Interface.esp` |
| `BuildOutput/Condition Cues` | `AHM_ConditionCues.esp` |
| `BuildOutput/Starting Conditions` | no plugin; optional fresh-start rules |
| `BuildOutput/Public Decency` | `AHM_PublicDecency.esp` |
| `BuildOutput/Combat` | no plugin; optional SkyPatcher INIs |
| `Dragonsreach/Strict` **or** `Dragonsreach/FourOnly` | `AHM_Dragonsreach.esp`; never both |

Dragonsreach's local generator carries the installed winning cell context from
the matching NEFARAM Synthesis output. Its result is profile-dependent and remains
local. Verify six/four expected collar references and put the plugin after that
Synthesis output. Do not reuse the generated plugin for another modlist.

The Interface output includes local Dear Diary/HUD overrides. Generated level-up
and Magic movies are not supplied in the kit. Preserve customized weapon-support
lists when updating. To retain Skyrim's low-health heartbeat, disable Silent
Heartbeat in your test profile. Audio comes from installed dependencies.

Launch SKSE through your chosen profile. Public decency applies after ten unpaused
seconds once per character. Its manual recorder repairs those four defaults after
a later setup import resets them. Do not autorun the full stock hard-mode preset.
Choose jail in MCM -> Actually Hard Mode -> New Game **before departure**. Loading
an established character never strips their gold or regular spells.

Scoped `-Deploy` helpers are conveniences for the specific local
`NEF-ORD-Asha-Test` installation, not general installers. Use the copy lists above
elsewhere. Public-decency/Combat deployers require MO2/Skyrim closed and back up
changed lists; equipment deployment preserves existing custom JSON exceptions.

## Optional Companions, equipment and spell learning

See [the recommended companion mods](README.md#recommended-companion-mods) for
ISL DESTified and Unattuned, alongside the Companions/equipment additions below.

Obtain [At Your Own Pace](https://www.nexusmods.com/skyrimspecialedition/mods/52704),
Companions 3.0.4CP, and [TS joining requirements](https://www.nexusmods.com/skyrimspecialedition/mods/139318),
1.0, separately. Load joining requirements after AYOP. Admission needs 40 in one
of One-Handed, Two-Handed, Archery, Block, Light Armor, Heavy Armor or Smithing;
Dragon Rising completion bypasses the gate. AYOP's radiant-job defaults are
10/25/40, configurable in MCM. Existing membership is not revoked. Both plugins
were disabled in the audited profile; these are recommendations.

[Burdens Of Skyrim 1.5](https://www.nexusmods.com/skyrimspecialedition/mods/15297)
is optional. Its author recommends a fresh save: gear may become unusable until
strength grows. Turn **Enable Weight Check Hotkey** off to avoid the U-key/status
shortcut. `burdens/defaults.json` records the equivalent local global edit; it is
not an ESP or installer. Numeric MCM/unequip notifications remain visible.

## Rollback and sharing

Keep the original save and prior files. Before removing weapon support, turn its
Equipment toggle off and save to release AHM's IED-owned block. File restoration
or plugin disabling alone cannot reverse saved settings, disabled placements or
new-game choices. Use your pre-install save for full rollback.

For one local MO2 archive from already-built output, run:

```powershell
python 'NEFARAM - Hardmode/release/Make-LocalBundle.py' --profile ord
```

Use `--profile stock` only with stock build outputs. See [PERMISSIONS.md](PERMISSIONS.md)
for module choices, dependency links, migration and omissions. This local-only
archive includes dependency-derived files and must not be uploaded to GitHub.

`release/Make-Playtest.ps1`, `Prepare-LocalAddons.ps1` and `New-LocalPatch.py` are
legacy release tooling. They are not a reviewed current source-kit publisher;
do not use their old Core/Local Add-ons path for public releases. Public packaging
must review exact inputs and every ZIP member with `tools/check-owned-files.py`,
including any explicitly permitted third-party exceptions. No new public runtime
release is approved by the local bundle helper.

## Scoped menu clock build

Run `& './ui/Build-Clocks.ps1'` to build the four local clock overrides; add `-Deploy` for the existing Asha test Interface add-on. See [hidden clocks](ui/CLOCKS.md). Only NEFARAM_ROOT and Node.js are needed for this scoped build.
