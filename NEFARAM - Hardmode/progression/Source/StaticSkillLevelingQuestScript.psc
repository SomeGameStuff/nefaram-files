; Signature-compatible quest for the verified ORD profile.
Scriptname StaticSkillLevelingQuestScript extends SKI_QuestBase

Actor Property PlayerRef Auto
String LEVELUP_MENU = "LevelUp Menu"
String CALL_PATH = "_root.LevelUpMenu_mc."
Float STORED_FATIGUE_LEVEL = 9999.0
Int Property PointsLeftAfterLvlUp Auto
GlobalVariable Property SkillLevelupsPerLevel Auto
GlobalVariable Property SkillPointsCap Auto
Int[] Property SkillCaps Auto
Int[] Property LevelingSettings Auto
GlobalVariable Property SkillPointsPerLevel Auto
GlobalVariable Property SkillPointsLevelMultiplier Auto
GlobalVariable Property SkillPointCost0 Auto
GlobalVariable Property SkillPointCost25 Auto
GlobalVariable Property SkillPointCost50 Auto
GlobalVariable Property SkillPointCost75 Auto
_SHFatigueSystem Property SHFatigue Auto
GlobalVariable Property GlobFatigue Auto
GlobalVariable Property SSLDebugEnabled Auto
String[] _TempSkillDiffs

Event OnInit()
    OnGameReload()
EndEvent

Event OnGameReload()
    UnregisterForMenu(LEVELUP_MENU)
    UnregisterForModEvent("SSL_SkillsDistributionCompleted")
    SkillPointsPerLevel.SetValue(0.0)
    SkillPointsLevelMultiplier.SetValue(0.0)
    RestorePractice()
EndEvent

Function RestorePractice()
    ; Only repair zeroes left by the previous quest on a prepared start.
    Float[] rates = new Float[18]
    rates[0] = 6.3 ; OneHanded
    rates[1] = 5.95 ; TwoHanded
    rates[2] = 9.3 ; Marksman
    rates[3] = 8.1 ; Block
    rates[4] = 1.0 ; Smithing
    rates[5] = 3.8 ; HeavyArmor
    rates[6] = 4.0 ; LightArmor
    rates[7] = 4.05 ; Pickpocket
    rates[8] = 45.0 ; Lockpicking
    rates[9] = 9.5 ; Sneak
    rates[10] = 0.75 ; Alchemy
    rates[11] = 0.36 ; Speechcraft
    rates[12] = 3.0 ; Alteration
    rates[13] = 3.15 ; Conjuration
    rates[14] = 1.35 ; Destruction
    rates[15] = 4.6 ; Mysticism
    rates[16] = 2.0 ; Restoration
    rates[17] = 900.0 ; Enchanting
    Int i = 0
    While i < rates.Length
        ActorValueInfo skill = ActorValueInfo.GetActorValueInfoByID(i + 6)
        If skill && skill.GetSkillUseMult() == 0.0
            skill.SetSkillUseMult(rates[i])
        EndIf
        i += 1
    EndWhile
EndFunction

; Keep the public entry points for old registrations and MCM callers.
Event OnMenuOpen(String asMenuName)
EndEvent

Event OnMenuClose(String asMenuName)
EndEvent

Function DisableSkillsLeveling()
    RestorePractice()
EndFunction

Function SaveSkillsDistribution(String eventName, String strArg, Float numArg, Form sender)
EndFunction

Function UpdateSkillCaps()
    If LevelingSettings && LevelingSettings.Length > 2
        LevelingSettings[2] = 0
    EndIf
EndFunction

String Function GetSkillNameById(Int id) Global
    String[] names = new String[18]
    names[0] = "onehanded"
    names[1] = "twohanded"
    names[2] = "marksman"
    names[3] = "block"
    names[4] = "smithing"
    names[5] = "heavyarmor"
    names[6] = "lightarmor"
    names[7] = "pickpocket"
    names[8] = "lockpicking"
    names[9] = "sneak"
    names[10] = "alchemy"
    names[11] = "speechcraft"
    names[12] = "alteration"
    names[13] = "conjuration"
    names[14] = "destruction"
    names[15] = "illusion"
    names[16] = "restoration"
    names[17] = "enchanting"
    If id >= 6 && id < 24
        Return names[id - 6]
    EndIf
    Return ""
EndFunction

Function LogMessage(String asTextToPrint, Int aiSeverity = 0) Global
    Debug.Trace("[AHM Practice] " + asTextToPrint, aiSeverity)
EndFunction

Function LogInfo(String asTextToPrint) Global
    LogMessage(asTextToPrint)
EndFunction

Function LogWarning(String asTextToPrint) Global
    LogMessage(asTextToPrint, 1)
EndFunction

Function LogError(String asTextToPrint) Global
    LogMessage(asTextToPrint, 2)
EndFunction
