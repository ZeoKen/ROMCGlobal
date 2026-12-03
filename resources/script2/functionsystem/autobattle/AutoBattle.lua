-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/AutoBattle/AutoBattle.txt

AutoBattle = class("AutoBattle")
local tempCreatureArray = {}
AutoBattle.ResearchTargetTime = 2000
AutoBattle.ChangeTargetTime = 100
AutoBattle.SearchTargetDistance = 10
AutoBattle.DistanceOffset = 0.5
AutoBattle.MoveDistance = 2
AutoBattle.SelectAnimTime = 350
AutoBattle.SelectScale = 1.5
AutoBattle.SearchRandomDistance = 5
AutoBattle.SquareSearchRandomDistance = 25
AutoBattle.currentCreature = nil
AutoBattle.searchPosition = nil
AutoBattle.searchRange = nil
AutoBattle.squareSearchRange = nil
AutoBattle.randomTarget = nil
AutoBattle.hatredTarget = nil
AutoBattle.hatredMinDistance = 999999999

local function TargetFilter(targetCreature, searchTargetArgs)
    local data = targetCreature.data
    if data == nil then
        return true
    end
    if data:NoAutoAttack() then
        return Game.MapManager:IsInDungeon()
    else
        return not data:GetFeature_IgnoreAutoBattle()
    end
end

AutoBattle.TargetFilter = TargetFilter

local function SearchRandomTarget(targetCreature, skillInfo)
    local dist = VectorUtility.DistanceXZ_Square(AutoBattle.searchPosition,
        targetCreature:GetPosition())
    if nil ~= AutoBattle.searchRange and AutoBattle.squareSearchRange < dist then
        return false
    end
    if not (dist < AutoBattle.SquareSearchRandomDistance)
        or not TargetFilter(targetCreature)
        or not skillInfo:CheckTarget(AutoBattle.currentCreature, targetCreature) then
        return false
    end
    AutoBattle.randomTarget = targetCreature
    return RandomUtil.Range(1, 10) < 5
end

local function SearchHatredTarget(targetCreature, hatredTime, skillInfo)
    if not TargetFilter(targetCreature)
        or not skillInfo:CheckTarget(AutoBattle.currentCreature, targetCreature) then
        return false
    end
    do
        local dist = VectorUtility.DistanceXZ(AutoBattle.searchPosition,
            targetCreature:GetPosition())
        if nil ~= AutoBattle.searchRange and AutoBattle.searchRange < dist then
            return false
        end
        if dist < AutoBattle.hatredMinDistance then
            AutoBattle.hatredTarget = targetCreature
            AutoBattle.hatredMinDistance = dist
        end
    end
    return false
end

function AutoBattle.SeartTarget(creature, skillInfo)
    local teamFirst = skillInfo:TeamFirst(creature)
    local lockedTarget = creature:GetLockTarget()
    if nil ~= lockedTarget then
        if (not teamFirst or lockedTarget:IsInMyTeam())
            and skillInfo:CheckTarget(creature, lockedTarget)
            and TargetFilter(creature, nil) then
            return lockedTarget
        end
    end
    local searchRange = SkillLogic_Base.DefaultSearchRange
    if creature:IsAutoBattleStanding() then
        searchRange = skillInfo:GetLaunchRange(creature)
        AutoBattle.searchRange = searchRange
        AutoBattle.squareSearchRange = searchRange * searchRange
    end
    if not teamFirst then
        AutoBattle.currentCreature = creature
        AutoBattle.searchPosition = creature:GetPosition()
        AutoBattle.randomTarget = nil
        SceneCreatureProxy.ForEachCreature(SearchRandomTarget, skillInfo)
        AutoBattle.currentCreature = nil
        AutoBattle.searchPosition = nil
        AutoBattle.searchRange = nil
        AutoBattle.squareSearchRange = nil
        if nil ~= AutoBattle.randomTarget then
            local targetCreature = AutoBattle.randomTarget
            AutoBattle.randomTarget = nil
            return targetCreature
        end
    end
    local sortComparator = teamFirst and SkillLogic_Base.SortComparator_TeamFirstDistance
        or SkillLogic_Base.SortComparator_Distance
    SkillLogic_Base.SearchTargetInRange(tempCreatureArray, creature:GetPosition(), searchRange,
        skillInfo, creature, TargetFilter, sortComparator)
    local targetCreature = tempCreatureArray[1]
    TableUtility.ArrayClear(tempCreatureArray)
    return targetCreature
