-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/IdleAI/IdleAI_AutoBattle.txt

IdleAI_AutoBattle = class("IdleAI_AutoBattle")
local UpdateInterval = 0.05
local TableClear = TableUtility.TableClear
local FindCreature = SceneCreatureProxy.FindCreature

function IdleAI_AutoBattle:ctor()
    self.autoBattle = AutoBattle.new()
    self:_ResetSkillInfo()

    function self.targetFilter(target)
        if nil == target then
            return false
        end
        if nil == self.skillInfo or self.skillNoTarget then
            return not (target:IsDead() or target.data:NoAccessable())
        end
        if not self.skillInfo:CheckTarget(Game.Myself, target) then
            return false
        end
        local squareRange
        return not self.standing
            or not (0 < self.skillLaunchRange)
            or not (squareRange
                < VectorUtility.DistanceXZ_Square(target:GetPosition(), Game.Myself:GetPosition()))
    end

    self.on = false
    self.requestOn = nil
    self.lockIDs = {}
    self.protectTeam = false
    self.standing = false
    self.currentTargetGUID = 0
    self.nextUpdateTime = 0
end

function IdleAI_AutoBattle:Clear(idleElapsed, time, deltaTime, creature)
    self.autoBattle:Reset()
    self.nextUpdateTime = 0
end

function IdleAI_AutoBattle:Prepare(idleElapsed, time, deltaTime, creature)
    if nil ~= creature.ai.parent and not creature.ai.forceUpdate and not creature:IsOnHandcart() then
        return false
    end
    if nil ~= self.requestOn then
        local on = self.requestOn
        self.requestOn = nil
        self:_Set(on)
    end
    return self.on
end

function IdleAI_AutoBattle:Start(idleElapsed, time, deltaTime, creature)

end

function IdleAI_AutoBattle:End(idleElapsed, time, deltaTime, creature)

end

function IdleAI_AutoBattle:Update(idleElapsed, time, deltaTime, creature)
    if time < self.nextUpdateTime then
        return true
    end
    self.nextUpdateTime = time + UpdateInterval
    if not next(self.lockIDs) then
        self.autoBattle:Update(creature, nil, nil, true)
        return true
    end
    do
        local ret, skillIDAndLevel, noTarget, forceLockCreature, skillInfo = self.autoBattle:Attack_Step1(creature)
        if not ret then
            return true
        end
        if nil ~= forceLockCreature then
            self.autoBattle:Attack_Step2(creature, nil, skillIDAndLevel, noTarget, forceLockCreature,
                skillInfo, false, true)
            return true
        end
        local targetCreature = self:GetLockTarget(creature, skillInfo, noTarget)
        if targetCreature and not skillInfo:CheckTarget(creature, targetCreature) or noTarget then
            targetCreature = nil
        end
        if nil == targetCreature then
            if noTarget or skillInfo:NoTargetAutoCast(creature) then
                self.autoBattle:Attack_Step2(creature, targetCreature, skillIDAndLevel, noTarget,
                    forceLockCreature, skillInfo, true, true)
            end
        else
            self.autoBattle:Attack_Step2(creature, targetCreature, skillIDAndLevel, noTarget,
                forceLockCreature, skillInfo, false, true)
        end
    end
    return true
end

function IdleAI_AutoBattle:_Set(on)
    self.on = on
    if self.on then
        self.ignoreAutoBattle = true
        Game.AutoBattleManager:SetController(self)
        self.ignoreAutoBattle = nil
        if Game.AutoBattleManager.on then
            local eventManager = EventManager.Me()
            eventManager:DispatchEvent(AutoBattleManagerEvent.StateChanged, Game.AutoBattleManager)
        else
            Game.AutoBattleManager:AutoBattleOn()
        end
    else
        TableClear(self.lockIDs)
        self.currentTargetGUID = 0
        self.protectTeam = false
        self.standing = false
        Game.AutoBattleManager:ClearController(self, true)
    end
end

