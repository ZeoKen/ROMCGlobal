-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/Logic/SkillLogic_SelfRange.txt

local SelfClass = {}
setmetatable(SelfClass, { __index = SkillLogic_TargetNone })
local SuperClass = SkillLogic_TargetNone

function SelfClass:Client_DoDeterminTargets(creature, creatureArray, maxCount, sortFunc)
    SuperClass.Client_DoDeterminTargets(self, creature, creatureArray)
    local skillInfo = self.info
    local range = skillInfo:GetTargetRange(creature)
    if not (0 < range) then
        return
    end
    do
        local p = creature:GetPosition()
        if skillInfo:UseCircleTraceCenter(creature) then
            local circleTraceCenterPosition = creature:GetCircleTraceCenterPosition()
            if circleTraceCenterPosition then
                p = circleTraceCenterPosition
            end
        end
        local minRange = skillInfo:GetTargetMinRange()
        local minRangeSquare = minRange * minRange
        SkillLogic_Base.SearchTargetInRange(creatureArray, p, range, skillInfo, creature,
            0 < minRange
                and function(targetCreature, args)
                    return VectorUtility.DistanceXZ_Square(p, targetCreature:GetPosition())
                        >= minRangeSquare
                end
                or nil,
            sortFunc)
    end
end

function SelfClass.GetShowLength(skillinfo, creature)
    return skillinfo:GetTargetRange(creature)
end

return SelfClass