end

function AutoBattle:ctor(workCheck, workCheckParam, workCall, workCallParam)
    self.workCheck = workCheck
    self.workCheckParam = workCheckParam
    self.workCall = workCall
    self.workCallParam = workCallParam
    self:Reset()
end

function AutoBattle:Reset()
    self.skillIndex = nil
    if nil == self.skillStatus then
        self.skillStatus = {}
    else
        TableUtility.TableClear(self.skillStatus)
    end
end

function AutoBattle:Update(creature, skillFilter, onlyNoTargetAutoCast, allowResearch)
    if not self.workCheck
        or self.workCheck(self.workCheckParam, creature, skillFilter, onlyNoTargetAutoCast,
            allowResearch) then
        self:Attack(creature, nil, skillFilter, onlyNoTargetAutoCast, allowResearch)
    end
end

function AutoBattle:Attack(creature, targetCreature, skillFilter, onlyNoTargetAutoCast,
    allowResearch)
    local creaturePosition = creature:GetPosition()
    if nil == creaturePosition then
        return false
    end
    local ret, skillIDAndLevel, noTarget, forceLockCreature, skillInfo = self:Attack_Step1(creature,
        skillFilter, onlyNoTargetAutoCast)
    if ret then
        return self:Attack_Step2(creature, targetCreature, skillIDAndLevel, noTarget,
            forceLockCreature, skillInfo, onlyNoTargetAutoCast, allowResearch)
    else
        return false
    end
end

function AutoBattle:Attack_Step1(creature, skillFilter, onlyNoTargetAutoCast)
    local skillIDAndLevel, noTarget, forceLockCreature = self:SelectSkill(creature, skillFilter,
        onlyNoTargetAutoCast)
    if nil == skillIDAndLevel then
        return false
    end
    local skillInfo = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
    return true, skillIDAndLevel, noTarget, forceLockCreature, skillInfo
end

function AutoBattle:Attack_Step2(creature, targetCreature, skillIDAndLevel, noTarget,
    forceLockCreature, skillInfo, onlyNoTargetAutoCast, allowResearch)
    local noSearch = false
    if onlyNoTargetAutoCast or nil ~= targetCreature then
        noSearch = true
    end
    if nil == forceLockCreature then
        forceLockCreature = targetCreature
        local hatredFirst = creature:IsAutoBattleProtectingTeam()
        if hatredFirst and skillInfo:TargetEnemy(creature) then
            AutoBattle.currentCreature = creature
            AutoBattle.searchPosition = creature:GetPosition()
            local AutoBattle2 = AutoBattle
            AutoBattle2.searchRange = creature:IsAutoBattleStanding()
                and skillInfo:GetLaunchRange(creature)
                or nil
            local AutoBattle3 = AutoBattle
            AutoBattle3.squareSearchRange = AutoBattle.searchRange
                and AutoBattle.searchRange * AutoBattle.searchRange
            AutoBattle.hatredTarget = nil
            AutoBattle.hatredMinDistance = 999999999
            Game.LogicManager_Hatred:ForEach(SearchHatredTarget, skillInfo)
            AutoBattle.currentCreature = nil
            AutoBattle.searchPosition = nil
            AutoBattle.searchRange = nil
            AutoBattle.squareSearchRange = nil
            AutoBattle.hatredMinDistance = 999999999
            if nil ~= AutoBattle.hatredTarget then
                forceLockCreature = AutoBattle.hatredTarget
                AutoBattle.hatredTarget = nil
                noSearch = true
            end
        end
    end
    local forceTargetCreature = false
    local targetPosition = nil
    local skillTargetType = skillInfo:GetTargetType(creature)
    if SkillTargetType.Point == skillTargetType then
        if (noTarget or skillInfo:NoTargetAutoCast()) and nil == forceLockCreature then
            targetPosition = creature:GetPosition()
        else
            forceTargetCreature = true
        end
    elseif SkillTargetType.None == skillTargetType and not noTarget then
        forceTargetCreature = true
    end
    if forceTargetCreature and nil == forceLockCreature then
        if noSearch then
            return false
        end
        forceLockCreature = AutoBattle.SeartTarget(creature, skillInfo)
        if nil == forceLockCreature then
            return false
        end
    end
    if nil ~= forceLockCreature then
        if (SkillTargetType.Creature == skillTargetType or forceTargetCreature)
            and noSearch
            and forceLockCreature == targetCreature
            and not skillInfo:CheckTarget(creature, forceLockCreature) then
            return false
        end
    end
    if skillInfo:GetSkillType() == SkillType.Function then
        return false
    end
    if nil == targetPosition and nil ~= forceLockCreature then
        targetPosition = forceLockCreature:GetPosition()
    end
    if self.workCall then
        self.workCall(self.workCallParam, creature, skillIDAndLevel, forceLockCreature,
            targetPosition, forceTargetCreature, noSearch, TargetFilter, allowResearch)
    else
        creature:Client_UseSkill(skillIDAndLevel, forceLockCreature, targetPosition,
            forceTargetCreature, noSearch, TargetFilter, allowResearch, nil, nil, true, true)
    end
    local skillStatus = self.skillStatus[skillIDAndLevel]
    if nil == skillStatus then
        skillStatus = {}
        self.skillStatus[skillIDAndLevel] = skillStatus
    end
    skillStatus.lastLaunchTime = ServerTime.CurServerTime() / 1000
    return true
