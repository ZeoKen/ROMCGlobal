-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/CancelAskUseSkillCommand.txt

CancelAskUseSkillCommand = class("CancelAskUseSkillCommand", pm.SimpleCommand)

function CancelAskUseSkillCommand:execute(note)
    local skillID = note.body
    FunctionSkill.Me():CancelSkill(skillID)
end
