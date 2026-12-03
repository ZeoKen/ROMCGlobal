-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/InteractLocal/InteractLocalVisit.txt

InteractLocalVisit = class("InteractLocalVisit", InteractLocalSimple)
InteractLocalVisit.noInteractGroup = true
local tickMgr = TimeTickManager.Me()

function InteractLocalVisit.Create(data, id)
    local args = InteractBase.GetArgs(data, id)
    return ReusableObject.Create(InteractLocalVisit, false, args)
end

function InteractLocalVisit:DoConstruct(asArray, data)
    InteractLocalVisit.super.DoConstruct(self, asArray, data)
    self.interactState = false
    local inRaid = Game.MapManager:IsRaidMode()
    if inRaid then
        self.isEnable = false
    else
        self.isEnable = true
    end
end

function InteractLocalVisit:DoDeconstruct(asArray)
    InteractLocalVisit.super.DoDeconstruct(self, asArray)
    self.isEnable = nil
    self.interactState = nil
    tickMgr:ClearTick(self)
end

function InteractLocalVisit:SetEnable(enable)
    self.isEnable = enable
end

function InteractLocalVisit:UpdateEnable()
    if FunctionBatteryCannon.Me():GetSkillConfig(self.staticData.id) then
        self.isEnable = true
    end
end

function InteractLocalVisit:Update(time, deltaTime)
    if self.isEnable then
        return InteractLocalVisit.super.Update(self, time, deltaTime)
    end
    self:UpdateEnable()
    if self.isEnable then
        return InteractLocalVisit.super.Update(self, time, deltaTime)
    else
        return false
    end
end

function InteractLocalVisit:CheckPosition(npc)
    if self:IsInVisit() then
        return true
    else
        return InteractLocalVisit.super.CheckPosition(self, npc)
    end
end

function InteractLocalVisit:IsInVisit()
    return self.interactState == true
end

function InteractLocalVisit:RequestGetOffAll()
    self:DoEndVisit()
end

function InteractLocalVisit:StartInteract()
    self:DoVisit()
end

function InteractLocalVisit:OnVisitEnd()
    ((InteractLocalManager.Me())):EndInteract()
end

function InteractLocalVisit:SetVisible(v)
    local npc = self:GetNpc()
    if npc then
        npc:SetVisible(v, LayerChangeReason.HidingSkill)
    end
end

function InteractLocalVisit:DoVisit()
    if self:IsInVisit() then
        return
    end
    local npc = self:GetNpc()
    if not npc then
        return
    end
    do
        local npcFunction = npc.data.staticData.NpcFunction
        if npcFunction then
            npcFunction = npcFunction[1] and npcFunction[1].type
        end
        if not npcFunction then
            return
        end
        local staticData = Table_NpcFunction[npcFunction]
        if staticData
            and FunctionNpcFunc.Me():CheckFuncState(staticData.NameEn, npc, staticData, nil)
                == NpcFuncState.Active then
            self.interactState = true
            ServiceInteractCmdProxy.Instance:CallConfirmMountInterCmd(self.id)
            FunctionNpcFunc.Me():DoNpcFunc(staticData, npc, nil,
                {
                    {
                        func = function()
                            tickMgr:CreateOnceDelayTick(500, self.DoEndVisit, self)
                        end,
                        nil,
                        npc = npc
                    }
                })
        end
    end
end

function InteractLocalVisit:DoEndVisit()
    if self:IsInVisit() then
        ServiceInteractCmdProxy.Instance:CallCancelMountInterCmd(self.id);
        ((FunctionBatteryCannon.Me())):Shutdown()
        self.interactState = false
        self:OnVisitEnd()
        return
    else
        return
    end
end

function InteractLocalVisit:GetInteractPrompt()
    return ZhString.InteractLocal_Simple
end