end

function AutoBattle:SelectSkill(creature, filter, onlyNoTargetAutoCast)
    local skillProxy = SkillProxy.Instance
    if nil == skillProxy then
        return nil
    end
    local skillItems = skillProxy:GetAutoBattleSkillsWithCombo()
    local startIndex = 1
    if nil ~= self.skillIndex then
        startIndex = self.skillIndex + 1
    end
    local skillItem, skillIndex, noTarget, forceLockCreature = self:LoopGetValidSkill(creature,
        skillItems, startIndex, filter, onlyNoTargetAutoCast)
    if nil == skillItem then
        return nil
    end
    if nil ~= skillIndex then
        self.skillIndex = skillIndex
    end
    return skillItem:GetID(), noTarget, forceLockCreature
end

local AutoBattleHardControlFields = {
    "Freeze", "FearRun", "NoAttack", "NoNormalAttack", "NoAct", "NoSkill", "NoMagicSkill",
    "NoPhySkill"
}
local AutoBattleHardControlStateEffects = {
    [CommonFun.StateEffect.Dizzy] = true,
    [CommonFun.StateEffect.Freeze] = true,
    [CommonFun.StateEffect.Stone] = true,
    [CommonFun.StateEffect.Sleep] = true,
    [CommonFun.StateEffect.Fear] = true,
    [CommonFun.StateEffect.Silence] = true
}
local AutoBattleSoftControlStateEffect = CommonFun.StateEffect.NoMove

local function IsAutoBattleControlBuffEffect(effect)
    if nil == effect then
        return false
    end
    for i = 1, #AutoBattleHardControlFields do
        if 1 == effect[ AutoBattleHardControlFields[i] ] then
            return true
        end
    end
    if 1 == effect.NoMove then
        return true
    end
    local stateEffect = effect.StateEffect
    if nil == stateEffect then
        return false
    end
    return true == AutoBattleHardControlStateEffects[stateEffect]
        or AutoBattleSoftControlStateEffect == stateEffect
end

function AutoBattle.HasType16StateEffect(targetCreature)
    if nil == targetCreature or nil == targetCreature.data then
        return false
    end
    local data = targetCreature.data
    if nil ~= data.props then
        local stateEffect = ((data.props:GetPropByName("StateEffect"))):GetValue()
        if nil ~= stateEffect and 0 ~= stateEffect then
            return true
        end
    end
    local buffIDActives = data.buffIDActives
    if nil == buffIDActives then
        return false
    end
    for buffID, active in pairs(buffIDActives) do
        if active then
            local buff = Table_Buffer[buffID]
            if nil ~= buff and IsAutoBattleControlBuffEffect(buff.BuffEffect) then
                return true
            end
        end
    end
    return false
end

