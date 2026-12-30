# Actually Hard Mode 0.3.0

Install [the MO2 ZIP](https://github.com/SomeGameStuff/nefaram-files/releases/tag/actually-hard-mode-v0.3.0),
choose modules and enable their plugins, then launch through SKSE/MO2. No external
commands or local build step are required. Acheron stripping and wolf tuning are
on by default. Read [installation, dependencies and upgrades](Public/README-INSTALL.txt).

The release adds independent Unbound departure hooks, scene-XP routing for
SexLab, Experience/Acheron settings APIs, withdrawal filter rules, reference-based
Dragonsreach removal and native runtime menu rules. Original dependency files
stay installed. No replacement third-party script or menu movie is bundled.
Permissively licensed native libraries are credited with their required notices.

**ORD practice and OStim award routing remain unbundled.** The new API integrations
and native menu behavior still require loaded-world tests; 0.3.0 is a prerelease.
Existing installed-feature testing does not validate these replacements.
See [the scope table](MODULES.md), [permission record](PERMISSIONS.md) and
[change notes](CHANGELOG.md). Design documents include unimplemented goals.
