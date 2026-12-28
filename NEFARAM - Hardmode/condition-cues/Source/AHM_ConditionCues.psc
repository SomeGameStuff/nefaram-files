Scriptname AHM_ConditionCues extends ReferenceAlias

; Mark an effect once per continuous application. Queue briefly applied effects
; for the same presentation path as persisted effects found after a load.
Form[] seen
Form[] pending
MagicEffect[] stageEffects
GlobalVariable sunHelmSounds
Sound[] maleCues
Sound[] femaleCues
Float[] lastCueAt
GlobalVariable coldVisuals
Float nextCueAt
Bool initialized

Event OnInit()
    Initialize()
EndEvent

Event OnPlayerLoadGame()
    Initialize()
EndEvent

Function Initialize()
    initialized = False
    UnregisterForUpdate()
    seen = PapyrusUtil.FormArray(0)
    pending = PapyrusUtil.FormArray(0)
    stageEffects = new MagicEffect[21]
    BindSunHelm()
    BindWithdrawal()
    BindSounds()
    lastCueAt = new Float[6]
    nextCueAt = Utility.GetCurrentRealTime()
    initialized = True
    Debug.Trace("[AHM Condition Cues] Player alias initialized.")
    RegisterForSingleUpdate(2.5)
EndFunction

Function BindSunHelm()
    String plugin = "SunHelmSurvival.esp"
    coldVisuals = Game.GetFormFromFile(0x82712A, plugin) as GlobalVariable
    sunHelmSounds = Game.GetFormFromFile(0x7DB221, plugin) as GlobalVariable
    GlobalVariable messages = Game.GetFormFromFile(0x23E9D, plugin) as GlobalVariable
    If messages
        messages.SetValue(0.0)
    EndIf
    stageEffects[0] = Game.GetFormFromFile(0x17C50, plugin) as MagicEffect
    stageEffects[1] = Game.GetFormFromFile(0x17C51, plugin) as MagicEffect
    stageEffects[2] = Game.GetFormFromFile(0x17C52, plugin) as MagicEffect
    stageEffects[3] = Game.GetFormFromFile(0x17C53, plugin) as MagicEffect
    stageEffects[4] = Game.GetFormFromFile(0x5C47A, plugin) as MagicEffect
    stageEffects[5] = Game.GetFormFromFile(0x5C47B, plugin) as MagicEffect
    stageEffects[6] = Game.GetFormFromFile(0x5C47C, plugin) as MagicEffect
    stageEffects[7] = Game.GetFormFromFile(0x5C47D, plugin) as MagicEffect
    stageEffects[8] = Game.GetFormFromFile(0x21E34, plugin) as MagicEffect
    stageEffects[9] = Game.GetFormFromFile(0x21E35, plugin) as MagicEffect
    stageEffects[10] = Game.GetFormFromFile(0x21E36, plugin) as MagicEffect
    stageEffects[11] = Game.GetFormFromFile(0x21E37, plugin) as MagicEffect
    stageEffects[12] = Game.GetFormFromFile(0x6ED2F4, plugin) as MagicEffect
    stageEffects[13] = Game.GetFormFromFile(0x6ED2F5, plugin) as MagicEffect
    stageEffects[14] = Game.GetFormFromFile(0x6ED2F6, plugin) as MagicEffect
    stageEffects[15] = Game.GetFormFromFile(0x6ED2F7, plugin) as MagicEffect
    stageEffects[16] = Game.GetFormFromFile(0xA7768F, plugin) as MagicEffect
EndFunction

Function BindWithdrawal()
    String plugin = "SL Survival.esp"
    stageEffects[17] = Game.GetFormFromFile(0x97F99, plugin) as MagicEffect
    stageEffects[18] = Game.GetFormFromFile(0x97F9A, plugin) as MagicEffect
    stageEffects[19] = Game.GetFormFromFile(0x97F9B, plugin) as MagicEffect
    stageEffects[20] = Game.GetFormFromFile(0x97F9C, plugin) as MagicEffect
EndFunction

