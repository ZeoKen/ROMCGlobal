-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PersonalPicturCombineItemCell.txt

autoImport("BaseCombineCell")
PersonalPicturCombineItemCell = class("PersonalPicturCombineItemCell", BaseCombineCell)
autoImport("PersonalPictureCell")

function PersonalPicturCombineItemCell:Init()
    self:InitCells(4, "PersonalPictureCell", PersonalPictureCell)
end
