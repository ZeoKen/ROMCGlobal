-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/PersonalPicturCombineItemWallCell.txt

autoImport("BaseCombineCell")
PersonalPicturCombineItemWallCell = class("PersonalPicturCombineItemWallCell", BaseCombineCell)
autoImport("PersonalPictureWallCell")

function PersonalPicturCombineItemWallCell:Init()
    self:InitCells(4, "PersonalPictureWallCell", PersonalPictureWallCell)
end
