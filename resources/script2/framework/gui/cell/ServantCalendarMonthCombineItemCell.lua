-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ServantCalendarMonthCombineItemCell.txt

autoImport("BaseCombineCell")
ServantCalendarMonthCombineItemCell = class("ServantCalendarMonthCombineItemCell", BaseCombineCell)
autoImport("ServantCalendarContainerCell")

function ServantCalendarMonthCombineItemCell:Init()
    self:InitCells(7, "ServantCalendarContainerCell", ServantCalendarContainerCell)
end
