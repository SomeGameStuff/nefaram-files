Scriptname AHM_StartModule extends SkyrimUnboundModule

SkyrimUnboundQuestScript Function Controller()
    Return Game.GetFormFromFile(0xD62, "Skyrim Unbound.esp") as SkyrimUnboundQuestScript
EndFunction

Function ApplyChoices()
    SkyrimUnboundQuestScript start = Controller()
    If start && start.GetStage() < 100 && start.Inventory
        start.Inventory.ChoiceGold = 0
        start.Inventory.ChoiceSpellsMode = 1
    EndIf
EndFunction

Function BeforeLoadingAddons()
    ApplyChoices()
EndFunction

Function AfterLoadingAddons()
    ApplyChoices()
EndFunction

Bool Function LoadPreset(String fileName)
    ApplyChoices()
    Return True
EndFunction

Function BeforeTeleportation()
    ApplyChoices()
    SkyrimUnboundQuestScript start = Controller()
    If start && start.Locations
        AHM_NewGameRules.ChooseDeparture(start.Locations, Game.GetPlayer())
    EndIf
    ClearDeparture()
EndFunction

Function AfterTeleportation()
    ClearDeparture()
EndFunction

Function ClearDeparture()
    Actor player = Game.GetPlayer()
    AHM_NewGameRules.ClearStartingGold(player, None)
    AHM_NewGameRules.ClearStartingSpells(player)
EndFunction
