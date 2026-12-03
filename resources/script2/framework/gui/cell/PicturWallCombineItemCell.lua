-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PicturWallCombineItemCell.txt

autoImport("BaseCombineCell")
PicturWallCombineItemCell = class("PicturWallCombineItemCell", BaseCombineCell)
autoImport("PictureWallCell")

function PicturWallCombineItemCell:Init()
    self:InitCells(1, "PictureWallCell", PictureWallCell)
end
