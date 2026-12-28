Scriptname SKI_ConfigBase extends Quest

Int Property TOP_TO_BOTTOM = 2 AutoReadOnly
String Property ModName Auto
String[] Property Pages Auto

Event OnConfigInit()
EndEvent
Event OnPageReset(String page)
EndEvent
Event OnSelectST()
EndEvent
Event OnDefaultST()
EndEvent
Event OnHighlightST()
EndEvent

Function SetCursorFillMode(Int mode)
EndFunction
Int Function AddToggleOptionST(String stateName, String text, Bool value, Int flags = 0)
    Return 0
EndFunction
Int Function AddTextOptionST(String stateName, String text, String value, Int flags = 0)
    Return 0
EndFunction
Function SetToggleOptionValueST(Bool value, Bool noUpdate = False, String stateName = "")
EndFunction
Function SetTextOptionValueST(String value, Bool noUpdate = False, String stateName = "")
EndFunction
Function SetInfoText(String text)
EndFunction
Function ForcePageReset()
EndFunction
