-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NMyselfPlayer_Logic.txt

local CannotUseSkillProp = {
    NoAct = 1,
    NoAttack = 1,
    NoSkill = 1,
    FearRun = 1,
    Freeze = 1,
    DeepFreeze = 1
}
local CheckCanUseSkillProp = {
    StateEffect = 1,
    NoNormalAttack = 1,
    AtkAttr = 1,
    NoMagicSkill = 1,
    NoPhySkill = 1
}

function NMyselfPlayer:Logic_SamplePosition(time)
    self.logicTransform:SamplePosition()
end

function NMyselfPlayer:Logic_Hit(action, stiff)
    GameFacade.Instance:sendNotification(MyselfEvent.BeHited, self)
    EventManager.Me():DispatchEvent(MyselfEvent.BeHited, self)
    self.ai:PushCommand(FactoryAICMD.Me_GetHitCmd(false, action, stiff), self)
end

function NMyselfPlayer:Logic_DeathBegin()
    GameFacade.Instance:sendNotification(MyselfEvent.DeathBegin, self)
    GameFacade.Instance:sendNotification(MyselfEvent.DeathEnd, self)
    EventManager.Me():DispatchEvent(MyselfEvent.DeathBegin, self)
end

function NMyselfPlayer:Logic_DeathEnd()

end

local superCastBegin = NMyselfPlayer.super.Logic_CastBegin

function NMyselfPlayer:Logic_CastBegin()
    local skillInfo = self.skill.info
    if skillInfo and skillInfo:IsGuideCast() then
        EventManager.Me():PassEvent(MyselfEvent.SkillGuideBegin, skillInfo)
    end
    superCastBegin(self)
end

local superCastEnd = NMyselfPlayer.super.Logic_CastEnd

function NMyselfPlayer:Logic_CastEnd()
    local skillInfo = self.skill.info
    local isTrigger = self.skill:IsTriggerKickSkill()
    if skillInfo and skillInfo:IsGuideCast() and not isTrigger then
        EventManager.Me():PassEvent(MyselfEvent.SkillGuideEnd, skillInfo)
        SkillProxy.Instance:startCdTimeBySkillId(skillInfo:GetSkillID())
        EventManager.Me():PassEvent(MyselfEvent.UsedSkill, skillInfo:GetSkillID())
    end
    superCastEnd(self)
end

function NMyselfPlayer:Logic_AddSkillFreeCast(skillInfo)
    if self.skillFreeCast ~= nil then
        self.skillFreeCast:Destroy()
    end
    local args = SkillFreeCast.GetArgs(self, skillInfo)
    self.skillFreeCast = SkillFreeCast_Client.Create(args)
    EventManager.Me():PassEvent(MyselfEvent.EnableUseSkillStateChange)
end

function NMyselfPlayer:Logic_OnSkillLaunch(skillID)
    local leadType = Table_Skill[skillID].Lead_Type
    local isTrigger = self.skill:IsTriggerKickSkill()
    if leadType ~= nil and leadType.type == SkillCastType.Lead and not isTrigger then
        SkillProxy.Instance:startCdTimeBySkillId(skillID)
        EventManager.Me():PassEvent(MyselfEvent.UsedSkill, skillID)
    end
end

function NMyselfPlayer:Logic_OnSkillAttack(skillID)
    local skill = Table_Skill[skillID]
    local leadType = skill.Lead_Type
    local skillType = skill.SkillType
    local isTrigger = self.skill:IsTriggerKickSkill()
    if leadType ~= nil and leadType.type == SkillCastType.Lead or isTrigger then
        return
    end
    if skillType ~= SkillType.FakeDead and skillType ~= SkillType.Ghost then
        SkillProxy.Instance:startCdTimeBySkillId(skillID)
    end
    EventManager.Me():PassEvent(MyselfEvent.UsedSkill, skillID)
end

function NMyselfPlayer:Logic_SetAttackTarget(targetCreature)
    self:SetWeakData(NMyselfPlayer.WeakKey_AttackTarget, targetCreature)
end

function NMyselfPlayer:Logic_GetAttackTarget()
    return self:GetWeakData(NMyselfPlayer.WeakKey_AttackTarget)
end

function NMyselfPlayer:Logic_MoveTo(p)
    NMyselfPlayer.super.Logic_MoveTo(self, p)
    self:Client_MoveHandler(p)
