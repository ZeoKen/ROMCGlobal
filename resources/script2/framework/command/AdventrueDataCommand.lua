-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/command/AdventrueDataCommand.txt

AdventrueDataCommand = class("AdventrueDataCommand", pm.SimpleCommand)

function AdventrueDataCommand:execute(note)
    if note == nil then
        return
    end
    if note.name == ServiceEvent.SceneManualQueryManualData then
        self:ReInit(note)
    elseif note.name == ServiceEvent.SceneManualManualUpdate then
        self:Update(note)
    end
end

function AdventrueDataCommand:ReInit(note)
    self:resetData(note, false)
end

function AdventrueDataCommand:Update(note)
    self:resetData(note, true)
end

function AdventrueDataCommand:resetData(note, isUpdate)
    local ManualData = note.body
    local type = nil
    if ManualData.update then
        type = ManualData.update.type
    elseif ManualData.item then
        type = ManualData.item.type
    end
    local bagData = AdventureDataProxy.Instance.bagMap[type]
    if bagData == nil or not self:NeedServerSync(type) then
        return
    end
    if isUpdate then
        bagData:UpdateItems(ManualData.update, type)
        self.facade:sendNotification(AdventureDataEvent.SceneManualManualUpdate)
    else
        bagData:UpdateItems(ManualData.item, type)
        self.facade:sendNotification(AdventureDataEvent.SceneManualQueryManualData)
        EventManager.Me():PassEvent(AdventureDataEvent.SceneManualManualInit)
    end
end

function AdventrueDataCommand:NeedServerSync(type)
    return true
end
