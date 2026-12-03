-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetDressingCombineItemCell.txt

autoImport("BaseCombineCell")
PetDressingCombineItemCell = class("PetDressingCombineItemCell", BaseCombineCell)
autoImport("PetDressingItemCell")

function PetDressingCombineItemCell:Init()
    self:InitCells(4, "PetDressingItemCell", PetDressingItemCell)
end
