-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/Skill/SkillFreeCast.txt

SkillFreeCast = class("SkillFreeCast", ReusableObject)
SkillFreeCast.PoolSize = 5
local CreatureHideOpt = Asset_Effect.DeActiveOpt.CreatureHide
local Idle = Asset_Role.ActionName.Idle
local FindCreature = SceneCreatureProxy.FindCreature
local tempArgs = { [1] = nil, [2] = nil, [3] = nil, [4] = nil }
local tempEffectArray = {}

function SkillFreeCast.GetArgs(creature, skillInfo)
    tempArgs[1] = skillInfo:GetSkillID()
    tempArgs[2] = skillInfo:GetCastInfo(creature)
    tempArgs[3] = creature.skill.targetCreatureGUID
    tempArgs[4] = creature.skill.phaseData:Clone()
    return tempArgs
end

function SkillFreeCast.Create(args)
    return ReusableObject.Create(SkillFreeCast, true, args)
end

function SkillFreeCast:ctor()
    self.effects = {}
    self.ses = {}
end

function SkillFreeCast:Update(time, deltaTime, creature)
    if not self.running then
        return
    end
    if self.phaseData:GetSkillPhase() == SkillPhase.None then
        self:_SwitchToFreeCast(creature)
    end
    if not self:Update_FreeCast(time, deltaTime, creature) then
        return
    end
    self.castTimeElapsed = self.castTimeElapsed + deltaTime
    if self.castTime < self.castTimeElapsed then
        self:_SwitchToAttack(creature)
    end
end

function SkillFreeCast:Update_FreeCast(time, deltaTime, creature)
    if not creature.assetRole:IsPlayingAction(Idle) then
        return true
    end
    self.info.LogicClass.CastPlayAction(self, creature)
    if self.targetCreatureGUID == 0 then
        creature.logicTransform:LookAt(self.phaseData:GetPosition())
    else
        local targetCreature = FindCreature(self.targetCreatureGUID)
        if targetCreature ~= nil then
            creature.logicTransform:LookAt(targetCreature:GetPosition())
        end
    end
    return true
end

function SkillFreeCast:_SwitchToFreeCast(creature)
    self.phaseData:SetSkillPhase(SkillPhase.FreeCast)
    if self.info.LogicClass.FreeCast(self, creature) then
        self:_OnPhaseChanged(creature)
    else
        self:_End(creature)
    end
end

function SkillFreeCast:_SwitchToNone(creature)
    self.phaseData:SetSkillPhase(SkillPhase.None)
    self:_End(creature)
end

function SkillFreeCast:_SwitchToAttack(creature)
    self.phaseData:SetSkillPhase(SkillPhase.Attack)
    self:_End(creature)
end

function SkillFreeCast:InterruptCast(creature)
    if self.running and self.phaseData:GetSkillPhase() == SkillPhase.FreeCast then
        self.phaseData:SetSkillPhase(SkillPhase.None)
        self:_End(creature)
    end
end

function SkillFreeCast:AddEffect(effect)
    if effect == nil then
        return
    end
    if self.visible == false then
        effect:SetActive(self.visible, CreatureHideOpt)
    end
    TableUtility.ArrayPushBack(self.effects, effect)
    effect:RegisterWeakObserver(self)
end

function SkillFreeCast:ObserverDestroyed(effect)
    TableUtility.ArrayRemove(self.effects, effect)
end

function SkillFreeCast:AddSE(se)
    TableUtility.ArrayPushBack(self.ses, se)
end

function SkillFreeCast:SetEffectVisible(visible)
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

function SkillFreeCast:GetSkillID()
    return self.info:GetSkillID()
end

function SkillFreeCast:_OnPhaseChanged(creature)
    local newPhase = self.phaseData:GetSkillPhase()
    if self.oldPhase == newPhase then
        return
    end
    if SkillPhase.FreeCast == newPhase then
        self:_OnLaunch(creature)
        creature:Logic_FreeCastBegin()
        self:LaunchCastWarningEffect(creature)
    elseif SkillPhase.FreeCast == self.oldPhase then
        creature:Logic_FreeCastEnd()
        self:ShutdownCastWarningEffect(creature)
    end
    self.oldPhase = newPhase
end

function SkillFreeCast:_OnLaunch(creature)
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

function SkillFreeCast:_End(creature)
    self:_Clear(creature)
    self.running = false
    self:_OnPhaseChanged(creature)
end

function SkillFreeCast:_DestroyEffects(creature)
    TableUtility.ArrayShallowCopy(tempEffectArray, self.effects)
    TableUtility.ArrayClear(self.effects)
    for i = #tempEffectArray, 1, -1 do
        tempEffectArray[i]:Destroy()
        tempEffectArray[i] = nil
    end
end

function SkillFreeCast:_DestroySEs(creature)
    for i = #self.ses, 1, -1 do
        self.ses[i]:Stop()
        self.ses[i] = nil
    end
end

function SkillFreeCast:_Clear(creature)
    self:_DestroyEffects(creature)
    self:_DestroySEs(creature)
end

function SkillFreeCast:LaunchCastWarningEffect(creature)
    if self.info:ShowWarningEffect() then
        self:ShowWarningEffect(creature)
    end
end

function SkillFreeCast:ShowWarningEffect(creature)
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
        self.sourceCreatureGuid = creature.data.id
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

function SkillFreeCast:GetCastWarningEffectPath(creature)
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

function SkillFreeCast:GetCastTime(creature)
    local castTime, _ = self.info:GetCastInfo(creature)
    return castTime
end

function SkillFreeCast:ShutdownCastWarningEffect(creature)
    local sourceCreature = creature
    if not sourceCreature and self.sourceCreatureGuid then
        local guid = self.phaseData:GetSkillPhase()
        sourceCreature = FindCreature(self.sourceCreatureGuid)
    end
    if not sourceCreature then
        return
    end
    sourceCreature:ClearCastWarningEffect(self.info:GetSkillID())
    if not self.sweepWarningKeys or not (0 < #self.sweepWarningKeys) then
        return
    end
    for i = 1, #self.sweepWarningKeys do
        sourceCreature:ClearCastWarningEffect(self.sweepWarningKeys[i])
    end
    TableUtility.ArrayClear(self.sweepWarningKeys)
end

function SkillFreeCast:DoConstruct(asArray, args)
    self.running = true
    self.visible = true
    self.castTimeElapsed = 0
    self.oldPhase = SkillPhase.None
    self.info = Game.LogicManager_Skill:GetSkillInfo(args[1])
    self.castTime = args[2]
    self.targetCreatureGUID = args[3]
    self.phaseData = args[4]
    self.phaseData:SetSkillPhase(self.oldPhase)
end

function SkillFreeCast:DoDeconstruct(asArray)
    self:ShutdownCastWarningEffect(creature)
    self.sourceCreatureGuid = nil
    self.running = nil
    self.visible = nil
    self.castTimeElapsed = nil
    self.oldPhase = nil
    self.info = nil
    self.castTime = nil
    self.targetCreatureGUID = nil
    if self.phaseData ~= nil then
        self.phaseData:Destroy()
        self.phaseData = nil
    end
    self:_Clear()
end
