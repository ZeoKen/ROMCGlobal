-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/EmojiCommand.txt

EmojiCommand = class("EmojiCommand", pm.SimpleCommand)

function EmojiCommand:execute(note)
    if note.name ~= EmojiEvent.PlayEmoji then
        return
    end
    do
        local roleid = note.body.roleid
        local emoji = note.body.emoji
        if roleid then
            if emoji then
                if nil == note.body.delay or not (0 < note.body.delay) then
                    SceneUIManager.Instance:RolePlayEmojiById(roleid, emoji)
                else
                    TimeTickManager.Me():CreateOnceDelayTick(note.body.delay,
                        function(owner, deltaTime)
                            if nil == SceneCreatureProxy.FindCreature(roleid) then
                                return
                            end
                            SceneUIManager.Instance:RolePlayEmojiById(roleid, emoji)
                        end,
                        self)
                end
            end
        end
    end
end
