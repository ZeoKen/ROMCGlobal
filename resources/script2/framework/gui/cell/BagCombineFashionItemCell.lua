-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BagCombineFashionItemCell.txt

autoImport("BaseCombineCell")
BagCombineFashionItemCell = class("BagCombineFashionItemCell", BaseCombineCell)
autoImport("BagFashionItemCell")

function BagCombineFashionItemCell:Init()
    self:InitCells(5, "BagFashionItemCell", BagFashionItemCell)
end