function AutoBattle:IsSkillAutoBattleValid(creature, skillIDAndLevel, autoBattleParams, skillInfo)
    local forceLockCreature = nil
    if nil == autoBattleParams then
        return true, forceLockCreature
    end
    if 1 == autoBattleParams.type then
        local skillStatus = self.skillStatus[skillIDAndLevel]
        if nil == skillStatus
            or nil == skillStatus.lastLaunchTime
            or not (ServerTime.CurServerTime() / 1000 < skillStatus.lastLaunchTime
                + autoBattleParams.time) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 2 == autoBattleParams.type then
        return false
    end
    if 3 == autoBattleParams.type then
        local props = creature.data.props
        local maxHP, HP
        if nil == props or not (autoBattleParams.value / 100.0 * maxHP <= HP) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 5 == autoBattleParams.type then
        local myTeam = TeamProxy.Instance.myTeam
        if nil == myTeam then
            return false
        end
        local members = myTeam:GetMembersList()
        if nil == members then
            return false
        end
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local skillLaunchRange = skillInfo2:GetLaunchRange(creature)
        local squareSkillLaunchRange = skillLaunchRange * skillLaunchRange
        local rolePosition = creature:GetPosition()
        local minHPPercent = 1
        local minHPCreature = nil
        local checkDragonContract = autoBattleParams.checkDragonContract
        local dragonContract = nil
        if checkDragonContract then
            dragonContract = Game.Myself:GetDragonContract()
            if dragonContract then
                local memberCreature = SceneCreatureProxy.FindCreature(dragonContract)
                local m = myTeam:GetMemberByGuid(dragonContract)
                if nil == memberCreature or memberCreature:IsDead() then
                    return false
                end
                if squareSkillLaunchRange
                    < VectorUtility.DistanceXZ_Square(rolePosition, memberCreature:GetPosition())
                    or nil == m.hpmax
                    or nil == m.hp then
                    return false
                end
                local maxHP = m.hpmax
                local HP = m.hp
                local HPPercent = HP / maxHP
                if (nil == minHPCreature or HPPercent < minHPPercent)
                    and skillInfo2:CheckTarget(creature, memberCreature) then
                    minHPPercent = HPPercent
                    minHPCreature = memberCreature
                end
            else
                local hasRelation
                for i = 1, #members do
                    local m = members[i]
                    local memberCreature = SceneCreatureProxy.FindCreature(m.id)
                    if nil ~= memberCreature
                        and not memberCreature:IsDead()
                        and hasRelation
                        and not (squareSkillLaunchRange
                            < VectorUtility.DistanceXZ_Square(rolePosition,
                                memberCreature:GetPosition()))
                        and nil ~= m.hpmax
                        and nil ~= m.hp then
                        local maxHP = m.hpmax
                        local HP = m.hp
                        local HPPercent = HP / maxHP
                        if (nil == minHPCreature or HPPercent < minHPPercent)
                            and skillInfo2:CheckTarget(creature, memberCreature) then
                            minHPPercent = HPPercent
                            minHPCreature = memberCreature
                        end
                    end
                end
            end
        else
            for i = 1, #members do
                local m = members[i]
                local memberCreature = SceneCreatureProxy.FindCreature(m.id)
                if nil ~= memberCreature and not memberCreature:IsDead() then
                    local targetNoBuffId = autoBattleParams.target_noBuff
                    local targetHasNoBuff = true
                    if targetNoBuffId ~= nil then
                        targetHasNoBuff = not memberCreature.data:HasBuffID(targetNoBuffId)
                    end
                    if targetHasNoBuff
                        and not (squareSkillLaunchRange
                            < VectorUtility.DistanceXZ_Square(rolePosition,
                                memberCreature:GetPosition()))
                        and nil ~= m.hpmax
                        and nil ~= m.hp then
                        local maxHP = m.hpmax
                        local HP = m.hp
                        local HPPercent = HP / maxHP
                        if (nil == minHPCreature or HPPercent < minHPPercent)
                            and skillInfo2:CheckTarget(creature, memberCreature) then
                            minHPPercent = HPPercent
                            minHPCreature = memberCreature
                        end
                    end
                end
            end
        end
        if nil == minHPCreature or autoBattleParams.teamvalue / 100.0 <= minHPPercent then
            return false
        end
        forceLockCreature = minHPCreature
        return true, forceLockCreature
    end
    if 7 == autoBattleParams.type then
        local myTeam = TeamProxy.Instance.myTeam
        if nil == myTeam then
            return false
        end
        local members = myTeam:GetPlayerMemberList(true, true)
        if nil == members then
            return false
        end
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local buffs = skillInfo2:GetTeamBuffs(creature)
        if nil == buffs or #buffs <= 0 then
            return false
        end
        local onlyLockTarget = nil
        if 1 == autoBattleParams.only_lock_target then
            onlyLockTarget = creature:GetLockTarget()
        end
        local followTargetID = nil
        if autoBattleParams.follow_target == 1 then
            local followid = Game.Myself:Client_GetFollowLeaderID()
            if followid ~= 0 then
                followTargetID = followid
            end
        end
        local skillLaunchRange = skillInfo2:GetLaunchRange(creature)
        local squareSkillLaunchRange = skillLaunchRange * skillLaunchRange
        local rolePosition = creature:GetPosition()
        for i = 1, #members do
            local m = members[i]
            local memberCreature = SceneCreatureProxy.FindCreature(m.id)
            if not (nil == memberCreature or memberCreature:IsDead()) then
                local isMatchLock = nil
                if followTargetID == nil then
                    isMatchLock = nil == onlyLockTarget or onlyLockTarget == memberCreature
                else
                    isMatchLock = followTargetID == m.id
                end
                if not (squareSkillLaunchRange
                    < VectorUtility.DistanceXZ_Square(rolePosition, memberCreature:GetPosition()))
                    and not memberCreature:HasBuffs(buffs)
                    and skillInfo2:CheckTarget(creature, memberCreature)
                    and isMatchLock then
                    forceLockCreature = memberCreature
                    break
                end
            end
        end
        if nil == forceLockCreature then
            return false
        else
            return true, forceLockCreature
        end
    end
    if 8 == autoBattleParams.type then
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local buffs = skillInfo2:GetSelfBuffs(creature)
        if buffs ~= nil and creature:HasBuffs(buffs) then
            return false
        end
        buffs = skillInfo2:GetSelectBuffs(creature)
        if buffs == nil or not creature:HasBuffs(buffs) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 9 == autoBattleParams.type then
        local myTeam = TeamProxy.Instance.myTeam
        if nil == myTeam then
            return false
        end
        local members = myTeam:GetMembersList()
        if nil == members then
            return false
        end
        local buffStateEffects = autoBattleParams.state_effect
        if nil == buffStateEffects or #buffStateEffects <= 0 then
            return false
        end
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local skillLaunchRange = skillInfo2:GetLaunchRange(creature)
        local squareSkillLaunchRange = skillLaunchRange * skillLaunchRange
        local rolePosition = creature:GetPosition()
        for i = 1, #members do
            local m = members[i]
            local memberCreature = SceneCreatureProxy.FindCreature(m.id)
            if nil ~= memberCreature
                and not memberCreature:IsDead()
                and not (squareSkillLaunchRange
                    < VectorUtility.DistanceXZ_Square(rolePosition, memberCreature:GetPosition()))
                and memberCreature:HasBuffStates(buffStateEffects)
                and skillInfo2:CheckTarget(creature, memberCreature) then
                forceLockCreature = memberCreature
                break
            end
        end
        if nil == forceLockCreature then
            return false
        else
            return true, forceLockCreature
        end
    end
    if 10 == autoBattleParams.type then
        local myTeam = TeamProxy.Instance.myTeam
        if nil == myTeam then
            return false
        end
        local members = myTeam:GetMembersList()
        if nil == members then
            return false
        end
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local skillLaunchRange = skillInfo2:GetLaunchRange(creature)
        local squareSkillLaunchRange = skillLaunchRange * skillLaunchRange
        local rolePosition = creature:GetPosition()
        for i = 1, #members do
            local m = members[i]
            local memberCreature = SceneCreatureProxy.FindCreature(m.id)
            if nil ~= memberCreature
                and memberCreature:IsDead()
                and not (squareSkillLaunchRange
                    < VectorUtility.DistanceXZ_Square(rolePosition, memberCreature:GetPosition()))
                and skillInfo2:CheckTarget(creature, memberCreature) then
                forceLockCreature = memberCreature
                break
            end
        end
        if nil == forceLockCreature then
            return false
        else
            return true, forceLockCreature
        end
    end
    if 11 == autoBattleParams.type then
        local props = creature.data.props
        local maxHP, HP
        if nil == props or not (HP <= autoBattleParams.value / 100.0 * maxHP) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 12 == autoBattleParams.type then
        if not creature:HasBuff(autoBattleParams.buffid)
            or not (creature:GetBuffLayer(autoBattleParams.buffid) >= autoBattleParams.num) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 13 == autoBattleParams.type then
        local myTeam = TeamProxy.Instance.myTeam
        if nil == myTeam then
            return false
        end
        local members = myTeam:GetMembersList()
        if nil == members then
            return false
        end
        local skillInfo2 = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
        local onlyLockTarget = nil
        if 1 == autoBattleParams.only_lock_target then
            onlyLockTarget = creature:GetLockTarget()
        end
        local skillLaunchRange = skillInfo2:GetLaunchRange(creature)
        local squareSkillLaunchRange = skillLaunchRange * skillLaunchRange
        local rolePosition = creature:GetPosition()
        for i = 1, #members do
            local m = members[i]
            local memberCreature = SceneCreatureProxy.FindCreature(m.id)
            if not (nil == memberCreature
                or memberCreature:IsDead()
                or squareSkillLaunchRange
                    < VectorUtility.DistanceXZ_Square(rolePosition, memberCreature:GetPosition())
                or not (memberCreature:GetBuffLayer(autoBattleParams.buffid) < autoBattleParams.num)
                or not skillInfo2:CheckTarget(creature, memberCreature)) then
                if nil == onlyLockTarget or onlyLockTarget == memberCreature then
                    forceLockCreature = memberCreature
                    break
                end
            end
        end
        if nil == forceLockCreature then
            return false
        else
            return true, forceLockCreature
        end
    end
    if 14 == autoBattleParams.type then
        local _LogicManagerSkill = Game.LogicManager_Skill
        local subSkillList = Game.SkillOptionManager:GetMultiSkillOption(SkillOptionManager.OptionEnum.BuffSkillList,
            skillIDAndLevel)
        if subSkillList == nil then
            return true, forceLockCreature
        end
        local isValid = false
        for i = 1, #subSkillList do
            local skillInfo2 = _LogicManagerSkill:GetSkillInfo(subSkillList[i])
            if not creature:HasBuffs(skillInfo2:GetSelfBuffs(creature))
                and not creature:HasBuffs(skillInfo2:GetSelectBuffs(creature))
                and not CDProxy.Instance:SkillIsInCD(math.floor(subSkillList[i] / 1000)) then
                isValid = true
                break
            end
        end
        if isValid == false then
            return isValid
        else
            return true, forceLockCreature
        end
    end
    if 15 == autoBattleParams.type then
        local props = creature.data.props
        local maxSP, SP
        if nil == props or not (autoBattleParams.value / 100.0 * maxSP <= SP) then
            return true, forceLockCreature
        else
            return false
        end
    end
    if 16 ~= autoBattleParams.type then
        return true, forceLockCreature
    end
    local limitBuffID = autoBattleParams.limit_buff_id
    if limitBuffID and not creature:HasBuff(limitBuffID) then
        return true
    end
    local downID = Game.Myself.data:GetDownID()
    local downCreature = nil
    if downID and downID ~= 0 then
        downCreature = SceneCreatureProxy.FindCreature(downID)
        if nil == downCreature or downCreature:IsDead() then
            return false
        end
    end
    if downCreature and AutoBattle.HasType16StateEffect(downCreature) then
        forceLockCreature = downCreature
        return true, forceLockCreature
    end
    if AutoBattle.HasType16StateEffect(Game.Myself) then
        forceLockCreature = Game.Myself
        return true, forceLockCreature
    else
        return false
    end
