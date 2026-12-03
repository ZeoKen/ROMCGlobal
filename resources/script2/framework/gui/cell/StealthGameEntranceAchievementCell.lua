-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/StealthGameEntranceAchievementCell.txt

StealthGameEntranceAchievementCell = class("StealthGameEntranceAchievementCell", CoreView)
local New = LuaColor.New(0.08235294117647059, 0.5882352941176471, 0)
local notFinishedColor = LuaColor.New(0.2784313725490196, 0.1568627450980392, 0)

function StealthGameEntranceAchievementCell:ctor(obj)
    StealthGameEntranceAchievementCell.super.ctor(self, obj)
    self.icon = self:FindComponent("Icon", UISprite)
    self.label = self:FindComponent("Label", UILabel)
    self.toggleGO = self:FindGO("Toggle")
end

function StealthGameEntranceAchievementCell:SetData(data)
    self.data = data
    local flag = data ~= nil and next(data) ~= nil
    self.gameObject:SetActive(flag)
    if flag then
        self.label.text = string.format("%s\t+%s", data.Desc, data.Point * data.Count)
        self:UpdateFinished()
        return
    else
        return
    end
end

function StealthGameEntranceAchievementCell:UpdateFinished()
    self:SetFinished(DungeonProxy.Instance:GetClientRaidAchievementFinished(self.data.id))
end

function StealthGameEntranceAchievementCell:SetFinished(finished)
    self.icon.color = finished and New or notFinishedColor
    self.label.color = finished and New or notFinishedColor
    self.toggleGO:SetActive(finished and true or false)
end
