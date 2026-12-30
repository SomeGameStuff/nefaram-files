Scriptname AHM_PublicDecency extends ReferenceAlias

; The existing player alias is retained so v1 characters upgrade on load.
; Only a confirmed dialogue fragment can start a warning or levy a bounty.
Int appliedVersion = 0
Actor player
Actor witness
Location warnedTown
Int phase = 0 ; idle, waiting for warning, grace, waiting for fine
Int speechTicks = 0
Float graceLeft = 0.0
Float nextWarningDay = 0.0
Bool enabled = True
Int fine = 100
Float graceSeconds = 15.0
Float radius = 650.0
Float cooldownHours = 6.0
Keyword cityType
Keyword townType
Keyword houseType
Keyword chastityBra
Keyword chastityBelt
Faction topless
Faction bottomless
Faction chest
Faction genitals
Faction sexScene
Faction zazScene
Topic warningTopic
Topic fineTopic

Event OnInit()
    Initialize()
EndEvent

Event OnPlayerLoadGame()
    Initialize()
EndEvent

Function Initialize()
    UnregisterForUpdate()
    player = GetActorReference()
    CancelWarning()
    cityType = PO3_SKSEFunctions.GetFormFromEditorID("LocTypeCity") as Keyword
    townType = PO3_SKSEFunctions.GetFormFromEditorID("LocTypeTown") as Keyword
    houseType = PO3_SKSEFunctions.GetFormFromEditorID("LocTypePlayerHouse") as Keyword
    chastityBra = PO3_SKSEFunctions.GetFormFromEditorID("zad_DeviousBra") as Keyword
    chastityBelt = PO3_SKSEFunctions.GetFormFromEditorID("zad_DeviousBelt") as Keyword
    topless = PO3_SKSEFunctions.GetFormFromEditorID("AND_ToplessFaction") as Faction
    bottomless = PO3_SKSEFunctions.GetFormFromEditorID("AND_BottomlessFaction") as Faction
    chest = PO3_SKSEFunctions.GetFormFromEditorID("AND_ShowingChestFaction") as Faction
    genitals = PO3_SKSEFunctions.GetFormFromEditorID("AND_ShowingGenitalsFaction") as Faction
    sexScene = PO3_SKSEFunctions.GetFormFromEditorID("SexLabAnimatingFaction") as Faction
    zazScene = PO3_SKSEFunctions.GetFormFromEditorID("zbfFactionAnimating") as Faction
    warningTopic = Game.GetFormFromFile(0x801, "AHM_PublicDecency.esp") as Topic
    fineTopic = Game.GetFormFromFile(0x803, "AHM_PublicDecency.esp") as Topic
    String config = "../ActuallyHardMode/PublicDecency"
    enabled = JsonUtil.GetIntValue(config, "enabled", 1) != 0
    If !MiscUtil.FileExists("Data/SKSE/Plugins/Fuz Ro D'oh.dll")
        enabled = False
        Debug.Trace("[AHM Public Decency] Fuz Ro D-oh unavailable; enforcement disabled.", 1)
    EndIf
    fine = JsonUtil.GetIntValue(config, "fine", 100)
    graceSeconds = JsonUtil.GetFloatValue(config, "graceseconds", 15.0)
    radius = JsonUtil.GetFloatValue(config, "radius", 650.0)
    cooldownHours = JsonUtil.GetFloatValue(config, "cooldownhours", 6.0)
    If fine < 1 || fine > 10000
        fine = 100
    EndIf
    If graceSeconds < 10.0 || graceSeconds > 120.0
        graceSeconds = 15.0
    EndIf
    If radius < 100.0 || radius > 1000.0
        radius = 650.0
    EndIf
    If cooldownHours < 1.0 || cooldownHours > 24.0
        cooldownHours = 6.0
    EndIf
    RegisterForMenu("Journal Menu")
    DisableNativeNudityFine()
    RegisterForSingleUpdate(2.0)
EndFunction

Event OnMenuClose(String menuName)
    If menuName == "Journal Menu"
        ; MCM imports must not re-arm v1's independent native scan.
        DisableNativeNudityFine()
    EndIf
EndEvent

Function DisableNativeNudityFine()
    DCurses_MCM menu = Game.GetFormFromFile(0x800, "Devious Curses.esp") as DCurses_MCM
    If menu && menu.IsRunning()
        DCurses_MCM.OnMCMOpened()
        If menu.consGuardScanNude != 0.0
            menu.consGuardScanNude = 0.0
            DCurses_MCM.UpdateSKSE()
        EndIf
        appliedVersion = 2
    EndIf
EndFunction

Location Function Settlement(Actor subject)
    If !subject || !cityType || !townType
        Return None
    EndIf
    Cell parentCell = subject.GetParentCell()
    ; Public streets only: homes, inns, barracks and jails are not scanned.
    If !parentCell || parentCell.IsInterior()
        Return None
    EndIf
    Location place = subject.GetCurrentLocation()
    If !place || (houseType && place.HasKeyword(houseType))
        Return None
    EndIf
    ; Direct location tags only. Stables can inherit a city parent while being
    ; outside its walls; following parents would wrongly police the outskirts.
    If place.HasKeyword(cityType) || place.HasKeyword(townType)
        Return place
    EndIf
    Return None
