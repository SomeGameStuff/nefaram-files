# Write for the player opening the release for the first time

A release page should answer: What does this mod do? Why might I want it? What
changes in my game? How do I install or change it? What does this version not do?
The reader has not seen the maintainer's chat, private profile or build process.

## Choose the right detail

Lead with the gameplay purpose, supported game/modlist and the download to use.
Explain changes as observable before/after behavior and their intended purpose.
Use implementation details only when they change a player's action or explain
a real compatibility limit. Keep test counts, API names, generator internals and
permission-audit mechanics in technical documentation. Give required credits and
notices their own appropriate place.

Say what the player does next. Prefer "Install the ZIP through Mod Organizer 2,
choose modules, and enable their plugins" over descriptions of developer tools
they do not need. Do not frame improvements around abandoned approaches or old
conversation problems unless an existing user actually needs migration steps.

Separate these cases instead of calling them all "outside the ZIP":

| Case | What the reader needs |
| --- | --- |
| A required external mod | Exact name, author/download link, supported version where material, and why it is required |
| An optional module | Effect, default selection and how to enable/disable it |
| An unfinished feature | The desired gameplay change, what this release actually does, the concrete unfinished work, and whether a supported player setup exists |
| An unsupported framework/version | Which users are affected, which behavior remains, and the supported alternative or explicit absence of a tested solution |
| An upgrade-only concern | Who needs to act, the exact old plugin/files involved, and the action; place it under Upgrading |

Do not tell strangers to "keep your local integration" unless you identify the
files/version involved. They may never have had one. Explain internal profile
abbreviations or replace them with the actual mods/behavior. For example, a
skill-learning change in one Ordinator test profile is not a general change to
Ordinator's perk trees.

## Explain what, why and where

For each meaningful change or limitation, establish:

1. **What:** name the resulting player behavior, including important defaults.
2. **Why:** explain the gameplay goal or concrete compatibility problem.
3. **Where:** give the exact installer choice, MCM page, installed file/key, or
   linked guide. Verify the control exists and whether the preset reapplies it.

If no supported player procedure exists, say so. Link unfinished source as a
developer starting point, not as if it were a ready-to-install player solution.
Do not present a partial INI edit as a complete fix when another script resets
it, and do not imply an author forbids something merely because our adaptation
is unfinished.

For example, replace "ORD practice conversion remains local-only; allocation
callbacks need reconciliation" with an explanation like: "This version does
not change how skills improve. If your setup gives skill points at level-up,
it will continue doing so. Restoring improvement through weapon use, crafting
and spellcasting also requires changing the script that turns those gains off
and the menu that spends the points. That combination is unfinished; there is
no supported installation option for it yet." Add verified links to the actual
work and explain that Ordinator's perks are a separate system.

## Installation, customization and validation

Keep the release page scannable: purpose, changes/defaults, installation,
compatibility/unfinished features and a short test-status statement. Put longer
dependency, customization and upgrade instructions in a linked player guide.
Use a table when mapping modules to settings locations. Plain language can be
precise; it does not require removing important limitations.

State whether the delivered version was tested in the game. Build success is
not gameplay acceptance. Explain the practical consequence and the checks still
needed, without filling the release page with an internal test transcript.

Before publishing, read the page without the chat history. Replace any phrase
whose meaning depends on the maintainer's private setup. Cross-check named
controls and paths against the shipped files. A documentation-only correction
normally updates the release body and guide; do not silently retag history or
replace a runtime archive and checksum to fix prose.
