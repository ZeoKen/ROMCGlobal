-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/BossCommand.txt

BossCommand = class("BossCommand", pm.SimpleCommand)

function BossCommand:execute(note)
    local data = note.body
    if not data then
        return
    end
    do
        local role = NSceneUserProxy.Instance:Find(data.userid)
        if role then
            role:PlayKilledMVPEffect()
        end
    end
end
