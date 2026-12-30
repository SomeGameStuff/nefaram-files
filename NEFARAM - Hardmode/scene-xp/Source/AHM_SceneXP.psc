Scriptname AHM_SceneXP extends ReferenceAlias

Bool ready = False

Event OnInit()
    Initialize()
EndEvent

Event OnPlayerLoadGame()
    Initialize()
EndEvent

Function Initialize()
    ready = False
    RegisterForModEvent("SexExpMcmRegister", "ReconcileRegistration")
    RegisterForMenu("Journal Menu")
    RegisterForModEvent("AnimationStart", "SceneStarted")
    RegisterForSingleUpdate(0.5)
EndFunction

Function RouteEndEvent()
    SexLabExperience adapter = Game.GetFormFromFile(0x803, "SexGrantsExperience.esp") as SexLabExperience
    If adapter && adapter.TheMCM && adapter.SexLab
        ; Keep upstream start/orgasm tracking. Only the awarding callback is routed.
        adapter.UnregisterForModEvent("AnimationEnd")
        RegisterForModEvent("AnimationEnd", "SceneEnded")
        ready = True
    EndIf
EndFunction

Event OnUpdate()
    RouteEndEvent()
    ; A framework reload can re-register its end callback. Reconcile without
    ; replacing its script or changing any stored award/rate configuration.
    RegisterForSingleUpdate(2.0)
EndEvent

Event ReconcileRegistration(String eventName, String strArg, Float numArg, Form sender)
    RegisterForSingleUpdate(0.5)
EndEvent

Event OnMenuClose(String menuName)
    If menuName == "Journal Menu"
        RegisterForSingleUpdate(0.5)
    EndIf
EndEvent

Event SceneEnded(String eventName, String strArg, Float numArg, Form sender)
    If !ready
        Return
    EndIf
    SexLabExperience adapter = Game.GetFormFromFile(0x803, "SexGrantsExperience.esp") as SexLabExperience
    SexLabFramework framework = Game.GetFormFromFile(0xD62, "SexLab.esm") as SexLabFramework
    SexExpMCM menu = Game.GetFormFromFile(0x800, "SexGrantsExperience.esp") as SexExpMCM
    If !adapter || !framework || !menu
        Return
    EndIf
    ; Leave the upstream loss calculation, cap, cooldown and orgasm checks intact.
    ; The only permitted upstream grant is a configured positive-rate loss.
    Int threadId = strArg as Int
    If menu.SLE_ExpLoss && menu.SLE_ExpLoss_Mult > 0.0 && menu.SLE_No_Match >= 0.0 && framework.IsVictim(threadId, GetActorReference())
        adapter.OnSexLabEnd(eventName, strArg, numArg, sender)
    EndIf
EndEvent

Event SceneStarted(String eventName, String strArg, Float numArg, Form sender)
    RouteEndEvent()
EndEvent
