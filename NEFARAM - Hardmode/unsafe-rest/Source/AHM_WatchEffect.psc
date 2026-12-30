Scriptname AHM_WatchEffect extends ActiveMagicEffect

Quest Property ControllerQuest Auto

Event OnEffectStart(Actor target, Actor caster)
    If caster == Game.GetPlayer() && ControllerQuest
        (ControllerQuest as AHM_RestController).AssignWatch(target)
    EndIf
EndEvent
