-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/StageCombineItemCell.txt

autoImport("BaseCombineCell")
StageCombineItemCell = class("StageCombineItemCell", BaseCombineCell)
autoImport("StageItemCell")

function StageCombineItemCell:Init()
    self:InitCells(4, "StageItemCell", StageItemCell)
end
