-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/Logic/SkillLogic_PointRange.txt

local SelfClass = {}
setmetatable(SelfClass, { __index = SkillLogic_TargetPoint })
local SuperClass = SkillLogic_TargetPoint

function SelfClass.GetPointEffectSize(skillInfo, creature)
    local size = skillInfo:GetBaseTargetRange() * 2
    local scale = skillInfo:GetTrapEffectScale(creature)
    if scale ~= 1 then
        size = size * scale
    end
    return size
end

function SelfClass:Client_DoDeterminTargets(creature, creatureArray, maxCount, sortFunc)
    SuperClass.Client_DoDeterminTargets(self, creature, creatureArray)
    local skillInfo = self.info
    local range = skillInfo:GetTargetRange(creature)
    if 0 < range then
        local p = self.phaseData:GetPosition()
        SkillLogic_Base.SearchTargetInRange(creatureArray, p, range, skillInfo, creature, nil,
            sortFunc)
    end
end

function SelfClass.GetIndicatorRange(skillInfo, creature)
    return skillInfo:GetLaunchRange(creature) * 2
end

function SelfClass.GetShowLength(skillinfo, creature)
    return skillinfo:GetLaunchRange(creature) / 2
end

return SelfClass
