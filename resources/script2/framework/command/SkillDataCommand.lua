-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/SkillDataCommand.txt

local SkillDataCommand = class("SkillDataCommand", pm.SimpleCommand)

function SkillDataCommand:execute(note)
    if note == nil then
        return
    end
    if note.name == ServiceEvent.SkillReqSkillData then
        self:ReqSkillData(note)
    elseif note.name == ServiceEvent.SkillSkillUpdate then
        self:Update(note)
    end
end

function SkillDataCommand:ReqSkillData(note)
    ((FunctionSkillEnableCheck.Me())):ResetConditionCache()
    SkillProxy.Instance:ServerReInit(note.body)
    InheritSkillProxy.Instance:ServerReInit(note.body)
    self.facade:sendNotification(SkillEvent.SkillUpdate)
    EventManager.Me():PassEvent(SkillEvent.SkillUpdate)
end

function SkillDataCommand:Update(note)
    local dirtyGUIDMap = SkillProxy.Instance:Update(note.body)
    self.facade:sendNotification(SkillEvent.SkillUpdate)
    EventManager.Me():PassEvent(SkillEvent.SkillUpdate, dirtyGUIDMap)
end

return SkillDataCommand