end

function NMyselfPlayer:Logic_OnMoveToNextCorner(nextCorner)
    self:Client_MoveHandler(nextCorner)
end

function NMyselfPlayer:Logic_StopMove()
    NMyselfPlayer.super.Logic_StopMove(self)
    self:Client_MoveHandler(self:GetPosition(), true)
end

function NMyselfPlayer:Logic_SetSkillState(lockTargetGUID)
    self.ai:SetSkillLockTarget(lockTargetGUID, self)
end

function NMyselfPlayer:Logic_SetHandInHandState(masterID, running)
    redlog("Call-->HandStatusUserCmd", masterID, running)
    ServiceNUserProxy.Instance:CallHandStatusUserCmd(running, masterID, nil, 0)
end

function NMyselfPlayer:Logic_SetDoubleActionState(masterID, running)
    if running then
        if not self:IsDoubleActionBuild() then
            helplog("Call-->HandStatusUserCmd", masterID, true)
            ServiceNUserProxy.Instance:CallHandStatusUserCmd(true, masterID, nil, 1)
        end
    elseif self:IsDoubleActionBuild() then
        redlog("Call-->HandStatusUserCmd", masterID, false)
        ServiceNUserProxy.Instance:CallHandStatusUserCmd(false, nil, nil, 1)
    end
end

function NMyselfPlayer:Logic_Freeze(on)
    if not on then
        NMyselfPlayer.super.Logic_Freeze(self, on)
        return
    end
    FunctionSystem.InterruptMyself(self:IsNoBreakSkill() == true, self.data:IsAttrCanMove())
    NMyselfPlayer.super.Logic_Freeze(self, on)
end

function NMyselfPlayer:Logic_DeepFreeze(on)
    if not on then
        NMyselfPlayer.super.Logic_DeepFreeze(self, on)
        return
    end
    FunctionSystem.InterruptMyself(self:IsNoBreakSkill() == true, self.data:IsAttrCanMove())
    NMyselfPlayer.super.Logic_DeepFreeze(self, on)
end

function NMyselfPlayer:Logic_BreakWeakFreeze()
    self.data:ForceClearWeakFreezeSkillBuff()
    if 0 == ((self.data.props:GetPropByName("Freeze"))):GetValue() then
        self:Logic_Freeze(false)
    end
end

function NMyselfPlayer:Logic_NoAct(on)
    if not on then
        NMyselfPlayer.super.Logic_NoAct(self, on)
        return
    end
    FunctionSystem.InterruptMyself(self:IsNoBreakSkill() == true, self.data:IsAttrCanMove())
    NMyselfPlayer.super.Logic_NoAct(self, on)
end

function NMyselfPlayer:Logic_FearRun(on)
    if on then
        FunctionSystem.InterruptMyself(self:IsNoBreakSkill() == true)
    else
        self:Client_DirMoveEnd()
    end
    NMyselfPlayer.super.Logic_FearRun(self, on)
end

function NMyselfPlayer:Logic_CheckCanUseSkill(p)
    local propName = p.propVO.name
    local isRelatedProp = CannotUseSkillProp[propName] ~= nil
    if isRelatedProp then
        local reasonCount = self.cannotUseSkillChecker.reasonCount
        if 0 < p:GetValue() then
            self.cannotUseSkillChecker:SetReason(propName)
        else
            self.cannotUseSkillChecker:RemoveReason(propName)
        end
        if reasonCount ~= self.cannotUseSkillChecker.reasonCount then
            EventManager.Me():PassEvent(MyselfEvent.EnableUseSkillStateChange)
        end
    elseif CheckCanUseSkillProp[propName] ~= nil then
        EventManager.Me():PassEvent(MyselfEvent.EnableUseSkillStateChange)
    end
end

function NMyselfPlayer:Logic_CanUseSkill()
    return not self.cannotUseSkillChecker:HasReason()
end

function NMyselfPlayer:Logic_CheckSkillCanUseByID(skillID)
    if self:Logic_IsFreeCast() then
        return false
    else
        return self:Logic_CheckSkillCanUseBySkillInfo(Game.LogicManager_Skill:GetSkillInfo(skillID))
    end
end

