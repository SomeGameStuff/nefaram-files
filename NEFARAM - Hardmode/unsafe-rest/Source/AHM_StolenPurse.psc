Scriptname AHM_StolenPurse extends ObjectReference

Quest Property ControllerQuest Auto

Event OnActivate(ObjectReference user)
    If user == Game.GetPlayer() && ControllerQuest
        (ControllerQuest as AHM_RestController).RecoverPurse(Self)
    EndIf
EndEvent
