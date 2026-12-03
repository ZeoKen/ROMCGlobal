-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/StealthGameAI/StealthNpcAI.txt

StealthNpcAI = class("StealthNpcAI", ReusableObject)
local _StealthConfig = GameConfig.RaidStealth

function StealthNpcAI:DoConstruct(asArray, id)
    self.id = id
    self.interestPos = LuaVector3.zero
    self.curTarPos = LuaVector3.zero
    self:InitData()
end

function StealthNpcAI:DoDeconstruct()
    self.id = nil
    if self.interestPos then
        self.interestPos:Destroy()
    end
    if self.curTarPos then
        self.curTarPos:Destroy()
    end
end

function StealthNpcAI:InitData()
    self.staticData = Table_StealthNpc[self.id]
    self.staticConfig = Table_StealthNpcConfig[self.staticData.Config]
    self.ai_DelayTime = 0
    self.alertValue = 0
    self.headRotateAnimEnabled = true
    self.isSelfSleeping = false
    self.isSelfKnockdown = false
end

function StealthNpcAI:CreateCreature(pos)
    if self.creature then
        return
    end
    local data = {}
    data.npcID = self.id
    data.id = self.id
    local posX = 0
    local posY = 0
    local posZ = 0
    if pos then
        local x = pos.x
        if x then
            posX = x
        end
        local y = pos.y
        if y then
            posY = y
        end
        local z = pos.z
        if z then
            posZ = z
        end
    end
    data.pos = { x = posX, y = posY, z = posZ }
    data.datas = {}
    data.attrs = {}
    data.mounts = {}
    local staticData = Table_Monster[self.id]
    data.staticData = staticData
    data.name = staticData.NameZh
    data.searchrange = 0
    creature = NSceneNpcProxy.Instance:Add(data, NNpc)
    local noAccessable, func_OnNpcBodyLoad
    if not staticData then
        noAccessable = creature.data:NoAccessable()
        creature.assetRole:SetColliderEnable(not noAccessable)
        self.creature = creature
        func_OnNpcBodyLoad = function(assetRole)
            if not self.creature then
                return
            end
            local body = assetRole and assetRole:GetPartObject(Asset_Role.PartIndex.Body)
            if not body then
                return
            end
            self.com_HeadRotateAnim = body:GetComponentInChildren(AI_HeadRotateAnim)
            local com_AISensorManager = body:GetComponent(AISensorManager)
            if com_AISensorManager then
                function com_AISensorManager.onTargetChanged(guid)
                    self:LockTargetChange(guid)
                end

                return
            end
            LogUtility.Error("Cannot Find AISensorManager From Npc: " .. tostring(self.id))
        end
        creature.assetRole:SetCallbackOnBodyChanged(func_OnNpcBodyLoad)
        func_OnNpcBodyLoad(creature.assetRole)
        return
    end
    if staticData.ShowName then
        creature.data.userdata:Set(UDEnum.SHOWNAME, staticData.ShowName)
    end
    if staticData.Scale then
        creature:Server_SetScaleCmd(staticData.Scale, true)
    end
    if staticData.Behaviors then
        creature.data:SetBehaviourData(staticData.Behaviors)
    end
    noAccessable = creature.data:NoAccessable()
    creature.assetRole:SetColliderEnable(not noAccessable)
    self.creature = creature
    func_OnNpcBodyLoad = function(assetRole)
        if not self.creature then
            return
        end
        local body = assetRole and assetRole:GetPartObject(Asset_Role.PartIndex.Body)
        if not body then
            return
        end
        self.com_HeadRotateAnim = body:GetComponentInChildren(AI_HeadRotateAnim)
        local com_AISensorManager = body:GetComponent(AISensorManager)
        if com_AISensorManager then
            function com_AISensorManager.onTargetChanged(guid)
                self:LockTargetChange(guid)
            end

            return
        end
        LogUtility.Error("Cannot Find AISensorManager From Npc: " .. tostring(self.id))
    end
    creature.assetRole:SetCallbackOnBodyChanged(func_OnNpcBodyLoad)
    func_OnNpcBodyLoad(creature.assetRole)
end

function StealthNpcAI:RemoveCreature()
    self.creature = nil
    NSceneNpcProxy.Instance:Remove(self.id)
end

function StealthNpcAI:GetActionNameAndDuration(actionCfgName)
    local cfg = _StealthConfig and _StealthConfig.Action and _StealthConfig.Action[actionCfgName]
    if cfg then
        return cfg[1], cfg[2]
    else
        return
    end