function IdleAI_AutoBattle:_GetNearestNpc(creature, randomRange)
    local minDis = 999999
    local finalcreature, isLockMVP, isLockMini, isLockDeadBoss = nil
    if Game.Myself and Game.Myself:LearnedAutoLockBoss() then
        isLockMVP = Game.SkillOptionManager:GetSkillOption(SkillOptionManager.OptionEnum.AutoLockMvp)
            == 0
        isLockMini = Game.SkillOptionManager:GetSkillOption(SkillOptionManager.OptionEnum.AutoLockMini)
            == 0
        isLockDeadBoss = Game.SkillOptionManager:GetSkillOption(SkillOptionManager.OptionEnum.AutoLockDeadBoss)
            == 0
    end
    for id, _ in pairs(self.lockIDs) do
        local creature2, dis = NSceneNpcProxy.Instance:FindNearestNpc(creature:GetPosition(), id,
            self.targetFilter, randomRange, true)
        if creature2 and dis then
            local curIsDeadBoss = finalcreature
                and finalcreature.data:IsBossType_Dead()
                and finalcreature.data:GetFeature_CanAutoLock()
            local curIsBoss = finalcreature
                and finalcreature.data:IsBossType_Mvp()
                and finalcreature.data:GetFeature_CanAutoLock()
            local curIsMini = finalcreature
                and finalcreature.data:IsBossType_Mini()
                and finalcreature.data:GetFeature_CanAutoLock()
            local tarCanAutoLock = creature2.data:GetFeature_CanAutoLock()
            local isForceSelect
            if tarCanAutoLock then
                if not isLockDeadBoss or not creature2.data:IsBossType_Dead() or curIsDeadBoss then
                    if not isLockMVP or not creature2.data:IsBossType_Mvp() or curIsBoss then
                        isForceSelect = isLockMini
                            and creature2.data:IsBossType_Mini()
                            and not curIsMini
                    else
                        isForceSelect = true
                    end
                else
                    isForceSelect = true
                end
            else
                isForceSelect = tarCanAutoLock
            end
            local cannotSelect
            if not isLockDeadBoss or not curIsDeadBoss then
                if not isLockMVP or not curIsBoss then
                    if isLockMini then
                        if curIsMini then
                            if creature2.data:IsBossType_Mini() then
                                cannotSelect = not tarCanAutoLock
                            else
                                cannotSelect = true
                            end
                        else
                            cannotSelect = curIsMini
                        end
                    else
                        cannotSelect = isLockMini
                    end
                elseif not creature2.data:IsBossType_Mvp() or not tarCanAutoLock then
                    cannotSelect = true
                elseif isLockMini then
                    if curIsMini then
                        if creature2.data:IsBossType_Mini() then
                            cannotSelect = not tarCanAutoLock
                        else
                            cannotSelect = true
                        end
                    else
                        cannotSelect = curIsMini
                    end
                else
                    cannotSelect = isLockMini
                end
            elseif not creature2.data:IsBossType_Dead() or not tarCanAutoLock then
                cannotSelect = true
            elseif not isLockMVP or not curIsBoss then
                if isLockMini then
                    if curIsMini then
                        if creature2.data:IsBossType_Mini() then
                            cannotSelect = not tarCanAutoLock
                        else
                            cannotSelect = true
                        end
                    else
                        cannotSelect = curIsMini
                    end
                else
                    cannotSelect = isLockMini
                end
            elseif not creature2.data:IsBossType_Mvp() or not tarCanAutoLock then
                cannotSelect = true
            elseif isLockMini then
                if curIsMini then
                    if creature2.data:IsBossType_Mini() then
                        cannotSelect = not tarCanAutoLock
                    else
                        cannotSelect = true
                    end
                else
                    cannotSelect = curIsMini
                end
            else
                cannotSelect = isLockMini
            end
            if finalcreature
                and ((finalcreature.data.props:GetPropByName("Hiding"))):GetValue() == 2 then
                isForceSelect = false
                cannotSelect = true
            end
            if not cannotSelect then
                if isForceSelect or dis < minDis then
                    minDis = dis
                    finalcreature = creature2
                end
            end
        end
    end
    return finalcreature
end

function IdleAI_AutoBattle:_ResetSkillInfo()
    self.skillInfo = nil
    self.skillNoTarget = false
    self.skillLaunchRange = 0
end

