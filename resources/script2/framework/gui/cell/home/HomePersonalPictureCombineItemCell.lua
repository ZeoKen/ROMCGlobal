-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Home/HomePersonalPictureCombineItemCell.txt

autoImport("BaseCombineCell")
HomePersonalPictureCombineItemCell = class("HomePersonalPictureCombineItemCell", BaseCombineCell)
autoImport("HomePersonalPictureWallCell")

function HomePersonalPictureCombineItemCell:Init()
    self:InitCells(1, "PersonalPictureWallCell", HomePersonalPictureWallCell)
end