EndFunction

Bool Function Exposed()
    ; Unknown/missing AND state is never assumed to mean naked.
    Bool bareTop = (topless && player.IsInFaction(topless)) || (chest && player.IsInFaction(chest))
    Bool bareBottom = (bottomless && player.IsInFaction(bottomless)) || (genitals && player.IsInFaction(genitals))
    If chastityBra && player.WornHasKeyword(chastityBra)
        bareTop = False
    EndIf
    If chastityBelt && player.WornHasKeyword(chastityBelt)
        bareBottom = False
    EndIf
    Return bareTop || bareBottom
EndFunction

Bool Function SafePlayer()
    If !enabled || !player || !player.Is3DLoaded() || player.IsDead() || player.IsInCombat()
        Return False
    EndIf
    If player.IsBleedingOut() || player.IsInKillMove() || player.GetCurrentScene() || player.GetSitState() != 0
        Return False
    EndIf
    If !Game.IsMovementControlsEnabled() || !Game.IsFightingControlsEnabled()
        Return False
    EndIf
    If (sexScene && player.IsInFaction(sexScene)) || (zazScene && player.IsInFaction(zazScene))
        Return False
    EndIf
    Return True
EndFunction

Bool Function Eligible(Actor guard, Location town)
    If !guard || !town || !guard.IsGuard() || !guard.Is3DLoaded() || guard.IsDead() || guard.IsInCombat()
        Return False
    EndIf
    If guard.IsHostileToActor(player) || guard.GetCurrentScene() || guard.GetSitState() != 0
        Return False
    EndIf
    If guard.GetDistance(player) > radius || Settlement(guard) != town
        Return False
    EndIf
    Return guard.HasLOS(player) && player.IsDetectedBy(guard)
EndFunction

Function CancelWarning()
    phase = 0
    witness = None
    warnedTown = None
    speechTicks = 0
    graceLeft = 0.0
EndFunction

Event OnUpdate()
    If appliedVersion < 2
        DisableNativeNudityFine()
    EndIf
    If Utility.IsInMenuMode()
        RegisterForSingleUpdate(2.0)
        Return
    EndIf
    If !enabled && appliedVersion >= 2
        CancelWarning()
        Return
    EndIf
    Location town = Settlement(player)
    If !SafePlayer() || !town || !Exposed()
        CancelWarning()
        RegisterForSingleUpdate(5.0)
        Return
    EndIf
    If phase > 0
        If warnedTown != town || !Eligible(witness, town)
            CancelWarning()
        ElseIf phase == 2
            graceLeft -= 2.0
            If graceLeft <= 0.0 && witness.GetDialogueTarget() != player
                phase = 3
                speechTicks = 0
                witness.Say(fineTopic)
            EndIf
        Else
            speechTicks += 1
            If speechTicks >= 15
                ; No confirmed speech means no charge.
                CancelWarning()
                nextWarningDay = Utility.GetCurrentGameTime() + 0.01
            EndIf
        EndIf
    ElseIf Utility.GetCurrentGameTime() >= nextWarningDay && warningTopic && fineTopic
        Actor[] loaded = PO3_SKSEFunctions.GetActorsByProcessingLevel(0)
        Actor nearest = None
        Float distance = radius + 1.0
        Int i = 0
        While i < loaded.Length
            Actor candidate = loaded[i]
            If Eligible(candidate, town) && candidate.GetDialogueTarget() != player
                Float range = candidate.GetDistance(player)
                If range < distance
                    nearest = candidate
                    distance = range
                EndIf
            EndIf
            i += 1
        EndWhile
        If nearest
            witness = nearest
            warnedTown = town
            phase = 1
            speechTicks = 0
            witness.Say(warningTopic)
        EndIf
    EndIf
    RegisterForSingleUpdate(2.0)
EndEvent

Function WarningFinished(Actor speaker)
    If phase != 1 || speaker != witness || !SafePlayer() || !Exposed()
        Return
    EndIf
    If Settlement(player) != warnedTown || !Eligible(witness, warnedTown)
        CancelWarning()
        Return
    EndIf
    phase = 2
    graceLeft = graceSeconds
    Debug.Trace("[AHM Public Decency] Guard warning delivered; grace period started.")
EndFunction

Function FineFinished(Actor speaker)
    If phase != 3 || speaker != witness || !SafePlayer() || !Exposed()
        Return
    EndIf
    If Settlement(player) != warnedTown || !Eligible(witness, warnedTown)
        CancelWarning()
        Return
    EndIf
    Faction crime = witness.GetCrimeFaction()
    If crime
        crime.ModCrimeGold(fine, False)
        nextWarningDay = Utility.GetCurrentGameTime() + cooldownHours / 24.0
        Debug.Trace("[AHM Public Decency] Announced settlement nudity fine: " + fine)
    EndIf
    CancelWarning()
EndFunction
