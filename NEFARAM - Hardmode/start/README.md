# Starting conditions

Launch SKSE through MO2 using NEF-ORD-Asha-Test. Choose **New** in Skyrim, finish setup, and start the adventure. The starting kit contributes zero gold and zero regular spells, including Bound Dagger. The patch forces Unbound’s No Spells option even after loading a preset, then removes remaining regular spells after all departure modules finish. Racial powers, lesser powers and passive mod abilities are preserved. Each starting-gear grant forces zero custom gold and clears any gold included in the kit. Departure clears the purse again after teleportation and after the startup quests finish, before the departure autosave. Loading an established character leaves their gold and learned spells alone. This cleanup only runs at new-game departure.

The default start picks one of Skyrim Unbound’s six existing exterior roadside markers in Falkreath, Haafingar, Hjaalmarch, the Rift, the Pale, or Whiterun. If none of the six can be resolved in the current Unbound load order, the script uses Unbound’s random wilderness option.

For a captured start, open **MCM → Actually Hard Mode → New Game** in the setup room and enable **Start in Whiterun jail**. This uses Skyrim Unbound’s jail start with a five-gold bounty and Skyrim’s normal sentence and property return. The starting purse is still empty.

The patch builds locally from the matching NEFARAM Start Patch source. It adds rules at adventure setup and departure. It does not add or replace spawn markers.

For an existing character affected by the old rules, remove the unwanted Bound Dagger with `player.removespell 0401CE06` in the console, then make a new manual save. This ID was verified in NEF-ORD-Asha-Test; it is Dragonborn.esm:01CE06.

If an older start already gave you gold, use `player.showinventory`, find the Gold count, then run `player.removeitem 0000000F <count>` with that exact count and make a new manual save. Loading an established save does not automatically remove its money.
