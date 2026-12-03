-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/MonsterCountUserCommand.txt

MonsterCountUserCommand = class("MonsterCountUserCommand", pm.SimpleCommand)

function MonsterCountUserCommand:execute(note)
    local num = note.body.num
    if note.name ~= ServiceEvent.FuBenCmdMonsterCountUserCmd then
        return
    end
    if 0 < num then
        MsgManager.NoticeRaidMsgById(1900, num)
    else
        EventManager.Me():DispatchEvent(SystemMsgEvent.RaidRemove)
    end
end