end

function AutoBattle:IsSkillItemValid(creature, skillItem, filter, onlyNoTargetAutoCast)
    if nil == skillItem then
        return false
    end
    local skillIDAndLevel = skillItem:GetID()
    if Game.Myself.data:CheckSnowAutoSkillIsActive(skillIDAndLevel) then
        return false
    end
    local skillInfo = Game.LogicManager_Skill:GetSkillInfo(skillIDAndLevel)
    if creature.data:NoAttack() and not skillInfo:IsAllSuperUse() then
        return false
    end
    local nowSkillInfo = creature.skill.info
    if nowSkillInfo
        and nowSkillInfo:GetChant_can_use_skill(Game.Myself)
        and creature.skill:IsCastSkill(creature.skill.phaseData:GetSkillPhase()) then
        local nowPhaseData = creature.skill.phaseData
        if not nowPhaseData
            or not creature.skill:IsCastSkill(nowPhaseData:GetSkillPhase())
            or not nowSkillInfo:CanUseOtherSkill(skillIDAndLevel, Game.Myself) then
            return false
        end
    end
    local noTarget = false
    local forceLockCreature = nil
    local autoBattlePriority = 0
    local autoBattleParams = skillInfo:GetAutoCondition(creature)
    if nil ~= autoBattleParams and 0 < #autoBattleParams then
        local autoBattleValid = false
        for i = 1, #autoBattleParams do
            local p = autoBattleParams[i]
            local valid, targetCreature = self:IsSkillAutoBattleValid(creature, skillIDAndLevel, p,
                skillInfo)
            if valid then
                autoBattleValid = true
                noTarget = 1 == p.no_target
                if p.Replace_ForceTarget == 1 then
                    local myself = Game.Myself
                    local followid = myself:Client_GetFollowLeaderID()
                    local creature2 = SceneCreatureProxy.FindCreature(followid)
                    forceLockCreature = creature2 or myself
                else
                    forceLockCreature = targetCreature
                end
                if nil == p.priority then
                    break
                end
                autoBattlePriority = p.priority
                break
            end
        end
        if not autoBattleValid then
            return false
        end
    end
    if skillItem:IsAutoShortCutLocked() then
        return false
    end
    if not SkillProxy.Instance:SkillCanBeUsed(skillItem) then
        return false
    end
    if 0 < SkillProxy.Instance:SkillInForgetTime(skillIDAndLevel // 1000) then
        return false
    end
    if nil ~= filter and not filter(skillIDAndLevel) then
        return false
    end
    if nil ~= forceLockCreature or not onlyNoTargetAutoCast or skillInfo:NoTargetAutoCast(creature) then
        return true, noTarget, forceLockCreature, autoBattlePriority
    else
        return false
    end
end

function AutoBattle:LoopGetValidSkill(creature, skillItems, startIndex, filter, onlyNoTargetAutoCast)
    local attackSkillIDAndLevel = creature.data:GetAttackSkillIDAndLevel()
    local attackSkillItem, attackSkillIndex = nil
    local attackSkillNoTarget = false
    local attackSkillForceLockCreature, selectedSkillItem, selectedIndex = nil
    local selectedNoTarget = false
    local selectedForceLockCreature = nil
    local selectedPriority = -1
    if nil ~= skillItems and 0 < #skillItems then
        local skillItemCount = #skillItems
        if startIndex <= skillItemCount then
            for i = startIndex, skillItemCount do
                local skillItem = skillItems[i]
                local skillID = skillItem:GetID()
                local valid, noTarget, forceLockCreature2, priority = self:IsSkillItemValid(creature,
                    skillItem, filter, onlyNoTargetAutoCast)
                if valid then
                    if attackSkillIDAndLevel == skillID then
                        attackSkillItem = skillItem
                        attackSkillNoTarget = noTarget
                    elseif (not creature.data:NoSkill() or skillItem:IsAllSuperUse())
                        and not creature:Logic_IsFreeCast()
                        and selectedPriority < priority then
                        selectedSkillItem = skillItem
                        selectedIndex = i
                        selectedNoTarget = noTarget
                        selectedForceLockCreature = forceLockCreature2
                        selectedPriority = priority
                    end
                end
            end
        end
        local endIndex = math.min(startIndex, skillItemCount)
        if 0 < endIndex and 1 < startIndex then
            for i = 1, endIndex do
                local skillItem = skillItems[i]
                local skillID = skillItem:GetID()
                local valid, noTarget, forceLockCreature2, priority = self:IsSkillItemValid(creature,
                    skillItem, filter, onlyNoTargetAutoCast)
                if valid then
                    if attackSkillIDAndLevel == skillID then
                        attackSkillItem = skillItem
                        attackSkillNoTarget = noTarget
                    elseif (not creature.data:NoSkill() or skillItem:IsAllSuperUse())
                        and not creature:Logic_IsFreeCast()
                        and selectedPriority < priority then
                        selectedSkillItem = skillItem
                        selectedIndex = i
                        selectedNoTarget = noTarget
                        selectedForceLockCreature = forceLockCreature2
                        selectedPriority = priority
                    end
                end
            end
        end
    end
    if nil == selectedSkillItem then
        return attackSkillItem, nil, attackSkillNoTarget, forceLockCreature
    else
        return selectedSkillItem, selectedIndex, selectedNoTarget, selectedForceLockCreature
    end
end
