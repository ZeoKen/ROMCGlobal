-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetCombineListCell.txt

autoImport("BaseCombineCell")
PetCombineListCell = class("PetCombineListCell", BaseCombineCell)
autoImport("PetComposeItemCell")

function PetCombineListCell:Init()
    self:InitCells(3, "PetComposeItemCell", PetComposeItemCell)
end
