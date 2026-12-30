# Magic menu crash and rollback — 28 December 2026

Status: likely regression in the experimental Active Effects UI override. Native failure confirmed during MagicMenu creation; exact mechanism remains unconfirmed. No successful post-rollback in-game reproduction check yet.

## Evidence

- Crash Logger report: `crash-2026-12-28-14-45-17.log`, Skyrim 1.6.1170, profile `NEF-ORD-Asha-Test`.
- Null read at `SkyrimSE.exe+0940179`, `rcx = 0`; relevant object `MagicMenu*`.
- Immediate callers: `SkyrimSoulsRE::CreateMenu` and `MagicMenuEx::Creator`. Their presence does not establish that Skyrim Souls caused the failure.
- `SkyrimSoulsRE.log` ends at `Creating menu MagicMenu` at 14:45:16. Inventory, barter and journal creation occurred earlier.
- Suspect add-on files: `Interface/magicmenu.swf` and `Interface/skyui/ahm_inventorylists.swf`, last written 14:25:39.
- The crashed process had been alive for 35 minutes, approximately since 14:10. This predates the private-library deployment. An import unavailable in an already-running MO2 VFS is one possible trigger; malformed/import-incompatible movies are another. Neither is proven by this report. Do not deploy new movie dependencies into a running process.

The recipe's 618 bytecode cases exercised selected functions and import-name structure. They did not run Skyrim's Scaleform loader, native MagicMenu constructor or the full imported symbol graph. They were insufficient evidence for deployment safety.

## Mitigation applied

The two suspect runtime files were renamed with a timestamp and `.mohidden` suffix for reversible quarantine. houseCARL confirms the original Dear Diary `magicmenu.swf` now wins and the private import is absent from the active VFS. The other AHM interface changes, scripts, saves and profile lists were untouched.

Matching generated build outputs were quarantined as well. `Build.ps1` omits the Magic patch by default. The recipe requires `--experimental`; the build's `-ExperimentalMagicMenu` switch is reserved for isolated investigation, not deployment. No replacement blocking implementation has been installed.

## Next check

Start a fresh MO2/SKSE process and open Tab, then Magic, several times using the existing save. If this succeeds, it strengthens the suspected regression diagnosis. If it crashes, compare the new report before changing another component. Active Effects remains available during rollback. Any future blocking implementation requires an actual menu-open test on a copied save before installation into the play profile.
## Replacement after the rollback

At the user's request, a new scoped recipe (`Build-ActiveEffects.cjs`) now patches only the existing shared list library. The runtime keeps the original Magic movie and original import graph. The scope predicate uses the Magic-specific icon-art marker so non-Magic contexts retain their original behavior. The earlier redirected-import recipe remains blocked and is no longer invoked by the normal build.

Static validation passes, including unchanged import tags, action-boundary relocation and 618 behavior cases. A separate profile with a copied latest save was prepared for testing, but the user explicitly canceled agent-run testing and elected to test personally. No live menu-pass or crash-free claim is made. A fresh full launch is required; use the single-file rollback documented in ui/README.md if necessary.