function NMyselfPlayer:Logic_CheckSkillCanUseBySkillInfo(skillInfo)
    local superUse = nil
    if not skillInfo then
        return false
    end
    if skillInfo:IsAllSuperUse() then
        return true
    end
    superUse = skillInfo.staticData.SuperUse
    if skillInfo:IsAttackTypeSkill() then
        if self.data:NoMagicSkill() and skillInfo:IsMagicType() then
            return false
        end
        if self.data:NoPhySkill() and skillInfo:IsPhyType() then
            return false
        end
    end
    if superUse == nil then
        if not self:Logic_CanUseSkill() then
            return false
        end
        if self.data:HasLimitSkill() then
            if self.data:GetLimitSkillTarget(skillInfo:GetSkillID() or 0) == nil then
                return false
            end
        end
        if self.data:HasLimitNotSkill() then
            if self.data:GetLimitNotSkill(skillInfo:GetSkillID() or 0) ~= nil then
                return false
            end
        end
        return not self.data:GetLimitNotElement(skillInfo:GetSkillID() or 0)
    end
    local SkillSuperUse2 = SkillSuperUse
    local reasons = self.cannotUseSkillChecker.reasons
    local res = true
    for k, v in pairs(reasons) do
        if SkillSuperUse2[k] == nil or superUse & SkillSuperUse2[k] == 0 then
            return false
        end
    end
    local stateEffect = skillInfo.staticData.SuperUseEffect
    if not stateEffect then
        return res
    end
    local propStateEffect = ((self.data.props:GetPropByName("StateEffect"))):GetValue()
    if stateEffect == propStateEffect or stateEffect & propStateEffect == propStateEffect then
        return res
    else
        return false
    end
end

function NMyselfPlayer:Logic_CanUseEnsembleSkill(skillInfo)
    if skillInfo == nil then
        return false
    end
    if not skillInfo:IsChorus() and self.data:Client_GetProps(MyselfData.ClientProps.SelfEnsemble) then
        return true
    end
    local _TeamProxy = TeamProxy.Instance
    if not _TeamProxy:IHaveTeam() then
        return false
    end
    local list = _TeamProxy.myTeam:GetPlayerMemberList(false, true)
    local _NSceneUserProxy = NSceneUserProxy.Instance
    local can, memberCreature = nil
    for i = 1, #list do
        memberCreature = _NSceneUserProxy:Find(list[i].id)
        if memberCreature ~= nil and can == true then
            return true
        end
    end
    return false
end

function NMyselfPlayer:Logic_PeakEffect()
    local peak = self.data.userdata:Get(UDEnum.PEAK_EFFECT) or 0
    if peak ~= 1 then
        return false
    end
    local showPeak = ((FunctionPerformanceSetting.Me())):GetSetting().showPeak
    return showPeak ~= false
end

function NMyselfPlayer:Logic_BeTaunt(open, fromID)
    local InputManager = Game.InputManager
    local disableMove = Game.InputManager.disableMove
    InputManager.disableMove = disableMove + (open and 1 or -1)
    FunctionSystem.InterruptMyselfAI()
    if open then
        self.nextRefreshTauntTime = 0
        self.beTauntGUID = fromID
    else
        self.beTauntGUID = false
        FunctionSystem.WeakInterruptMyself(true)
    end
end

function NMyselfPlayer:Logic_IsBeTaunt()
    return self.beTauntGUID ~= nil and self.beTauntGUID ~= false
end

function NMyselfPlayer:_UpdateBeTaunt()
    local creature = self.beTauntGUID and SceneCreatureProxy.FindCreature(self.beTauntGUID)
    if creature and RoleDefines_Camp.ENEMY == creature.data:GetCamp() then
        self:Client_LockTarget(creature)
        self:Client_AutoAttackTarget(creature)
    end
end

function NMyselfPlayer:Logic_Spin(duration, speed)
    self.ai:PushCommand(FactoryAICMD.Me_GetSpinCmd(duration, speed), self)
end

function NMyselfPlayer:Logic_SpinEnd()
    self.ai:PushCommand(FactoryAICMD.Me_GetSpinEndCmd(), self)
end

function NMyselfPlayer:IsNoBreakSkill()
    if not self.skill:IsCastingSkill() then
        return
    end
    local skillInfo = self.skill.info
    if skillInfo then
        local skillID = skillInfo:GetSkillID()
        return self:GetNoBreakSkills(skillID)
    else
        return
    end
end
