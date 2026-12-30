Scriptname AHM_InterfacePlayer extends ReferenceAlias

; This alias already exists in AHM_Interface.esp, so existing saves need no
; new quest, properties, plugin, or profile changes.
Bool weaponSupportEnabled = True
Bool ready = False
Bool pendingDraw = False
Bool drawRequested = False
Bool changingEquipment = False
Bool iedAvailable = False
Bool iedBlocked = False
Float drawDeadline = 0.0
Float equipDeadline = 0.0
Float nextDrawAt = 0.0
Int drawAttempts = 0
Weapon observedRight
Weapon observedLeft
Actor player
Form[] supportingItems
Form[] unsupportedItems
Faction sexLabAnimating
Faction zazAnimating

Event OnInit()
    InitializeWeaponSupport()
EndEvent

Event OnPlayerLoadGame()
    AHM_Interface display = GetOwningQuest() as AHM_Interface
    If display
        display.InitializeDisplay()
    EndIf
    InitializeWeaponSupport()
EndEvent

Function InitializeWeaponSupport()
    ready = False
    UnregisterForUpdate()
    player = GetActorReference()
    If player
        observedRight = player.GetEquippedWeapon(False)
        observedLeft = player.GetEquippedWeapon(True)
    EndIf
    ClearDrawRequest()
    changingEquipment = False
    String config = "../ActuallyHardMode/WeaponSupport"
    supportingItems = JsonUtil.FormListToArray(config, "supportingitems")
    unsupportedItems = JsonUtil.FormListToArray(config, "unsupporteditems")
    sexLabAnimating = PO3_SKSEFunctions.GetFormFromEditorID("SexLabAnimatingFaction") as Faction
    zazAnimating = PO3_SKSEFunctions.GetFormFromEditorID("zbfFactionAnimating") as Faction
    iedAvailable = MiscUtil.FileExists("Data/SKSE/Plugins/ImmersiveEquipmentDisplays.dll")
    ; IED blocks persist in saves. Reconcile our own block on every load.
    If iedAvailable && player
        IED.RemoveActorBlock(player, "AHM_Interface.esp")
    EndIf
    iedBlocked = False
    ready = True
    If weaponSupportEnabled
        RegisterForSingleUpdate(1.0)
    EndIf
EndFunction

Bool Function IsWeaponSupportEnabled()
    Return weaponSupportEnabled
EndFunction

Function SetWeaponSupportEnabled(Bool enabled)
    weaponSupportEnabled = enabled
    InitializeWeaponSupport()
EndFunction

Function ClearDrawRequest()
    pendingDraw = False
    drawRequested = False
    drawDeadline = 0.0
    equipDeadline = 0.0
    nextDrawAt = 0.0
    drawAttempts = 0
EndFunction

Function QueueDrawRequest()
    ClearDrawRequest()
    pendingDraw = True
EndFunction

Bool Function HasWeaponSupport()
    Armor body = player.GetWornForm(0x00000004) as Armor ; slot 32, body
    If body && (!unsupportedItems || unsupportedItems.Find(body) < 0)
        Return True
    EndIf
    Int index = 0
    While supportingItems && index < supportingItems.Length
        ; Only equipped armor may act as a belt/harness. Carrying one does not.
        Armor support = supportingItems[index] as Armor
        If support && player.IsEquipped(support) && (!unsupportedItems || unsupportedItems.Find(support) < 0)
            Return True
        EndIf
        index += 1
    EndWhile
    Return False
EndFunction

Bool Function InForcedSequence()
    If !player || !player.Is3DLoaded() || player.IsDead() || player.IsBleedingOut() || player.IsInKillMove()
        Return True
    EndIf
    If player.IsOnMount() || player.GetSitState() != 0 || player.GetCurrentScene()
        Return True
    EndIf
    If sexLabAnimating && player.IsInFaction(sexLabAnimating)
        Return True
    EndIf
    If zazAnimating && player.IsInFaction(zazAnimating)
        Return True
    EndIf
    Return False
EndFunction

Function UpdateEquipmentDisplays(Bool supported)
    Bool block = weaponSupportEnabled && !supported
    If iedAvailable && block != iedBlocked
        If block
            IED.AddActorBlock(player, "AHM_Interface.esp")
        Else
            IED.RemoveActorBlock(player, "AHM_Interface.esp")
        EndIf
        iedBlocked = block
    EndIf
