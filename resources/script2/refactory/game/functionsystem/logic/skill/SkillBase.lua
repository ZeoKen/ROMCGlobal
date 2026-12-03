-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/SkillBase.txt

SkillBase = class("SkillBase")
local FindCreature = SceneCreatureProxy.FindCreature
local CreatureHideOpt = Asset_Effect.DeActiveOpt.CreatureHide
local AttackDurationLimit = 3
local AttackDurationLimit_NoAction = 1
local AttackDurationLimit_Temp = 0.8
local AttackWorker = {
    [1] = nil,
    [2] = autoImport("SkillAttackWorker_Dive"),
    [3] = autoImport("SkillAttackWorker_MissileFrom"),
    [4] = autoImport("SkillAttackWorker_Dash"),
    [5] = autoImport("SkillAttackWorker_Jump"),
    [6] = autoImport("SkillAttackWorker_JumpDown")
}
local CastWorker = {
    [1] = autoImport("SkillCastWorker_IntervalEffect"),
    [2] = autoImport("SkillCastWorker_JumpUp")
}
local tempEffectArray = {}
SkillBase.AttackWorker = AttackWorker

function SkillBase:ctor()
    self.info = nil
    self.visible = true
    self.phaseData = SkillPhaseData.Create(0)
    self.oldPhase = SkillPhase.None
    self.fireIndex = 1
    self.fireCount = 1
    self.instanceID = 1
    self.effects = {}
    self.ses = {}
    self.comboDamageLabels = {}
    self.attackWorker = nil
    self.attackTimeElapsed = -1
    self.attackTimeDuration = -1
    self.running = false
    self.interrupt = nil
    self.lockRotation = false
    self.noMoveAction = false
    self.castWorker = nil
    self.castEndTime = 0
end

function SkillBase:IsClientSkill()
    return false
end

function SkillBase:IsServerSkill()
    return false
end

function SkillBase:OnDelayHit(creature, phaseData)

end

function SkillBase:SetEffectVisible(visible)
    if self.visible == visible then
        return
    end
    self.visible = visible
    do
        local effect = nil
        for i = 1, #self.effects do
            effect = self.effects[i]
            if effect ~= nil then
                effect:SetActive(self.visible, CreatureHideOpt)
            end
        end
    end
end

function SkillBase:Speak(creature)
    if creature:IsMonokumaStealth() then
        Game.MonokumaAnnounceManager:OnPlayerSkillSpeak(self.info:GetSkillID(), creature)
        return
    end
    if self:IsAttackSkill(creature)
        and not self:IsTriggerKickSkill(self.info:GetSkillID(), creature) then
        return
    end
    local skillName = self.info:GetSpeakName(creature)
    if nil == skillName then
        return
    end
    if self.info:NoSpeak(creature) then
        return
    end
    local sceneUI = creature:GetSceneUI()
    if nil ~= sceneUI then
        sceneUI.roleTopUI:SpeakSkill(skillName)
    end
end

function SkillBase:_PreLaunch(creature)
    local preLaunchParams = self.info:GetPreLaunchParams(creature)
    local type
    if preLaunchParams == nil or type ~= 1 then
        return
    end
    do
        local parts = creature:GetDressParts()
        for k, v in pairs(preLaunchParams) do
            local index = Asset_Role.PartIndex[k]
            if index ~= nil then
                parts[index] = v
            end
        end
        creature.assetRole:Redress(parts, true)
    end
end

function SkillBase:_ResetPreLaunch(creature)
    local preLaunchParams = self.info:GetPreLaunchParams(creature)
    local type
    if preLaunchParams ~= nil and type == 1 then
        creature:ReDress()
    end
end

function SkillBase:GetSkillID()
    return self.info and self.info:GetSkillID()
end

function SkillBase:SetSkillID(skillID)
    if 0 == skillID then
        self.info = nil
    else
        self.info = Game.LogicManager_Skill:GetSkillInfo(skillID)
        Debug_AssertFormat(nil ~= self.info and nil ~= self.info.LogicClass,
            "Skill or LogicClass is nil: {0}", skillID)
    end
