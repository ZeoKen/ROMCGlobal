-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetFeedCombineItemCell.txt

autoImport("BaseCombineCell")
PetFeedCombineItemCell = class("PetFeedCombineItemCell", BaseCombineCell)
autoImport("ExchangeItemCell")

function PetFeedCombineItemCell:Init()
    self:InitCells(4, "ExchangeItemCell", ExchangeItemCell)
end
