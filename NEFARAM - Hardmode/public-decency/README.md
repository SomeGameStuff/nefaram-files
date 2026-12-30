# Public decency v2

The current original guard module replaces v1's automatic native-nudity fine
with an audible/subtitled warning and a chance to cover up. An eligible guard
must see and detect an exposed player on streets directly tagged as a city or
town. Interiors and locations that only inherit a city parent are excluded.
Advanced Nudity Detection supplies exposure factions; chastity bra/belt and
scene/control/combat safety checks remain respected.

The nearest eligible guard speaks an original warning. A confirmed end fragment
starts the default 15-second grace period. Cover up, leave the settlement, or
break witness eligibility to cancel it. Remaining exposed permits an announced
100-gold nonviolent bounty on the guard's crime faction, only after the fine
line completes. The default cooldown is six game hours. No immediate arrest,
inventory sweep or second collection system is added; normal guard/jail rules
handle the bounty. Silent or interrupted speech cannot silently charge gold.

Requires matching Devious Curses NG, Advanced Nudity Detection, PapyrusUtil,
powerofthree's Papyrus Extender, SKSE and Fuz Ro D-oh - Silent Voice. Missing
Fuz disables this module's enforcement. The migration disables Devious Curses'
native guard-nudity scan, including after MCM closure, to avoid duplicate fines.
It does not turn on unrelated civilian consequences. If removing this module,
restore your preferred native Devious Curses scan setting manually.

Settings are in SKSE/Plugins/ActuallyHardMode/PublicDecency.json: enabled, fine,
graceseconds, radius and cooldownhours. Preserve custom settings on upgrades.
The source repair recorder now sets only the old guard scan to zero; it is
manual, is not required by the public installer, and never autoruns a full MCM
recording. Earlier docs describing four forced native defaults apply to v1.

The existing AHM_PublicDecency.esp quest/player alias and plugin identity are
retained. Two original response topics/INFOs and two end-fragment scripts were
added. Build-Public.ps1 checks the generated dialogue and compiles all three
scripts. A new loaded-world test must still verify speech playback, grace
timing, interrupted lines, guard detection, crime faction and the jail sequence.
The release remains a prerelease; prior installed-feature reports do not prove
acceptance of this newer dialogue version.
