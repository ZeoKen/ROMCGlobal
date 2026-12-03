-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/ActionCommand.txt

ActionCommand = class("ActionCommand", pm.SimpleCommand)

function ActionCommand:execute(note)
    local role = note.body.role
    if not role then
        return
    end
    do
        local action = note.body.action
        local num = note.body.num
        local normalizedTime = note.body.normalizedTime
        if note.name == ActionEvent.PlayEmojiAction then
            local data = Table_ActionAnime[action]
            if data then
                self:RolePlayEmojiAction(role, data)
            end
        elseif note.name == ActionEvent.PlayStateAction then
            self:RolePlayStateAction(role, action)
        elseif note.name == ActionEvent.PlayNormalAction then
            local data = Table_ActionAnime[action]
            if data then
                self:RolePlayNormalAction(role, data.Name, num, normalizedTime)
            end
        end
    end
end

function ActionCommand:RolePlayEmojiAction(role, data)
    if data then

    end
end

function ActionCommand:RolePlayStateAction(role, id)
    if role ~= Game.Myself then
        local statename = string.format("state%d", id)
        printOrange(string.format("player:%s State Anim:%s", tostring(role.gameObject.name),
            statename))
        RoleControllerInterface.ServerAction(role, statename)
    end
end

function ActionCommand:RolePlayNormalAction(role, name, num, normalizedTime)
    if not num then
        num = 1
    end
    if not normalizedTime then
        normalizedTime = 0
    end
    if role == Game.Myself then
        role:Action(name, num, normalizedTime)
    else
        RoleControllerInterface.ServerAction(role, name, num, normalizedTime)
    end
end
