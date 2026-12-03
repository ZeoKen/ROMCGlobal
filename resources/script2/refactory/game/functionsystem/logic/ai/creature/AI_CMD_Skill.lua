-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Creature/AI_CMD_Skill.txt

AI_CMD_Skill = {}

function AI_CMD_Skill:ResetArgs(args)
    args[2]:CopyTo(self.args[1])
end

function AI_CMD_Skill:Construct(args)
    self.args[1] = args[2]:Clone()
    local fromCreature = args[3]
    local info = Game.LogicManager_Skill:GetSkillInfo(self.args[1]:GetSkillID())
    if info and info:AllowConcurrent(fromCreature) then
        self:SetConcurrent(true)
    end
    return 1
end

function AI_CMD_Skill:Deconstruct()
    self.args[1]:Destroy()
    self.args[1] = nil
end

function AI_CMD_Skill:Start(time, deltaTime, creature)
    local skill = creature.skill
    local phaseData = self.args[1]
    local ret, allowInterrupt = skill:SetPhase(phaseData, creature)
    if not ret then
        return ret
    end
    if allowInterrupt then
        self:SetInterruptLevel(2)
    else
        self:SetInterruptLevel(1)
    end
    return ret
end

function AI_CMD_Skill:End(time, deltaTime, creature)
    local skill = creature.skill
    skill:End(creature)
    if skill.info:NoWait(creature) then
        creature.ai:SetNoIdleAction()
    elseif not skill.info:NoAttackWait(creature) then
        local endAction = skill.info:GetEndAction(creature)
        if nil == endAction or "" == endAction then
            creature.ai:SetIdleAction(Asset_Role.ActionName.AttackIdle)
        else
            creature.ai:SetIdleAction(endAction)
        end
    end
end

function AI_CMD_Skill:Update(time, deltaTime, creature)
    local skill = creature.skill
    skill:Update(time, deltaTime, creature)
    if skill.interrupt then
        self:SetInterruptLevel(2)
    end
    if not skill.running then
        self:End(time, deltaTime, creature)
    end
end

function AI_CMD_Skill.ToString()
    return "AI_CMD_Skill", AI_CMD_Skill
end