function IdleAI_AutoBattle:GetLockTarget(creature, skillInfo, noTarget)
    self.skillInfo = skillInfo
    if nil == skillInfo then
        self.skillNoTarget = false
        self.skillLaunchRange = 0
    else
        if SkillTargetType.Creature == skillInfo:GetTargetType(self) then
            self.skillNoTarget = false
        else
            self.skillNoTarget = noTarget or false
        end
        self.skillLaunchRange = skillInfo:GetLaunchRange(creature)
    end
    local lockedTarget = creature:GetLockTarget()
    if nil ~= lockedTarget
        and nil ~= lockedTarget.data
        and nil ~= lockedTarget.data.staticData
        and self.lockIDs[lockedTarget.data.staticData.id]
        and self.targetFilter(lockedTarget) then
        self.currentTargetGUID = 0
        self:_ResetSkillInfo()
        return lockedTarget
    end
    local targetCreature = nil
    if 0 ~= self.currentTargetGUID then
        targetCreature = FindCreature(self.currentTargetGUID)
        if nil == targetCreature then
            self.currentTargetGUID = 0
        elseif self.targetFilter(targetCreature) then
            self:_ResetSkillInfo()
            return targetCreature
        end
    end
    local randomRange = nil
    if nil == skillInfo then
        randomRange = AutoBattle.SearchRandomDistance
    else
        randomRange = skillInfo:GetLaunchRange(creature)
        if randomRange == nil or randomRange <= 0 then
            randomRange = AutoBattle.SearchRandomDistance
        end
    end
    targetCreature = self:_GetNearestNpc(creature, randomRange)
    if nil == targetCreature then
        local myself = Game.Myself
        if myself == nil or not self.targetFilter(myself) then
            self:_ResetSkillInfo()
            return nil
        end
        self:_ResetSkillInfo()
        return myself
    end
    if targetCreature.data ~= nil then
        self.currentTargetGUID = targetCreature.data.id
    end
    self:_ResetSkillInfo()
    return targetCreature
end

function IdleAI_AutoBattle:SearchLockTarget(creature, skillInfo, noTarget)
    self.skillInfo = skillInfo
    if nil == skillInfo then
        self.skillNoTarget = false
        self.skillLaunchRange = 0
    else
        if SkillTargetType.Creature == skillInfo:GetTargetType(self) then
            self.skillNoTarget = false
        else
            self.skillNoTarget = noTarget or false
        end
        self.skillLaunchRange = skillInfo:GetLaunchRange(creature)
    end
    local randomRange = nil
    if nil == skillInfo then
        randomRange = AutoBattle.SearchRandomDistance
    else
        randomRange = skillInfo:GetLaunchRange(creature)
        if randomRange <= 0 then
            randomRange = AutoBattle.SearchRandomDistance
        end
    end
    targetCreature = self:_GetNearestNpc(creature, randomRange)
    if nil == targetCreature then
        self.currentTargetGUID = 0
    else
        self.currentTargetGUID = targetCreature.data.id
    end
    self:_ResetSkillInfo()
    return targetCreature
end

function IdleAI_AutoBattle:IsProtectingTeam(creature)
    return self.on and self.protectTeam
end

function IdleAI_AutoBattle:IsStanding(creature)
    return self.on and self.standing
end

function IdleAI_AutoBattle:Request_ClearCurrentTarget()
    self.currentTargetGUID = 0
end

function IdleAI_AutoBattle:Request_SetLockID(lockID)
    helplog("Request_SetLockID", lockID)
    self.lockIDs[lockID] = 1
    if lockID == 0 then
        self.currentTargetGUID = 0
    end
end

function IdleAI_AutoBattle:Request_UnSetLockID(lockID)
    helplog("Request_UnSetLockID", lockID)
    self.lockIDs[lockID] = nil
    if not next(self.lockIDs) then
        self:_Set(false)
    end
end

function IdleAI_AutoBattle:Request_SetProtectTeam(on)
    self.protectTeam = on
end

function IdleAI_AutoBattle:Request_SetStanding(on)
    self.standing = on
end

function IdleAI_AutoBattle:Request_Set(on)
    helplog("Request_Set", on)
    self.requestOn = on
end

function IdleAI_AutoBattle:AutoBattleOn()
    if self.ignoreAutoBattle then
        return
    end
    if nil == self.requestOn then
        if self.on then
            return
        end
    elseif self.requestOn then
        return
    end
    Game.Myself.ai:SetAuto_Battle(true, Game.Myself)
end

function IdleAI_AutoBattle:AutoBattleOff()
    if self.ignoreAutoBattle then
        return
    end
    if nil == self.requestOn then
        if not self.on then
            return
        end
    elseif not self.requestOn then
        return
    end
    local myself = Game.Myself
    local myAI = myself.ai
    myAI:SetAuto_Battle(false, myself)
end

function IdleAI_AutoBattle:AutoBattleLost()
    if self.on then
        self:_Set(false)
    end
end
