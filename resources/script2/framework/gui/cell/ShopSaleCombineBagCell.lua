-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ShopSaleCombineBagCell.txt

autoImport("BagCombineItemCell")
ShopSaleCombineBagCell = class("ShopSaleCombineBagCell", BagCombineItemCell)
autoImport("ShopSaleBagCell")

function ShopSaleCombineBagCell:Init()
    self:InitCells(5, "ShopSaleBagCell", ShopSaleBagCell)
end
