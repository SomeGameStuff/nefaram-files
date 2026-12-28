Scriptname AHM_RestController extends Quest

; Saved state. Survival is a uniform threshold expressed as survival probability.
Float survival = 1.0
Float threshold = 0.0
Float protectedUntil = 0.0
Float openedAt
Cell openedCell
Location openedLocation
Bool sessionOpen = False
Bool menuClosed = False
Bool sleepSeen = False
Bool sleeping = False
Bool interrupted = False
Bool processing = False
Sound Property WarningSound Auto
Activator Property Purse Auto
ObjectReference stolenPurse
Int stolenGold
Float closedAt
Float sleptFrom
Float sleptUntil
Int openedArea
Int pendingKind
Spell Property WatchPower Auto
Actor watcher
Actor sessionWatcher
ObjectReference sessionTent
Float campUntil
Actor pendingHostile
Cell pendingCell
Location pendingLocation
ObjectReference rentalBed

Event OnInit()
    Initialize()
EndEvent

Function Initialize()
    RegisterForSleep()
    RegisterForMenu("Sleep/Wait Menu")
    Acheron.RegisterForActorDefeated(Self)
    Acheron.RegisterForActorRescued(Self)
    If WatchPower && !Game.GetPlayer().HasSpell(WatchPower)
        Game.GetPlayer().AddSpell(WatchPower, False)
    EndIf
    If threshold <= 0.0 || threshold >= 1.0
        ResetThreshold()
    EndIf
    ; Never replay a partially observed menu after reload.
    sessionOpen = False
    sleeping = False
    processing = False
    pendingHostile = None
    UnregisterForUpdate()
EndFunction

Function ResetThreshold()
    threshold = Utility.RandomFloat(0.000001, 0.999999)
    survival = 1.0
EndFunction

Event OnActorDefeated(Actor victim)
    If victim == Game.GetPlayer()
        ProtectAfterDefeat()
    EndIf
EndEvent

Event OnActorRescued(Actor victim)
    If victim == Game.GetPlayer()
        ProtectAfterDefeat()
    EndIf
EndEvent

Function ProtectAfterDefeat()
    Float untilTime = Utility.GetCurrentGameTime() + 1.0
    If untilTime > protectedUntil
        protectedUntil = untilTime
    EndIf
    sessionOpen = False
    pendingHostile = None
EndFunction

Event OnMenuOpen(String menuName)
    ; A new rest cancels an attack that has not started yet.
    pendingHostile = None
    If sessionOpen || processing || !SafeToStart()
        Return
    EndIf
    Actor player = Game.GetPlayer()
    openedAt = Utility.GetCurrentGameTime()
    openedCell = player.GetParentCell()
    openedLocation = player.GetCurrentLocation()
    openedArea = AreaType(openedLocation)
    SnapshotCamp(player)
    rentalBed = FindRentedBed(player)
    sessionWatcher = None
    If CanWatch(watcher)
        sessionWatcher = watcher
    EndIf
    sessionOpen = True
    menuClosed = False
    sleepSeen = False
    sleeping = False
    interrupted = False
EndEvent

Event OnSleepStart(Float startTime, Float desiredEndTime)
    If sessionOpen
        sleptFrom = startTime
        sleepSeen = True
        sleeping = True
    EndIf
EndEvent

Event OnSleepStop(Bool wasInterrupted)
    If sessionOpen && sleepSeen
        sleeping = False
        sleptUntil = Utility.GetCurrentGameTime()
        interrupted = wasInterrupted
        If menuClosed
            RegisterForSingleUpdate(3.0)
        EndIf
    EndIf
EndEvent

Event OnMenuClose(String menuName)
    If sessionOpen
        closedAt = Utility.GetCurrentGameTime()
        menuClosed = True
        RegisterForSingleUpdate(3.0)
    EndIf
EndEvent

Event OnUpdate()
    Actor player = Game.GetPlayer()
    If pendingHostile
        Actor hostile = pendingHostile
        pendingHostile = None
        If SafeToStart() && pendingCell == player.GetParentCell() && pendingLocation == player.GetCurrentLocation() && EligibleHostile(hostile, pendingKind)
            hostile.StartCombat(player)
        EndIf
        Return
    EndIf
    If !sessionOpen || !menuClosed || processing
        Return
    EndIf
    If sleeping || UI.IsMenuOpen("Sleep/Wait Menu")
        RegisterForSingleUpdate(3.0)
        Return
    EndIf
    processing = True
    sessionOpen = False
    If !interrupted && openedCell == player.GetParentCell() && openedLocation == player.GetCurrentLocation() && SafeToStart()
        ResolveRest(player)
    EndIf
    processing = False
