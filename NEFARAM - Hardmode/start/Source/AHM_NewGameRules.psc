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
        If marker
            Cell destination = marker.GetParentCell()
            Int locationIndex = wilderness.Find(marker)
            If locationIndex >= 0 && destination && !destination.IsInterior()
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
    Else
        Debug.Trace("[AHM New Game] Roadside markers are unavailable. Using Unbound's wilderness selection.", 1)
    EndIf
EndFunction

Function ClearStartingGold(Actor player, MiscObject gold) Global
    If player && gold
        Int total = player.GetItemCount(gold)
        If total > 0
            player.RemoveItem(gold, total, True)
        EndIf
    EndIf
EndFunction
