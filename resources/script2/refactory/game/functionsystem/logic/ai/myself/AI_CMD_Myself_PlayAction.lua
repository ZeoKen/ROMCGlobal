-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/Myself/AI_CMD_Myself_PlayAction.txt

AI_CMD_Myself_PlayAction = {}
setmetatable(AI_CMD_Myself_PlayAction, { __index = AI_CMD_PlayAction })

function AI_CMD_Myself_PlayAction.ToString()
    return "AI_CMD_Myself_PlayAction", AI_CMD_Myself_PlayAction
end
