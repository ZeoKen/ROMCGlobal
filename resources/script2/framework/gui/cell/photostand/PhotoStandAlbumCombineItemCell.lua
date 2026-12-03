-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PhotoStand/PhotoStandAlbumCombineItemCell.txt

autoImport("BaseCombineCell")
autoImport("PhotoStandAlbumCell")
PhotoStandAlbumCombineItemCell = class("PhotoStandAlbumCombineItemCell", BaseCombineCell)

function PhotoStandAlbumCombineItemCell:Init()
    self:InitCells(3, "PhotoStandAlbumCell", PhotoStandAlbumCell)
end
