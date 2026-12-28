Scriptname AHM_InterfacePlayer extends ReferenceAlias

Event OnPlayerLoadGame()
    AHM_Interface display = GetOwningQuest() as AHM_Interface
    If display
        display.InitializeDisplay()
    EndIf
EndEvent
