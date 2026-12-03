-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/PlayerTeamInfoCommand.txt

PlayerTeamInfoCommand = class("PlayerTeamInfoCommand", pm.SimpleCommand)

function PlayerTeamInfoCommand:execute(note)
    FunctionTeamInvite.Me():HandleQueryUserTeamInfo(note.body)
end
