Scriptname TIF_AHM_DecencyWarning extends TopicInfo Hidden

Function Fragment_0(ObjectReference akSpeakerRef)
    Quest owner = GetOwningQuest()
    If owner
        AHM_PublicDecency rules = owner.GetAlias(0) as AHM_PublicDecency
        If rules
            rules.WarningFinished(akSpeakerRef as Actor)
        EndIf
    EndIf
EndFunction
