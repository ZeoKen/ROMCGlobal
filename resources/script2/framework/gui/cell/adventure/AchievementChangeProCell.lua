-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AchievementChangeProCell.txt

local baseCell = autoImport("BaseCell")
AchievementChangeProCell = class("AdventureAchievementCell", baseCell)

function AchievementChangeProCell:Init()
    self:initView()
end

function AchievementChangeProCell:initView()
    self.content = self.gameObject:GetComponent(UILabel)
end

function AchievementChangeProCell:SetData(data)
    local time = data.time
    time = os.date("%Y.%m.%d", time)
    local name = data.name
    self.content.text = string.format(ZhString.AdventureAchievePage_ChangeProfessionInfo, time, name)
end