EndEvent

Function ResolveRest(Actor player)
    Float start = openedAt
    Float finish = closedAt
    Float modifier = 0.5
    If sleepSeen
        start = sleptFrom
        finish = sleptUntil
        modifier = 1.0
    EndIf
    ; A canceled wait advances the clock slightly. Skyrim waits in whole hours.
    If (finish - start) * 24.0 < 0.5
        Return
    EndIf
    If rentalBed && rentalBed.GetActorOwner() == player.GetActorBase()
        Return
    EndIf
    Float rate = ClassifyRate(player)
    If rate <= 0.0 || finish <= protectedUntil
        Return
    EndIf
    If start < protectedUntil
        start = protectedUntil
    EndIf
    Bool guarded = sessionWatcher && sessionWatcher == watcher && CanWatch(sessionWatcher)
    If guarded
        modifier *= 0.5
    EndIf
    If rate == 0.04 && sessionTent && !sessionTent.IsDisabled() && campUntil > start
        Float campEnd = campUntil
        If campEnd > finish
            campEnd = finish
        EndIf
        survival *= Math.Pow(1.0 - (0.015 * modifier), (campEnd - start) * 24.0)
        start = campEnd
    EndIf
    survival *= Math.Pow(1.0 - (rate * modifier), (finish - start) * 24.0)
    If survival <= threshold
        ResetThreshold()
        protectedUntil = finish + 0.25
        DispatchEncounter(player, guarded)
    EndIf
EndFunction

ObjectReference Function FindRentedBed(Actor player)
    Location loc = player.GetCurrentLocation()
    Keyword inn = Game.GetFormFromFile(0x1CB87, "Skyrim.esm") as Keyword
    If !loc || !loc.HasKeyword(inn)
        Return None
    EndIf
    Actor[] loaded = PO3_SKSEFunctions.GetActorsByProcessingLevel(0)
    If !loaded
        Return None
    EndIf
    Int i = 0
    While i < loaded.Length
        RentRoomScript keeper = loaded[i] as RentRoomScript
        If keeper && keeper.Bed && !keeper.Bed.IsDisabled() && keeper.Bed.GetParentCell() == player.GetParentCell() && keeper.Bed.GetDistance(player) <= 600.0 && keeper.Bed.GetActorOwner() == player.GetActorBase()
            Return keeper.Bed
        EndIf
        i += 1
    EndWhile
    Return None
EndFunction

Function DispatchEncounter(Actor player, Bool guarded)
    Int area = AreaType(player.GetCurrentLocation())
    Int roll = Utility.RandomInt(0, 99)
    ; 0 = warning, 1 = predator, 2 = bandit, 3 = patrol, 4 = theft.
    Int kind = 0
    If area == 0 && roll >= 70
        kind = 4
    ElseIf area == 1
        If roll >= 80
            kind = 2
        ElseIf roll >= 45
            kind = 1
        ElseIf roll >= 25
            kind = 4
        EndIf
    ElseIf area == 2
        If roll >= 85 && sleepSeen && !guarded
            ; A capture attempt starts with a confrontation. Acheron owns any defeat.
            kind = 2
        ElseIf roll >= 35 && roll < 85
            kind = 2
        ElseIf roll >= 15 && roll < 35
            kind = 4
        EndIf
    ElseIf area == 3 && roll >= 20
        kind = 1
    ElseIf area == 4 && roll >= 30
        kind = 3
    EndIf
    WarningSound.Play(player)
    If kind == 0 || (player.IsInInterior() && area <= 1)
        Return
    EndIf
    Actor found = FindHostile(kind)
    If !found || !SafeToStart()
        Return
    EndIf
    If kind == 4
        AttemptTheft(player, found)
        Return
    EndIf
    pendingKind = kind
    pendingCell = player.GetParentCell()
    pendingLocation = player.GetCurrentLocation()
    pendingHostile = found
    RegisterForSingleUpdate(5.0)
EndFunction

Function AttemptTheft(Actor player, Actor thief)
    ; Transfer a small amount into one recoverable purse. Leave at least 50 gold.
    If stolenPurse || stolenGold > 0
        Return
    EndIf
    Form gold = Game.GetFormFromFile(0xF, "Skyrim.esm")
    Int amount = player.GetItemCount(gold) - 50
    If amount <= 0
        Return
    EndIf
    If amount > 25
        amount = 25
    EndIf
    stolenPurse = thief.PlaceAtMe(Purse, 1, True)
    If stolenPurse
        stolenGold = amount
        player.RemoveItem(gold, amount, True)
        Debug.Notification("A thief dropped your purse nearby.")
    EndIf
