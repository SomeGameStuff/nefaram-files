# Fertility Mode Compatibility

[Back to the guide](https://somegamestuff.github.io/nefaram-files/skyrimnet.html#fix-fertility-mode)

Public fix notes · reviewed 31 December 2026 UTC.

## What it changes

Repairs SeverActions’ Fertility Mode bridge for Fertility Mode 3 Fixes and Updates. It reads the actual cycle day and father form instead of missing storage properties. Enable the separate loose-script override at higher priority than SeverActions; it adds no plugin.

## Requirements

Requires SeverActions 4.9.2 and Fertility Mode 3 Fixes and Updates. The repair is pinned to the reviewed bridge version.

## Setup and availability

A reviewed local build supplies one loose script at higher priority than SeverActions. It adds no ESP and does not require save cleaning. The patch changes fertility-data reads to DayOfCycle and CurrentFatherForm while preserving the public interface. Rebuilt dependency code is not distributed here; there is no standalone player download on this page.

## Test status

Enabled in the current test profile. Compilation and round-trip checks passed; confirmation from a fresh gameplay log is still pending.

## Rollback

Disable the separate compatibility override with Skyrim closed. Review the bridge again after either dependency changes.
