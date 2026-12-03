-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ServantCalendarWeekTimeLineCell.txt

autoImport("BaseCell")
ServantCalendarWeekTimeLineCell = class("ServantCalendarWeekTimeLineCell", ItemCell)

function ServantCalendarWeekTimeLineCell:Init()
    self.timeLab = self:FindComponent("TimeLab", UILabel)
end

local FORMAT = "%s:00"

function ServantCalendarWeekTimeLineCell:SetData(data)
    self.timeLab.text = string.format(FORMAT, data)
end
