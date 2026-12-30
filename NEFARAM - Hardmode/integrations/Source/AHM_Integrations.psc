Scriptname AHM_Integrations extends ReferenceAlias

Bool startArmed = False
Bool startCompleted = False
Int baselineFrames = 0

Event OnInit()
    Initialize()
EndEvent

Event OnPlayerLoadGame()
    Initialize()
EndEvent

Event OnLocationChange(Location oldLocation, Location newLocation)
    ; Temporary placed references may not exist until their cell loads.
    RegisterForSingleUpdate(1.0)
EndEvent

Event OnMenuClose(String menuName)
    If menuName == "Journal Menu"
        RegisterForSingleUpdate(1.0)
    EndIf
EndEvent

Function Initialize()
    RegisterForMenu("Journal Menu")
    RegisterForModEvent("SkyrimUnbound_OnAdventureBegun", "AdventureBegun")
    RegisterForModEvent("SkyrimUnbound_OnControlsEnabledAfterRaceMenu", "ApplyStartChoices")
    RegisterForSingleUpdate(1.0)
EndFunction

Bool Function Selected(String module)
    Return MiscUtil.FileExists("Data/SKSE/Plugins/ActuallyHardMode/" + module + ".json")
EndFunction

Event OnUpdate()
    If Utility.IsInMenuMode()
        RegisterForSingleUpdate(1.0)
        Return
    EndIf
    ApplySettings()
    PrepareStart()
    ; Retry initialization while the setup room/framework MCMs initialize.
    baselineFrames += 1
    If (startArmed && !startCompleted) || baselineFrames < 15
        RegisterForSingleUpdate(2.0)
    EndIf
EndEvent

Function ApplySettings()
    If Game.IsPluginInstalled("AHM_FollowerTerms.esp")
        GlobalVariable extra = Game.GetFormFromFile(0x24F7B, "DeviousFollowers.esp") as GlobalVariable
        GlobalVariable discount = Game.GetFormFromFile(0x231897, "DeviousFollowers.esp") as GlobalVariable
        If extra && discount
            extra.SetValue(150.0)
            discount.SetValue(0.5)
        EndIf
    EndIf
    If Selected("CombatGear")
        AcheronMCM menu = Game.GetFormFromFile(0x800, "Acheron.esm") as AcheronMCM
        If menu
            menu.SetSettingFloat("fStripChance", 3.0)
            menu.SetSettingFloat("fStripDestroy", 0.0)
            menu.SetSettingBool("bStripDrop", False)
        EndIf
    EndIf
    If Selected("Experience") && MiscUtil.FileExists("Data/SKSE/Plugins/Experience.dll")
        ; Experience's API is keyed by setting name, independent of INI sections.
        Experience.SetSettingBool("bEnableReading", False)
        Experience.SetSettingBool("bEnableSkillXP", False)
        Experience.SetSettingInt("iXPQuestObjectives", 0)
        Experience.SetSettingFloat("fKillingMult", 0.5)
        Experience.SetSettingFloat("fDamageThreshold", 0.25)
        String[] categories = StringUtil.Split("Default|City|Town|Settlement|Cave|Camp|Fort|NordicRuin|DwemerRuin|Shipwreck|Grove|Landmark|DragonLair|Farm|WoodMill|Mine|MilitaryCamp|Doomstone|WheatMill|Smelter|Stable|ImperialTower|Clearing|Pass|Altar|Rock|Lighthouse|OrcStronghold|GiantCamp|Shack|NordicTower|NordicDwelling|Docks|DaedricShrine|Castle|MiraakTemple|StandingStone|TelvanniTower|CastleKarstaag", "|")
        Int i = 0
        While i < categories.Length
            Experience.SetSettingInt("iXPDisc" + categories[i], 0)
            i += 1
        EndWhile
    EndIf
    If Selected("Dragonsreach")
        DisableCollars()
    EndIf
EndFunction

Function DisableCollars()
    If !Game.IsPluginInstalled("paradise_halls_farengars_study.esp")
        Return
    EndIf
    Int[] references = new Int[6]
    references[0] = 0xD67
    references[1] = 0xD68
    references[2] = 0xD69
    references[3] = 0xD71
    references[4] = 0xD65
    references[5] = 0xD66
    Int count = JsonUtil.GetIntValue("../ActuallyHardMode/Dragonsreach", "includeblanks", 1) * 2 + 4
    If count != 4 && count != 6
        count = 6
    EndIf
    Int i = 0
    While i < count
        ObjectReference placed = Game.GetFormFromFile(references[i], "paradise_halls_farengars_study.esp") as ObjectReference
        Form expected
        If i < 4
            expected = Game.GetFormFromFile(0xBC5FC8, "DiaryOfMine.esm")
        Else
            expected = Game.GetFormFromFile(0xC815DA, "DiaryOfMine.esm")
        EndIf
        If placed && expected && placed.GetBaseObject() == expected && !placed.IsDisabled()
            ; Known placed references only. Never delete or remove inventory items.
            placed.DisableNoWait()
        EndIf
        i += 1
    EndWhile
EndFunction

Function PrepareStart()
    If !Selected("StartingConditions") || startCompleted
        Return
    EndIf
    SkyrimUnboundQuestScript start = Game.GetFormFromFile(0xD62, "Skyrim Unbound.esp") as SkyrimUnboundQuestScript
    If !start
        Return
    EndIf
    If start.GetStage() >= 100
        If startArmed
            CompleteDeparture()
        Else
            ; Installing into an established game must never clear earned property.
            startCompleted = True
        EndIf
        Return
    EndIf
    If !start.IsFullyInitialized || !start.SkyrimUnboundModules
        Return
    EndIf
    AHM_StartModule module = Game.GetFormFromFile(0x801, "AHM_Integrations.esp") as AHM_StartModule
    If module
        If !start.SkyrimUnboundModules.HasForm(module)
            start.SkyrimUnboundModules.AddForm(module)
        EndIf
        startArmed = True
        module.ApplyChoices()
    EndIf
EndFunction

Event ApplyStartChoices(String eventName, String strArg, Float numArg, Form sender)
    PrepareStart()
EndEvent

Event AdventureBegun(String eventName, String strArg, Float numArg, Form sender)
    If startArmed && !startCompleted
        CompleteDeparture()
    EndIf
EndEvent

Function CompleteDeparture()
    AHM_StartModule module = Game.GetFormFromFile(0x801, "AHM_Integrations.esp") as AHM_StartModule
    If module
        module.ClearDeparture()
    EndIf
    startCompleted = True
    Debug.Trace("[AHM] Independent departure integration completed once.")
EndFunction
