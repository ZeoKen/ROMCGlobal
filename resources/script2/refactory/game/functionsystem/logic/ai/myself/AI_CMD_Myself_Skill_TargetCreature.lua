-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_Skill_TargetCreature.txt

local AccessHelper = AI_CMD_Myself_AccessHelper
local SkillCMD = {}
local SkillCMD_Track = {}
local SkillCMD_Run = {}
setmetatable(SkillCMD_Run, { __index = AI_CMD_Myself_Skill_Run })
local phaseCMD, nextPhaseCMD = nil
local ResearchInterval = 0.5
local nextResearchTime = 0

function SkillCMD:Start(time, deltaTime, creature)
    local args = self.args
    local targetCreature = SceneCreatureProxy.FindCreature(args[2])
    if nil == targetCreature or Game.Myself == targetCreature then
        return false
    end
    if SkillCMD_Run == phaseCMD then
        if phaseCMD.Start(self, time, deltaTime, creature, targetCreature) then
            return true
        end
        phaseCMD = nil
        return false
    end
    local targetPosition = targetCreature:GetPosition()
    local skill = creature.skill
    local skillInfo = skill.info
    local launchRange = 0
    if not args[8] then
        launchRange = skillInfo:GetLaunchRange(creature)
    end
    local currentPosition
    if not (0 < launchRange)
        or not (VectorUtility.DistanceXZ_Square(currentPosition, targetPosition) > launchRange
            * launchRange) then
        if SkillCMD_Run.Start(self, time, deltaTime, creature, targetCreature, args[16]) then
            phaseCMD = SkillCMD_Run
            return true
        else
            return false
        end
    end
    if creature:IsAutoBattleStanding() then
        creature:Client_ClearAutoBattleCurrentTarget()
        local lockedTarget = creature:GetLockTarget()
        if lockedTarget == targetCreature then
            creature:Client_LockTarget(nil)
        end
        return false
    end
    if not SkillCMD_Track.Start(self, time, deltaTime, creature, targetCreature, launchRange,
        args[4]) then
        return false
    end
    phaseCMD = SkillCMD_Track
    if args[12] then
        self:SetConcurrent(false)
    end
    return true
end

function SkillCMD:End(time, deltaTime, creature)
    phaseCMD.End(self, time, deltaTime, creature)
    if nil == nextPhaseCMD then
        phaseCMD = nil
    else
        phaseCMD = nextPhaseCMD
        nextPhaseCMD = nil
        self:SetKeepAlive(true)
    end
end

function SkillCMD:Update(time, deltaTime, creature)
    phaseCMD.Update(self, time, deltaTime, creature)
end

function SkillCMD_Track:Start(time, deltaTime, creature, targetCreature, launchRange, ignoreNavMesh)
    local ret, canLaunch = AccessHelper.Start(self, time, deltaTime, creature, targetCreature,
        launchRange, ignoreNavMesh)
    if canLaunch then
        nextPhaseCMD = SkillCMD_Run
    elseif ret then
        self:SetInterruptLevel(2)
        nextResearchTime = time + ResearchInterval
    end
    return ret
end

function SkillCMD_Track:End(time, deltaTime, creature)
    AccessHelper.End(self, time, deltaTime, creature)
end

function SkillCMD_Track:Update(time, deltaTime, creature)
    local targetCreature = SceneCreatureProxy.FindCreature(self.args[2])
    if nil == targetCreature then
        self:End(time, deltaTime, creature)
        return
    end
    local skill = creature.skill
    local skillInfo = skill.info
    local launchRange = skillInfo:GetLaunchRange(creature)
    local ret, canLaunch = AccessHelper.Update(self, time, deltaTime, creature, targetCreature,
        launchRange, self.args[4])
    if ret then
        if canLaunch then
            nextPhaseCMD = SkillCMD_Run
        end
        self:End(time, deltaTime, creature)
    elseif creature:IsAutoBattleStanding() then
        creature:Client_ClearAutoBattleCurrentTarget()
        local lockedTarget = creature:GetLockTarget()
        if lockedTarget == targetCreature then
            creature:Client_LockTarget(nil)
        end
        self:End(time, deltaTime, creature)
        return
    elseif self.args[6] and nextResearchTime < time then
        nextResearchTime = time + ResearchInterval
        targetCreature = SkillCMD_Track.SearchTarget(self, time, deltaTime, creature)
        if nil ~= targetCreature then
            self.args[2] = targetCreature.data.id
        end
    end
end

local tempCreatureArray = {}

function SkillCMD_Track:SearchTarget(time, deltaTime, creature)
    local targetCreature = nil
    local skill = creature.skill
    local skillInfo = skill.info
    local launchRange = skillInfo:GetLaunchRange(creature)
    local teamFirst = skillInfo:TeamFirst(creature)
    local hatredFirst = creature:IsAutoBattleProtectingTeam() and skillInfo:TargetEnemy(creature)
    local searchRange = 40
    if hatredFirst then
        SkillLogic_Base.SearchTargetInRange(tempCreatureArray, creature:GetPosition(), searchRange,
            skillInfo, creature, AutoBattle.TargetFilter,
            SkillLogic_Base.SortComparator_HatredFirstDistance)
        targetCreature = tempCreatureArray[1]
        TableUtility.ArrayClear(tempCreatureArray)
        if nil == targetCreature or not targetCreature:IsHatred() then
            local autoBattleLockTarget, lockIDs = creature.ai:SearchAutoBattleLockTarget(creature,
                skillInfo)
            if nil ~= autoBattleLockTarget then
                targetCreature = autoBattleLockTarget
            end
        end
    elseif teamFirst then
        SkillLogic_Base.SearchTargetInRange(tempCreatureArray, creature:GetPosition(), searchRange,
            skillInfo, creature, AutoBattle.TargetFilter,
            SkillLogic_Base.SortComparator_TeamFirstDistance)
        targetCreature = tempCreatureArray[1]
        TableUtility.ArrayClear(tempCreatureArray)
        if nil == targetCreature or not targetCreature:IsInMyTeam() then
            local autoBattleLockTarget, lockIDs = creature.ai:SearchAutoBattleLockTarget(creature,
                skillInfo)
            if nil ~= autoBattleLockTarget then
                targetCreature = autoBattleLockTarget
            end
        end
    else
        local autoBattleLockTarget, lockIDs = creature.ai:SearchAutoBattleLockTarget(creature,
            skillInfo)
        if nil == autoBattleLockTarget then
            SkillLogic_Base.SearchTargetInRange(tempCreatureArray, creature:GetPosition(),
                searchRange, skillInfo, creature, AutoBattle.TargetFilter,
                SkillLogic_Base.SortComparator_Distance)
            targetCreature = tempCreatureArray[1]
            TableUtility.ArrayClear(tempCreatureArray)
        else
            targetCreature = autoBattleLockTarget
        end
    end
    if nil ~= targetCreature then
        creature:Client_LockTarget(targetCreature)
    end
    return targetCreature
end

function SkillCMD_Run:Start(time, deltaTime, creature, targetCreature)
    return AI_CMD_Myself_Skill_Run.Start(self, time, deltaTime, creature, targetCreature,
        targetCreature:GetPosition(), self.args[7], self.args[9], self.args[10], self.args[11],
        self.args[16])
end

return SkillCMD
