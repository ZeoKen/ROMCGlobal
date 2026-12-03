-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/NewSuperGvgRankCombineCell.txt

autoImport("BaseCombineCell")
autoImport("NewSuperGvgRankCell")
NewSuperGvgRankCombineCell = class("NewSuperGvgRankCombineCell", BaseCombineCell)

function NewSuperGvgRankCombineCell:Init()
    self:InitCells(3, "NewSuperGvgRankCell", NewSuperGvgRankCell)
end
