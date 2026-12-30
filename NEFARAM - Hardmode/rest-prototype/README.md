# Unsafe rest: offline exposure prototype

This is a reference model, not a playable mod. Run `python -m unittest discover -s "NEFARAM - Hardmode/rest-prototype"` from the repository root. It models hourly risk, waiting, watch, protection expiry, and a persistent event threshold. Callers must split intervals whenever eligibility, location class, or watch changes and consume at most one event per rest. It does not identify any of those conditions itself.

The game integration still needs a start-game quest and saved state, verified sleep and wait callbacks, classification based on actual rental/ownership and encounter state, an explicit watcher selection, and reliable scripted-rest and defeat exclusions. Warning/encounter implementation and copied-save testing must follow. Do not deploy this reference model to MO2 or treat its passing tests as proof of in-game behavior.

## Diagnostic build

`./Build.ps1` generates a separate diagnostic-only plugin, SEQ and compiled script in `BuildOutput`. It uses SKSE menu events and vanilla sleep events, and logs their order, timestamps, cell and location. It never changes gameplay. Install only to an isolated test profile and copied save with Papyrus logging enabled; do not use it as the playable feature. Capture one-hour and eight-hour waits and sleeps, canceled menus, scripted sleep, and cell changes. Inspect `[AHM RestProbe]` lines in Papyrus.0.log. Remove the diagnostic mod and return to the copied pre-install save afterwards.
