-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ExchangeCombineItemCell.txt

autoImport("BaseCombineCell")
ExchangeCombineItemCell = class("ExchangeCombineItemCell", BaseCombineCell)
autoImport("ExchangeItemCell")

function ExchangeCombineItemCell:Init()
    self:InitCells(5, "ExchangeItemCell", ExchangeItemCell)
end
