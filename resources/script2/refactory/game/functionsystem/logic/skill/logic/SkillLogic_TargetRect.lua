-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/Logic/SkillLogic_TargetRect.txt

local SelfClass = {}
setmetatable(SelfClass, { __index = SkillLogic_TargetCreature })
local SuperClass = SkillLogic_TargetCreature
local FindCreature = SceneCreatureProxy.FindCreature
local tempVector2 = LuaVector2.Zero()
local tempVector2_1 = LuaVector2.Zero()
local vecMyForward = LuaVector3(0, 0, 0)
local vecNpcToMe = LuaVector3(0, 0, 0)

function SelfClass:Client_DoDeterminTargets(creature, creatureArray, maxCount, sortFunc)
    SuperClass.Client_DoDeterminTargets(self, creature, creatureArray, maxCount)
    local targetCreature = FindCreature(self.targetCreatureGUID)
    if targetCreature == nil then
        return
    end
    local skillInfo = self.info
    local p = creature:GetPosition()
    local angleY = VectorHelper.GetAngleByAxisY(p, targetCreature:GetPosition())
    if skillInfo:IsArc() then
        local range = skillInfo.logicParam.distance
        if 0 < range then
            LuaVector3.Better_Set(vecMyForward, creature:GetForward())
            SkillLogic_Base.SearchTargetInRange(creatureArray, p, range, skillInfo, creature,
                function(targetCreature, args)
                    local halfAngle = skillInfo.logicParam.angle or 0
                    halfAngle = halfAngle / 2
                    VectorUtility.Asign_3(vecNpcToMe, targetCreature:GetPosition())
                    local myselfPos = creature:GetPosition()
                    LuaVector3.Sub(vecNpcToMe, myselfPos)
                    return LuaVector3.Angle(vecNpcToMe, vecMyForward) < halfAngle
                end,
                sortFunc)
        end
    else
        skillInfo:GetTargetForwardRect(creature, tempVector2, tempVector2_1)
        SkillLogic_Base.SearchTargetInRect(creatureArray, p, tempVector2, tempVector2_1, angleY,
            skillInfo, creature, nil, sortFunc)
    end
end

function SelfClass.GetShowLength(skillinfo, creature)
    skillinfo:GetTargetForwardRect(creature, tempVector2, tempVector2_1)
    return tempVector2_1[1], tempVector2_1[2]
end

return SelfClass
