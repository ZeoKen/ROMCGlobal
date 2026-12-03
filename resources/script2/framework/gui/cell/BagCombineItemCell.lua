-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BagCombineItemCell.txt

autoImport("BaseCombineCell")
BagCombineItemCell = class("BagCombineItemCell", BaseCombineCell)
autoImport("BagItemCell")

function BagCombineItemCell:Init()
    self:InitCells(5, "BagItemCell", BagItemCell)
end
