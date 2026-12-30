Scriptname AHM_NewGameRules Hidden

Function ChooseDeparture(SkyrimUnboundModuleLocations locations, Actor player) Global
    If StorageUtil.GetIntValue(player, "AHM.StartInJail", 0) == 1
        Int jailType = locations.LocationTypeLists.Find(locations.HoldsWithJail)
        Int whiterun = locations.HoldsWithJail.Find(locations.Hold_Whiterun)
        If jailType >= 0 && whiterun >= 0
            locations.ChoiceLocationType = jailType + 1
            locations.ChoiceLocation = whiterun + 1
            ; Keep Unbound's ordinary sentence and equipment return.
            locations.ChoiceBounty = 5
            Debug.Trace("[AHM New Game] Selected Whiterun jail.")
            Return
        EndIf
    EndIf

    FormList wilderness = locations.Markers_Wilderness
    Int startType = locations.LocationTypeLists.Find(wilderness)
    If startType < 0
        Debug.Trace("[AHM New Game] Skyrim Unbound wilderness list is unavailable.", 1)
        Return
    EndIf

    ; Existing Skyrim Unbound roadside markers in exterior Tamriel cells.
    Int[] markers = new Int[6]
    markers[0] = 0x308771 ; Falkreath road
    markers[1] = 0x26164F ; Haafingar roadsign
    markers[2] = 0x5BE180 ; road near Dragon Bridge
    markers[3] = 0x28EF5C ; Rift roadsign
    markers[4] = 0x2D0C64 ; Pale forest road
    markers[5] = 0x5B907B ; Whiterun tundra road

    Int[] eligible = new Int[6]
    Int count = 0
    Int i = 0
    While i < markers.Length
        ObjectReference marker = Game.GetFormFromFile(markers[i], "Skyrim Unbound.esp") as ObjectReference
        ; The curated references are checked against the exterior records at build review.
        ; Membership can be checked before teleporting, even when the cell is unloaded.
        If marker
            Int locationIndex = wilderness.Find(marker)
            If locationIndex >= 0
                eligible[count] = locationIndex + 1
                count += 1
            EndIf
        EndIf
        i += 1
    EndWhile

    locations.ChoiceLocationType = startType + 1
    locations.ChoiceLocation = 0
    locations.ChoiceBounty = 0
    If count > 0
        locations.ChoiceLocation = eligible[Utility.RandomInt(0, count - 1)]
        Debug.Trace("[AHM New Game] Selected roadside marker " + wilderness.GetAt(locations.ChoiceLocation - 1))
    Else
        Debug.Trace("[AHM New Game] Roadside markers are unavailable. Using Unbound's wilderness selection.", 1)
    EndIf
EndFunction

Function ClearStartingGold(Actor player, MiscObject gold) Global
    If !player
        Return
    EndIf
    ; Resolve the vanilla coin even if an existing setup save has an unbound property.
    If !gold
        gold = Game.GetFormFromFile(0xF, "Skyrim.esm") as MiscObject
    EndIf
    If gold
        Int total = player.GetItemCount(gold)
        If total > 0
            player.RemoveItem(gold, total, True)
        EndIf
    EndIf
EndFunction

; Called only at new-game departure; never strips spells on loading an existing game.
Function ClearStartingSpells(Actor player) Global
    If !player
        Return
    EndIf
    ; Walk added spells backwards because removal changes this list.
    Int i = player.GetSpellCount()
    Int removed = 0
    While i > 0
        i -= 1
        If RemoveStartingSpell(player, player.GetNthSpell(i))
            removed += 1
        EndIf
    EndWhile
    ActorBase base = player.GetActorBase()
    i = base.GetSpellCount()
    While i > 0
        i -= 1
        If RemoveStartingSpell(player, base.GetNthSpell(i))
            removed += 1
        EndIf
    EndWhile
    Race playerRace = player.GetRace()
    i = playerRace.GetSpellCount()
    While i > 0
        i -= 1
        If RemoveStartingSpell(player, playerRace.GetNthSpell(i))
            removed += 1
        EndIf
    EndWhile
    Debug.Trace("[AHM New Game] Removed starting spells: " + removed)
EndFunction

Bool Function RemoveStartingSpell(Actor player, Spell candidate) Global
    ; Type 0 is a regular spell. Keep powers, lesser powers and passive abilities.
    If candidate && PO3_SKSEFunctions.GetSpellType(candidate) == 0 && player.HasSpell(candidate)
        player.UnequipSpell(candidate, 0)
        player.UnequipSpell(candidate, 1)
        Return player.RemoveSpell(candidate)
    EndIf
    Return False
EndFunction