EndFunction

Function RecoverPurse(ObjectReference bag)
    If !bag || bag != stolenPurse || stolenGold <= 0
        Return
    EndIf
    Int amount = stolenGold
    stolenGold = 0
    stolenPurse = None
    Game.GetPlayer().AddItem(Game.GetFormFromFile(0xF, "Skyrim.esm"), amount)
    bag.Disable()
    bag.Delete()
EndFunction

Actor Function FindHostile(Int kind)
    Actor[] loaded = PO3_SKSEFunctions.GetActorsByProcessingLevel(0)
    If !loaded
        Return None
    EndIf
    Int i = 0
    While i < loaded.Length
        Actor candidate = loaded[i]
        If EligibleHostile(candidate, kind)
            Return candidate
        EndIf
        i += 1
    EndWhile
    Return None
EndFunction

Bool Function EligibleHostile(Actor candidate, Int kind)
    Actor player = Game.GetPlayer()
    If !candidate || candidate == player || candidate.IsDead() || candidate.IsDisabled() || !candidate.Is3DLoaded() || candidate.IsPlayerTeammate() || candidate.IsEssential() || candidate.IsChild() || candidate.GetCurrentScene() || candidate.IsInCombat() || candidate.IsBleedingOut() || candidate.GetDialogueTarget() || Acheron.IsDefeated(candidate) || Acheron.IsPacified(candidate)
        Return False
    EndIf
    Float distance = candidate.GetDistance(player)
    If distance < 1000.0 || distance > 3000.0 || !candidate.HasLOS(player)
        Return False
    EndIf
    If kind == 4
        Faction thieves = Game.GetFormFromFile(0x23EEC, "Skyrim.esm") as Faction
        Return candidate.GetParentCell() == player.GetParentCell() && thieves && candidate.IsInFaction(thieves)
    EndIf
    If !candidate.IsHostileToActor(player)
        Return False
    EndIf
    If kind == 3
        Location loc = player.GetCurrentLocation()
        Return (loc.HasKeyword(Game.GetFormFromFile(0x130E2, "Skyrim.esm") as Keyword) && candidate.HasKeyword(Game.GetFormFromFile(0x13796, "Skyrim.esm") as Keyword)) || (loc.HasKeyword(Game.GetFormFromFile(0x130E3, "Skyrim.esm") as Keyword) && candidate.HasKeyword(Game.GetFormFromFile(0x1397A, "Skyrim.esm") as Keyword))
    EndIf
    If kind == 1
        Race species = candidate.GetRace()
        Return species == (Game.GetFormFromFile(0x1320A, "Skyrim.esm") as Race) || species == (Game.GetFormFromFile(0x131E7, "Skyrim.esm") as Race) || species == (Game.GetFormFromFile(0x131E8, "Skyrim.esm") as Race) || species == (Game.GetFormFromFile(0x131E9, "Skyrim.esm") as Race) || species == (Game.GetFormFromFile(0x13200, "Skyrim.esm") as Race) || species == (Game.GetFormFromFile(0x13202, "Skyrim.esm") as Race)
    EndIf
    Faction bandits = Game.GetFormFromFile(0x1BCC0, "Skyrim.esm") as Faction
    Return bandits && candidate.IsInFaction(bandits)
EndFunction

Int Function AreaType(Location loc)
    If !loc
        Return 1
    EndIf
    Keyword dungeon = Game.GetFormFromFile(0x130DB, "Skyrim.esm") as Keyword
    Keyword bandits = Game.GetFormFromFile(0x130DF, "Skyrim.esm") as Keyword
    Keyword den = Game.GetFormFromFile(0x130DE, "Skyrim.esm") as Keyword
    Keyword city = Game.GetFormFromFile(0x13168, "Skyrim.esm") as Keyword
    Keyword town = Game.GetFormFromFile(0x13166, "Skyrim.esm") as Keyword
    Keyword settlement = Game.GetFormFromFile(0x13167, "Skyrim.esm") as Keyword
    Keyword stables = Game.GetFormFromFile(0x14CAD, "Unofficial Skyrim Modders Patch.esp") as Keyword
    If (loc.HasKeyword(bandits) || loc.HasKeyword(den) || loc.HasKeyword(dungeon)) && loc.IsCleared()
        Return 1
    ElseIf loc.HasKeyword(bandits) && !loc.IsCleared()
        Return 2
    ElseIf loc.HasKeyword(den) && !loc.IsCleared()
        Return 3
    ElseIf loc.HasKeyword(dungeon) && !loc.IsCleared()
        Return 4
    ElseIf loc.HasKeyword(city) || loc.HasKeyword(town) || loc.HasKeyword(settlement) || (stables && loc.HasKeyword(stables))
        Return 0
    EndIf
    Return 1
