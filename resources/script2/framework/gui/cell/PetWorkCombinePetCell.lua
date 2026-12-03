-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetWorkCombinePetCell.txt

autoImport("BaseCombineCell")
PetWorkCombinePetCell = class("PetWorkCombinePetCell", BaseCombineCell)
autoImport("PetWorkSpacePetHeadCell")

function PetWorkCombinePetCell:Init()
    self:InitCells(4, "PetWorkSpacePetHeadCell", PetWorkSpacePetHeadCell)
end
