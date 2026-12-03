-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/SkillLogic_TargetNone.txt

SkillLogic_TargetNone = { TargetType = SkillTargetType.None }
setmetatable(SkillLogic_TargetNone, { __index = SkillLogic_Base })
local SuperClass = SkillLogic_Base

function SkillLogic_TargetNone:Cast(creature)
    if not SuperClass.Cast(self, creature) then
        return false
    end
    local angleY = self.phaseData:GetAngleY()
    if not self.info:CheckIsMoveAround(true, true)
        and angleY ~= nil
        and creature:GetCreatureType() == Creature_Type.Npc
        and not self.info:NoSetNpcAngle() then
        creature.logicTransform:SetAngleY(angleY)
    end
    return true
end

function SkillLogic_TargetNone:Attack(creature, isAttackSkill, isTriggerSkill, noAttackCallback)
    local angleY = self.phaseData:GetAngleY()
    if angleY ~= nil
        and creature:GetCreatureType() == Creature_Type.Npc
        and not self.info:NoSetNpcAngle() then
        creature.logicTransform:SetAngleY(angleY)
    end
    return SuperClass.Attack(self, creature, isAttackSkill, isTriggerSkill, noAttackCallback)
end

function SkillLogic_TargetNone:Client_DoDeterminTargets(creature, creatureArray, maxCount)
    local skillInfo = self.info
    if not skillInfo:SelectLockedTarget(creature) then
        return
    end
    local lockedCreature = creature:GetLockTarget()
    if nil == lockedCreature or not skillInfo:CheckTarget(creature, lockedCreature) then
        return
    end
    local range = skillInfo:GetLaunchRange(creature)
    local distance
    if 0 < range and range * range < distance then
        return
    end
    if 1 == maxCount then
        TableUtility.ArrayPushFront(creatureArray, lockedCreature)
    else
        TableUtility.ArrayPushBack(creatureArray, lockedCreature)
    end
end