EndFunction

Function SnapshotCamp(Actor player)
    sessionTent = None
    campUntil = 0.0
    CampfireAPI api = Game.GetFormFromFile(0x24095, "Campfire.esm") as CampfireAPI
    If !api || !api.CurrentTent || !api.LastUsedCampfire || !api.isCampfireTentNoShelter
        Return
    EndIf
    ObjectReference tent = api.CurrentTent
    CampCampfire fire = api.LastUsedCampfire as CampCampfire
    If !fire || fire.IsDisabled() || tent.IsDisabled() || tent.GetDistance(player) > 500.0 || fire.GetDistance(player) > 1000.0 || tent.GetBaseObject().HasKeyword(api.isCampfireTentNoShelter) || fire.campfire_stage != 2
        Return
    EndIf
    Float remaining = fire.GetRemainingDisplayTime()
    If remaining > 0.0
        sessionTent = tent
        campUntil = openedAt + (remaining / 24.0)
    EndIf
EndFunction

Function AssignWatch(Actor candidate)
    If candidate == watcher && candidate != None
        watcher = None
        Debug.Notification("Your companion is no longer keeping watch.")
    ElseIf CanWatch(candidate)
        watcher = candidate
        Debug.Notification("Your companion will keep watch when you rest nearby.")
    Else
        Debug.Notification("This companion cannot keep watch right now.")
    EndIf
EndFunction

Bool Function CanWatch(Actor candidate)
    If !candidate || candidate == Game.GetPlayer() || !candidate.Is3DLoaded() || candidate.IsDisabled() || candidate.IsDead() || candidate.IsBleedingOut() || candidate.IsInCombat() || candidate.GetCurrentScene() || candidate.GetSleepState() != 0 || !candidate.IsPlayerTeammate()
        Return False
    EndIf
    If candidate.GetDistance(Game.GetPlayer()) > 1000.0 || candidate.GetActorValuePercentage("Health") < 0.5 || Acheron.IsDefeated(candidate) || Acheron.IsPacified(candidate)
        Return False
    EndIf
    ; Only the verified Devious Followers agreement holder counts as paid.
    Quest agreement = Game.GetFormFromFile(0xD62, "DeviousFollowers.esp") as Quest
    GlobalVariable enabled = Game.GetFormFromFile(0xC54B, "DeviousFollowers.esp") as GlobalVariable
    GlobalVariable daily = Game.GetFormFromFile(0xC547, "DeviousFollowers.esp") as GlobalVariable
    If !agreement || !agreement.IsRunning() || !enabled || enabled.GetValueInt() == 0 || !daily || daily.GetValue() <= 0.0
        Return False
    EndIf
    Int stage = agreement.GetStage()
    If stage < 10 || stage >= 98
        Return False
    EndIf
    ReferenceAlias leader = agreement.GetAlias(1) as ReferenceAlias
    Return leader && leader.GetActorRef() == candidate
EndFunction

Bool Function SafeToStart()
    Actor player = Game.GetPlayer()
    If !player || player.IsDead() || player.IsBleedingOut() || player.IsInCombat() || player.IsInKillMove() || player.IsOnMount() || player.GetDialogueTarget() || player.GetCurrentScene() || Acheron.IsDefeated(player) || Acheron.IsPacified(player)
        Return False
    EndIf
    Return Game.IsMovementControlsEnabled() && Game.IsFightingControlsEnabled() && Game.IsMenuControlsEnabled()
EndFunction

Float Function ClassifyRate(Actor player)
    Location loc = player.GetCurrentLocation()
    Cell playerCell = player.GetParentCell()
    Faction playerFaction = Game.GetFormFromFile(0xDB1, "Skyrim.esm") as Faction
    If player.IsInInterior() && playerCell && (playerCell.GetActorOwner() == player.GetActorBase() || (playerFaction && playerCell.GetFactionOwner() == playerFaction))
        Return 0.0
    EndIf
    If loc && loc.HasKeyword(Game.GetFormFromFile(0x1CD59, "Skyrim.esm") as Keyword)
        Return 0.0
    EndIf
    If openedArea == 0
        Return 0.005
    ElseIf openedArea >= 2
        Return 0.08
    EndIf
    Return 0.04
EndFunction