end

function SkillBase:GetCastTime(creature)
    local castTime, _ = self.info:GetCastInfo(creature)
    return castTime
end

function SkillBase:IsAttackSkill(creature)
    local result
    if creature.data == nil then
        result = false
    else
        result = creature.data:IsAttackSkill(self.info:GetSkillID())
    end
    return result
end

function SkillBase:IsCastSkill(phase)
    if phase == SkillPhase.Cast then
        return true
    end
    return phase == SkillPhase.FreeCast
end

function SkillBase:AddEffect(effect)
    if false == self.visible and effect ~= nil then
        effect:SetActive(self.visible, CreatureHideOpt)
    end
    TableUtility.ArrayPushBack(self.effects, effect)
    effect:RegisterWeakObserver(self)
end

function SkillBase:ObserverDestroyed(effect)
    TableUtility.ArrayRemove(self.effects, effect)
end

function SkillBase:AddSE(se)
    TableUtility.ArrayPushBack(self.ses, se)
end

function SkillBase:CreateComboDamageLabel(i)
    local comboDamageLabel = self.comboDamageLabels[i]
    if nil == comboDamageLabel then
        comboDamageLabel = SceneUIManager.Instance:GetStaticHurtLabelWorker()
        comboDamageLabel:AddRef()
        self.comboDamageLabels[i] = comboDamageLabel
    end
    return comboDamageLabel
end

function SkillBase:GetComboDamageLabel(i)
    return self.comboDamageLabels[i]
end

function SkillBase:Fire(creature)
    if not self.running then
        return
    end
    if self.fireIndex > self.fireCount and not self.info:NoLimitFire(creature) then
        return
    end
    local LogicClass = self.info.LogicClass
    LogicClass.Fire(self, creature)
    self:AddFireIndex()
    if not (self.fireIndex > self.fireCount) then
        return
    end
    self:_BeNotDieBlocker()
    if self.attackAction == nil then
        return
    end
    do
        local info = self:GetAnimationEventInfo(creature.assetRole, self.attackAction)
        if info ~= nil and info.interrupt == nil then
            self:Interrupt(creature)
        end
    end
end

function SkillBase:Interrupt(creature)
    if self.running then
        self.interrupt = true
        return
    else
        return
    end
end

function SkillBase:End(creature)
    self:SetConcurrent(creature, false, true)
    if self.running then
        self:_End(creature)
        return
    else
        return
    end
end

function SkillBase:AddFireIndex()
    self.fireIndex = self.fireIndex + 1
end

function SkillBase:_OnPhaseChanged(creature)
    local newPhase = self.phaseData:GetSkillPhase()
    if self.oldPhase == newPhase then
        return
    end
    if SkillPhase.Cast == newPhase then
        self:_OnLaunch(creature)
        creature:Logic_CastBegin()
        self:LaunchCastWarningEffect(creature)
    else
        self:TryCastEnd(creature)
        if SkillPhase.Attack == newPhase or SkillPhase.Invalid == newPhase then
            if not self:IsCastSkill(self.oldPhase) then
                self:_OnLaunch(creature)
            end
            self:_OnAttack(creature)
        end
    end
    self.oldPhase = newPhase
end

function SkillBase:_OnLaunch(creature)
    self:_PreLaunch(creature)
    self:Speak(creature)
end

function SkillBase:LaunchCastWarningEffect(creature)
    if not self.info:ShowWarningEffect() then
        return
    end
    if self.info:HasCustomWarningEffect() then
        self:ShowCustomWarningEffect(creature)
    else
        self:ShowWarningEffect(creature)
    end
end

function SkillBase:ShowCustomWarningEffect(creature)
    local key = self.info:GetSkillID()
    local castTime = self:GetCastTime(creature)
    local customPath, customSize = self.info:GetCustomWarningEffectPath(creature)
    self:PlayCastWarningEffectAtPos(creature, key, customPath, customSize, castTime)
end

