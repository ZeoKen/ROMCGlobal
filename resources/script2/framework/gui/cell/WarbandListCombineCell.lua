-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WarbandListCombineCell.txt

autoImport("BaseCombineCell")
autoImport("WarbandListCell")
WarbandListCombineCell = class("WarbandListCombineCell", BaseCombineCell)

function WarbandListCombineCell:Init()
    self:InitCells(2, "WarbandListCell", WarbandListCell)
end
