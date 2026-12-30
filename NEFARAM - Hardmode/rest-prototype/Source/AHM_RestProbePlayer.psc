Scriptname AHM_RestProbePlayer extends ReferenceAlias

Event OnPlayerLoadGame()
    (GetOwningQuest() as AHM_RestProbe).Initialize()
EndEvent
