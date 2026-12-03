-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Skill/Logic/SkillLogic_Single.txt

local SelfClass = {}
setmetatable(SelfClass, { __index = SkillLogic_TargetCreature })
local SuperClass = SkillLogic_TargetCreature
return SelfClass
