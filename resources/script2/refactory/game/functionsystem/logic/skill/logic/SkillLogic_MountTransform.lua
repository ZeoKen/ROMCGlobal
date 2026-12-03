-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/Logic/SkillLogic_MountTransform.txt

local SelfClass = {}
setmetatable(SelfClass, { __index = SkillLogic_TargetNone })
local SuperClass = SkillLogic_TargetNone

function SelfClass:Attack(creature, isAttackSkill, isTriggerSkill)
    if creature:Logic_PlayMountTransformAction(SelfClass.OnTransformCallback,
        { creatureGUID = creature.data.id, instanceID = self.instanceID }) then
        local ret, actionPlayed, attackSpeed = SuperClass.Attack(self, creature, isAttackSkill,
            isTriggerSkill, true)
        return ret, true, attackSpeed
    else
        return false, false
    end
end

function SelfClass.OnTransformCallback(args)
    local creatureGUID = args and args.creatureGUID
    local skillInstanceID = args and args.instanceID
    local creature = SceneCreatureProxy.FindCreature(creatureGUID)
    if not creature then
        return
    end
    if creature.skill.instanceID == skillInstanceID then
        creature:Logic_OnMountTransformActionFinished()
        SkillLogic_Base.OnAttackFinished(creatureGUID, skillInstanceID)
        return
    else
        return
    end
end

return SelfClass
