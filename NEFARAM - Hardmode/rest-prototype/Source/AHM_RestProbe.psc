Scriptname AHM_RestProbe extends Quest

; Diagnostic only: no gameplay changes. Run on a copied save with Papyrus logging.
Float menuOpenedAt
Float sleepStartedAt
Bool menuOpen
Bool sleeping

Event OnInit()
    Initialize()
EndEvent

Function Initialize()
    RegisterForSleep()
    RegisterForMenu("Sleep/Wait Menu")
    Debug.Trace("[AHM RestProbe] registered")
EndFunction

Event OnMenuOpen(String menuName)
    menuOpenedAt = Utility.GetCurrentGameTime()
    menuOpen = True
    Debug.Trace("[AHM RestProbe] menu open time=" + menuOpenedAt + " cell=" + Game.GetPlayer().GetParentCell() + " location=" + Game.GetPlayer().GetCurrentLocation())
EndEvent

Event OnMenuClose(String menuName)
    Float now = Utility.GetCurrentGameTime()
    Debug.Trace("[AHM RestProbe] menu close time=" + now + " hours=" + ((now - menuOpenedAt) * 24.0) + " menuOpen=" + menuOpen + " sleeping=" + sleeping + " cell=" + Game.GetPlayer().GetParentCell())
    menuOpen = False
EndEvent

Event OnSleepStart(Float startTime, Float desiredEndTime)
    sleepStartedAt = Utility.GetCurrentGameTime()
    sleeping = True
    Debug.Trace("[AHM RestProbe] sleep start actual=" + sleepStartedAt + " eventStart=" + startTime + " desiredEnd=" + desiredEndTime + " menuOpen=" + menuOpen + " cell=" + Game.GetPlayer().GetParentCell())
EndEvent

Event OnSleepStop(Bool interrupted)
    Float now = Utility.GetCurrentGameTime()
    Debug.Trace("[AHM RestProbe] sleep stop time=" + now + " hours=" + ((now - sleepStartedAt) * 24.0) + " interrupted=" + interrupted + " sleeping=" + sleeping + " menuOpen=" + menuOpen + " cell=" + Game.GetPlayer().GetParentCell())
    sleeping = False
EndEvent
