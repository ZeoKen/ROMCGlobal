-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/InteractLocal/InteractLocalHug.txt

InteractLocalHug = class("InteractLocalHug", InteractLocalSimple)
local tickMgr = TimeTickManager.Me()

function InteractLocalHug.Create(data, id)
    local args = InteractBase.GetArgs(data, id)
    return ReusableObject.Create(InteractLocalHug, false, args)
end

function InteractLocalHug:DoConstruct(asArray, data)
    InteractLocalHug.super.DoConstruct(self, asArray, data)
    self.interactState = false
end

function InteractLocalHug:DoDeconstruct(asArray)
    InteractLocalHug.super.DoDeconstruct(self, asArray)
    self.interactState = nil
    self.actionInstanceId = nil
    self.placeSlot = nil
    self.lastPos = nil
end

function InteractLocalHug:CheckPosition(npc)
    if self:IsHug() then
        return true
    else
        return InteractLocalHug.super.CheckPosition(self, npc)
    end
end

function InteractLocalHug:IsHug()
    return self.interactState == true
end

function InteractLocalHug:RequestGetOffAll()
    self:DoPutDown()
end

function InteractLocalHug:StartInteract()
    if self.interactState then
        self:DoPutDown()
        if not self.groupAction or not self.groupAction.off_act then
            tickMgr:CreateOnceDelayTick(1000, self.OnInteractPlotEnd, self)
        end
    else
        self:DoHug()
        tickMgr:CreateOnceDelayTick(1000, self.OnInteractPlotEnd, self)
    end
end

function InteractLocalHug:OnInteractPlotEnd()
    self.actionInstanceId = nil;
    ((InteractLocalManager.Me())):EndInteract()
end

function InteractLocalHug:GetPos()
    local npc = self:GetNpc()
    if npc then
        return npc:GetPosition()
    else
        return
    end
end

function InteractLocalHug:SetPos(p)
    local npc = self:GetNpc()
    if npc then
        npc:Client_PlaceTo(p, false)
    end
end

function InteractLocalHug:SetDir(d)
    local npc = self:GetNpc()
    if npc then
        npc:Client_SetDirCmd(AI_CMD_SetAngleY.Mode.SetAngleY, d, true)
    end
end

function InteractLocalHug:SetVisible(v)
    local npc = self:GetNpc()
    if not npc then
        return
    end
    npc:SetVisible(v, LayerChangeReason.HidingSkill)
    if self.effect then
        self.effect:SetActive(v)
    end
end

function InteractLocalHug:GetIdInGroup()
    return self.id % 100
end

function InteractLocalHug:DoHug()
    if self:IsHug() then
        return
    end
    ((InteractLocalManager.Me())):OnInteractLocalHugBreakOther()
    local Myself = Game.Myself
    local Client_AddHugRole = Myself.Client_AddHugRole
    local id = self.staticData.id
    Client_AddHugRole(Myself, id, nil, nil, nil, self.groupConfig.hugScale or 0.5)
    self:SetVisible(false)
    self.placeSlot = nil
    self.interactState = true
    if not self.lastPos then
        self.lastPos = self:GetPos()
    end
end

function InteractLocalHug:DoPutDown()
    if not self:IsHug() then
        return
    end
    Game.Myself:Client_RemoveHugRole()
    local myPos = Game.Myself:GetPosition()
    local slot, pos, dir = self.interactGroup:TryMatchBestSlot(myPos)
    if 0 < slot then
        self.placeSlot = slot
        if dir then
            self:SetDir(dir)
        end
        self:SetPos(pos)
    else
        self.placeSlot = nil
        if self.interactGroup:CheckSafeInBoundPos(myPos) then
            self:SetPos(myPos)
        else
            local initialPos = self.interactGroup:GetInitialPos(self.id)
            self:SetPos(initialPos)
        end
    end
    self:SetVisible(true)
    self.interactState = false
end

function InteractLocalHug:GetPlaceSlot()
    return self.placeSlot
end

function InteractLocalHug:GetInteractPrompt()
    if self:IsHug() then
        return ZhString.InteractLocal_HugOff
    else
        return ZhString.InteractLocal_HugOn
    end
end

function InteractLocalHug:CreateEffect(effect)
    if not effect then
        return
    end
    local path = EffectMap.Maps[effect]
    if not path then
        return
    end
    local npc = self:GetNpc()
    if npc then
        local effect2 = Asset_Effect.PlayOn(path, npc.assetRole.completeTransform)
        self.effect = effect2
        return
    end
    redlog("InteractLocalHug:CreateEffect npc not found! id = " .. tostring(self.id))
end

function InteractLocalHug:DestroyEffect()
    if self.effect then
        self.effect:Destroy()
        self.effect = nil
    end
end

function InteractLocalHug:Destroy()
    self:DestroyEffect()
    InteractLocalHug.super.Destroy(self)
end

InteractLocalCollectHug = class("InteractLocalCollectHug", InteractLocalHug)
InteractLocalCollectHug.noInteractGroup = true

function InteractLocalCollectHug:DoHug()
    if self:IsHug() then
        return
    end
    ((InteractLocalManager.Me())):OnInteractLocalHugBreakOther()
    self.interactState = true
    local npc = self:GetNpc()
    if npc then
        ServiceQuestProxy.Instance:CallVisitNpcUserCmd(npc.data.id)
    end
end

function InteractLocalCollectHug:DoPutDown()
    if self:IsHug() then
        ServiceActivityCmdProxy.Instance:CallPutGoodsCmd(self.serverHoldPet, self.serverHoldPetBuff)
        self.serverHoldPet = nil
        self.interactState = false
        return
    else
        return
    end
end

function InteractLocalCollectHug:SetServerHoldPet(buffid, npcid)
    self.serverHoldPetBuff = buffid
    self.serverHoldPet = npcid
end

function InteractLocalCollectHug:GetInteractPrompt()
    if self:IsHug() then
        return ZhString.InteractLocal_HugOff
    else
        return ZhString.InteractLocal_CollectHugOn
    end
end
