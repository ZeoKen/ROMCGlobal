-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CardRandomMakeMaterialCell.txt

CardRandomMakeMaterialCell = class("CardRandomMakeMaterialCell", ItemCell)

function CardRandomMakeMaterialCell:InitItemCell()
    CardRandomMakeMaterialCell.super.InitItemCell(self)
    self:AddCellClickEvent()
end
