-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_Skill_TargetPoint.txt

local MoveToHelper = AI_CMD_Myself_MoveToHelper
local SkillCMD = {}
local SkillCMD_Track = {}
local SkillCMD_Run = {}
setmetatable(SkillCMD_Run, { __index = AI_CMD_Myself_Skill_Run })
local phaseCMD, nextPhaseCMD = nil

function SkillCMD:Start(time, deltaTime, creature)
    local args = self.args
    if nil == args[3] and not args[17] then
        return false
    end
    if args[17] then
        args[3] = ((FunctionSkillTargetPointLauncher.Me())):GetTargetPointPostion()
    end
    if nil == args[3] then
        return false
    end
    local skill = creature.skill
    local skillInfo = skill.info
    local launchRange = 0
    if not args[8] then
        launchRange = skillInfo:GetLaunchRange(creature)
    end
    local currentPosition
    if not (0 < launchRange)
        or not (VectorUtility.DistanceXZ_Square(currentPosition, args[3]) > launchRange
            * launchRange) then
        if SkillCMD_Run.Start(self, time, deltaTime, creature) then
            phaseCMD = SkillCMD_Run
            return true
        else
            return false
        end
    end
    if creature:IsAutoBattleStanding() then
        creature:Client_ClearAutoBattleCurrentTarget()
        return false
    end
    if not SkillCMD_Track.Start(self, time, deltaTime, creature) then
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
    if nil ~= nextPhaseCMD then
        phaseCMD = nextPhaseCMD
        nextPhaseCMD = nil
        self:SetKeepAlive(true)
    end
end

function SkillCMD:Update(time, deltaTime, creature)
    phaseCMD.Update(self, time, deltaTime, creature)
end

function SkillCMD_Track:Start(time, deltaTime, creature)
    if MoveToHelper.Start(self, time, deltaTime, creature, self.args[3], self.args[4]) then
        self:SetInterruptLevel(2)
        return true
    else
        return false
    end
end

function SkillCMD_Track:End(time, deltaTime, creature)
    MoveToHelper.End(self, time, deltaTime, creature)
end

function SkillCMD_Track:Update(time, deltaTime, creature)
    local currentPosition = creature:GetPosition()
    local skill = creature.skill
    local skillInfo = skill.info
    local launchRange = skillInfo:GetLaunchRange(creature)
    if self.args[17] then
        self.args[3] = ((FunctionSkillTargetPointLauncher.Me())):GetTargetPointPostion()
        if not self.args[3] then
            self:End(time, deltaTime, creature)
            return
        end
    end
    if VectorUtility.DistanceXZ_Square(currentPosition, self.args[3]) < launchRange * launchRange then
        nextPhaseCMD = SkillCMD_Run
        self:End(time, deltaTime, creature)
        return
    end
    if creature:IsAutoBattleStanding() then
        creature:Client_ClearAutoBattleCurrentTarget()
        self:End(time, deltaTime, creature)
        return
    end
    MoveToHelper.Update(self, time, deltaTime, creature)
end

function SkillCMD_Run:Start(time, deltaTime, creature)
    return AI_CMD_Myself_Skill_Run.Start(self, time, deltaTime, creature, nil, self.args[3],
        self.args[7], self.args[9], self.args[10], self.args[11])
end

return SkillCMD
