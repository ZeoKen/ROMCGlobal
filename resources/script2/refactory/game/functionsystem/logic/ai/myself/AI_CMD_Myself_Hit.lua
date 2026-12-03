-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_Hit.txt

AI_CMD_Myself_Hit = {}
setmetatable(AI_CMD_Myself_Hit, { __index = AI_CMD_Hit })

function AI_CMD_Myself_Hit:Update(time, deltaTime, creature)
    AI_CMD_Hit.Update(self, time, deltaTime, creature)
end

function AI_CMD_Myself_Hit.ToString()
    return "AI_CMD_Myself_Hit", AI_CMD_Myself_Hit
end
