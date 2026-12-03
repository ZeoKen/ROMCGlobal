-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureFoodPageCombineItemCell.txt

autoImport("BaseCombineCell")
AdventureFoodPageCombineItemCell = class("AdventureFoodPageCombineItemCell", BaseCombineCell)

function AdventureFoodPageCombineItemCell:Init()
    self:InitCells(5, "AdventureFoodItemCell", AdventureFoodItemCell)
end
