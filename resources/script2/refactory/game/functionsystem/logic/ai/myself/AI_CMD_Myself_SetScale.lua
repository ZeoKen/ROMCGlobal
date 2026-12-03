-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_SetScale.txt

AI_CMD_Myself_SetScale = {}
setmetatable(AI_CMD_Myself_SetScale, { __index = AI_CMD_SetScale })

function AI_CMD_Myself_SetScale.ToString()
    return "AI_CMD_Myself_SetScale", AI_CMD_Myself_SetScale
end
