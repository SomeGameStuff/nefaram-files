Scriptname AHM_FollowerTerms extends ReferenceAlias

Event OnInit()
    ApplyTerms()
EndEvent

Event OnPlayerLoadGame()
    ApplyTerms()
EndEvent

Function ApplyTerms()
    GlobalVariable extra = Game.GetFormFromFile(0x24F7B, "DeviousFollowers.esp") as GlobalVariable
    GlobalVariable discount = Game.GetFormFromFile(0x231897, "DeviousFollowers.esp") as GlobalVariable
    If extra && discount
        extra.SetValue(150.0)
        discount.SetValue(0.5)
    EndIf
EndFunction