EndFunction

Event OnObjectEquipped(Form baseObject, ObjectReference reference)
    If !ready || !weaponSupportEnabled || changingEquipment
        Return
    EndIf
    If (baseObject as Weapon) && !HasWeaponSupport()
        ; Keep the request through inventory/favorites menus. The draw timeout
        ; starts only after returning to gameplay, not while selecting a weapon.
        QueueDrawRequest()
    EndIf
    RegisterForSingleUpdate(0.15)
EndEvent

Event OnObjectUnequipped(Form baseObject, ObjectReference reference)
    If ready && weaponSupportEnabled && !changingEquipment
        ; Recheck after the engine has finished changing the outfit.
        RegisterForSingleUpdate(0.15)
    EndIf
EndEvent

Event OnUpdate()
    If !ready || !weaponSupportEnabled
        Return
    EndIf
    If !player
        InitializeWeaponSupport()
        Return
    EndIf
    ; Inventory can disable controls and delay the hand-slot update. Neither is
    ; a scripted-scene cancellation. Do not consume the request inside a menu.
    If Utility.IsInMenuMode()
        RegisterForSingleUpdate(0.15)
        Return
    EndIf
    Weapon right = player.GetEquippedWeapon(False)
    Weapon left = player.GetEquippedWeapon(True)
    Bool newWeapon = (right && right != observedRight) || (left && left != observedLeft)
    observedRight = right
    observedLeft = left
    Bool supported = HasWeaponSupport()
    UpdateEquipmentDisplays(supported)
    If supported
        ClearDrawRequest()
        RegisterForSingleUpdate(1.0)
        Return
    EndIf
    ; Polling may see an equip before OnObjectEquipped is delivered. Treat a
    ; newly occupied hand as equip intent instead of immediately unequipping it.
    If newWeapon
        QueueDrawRequest()
    EndIf
    If InForcedSequence()
        ClearDrawRequest()
        RegisterForSingleUpdate(1.0)
        Return
    EndIf
    If !Game.IsMovementControlsEnabled() || !Game.IsFightingControlsEnabled()
        ; Menus can take a frame to release controls. Keep the equip request.
        RegisterForSingleUpdate(0.15)
        Return
    EndIf
    If !right && !left
        If pendingDraw
            ; OnObjectEquipped can arrive before GetEquippedWeapon is updated.
            If equipDeadline == 0.0
                equipDeadline = Utility.GetCurrentRealTime() + 3.0
            ElseIf Utility.GetCurrentRealTime() >= equipDeadline
                ClearDrawRequest()
            EndIf
            RegisterForSingleUpdate(0.15)
        Else
            RegisterForSingleUpdate(1.0)
        EndIf
        Return
    EndIf
    If player.IsWeaponDrawn()
        ClearDrawRequest()
        RegisterForSingleUpdate(0.35)
        Return
    EndIf
    If pendingDraw
        Float now = Utility.GetCurrentRealTime()
        If !drawRequested || (drawAttempts < 2 && now >= nextDrawAt)
            If !drawRequested
                drawDeadline = now + 4.0
            EndIf
            drawRequested = True
            drawAttempts += 1
            nextDrawAt = now + 0.5
            player.DrawWeapon()
            RegisterForSingleUpdate(0.15)
            Return
        ElseIf now < drawDeadline
            RegisterForSingleUpdate(0.15)
            Return
        EndIf
        ; One bounded retry handles the engine's equip/draw transition. A mod
        ; that genuinely prevents drawing must not cause an endless draw loop.
        Debug.Trace("[AHM Weapon Support] Unable to draw selected weapon; returning it to inventory.", 1)
    EndIf
    ClearDrawRequest()
    changingEquipment = True
    If right && player.GetEquippedWeapon(False) == right
        player.UnequipItemEx(right, 1, False)
    EndIf
    If left && player.GetEquippedWeapon(True) == left
        player.UnequipItemEx(left, 2, False)
    EndIf
    changingEquipment = False
    RegisterForSingleUpdate(0.35)
EndEvent
