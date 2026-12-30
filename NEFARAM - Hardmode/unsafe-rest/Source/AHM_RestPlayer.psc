Scriptname AHM_RestPlayer extends ReferenceAlias

Event OnPlayerLoadGame()
    (GetOwningQuest() as AHM_RestController).Initialize()
EndEvent