end

function StealthNpcAI:GetLoopActionName(actionCfgName)
    local value = _StealthConfig
    if not value then
        return value
    end
    return _StealthConfig.LoopAction and _StealthConfig.LoopAction[actionCfgName]
end

function StealthNpcAI:LockTargetChange(guid)
    if self.currentTargetGUID == guid then
        return
    end
    local curIsLockMyself = self.isLockMyself
    self.isLockMyself = false
    self.targetStealthNpc = nil
    if guid == 0 then
        if curIsLockMyself and self:IsAlertDanger() then
            self:SetInterestPos(self.currentTarget:GetPosition())
            self:EnableHeadRotateAnim(false)
        end
        self.currentTarget = nil
        if com_HeadRotateAnim then
            com_HeadRotateAnim.lockTarget = nil
        end
    else
        if guid == Game.Myself.data.id then
            self.currentTarget = Game.Myself
            self.isLockMyself = true
        else
            self.targetStealthNpc = StealthAIManager.Me():GetStealthNpc(guid)
            self.currentTarget = self.targetStealthNpc and self.targetStealthNpc.creature
        end
        if com_HeadRotateAnim then
            com_HeadRotateAnim.lockTarget = self.currentTarget.assetRole:GetCPOrRoot(RoleDefines_CP.Hair)
        end
    end
    self.currentTargetGUID = guid
end

function StealthNpcAI:EnableHeadRotateAnim(enable)
    if not self.com_HeadRotateAnim or self.headRotateAnimEnabled == enable then
        return
    end
    self.headRotateAnimEnabled = enable ~= false
    self.com_HeadRotateAnim.enabled = self.headRotateAnimEnabled
    if self.headRotateAnimEnabled then
        return
    end
    self.com_HeadRotateAnim:LookHorizontal()
end

function StealthNpcAI:NoiseRecieved(pos, puzzleLevel)
    local puzzleDefLv = self.staticConfig and self.staticConfig.PuzzleDefLv or 1
    if puzzleLevel < puzzleDefLv then
        return
    end
    self:SetInterestPos(pos)
    if not self.staticConfig.PuzzleNoticeDis or not (0 < self.staticConfig.PuzzleNoticeDis) then
        return
    end
    do
        local stealthNpcs = StealthAIManager.Me():FindNearNpcs(pos,
            self.staticConfig.PuzzleNoticeDis)
        for i = 1, #stealthNpcs do
            stealthNpcs[i]:SetInterestPos(pos, puzzleLevel)
        end
        self:CMD_RotateToInterestPos()
        self:CMD_PlayAction("Notify")
    end
end

function StealthNpcAI:SetInterestPos(pos, interestLv)
    if pos then
        if self.interestLv and interestLv < self.interestLv then
            return
        end
        self.interestPos:Better_Set(pos[1], pos[2], pos[3])
    else
        self.interestPos[1] = -10086
    end
    self.interestLv = interestLv or 0
end

function StealthNpcAI:SetSleeping(value)
    if value == self.isSelfSleeping then
        return
    end
    self.isSelfSleeping = value
    if value then
        self:CMD_PlayLoopAction("Sleep")
    else
        self:CMD_PlayAction("WakeUp")
    end
end

function StealthNpcAI:SetKnockdown(value)
    if value == self.isSelfKnockdown then
        return
    end
    self.isSelfKnockdown = value
    if value then
        self:CMD_PlayLoopAction("Knockdown")
    else
        self:CMD_PlayAction("WakeUp")
    end
end

function StealthNpcAI:IsAlertDanger()
    local alertValue = self.alertValue
    return (_StealthConfig and _StealthConfig.AlertDangerValue or 10) < alertValue
end

function StealthNpcAI:IsAlertDiscover()
    local alertValue = self.alertValue
    return (_StealthConfig and _StealthConfig.AlertDiscoverValue or 10) < alertValue
end

function StealthNpcAI:GetInterestPos()
    if self.currentTarget then
        return self.currentTarget:GetPosition()
    end
    if interestPos[1] == -10086 then
        return
    else
        return self.interestPos
    end
end

function StealthNpcAI:IsSleeping()
    return self.isSelfSleeping
end

function StealthNpcAI:IsKnockdown()
    return self.isSelfKnockdown
end

