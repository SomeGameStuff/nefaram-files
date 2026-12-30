Scriptname AHM_Interface extends SKI_ConfigBase

Bool showBars = False
Bool showStatus = False
Bool showWidgets = False
Bool openStatusPending = False

String statusMenu = "ShowStats"
String needsMenu = "NeedsWidget"
String effectsMenu = "WidgetActiveEffects"

Event OnConfigInit()
    ModName = "Actually Hard Mode"
    InitializeDisplay()
EndEvent

Function InitializeDisplay()
    openStatusPending = False
    If !Pages || Pages.Length != 3
        Pages = new String[3]
        Pages[0] = "Display"
        Pages[1] = "New Game"
        Pages[2] = "Equipment"
    EndIf
    RegisterForMenu("Journal Menu")
    RegisterForMenu("HUD Menu")
    RegisterForMenu(needsMenu)
    RegisterForMenu(effectsMenu)
    RegisterForMenu(statusMenu)
    ApplyBars()
    RegisterForSingleUpdate(0.8)
EndFunction

Event OnMenuOpen(String menuName)
    If menuName == statusMenu && !showStatus
        PO3_SKSEFunctions.HideMenu(statusMenu)
    ElseIf menuName == "HUD Menu" || menuName == needsMenu || menuName == effectsMenu
        RegisterForSingleUpdate(0.8)
    EndIf
EndEvent

Event OnMenuClose(String menuName)
    If menuName == "Journal Menu"
        RegisterForSingleUpdate(0.3)
    EndIf
EndEvent

Event OnUpdate()
    ApplyWidgets()
    If openStatusPending && !UI.IsMenuOpen("Journal Menu")
        openStatusPending = False
        If showStatus
            PO3_SKSEFunctions.ShowMenu(statusMenu)
        EndIf
    EndIf
EndEvent

Function ApplyBars()
    TrueHUD_MCM widgetConfig = Game.GetFormFromFile(0x800, "TrueHUD.esl") as TrueHUD_MCM
    If !widgetConfig || !MCM.IsInstalled()
        Return
    EndIf
    MCM.SetModSettingBool("TrueHUD", "bEnablePlayerWidget:General", showBars)
    MCM.SetModSettingBool("TrueHUD", "bEnableActorInfoBars:General", showBars)
    MCM.SetModSettingBool("TrueHUD", "bEnableBossBars:General", showBars)
    widgetConfig.OnConfigClose()
EndFunction

Function ApplyWidgets()
    If UI.IsMenuOpen(needsMenu)
        UI.InvokeBool(needsMenu, "_root.setShown", showWidgets)
    EndIf
    If UI.IsMenuOpen(effectsMenu)
        UI.InvokeBool(effectsMenu, "_root.widget.setVisible", showWidgets)
    EndIf
EndFunction

Event OnPageReset(String page)
    If page == "Equipment"
        AHM_InterfacePlayer rules = GetAlias(0) as AHM_InterfacePlayer
        If rules
            AddToggleOptionST("WeaponSupport", "Require support to sheath", rules.IsWeaponSupportEnabled())
        EndIf
        Return
    EndIf
    If page == "New Game"
        Quest unbound = Game.GetFormFromFile(0xD62, "Skyrim Unbound.esp") as Quest
        If !MiscUtil.FileExists("Data/Scripts/AHM_NewGameRules.pex")
            AddTextOptionST("StartMissing", "Starting conditions", "Optional add-on required")
        ElseIf unbound && unbound.GetStage() < 90
            AddToggleOptionST("PrisonerStart", "Start in Whiterun jail", StorageUtil.GetIntValue(Game.GetPlayer(), "AHM.StartInJail", 0) == 1)
        Else
            AddTextOptionST("StartLocked", "Starting location", "Adventure already begun")
        EndIf
        Return
    EndIf
    SetCursorFillMode(TOP_TO_BOTTOM)
    AddToggleOptionST("Bars", "Bars", showBars)
    AddToggleOptionST("Status", "Status", showStatus)
    AddToggleOptionST("Widgets", "Widgets", showWidgets)
    If showStatus
        AddTextOptionST("OpenStatus", "Open character sheet", "After closing MCM")
    EndIf
EndEvent

State Bars
    Event OnSelectST()
        showBars = !showBars
        SetToggleOptionValueST(showBars)
        ApplyBars()
    EndEvent

    Event OnDefaultST()
        showBars = False
        SetToggleOptionValueST(False)
        ApplyBars()
    EndEvent

    Event OnHighlightST()
        SetInfoText("Show the TrueHUD resource, target and boss bars.")
    EndEvent
EndState

State Status
    Event OnSelectST()
        showStatus = !showStatus
        If !showStatus
            openStatusPending = False
        EndIf
        ForcePageReset()
    EndEvent

    Event OnDefaultST()
        showStatus = False
        openStatusPending = False
        ForcePageReset()
    EndEvent

    Event OnHighlightST()
        SetInfoText("Allow the character sheet to be opened from this menu.")
    EndEvent
EndState

State Widgets
    Event OnSelectST()
        showWidgets = !showWidgets
        SetToggleOptionValueST(showWidgets)
        ApplyWidgets()
    EndEvent

    Event OnDefaultST()
        showWidgets = False
        SetToggleOptionValueST(False)
        ApplyWidgets()
    EndEvent

    Event OnHighlightST()
        SetInfoText("Show Needs Widget AIO and STB Active Effects.")
    EndEvent
EndState

State OpenStatus
    Event OnSelectST()
        openStatusPending = showStatus
        If openStatusPending
            SetTextOptionValueST("Queued")
        EndIf
    EndEvent

    Event OnHighlightST()
        SetInfoText("Open the character sheet when you leave the pause menu.")
    EndEvent
EndState
State PrisonerStart
    Event OnSelectST()
        Actor player = Game.GetPlayer()
        Bool jail = StorageUtil.GetIntValue(player, "AHM.StartInJail", 0) == 0
        StorageUtil.SetIntValue(player, "AHM.StartInJail", jail as Int)
        SetToggleOptionValueST(jail)
    EndEvent

    Event OnDefaultST()
        StorageUtil.SetIntValue(Game.GetPlayer(), "AHM.StartInJail", 0)
        SetToggleOptionValueST(False)
    EndEvent

    Event OnHighlightST()
        SetInfoText("Begin in Whiterun jail. Turn this off to start with zero gold on a random outdoor road.")
    EndEvent
EndState

State WeaponSupport
    Event OnSelectST()
        AHM_InterfacePlayer rules = GetAlias(0) as AHM_InterfacePlayer
        If rules
            Bool enabled = !rules.IsWeaponSupportEnabled()
            rules.SetWeaponSupportEnabled(enabled)
            SetToggleOptionValueST(enabled)
        EndIf
    EndEvent

    Event OnDefaultST()
        AHM_InterfacePlayer rules = GetAlias(0) as AHM_InterfacePlayer
        If rules
            rules.SetWeaponSupportEnabled(True)
            SetToggleOptionValueST(True)
        EndIf
    EndEvent

    Event OnHighlightST()
        SetInfoText("Without torso clothing, armor or an approved belt, keep weapons in your hands. Sheathing returns them to inventory. No items are dropped.")
    EndEvent
EndState