function SkillBase:ShutdownCustomWarningEffect(creature)
    local key = self.info:GetSkillID()
    creature:ClearCastWarningEffect(key)
end

function SkillBase:ShutdownCastWarningEffect(creature)
    creature:ClearCastWarningEffect(self.info:GetSkillID())
    if not self.sweepWarningKeys or not (0 < #self.sweepWarningKeys) then
        return
    end
    for i = 1, #self.sweepWarningKeys do
        creature:ClearCastWarningEffect(self.sweepWarningKeys[i])
    end
    TableUtility.ArrayClear(self.sweepWarningKeys)
end

function SkillBase:_OnAttack(creature)

end

function SkillBase:_BeDieBlocker(creature)
    local phaseData = self.phaseData
    local targetCount = phaseData:GetTargetCount()
    if not (0 < targetCount) then
        return
    end
    for i = 1, targetCount do
        local guid, _, __ = phaseData:GetTarget(i)
        local creature2 = FindCreature(guid)
        if nil ~= creature2 and not creature2:IsDead() then
            creature2.ai:SetDieBlocker(self)
        end
    end
end

function SkillBase:_BeNotDieBlocker(creature)
    local phaseData = self.phaseData
    local targetCount = phaseData:GetTargetCount()
    if not (0 < targetCount) then
        return
    end
    for i = 1, targetCount do
        local guid, _, __ = phaseData:GetTarget(i)
        local creature2 = FindCreature(guid)
        if nil ~= creature2 then
            creature2.ai:ClearDieBlocker(self)
        end
    end
end

function SkillBase:_DestroyEffects(creature)
    TableUtility.ArrayShallowCopy(tempEffectArray, self.effects)
    TableUtility.ArrayClear(self.effects)
    for i = #tempEffectArray, 1, -1 do
        tempEffectArray[i]:Destroy()
        tempEffectArray[i] = nil
    end
end

function SkillBase:_DestroySEs(creature)
    for i = #self.ses, 1, -1 do
        self.ses[i]:Stop()
        self.ses[i] = nil
    end
end

function SkillBase:_CreateComboDamageLabels(creature)
    if 0 < #self.comboDamageLabels then
        return
    end
    local targetCount = self.phaseData:GetTargetCount()
    if not (0 < targetCount) then
        return
    end
    do
        local labels = self.comboDamageLabels
        for i = 1, targetCount do
            labels[i] = SceneUIManager.Instance:GetStaticHurtLabelWorker()
            labels[i]:AddRef()
        end
    end
end

function SkillBase:_DestroyComboDamageLabels(creature)
    if not (0 < #self.comboDamageLabels) then
        return
    end
    do
        local labels = self.comboDamageLabels
        for i = #labels, 1, -1 do
            labels[i]:SubRef()
            labels[i] = nil
        end
    end
end

function SkillBase:_Clear(creature)
    if creature then
        creature:Logic_OnMountTransformActionFinished()
    end
    self:_BeNotDieBlocker(creature)
    self:_DestroyEffects(creature)
    self:_DestroySEs(creature)
    self:_DestroyComboDamageLabels(creature)
    if nil ~= self.attackWorker then
        self.attackWorker:End(self, creature)
        self.attackWorker:Destroy()
        self.attackWorker = nil
    end
    self.fireIndex = 1
    self.fireCount = 1
    self.attackTimeElapsed = -1
    self.attackTimeDuration = -1
    self.interrupt = nil
    if self.castWorker then
        self.castWorker:End(self, creature)
        self.castWorker:Destroy()
        self.castWorker = nil
    end
end

function SkillBase:_SwitchToCast(creature)
    self.castEndTime = self:GetCastTime(creature) + UnityTime
    local LogicClass = self.info.LogicClass
    self.instanceID = self.instanceID + 1
    local castParams = self.info:GetCastParams(creature)
    if LogicClass.Cast(self, creature) then
        if self.info:GetEffectInterval() then
            local castWorkerClass = CastWorker[1]
            local worker = castWorkerClass.Create(self.info)
            self.castWorker = worker
            worker:Start(self, creature)
        elseif castParams and castParams.type then
            local castWorkerClass = CastWorker[castParams.type]
            local worker = castWorkerClass.Create(self.info)
            self.castWorker = worker
            worker:Start(self, creature)
        end
        self.running = true
        self:_OnPhaseChanged(creature)
    else
        self:_End(creature)
    end
    self:SetConcurrent(creature, true)
end

function SkillBase:_SwitchToFreeCast(creature)
    creature:Logic_AddSkillFreeCast(self.info)
end

function SkillBase:_SwitchToAttack(creature, ignoreCast)
    local preAttackParams = self.info:GetPreAttackParams(creature)
    if nil == preAttackParams then
        local LogicClass = self.info.LogicClass
        self.instanceID = self.instanceID + 1
        local ret, actionPlayed, attackSpeed = LogicClass.Attack(self, creature,
            self:IsAttackSkill(creature), self:IsTriggerKickSkill(self:GetSkillID(), creature))
        local getAdjustAttackDuration = self.info:GetAdjustAttackDuration(creature)
        if self:_CheckAttackResult(ret, actionPlayed, attackSpeed, getAdjustAttackDuration) then
            self.running = true
            if not actionPlayed and self.info:NoAction(creature) then
                self:Fire(creature)
                self.attackTimeDuration = 0
            end
            self:_BeDieBlocker(creature)
            self:_OnPhaseChanged(creature)
        else
            self:_End(creature, ignoreCast)
        end
        self:SetConcurrent(creature, true)
        return
    end
    local attackWorkerClass = AttackWorker[preAttackParams.type]
    local worker = attackWorkerClass.Create(preAttackParams)
    if worker:Start(self, creature) then
        self.attackWorker = worker
        self.running = true
        self:_BeDieBlocker(creature)
        self:_OnPhaseChanged(creature)
    else
        worker:Destroy()
        self:_End(creature, ignoreCast)
    end
    self:SetConcurrent(creature, true)
end

function SkillBase:_SwitchToInvalid(creature)
    self.running = true
    self:_OnPhaseChanged(creature)
end

function SkillBase:_CheckAttackResult(ret, actionPlayed, attackSpeed, useAdjustAttackDuration)
    if not ret then
        return ret
    end
    self.attackTimeElapsed = 0
    if actionPlayed then
        self.attackTimeDuration = useAdjustAttackDuration and AttackDurationLimit_Temp
            or AttackDurationLimit
    else
        self.attackTimeDuration = AttackDurationLimit_NoAction
    end
    return ret
end

function SkillBase:_End(creature, ignoreCast)
    self.attackAction = nil
    self:_Clear(creature)
    self:_ResetPreLaunch(creature)
    self:CastEnd(creature)
    self.running = false
    self:_OnPhaseChanged(creature)
end

function SkillBase:SetAttackWorkerMove(creature, x, y, z)
    local attackWorker = self.attackWorker
    if attackWorker == nil or attackWorker.SetWorkerMove == nil then
        return false
    else
        return attackWorker:SetWorkerMove(self, creature, x, y, z)
    end
end

function SkillBase:SetConcurrent(creature, value, ignoreAI)
    if not self.info or not self.info:AllowConcurrent(creature) then
        return false
    end
    if not ignoreAI then
        creature.ai:SetConcurrent(value)
    end
    if self.info:IsSkillDirectionRect(creature) then
        if not value or not creature:IsConcurrentRotateOnly() then
            self:SetLockRotation(creature, value)
        end
    end
    if self.info:NoMoveAction(creature) then
        self:SetNoMoveAction(creature, value)
    end
    return true
end

function SkillBase:SetLockRotation(creature, value)
    if self.lockRotation == value then
        return
    end
    self.lockRotation = value
    creature:Logic_LockRotation(value)
end

function SkillBase:SetNoMoveAction(creature, value)
    if self.noMoveAction == value then
        return
    end
    self.noMoveAction = value
    creature:Client_NoMoveAction(value)
end

function SkillBase:Update_Cast(time, deltaTime, creature)
    if self.castWorker then
        self.castWorker:Update(self, time, deltaTime, creature)
    end
    return self.info.LogicClass.Update_Cast(self, time, deltaTime, creature)
end

function SkillBase:Update_Attack(time, deltaTime, creature)
    local ret = false
    if nil == self.attackWorker then
        ret = self.info.LogicClass.Update_Attack(self, time, deltaTime, creature)
    else
        ret = self.attackWorker:Update(self, time, deltaTime, creature)
    end
    if not ret then
        return ret
    end
    if 0 <= self.attackTimeElapsed then
        self.attackTimeElapsed = self.attackTimeElapsed + deltaTime
        if self.attackTimeDuration <= self.attackTimeElapsed then
            self.attackTimeElapsed = -1
            return false
        else
            return ret
        end
    end
    if self.info:NoActionNeedFire() then
        self.attackTimeElapsed = 0.5
    end
    return ret
end

function SkillBase:Update(time, deltaTime, creature)
    if not self.running then
        return
    end
    self:TryCastEnd(creature)
    local skillPhase = self.phaseData:GetSkillPhase()
    if SkillPhase.Cast == skillPhase then
        if not self:Update_Cast(time, deltaTime, creature) and self.running then
            self:_SwitchToAttack(creature)
        end
    elseif SkillPhase.Attack == skillPhase then
        if not self:Update_Attack(time, deltaTime, creature) then
            self:_End(creature)
        end
    elseif SkillPhase.Invalid == skillPhase then
        self:_End(creature)
    end
end

function SkillBase:CheckChant(creature)
    return self.info:NoChant(creature)
end

function SkillBase:IsCastingMoveRunSkill()
    return false
end

function SkillBase:IsGuideCast()
    return self.info:IsGuideCast()
end

function SkillBase:ShowWarningEffect(creature)
    if not creature then
        return
    end
    do
        local warningType, path, path02 = self:GetCastWarningEffectPath(creature)
        if not path then
            return
        end
        local key = self.info:GetSkillID()
        local castTime = self:GetCastTime(creature)
        local endSize, endSize2 = self.info:GetShowLength(creature)
        local scale = creature:GetScale() or 1
        if scale == 0 or not endSize then
            return
        end
        if warningType == Asset_Effect.WarningEffectType.Sweep then
            local sweepAngle = self.info:GetWarningAngle()
            local warningDir = self.info:GetWarningDir()
            local targetAngles = self.info:GetWarningExtendAngles()
            local noZeroAngle = self.info:GetWarningNoZeroAngle()
            if not noZeroAngle then
                table.insert(targetAngles, 0)
            end
            self.sweepWarningKeys = self.sweepWarningKeys or {}
            TableUtility.ArrayClear(self.sweepWarningKeys)
            for i = 1, #targetAngles do
                local subKey = key * 1000 + i
                self.sweepWarningKeys[#self.sweepWarningKeys + 1] = subKey
                local value = creature
                local PlayCastSweepWarningEffect = value.PlayCastSweepWarningEffect
                local value2 = subKey
                local value3 = path
                local value4 = path02
                local num = endSize / scale
                PlayCastSweepWarningEffect(value, value2, value3, value4, num,
                    (endSize2 or endSize) / scale, castTime, sweepAngle, warningDir, targetAngles[i])
            end
        else
            local value = creature
            local PlayCastWarningEffect = value.PlayCastWarningEffect
            local value2 = key
            local value3 = path
            local num = endSize / scale
            PlayCastWarningEffect(value, value2, value3, num, (endSize2 or endSize) / scale,
                castTime)
        end
    end
end

function SkillBase:GetCastWarningEffectPath(creature)
    if self.info.logicParam.angle then
        return Asset_Effect.WarningEffectType.Sweep, EffectMap.SkillEffectMap.Eff_sweep_buff01, EffectMap.SkillEffectMap.Eff_sweep_buff02
    end
    if self.info.logicParam.range then
        return Asset_Effect.WarningEffectType.Circle, EffectMap.SkillEffectMap.Eff_circular_buff
    end
    if self.info.logicParam.distance then
        return Asset_Effect.WarningEffectType.Rect, EffectMap.SkillEffectMap.Eff_square_buff
    else
        return nil, nil
    end
end

function SkillBase:PlayCastWarningEffectAtPos(creature, key, path, targetSize, casttime)
    local effect = creature:GetWeakData(key)
    if effect then
        return
    end
    local targetPos = self.phaseData:GetPosition()
    effect = Asset_Effect.PlayAt(path, targetPos, nil, nil, targetSize)
    creature:SetWeakData(key, effect)
end

function SkillBase:IsCastingShiftPointSkill()
    return false
end

function SkillBase:IsTriggerKickSkill(skillid, creature)
    return false
end

function SkillBase:IsFirstHitBackOnly()
    return self.info:IsFirstHitBackOnly()
end

function SkillBase:IsLastHitOnly()
    return self.info:IsLastHitOnly()
end

function SkillBase:GetAttackUIEffectPath()
    return self.info:GetAttackUIEffectPath()
end

function SkillBase:TryCastEnd(creature)
    if UnityTime >= self.castEndTime then
        self:CastEnd(creature)
    end
end

function SkillBase:CastEnd(creature)
    if 0 < self.castEndTime then
        self.castEndTime = 0
        creature:Logic_CastEnd()
        creature:ClearChantSkill(self:GetSkillID())
        self:ShutdownCastWarningEffect(creature)
        self:ShutdownCustomWarningEffect(creature)
        self:_DestroyEffects(creature)
    end
end

function SkillBase:IsLeadSkill(creature)
    return self.info:IsGuideCast(creature) or self.info:InfiniteCast(creature)
end

function SkillBase:NoBetterFight(creature)
    if GameConfig.SystemForbid.BetterFight then
        return true
    end
    if creature.assetRole:GetPartObject(Asset_Role.PartIndex.Body) == nil then
        return true
    end
    if self:IsLeadSkill() then
        return true
    end
    return self:IsAttackSkill(creature) and true or false
end

function SkillBase:GetAnimationEventInfo(assetRole, name)
    local bodyID = assetRole:GetPartID(Asset_Role.PartIndex.Body)
    if bodyID == nil or bodyID <= 0 then
        return
    end
    local bodyData = Table_Body[bodyID]
    if bodyData == nil then
        return
    end
    local branch = bodyData.AvatarBranch or 0
    local config = Table_AnimationEventInfo[branch]
    if config == nil then
        return
    else
        return config[name]
    end
end

function SkillBase:GetCastInfo(creature)
    local castTime, allowInterrupted = self.info:GetCastInfo(creature)
    self.originCastTime = castTime
    if self:NoBetterFight(creature) then
        return castTime, allowInterrupted
    end
    local name = SkillLogic_Base.GetAttackAction(self, creature)
    if name == nil then
        self.attackAction = name
        self.phaseData:SetActionName(name)
        return castTime, allowInterrupted
    end
    do
        local assetRole = creature.assetRole
        name = assetRole:ConvertActionName(name, nil, true)
        if self.info:NoBetterFight() then
            self.attackAction = name
            self.phaseData:SetActionName(name)
            return castTime, allowInterrupted
        end
        local info = self:GetAnimationEventInfo(assetRole, name)
        if info == nil then
            self.attackAction = name
            self.phaseData:SetActionName(name)
            return castTime, allowInterrupted
        end
        local fire = info.fire
        if fire ~= nil then
            castTime = castTime - fire
        end
        self.attackAction = name
        self.phaseData:SetActionName(name)
    end
    return castTime, allowInterrupted
end

function SkillBase:NeedDelayAttack()
    return false
end

function SkillBase:IsCastingSkill()
    local skillPhase = self.phaseData:GetSkillPhase()
    return SkillPhase.Cast == skillPhase or SkillPhase.Attack == skillPhase
end

function SkillBase:IsCastingMoveBreakSkill()
    return false
end