function StealthNpcAI:CMD_PlayAction(actionCfgName)
    if not self.creature then
        return
    end
    local action, duration = self:GetActionNameAndDuration(actionCfgName)
    if action then
        self.creature:Server_PlayActionCmd(action)
        self:CMD_AddAIDelay(duration)
        return
    else
        return
    end
end

function StealthNpcAI:CMD_PlayLoopAction(actionCfgName)
    if not self.creature then
        return
    end
    local action = self:GetLoopActionName(actionCfgName)
    if action then
        self.creature:Server_PlayActionCmd(action)
        return
    else
        return
    end
end

function StealthNpcAI:CMD_RotateToInterestPos()
    if not self.creature then
        return
    end
    local interestPos = self:GetInterestPos()
    if interestPos then
        self.creature.logicTransform:RotateTo(interestPos)
        return
    else
        return
    end
end

function StealthNpcAI:CMD_AddAIDelay(delay)
    self.ai_DelayTime = self.ai_DelayTime + duration
end

function StealthNpcAI:Update(time, deltaTime)
    self:UpdateData(time, deltaTime)
    self:UpdateBehaviour(time, deltaTime)
end

function StealthNpcAI:UpdateData(time, deltaTime)
    local curIsDanger = self:IsAlertDanger()
    if self.isLockMyself then
        if not self.staticConfig
            or not self.creature
            or not self.currentTarget
            or self:IsAlertDiscover() then
            return
        end
        local distance = LuaVector3.Distance(self.creature:GetPosition(),
            self.currentTarget:GetPosition())
        local disRatio = 1 - NumberUtility.Clamp01(distance / self.staticConfig.AlertFarDis)
        local alertSpeed = disRatio * (self.staticConfig.AlertNearSpeed
            - self.staticConfig.AlertFarSpeed)
        self.alertValue = self.alertValue + alertSpeed * deltaTime
        if self:IsAlertDiscover() then
            self:AlertModeChange()
            return
        end
    elseif _StealthConfig and 0 < self.alertValue then
        local alertSpeed = curIsDanger and _StealthConfig.AlertReduceSpeed_Danger
            or _StealthConfig.AlertReduceSpeed_Normal
        self.alertValue = self.alertValue - alertSpeed * deltaTime
        if self.alertValue < 0 then
            self.alertValue = 0
            self:AlertValueClear()
        end
    end
    if curIsDanger ~= self:IsAlertDanger() then
        self:AlertModeChange()
    end
end

function StealthNpcAI:AlertModeChange()
    if not self:IsAlertDanger() then
        self:EnableHeadRotateAnim(true)
    end
end

function StealthNpcAI:AlertValueClear()

end

function StealthNpcAI:UpdateBehaviour(time, deltaTime)
    if self:IsSleeping() or self:IsKnockdown() then
        return
    end
    if 0 < self.ai_DelayTime then
        self.ai_DelayTime = self.ai_DelayTime - deltaTime
        return
    end
    if not self.creature then
        return
    end
    if self:GetInterestPos() then
        self:Behavior_MoveToInterestPos()
    elseif not self:IsAlertDanger() and not (0 < self.alertValue) then
        self:Behavior_Patrol()
    end
end

function StealthNpcAI:Behavior_MoveToInterestPos()
    local interestPos = self:GetInterestPos()
    if LuaVector3.Distance_Square(interestPos, self.creature:GetPosition()) < 1 then
        self:MoveToArrived()
        return
    end
    if not self.creature:IsMoving() or not VectorUtility.AlmostEqual_3(self.curTarPos, interestPos) then
        self.creature:Server_MoveToCmd(interestPos)
        self.curTarPos:Better_SetPos(interestPos)
        return
    else
        return
    end
end

function StealthNpcAI:MoveToArrived()
    self.creature:Server_SetPosCmd(self.creature:GetPosition())
    if self.currentTarget then
        if self.isLockMyself then
            return
        end
        if not self.targetStealthNpc or not self.targetStealthNpc:IsKnockdown() then
            AISensorManager.RemoveInterestTarget(self.currentTarget.assetRole.completeTransform)
            self:LockTargetChange(0)
            self:CMD_AddAIDelay(self.staticConfig.PuzzleWaitTime)
        else
            self.targetStealthNpc:SetKnockdown(false)
            self:CMD_PlayAction("WakeOther")
        end
    else
        self:EnableHeadRotateAnim(true)
        if self:IsAlertDanger() then
            self:CMD_AddAIDelay(self.staticConfig.AlertPatrolWaitTime)
        end
    end
end

function StealthNpcAI:Behavior_Patrol()

end
