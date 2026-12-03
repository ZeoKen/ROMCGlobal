-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PostcardListCombineItemCell.txt

autoImport("BaseCombineCell")
PostcardListCombineItemCell = class("PostcardListCombineItemCell", BaseCombineCell)
autoImport("PostcardListCell")

function PostcardListCombineItemCell:Init()
    self:InitCells(4, "PersonalPictureCell", PostcardListCell)
end