Function BindSounds()
    ; Cue slots follow hunger, thirst, fatigue, cold, withdrawal and other effects.
    String sunHelm = "SunHelmSurvival.esp"
    String survival = "ccqdrsse001-survivalmode.esl"
    String devices = "Devious Devices - Contraptions.esm"
    maleCues = new Sound[6]
    femaleCues = new Sound[6]
    maleCues[0] = Game.GetFormFromFile(0x1035B5, sunHelm) as Sound
    femaleCues[0] = maleCues[0]
    maleCues[1] = Game.GetFormFromFile(0x1035B7, sunHelm) as Sound
    femaleCues[1] = Game.GetFormFromFile(0x1035B6, sunHelm) as Sound
    maleCues[2] = Game.GetFormFromFile(0x1035B4, sunHelm) as Sound
    femaleCues[2] = Game.GetFormFromFile(0x1035B3, sunHelm) as Sound
    maleCues[3] = Game.GetFormFromFile(0x94B, survival) as Sound
    femaleCues[3] = Game.GetFormFromFile(0x94D, survival) as Sound
    maleCues[4] = Game.GetFormFromFile(0x297DB, devices) as Sound
    femaleCues[4] = Game.GetFormFromFile(0x297DC, devices) as Sound
    maleCues[5] = Game.GetFormFromFile(0x137E8, "Skyrim.esm") as Sound
    femaleCues[5] = maleCues[5]
EndFunction

Event OnMagicEffectApply(ObjectReference caster, MagicEffect effect)
    If initialized && ShouldNotify(effect)
        QueueNotice(effect)
    EndIf
EndEvent

Event OnUpdate()
    Actor player = GetActorReference()
    If !player || player.IsDead()
        RegisterForSingleUpdate(5.0)
        Return
    EndIf
    If Utility.IsInMenuMode() || player.GetCurrentScene() || player.GetDialogueTarget() || player.IsInKillMove() || player.IsBleedingOut() || !Game.IsMovementControlsEnabled()
        RegisterForSingleUpdate(3.0)
        Return
    EndIf

    MagicEffect[] active = PO3_SKSEFunctions.GetActiveEffects(player)
    Int i = seen.Length - 1
    While i >= 0
        MagicEffect prior = seen[i] as MagicEffect
        If (!active || active.Find(prior) < 0) && pending.Find(prior) < 0
            seen = PapyrusUtil.RemoveForm(seen, prior)
        EndIf
        i -= 1
    EndWhile
    i = 0
    While active && i < active.Length
        MagicEffect effect = active[i]
        If ShouldNotify(effect)
            QueueNotice(effect)
        EndIf
        i += 1
    EndWhile

    Float now = Utility.GetCurrentRealTime()
    While pending.Length > 0 && now >= nextCueAt
        MagicEffect nextEffect = pending[0] as MagicEffect
        pending = PapyrusUtil.RemoveForm(pending, nextEffect)
        PlayCue(player, nextEffect, now)
    EndWhile
    RegisterForSingleUpdate(2.5)
EndEvent

Function QueueNotice(MagicEffect effect)
    If seen.Find(effect) < 0
        seen = PapyrusUtil.PushForm(seen, effect)
        pending = PapyrusUtil.PushForm(pending, effect)
    EndIf
EndFunction

Bool Function ShouldNotify(MagicEffect effect)
    If !effect
        Return False
    EndIf
    Int slot = CueSlot(effect)
    If slot < 3
        ; Normally SunHelm plays these exact sounds on need transitions.
        Return !sunHelmSounds || sunHelmSounds.GetValueInt() == 0
    ElseIf slot == 3
        Return !coldVisuals || coldVisuals.GetValueInt() == 0
    EndIf
    Return slot == 4 || effect.IsEffectFlagSet(4) || effect.IsEffectFlagSet(1)
EndFunction

Int Function CueSlot(MagicEffect effect)
    Int index = stageEffects.Find(effect)
    If index < 0
        Return 5
    ElseIf index < 16
        Return index / 4
    ElseIf index == 16
        Return 3
    EndIf
    Return 4
EndFunction

Function PlayCue(Actor player, MagicEffect effect, Float now)
    If !ShouldNotify(effect)
        Return
    EndIf
    Int slot = CueSlot(effect)
    If (slot < 5 && !PO3_SKSEFunctions.HasActiveMagicEffect(player, effect)) || (lastCueAt[slot] > 0.0 && now - lastCueAt[slot] < 15.0)
        Return
    EndIf
    Sound cue = maleCues[slot]
    If player.GetActorBase().GetSex() == 1 && femaleCues[slot]
        cue = femaleCues[slot]
    EndIf
    If cue
        Int instance = cue.Play(player)
        If instance >= 0
            Sound.SetInstanceVolume(instance, 0.4)
            lastCueAt[slot] = now
            nextCueAt = now + 3.0
        EndIf
    EndIf
EndFunction
