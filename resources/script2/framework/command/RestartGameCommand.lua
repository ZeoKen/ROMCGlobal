-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/RestartGameCommand.txt

local RestartGameCommand = class("RestartGameCommand", pm.SimpleCommand)

function RestartGameCommand:execute(note)
    ((FunctionNetError.Me())):ErrorBackToLogin()
end

return RestartGameCommand
