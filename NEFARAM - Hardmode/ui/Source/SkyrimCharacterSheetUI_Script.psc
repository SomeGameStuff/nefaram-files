Scriptname SkyrimCharacterSheetUI_Script extends Quest

Event OnInit()
    Init()
EndEvent

Function Init()
    UnregisterForMenu("InventoryMenu")
    UnregisterForMenu("MagicMenu")
EndFunction

Event OnMenuOpen(String sMenuName)
    ; Ignore an already queued callback from a prepared save.
EndEvent
