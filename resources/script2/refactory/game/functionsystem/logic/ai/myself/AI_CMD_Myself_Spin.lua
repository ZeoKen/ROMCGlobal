-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_Spin.txt

AI_CMD_Myself_Spin = {}
setmetatable(AI_CMD_Myself_Spin, { __index = AI_CMD_Spin })

function AI_CMD_Myself_Spin:Update(time, deltaTime, creature)
    AI_CMD_Spin.Update(self, time, deltaTime, creature)
end

function AI_CMD_Myself_Spin.ToString()
    return "AI_CMD_Myself_Spin", AI_CMD_Myself_Spin
end
