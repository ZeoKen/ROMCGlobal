-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureCombineItemCell.txt

autoImport("BaseCombineCell")
AdventureCombineItemCell = class("AdventureCombineItemCell", BaseCombineCell)
autoImport("AdventrueItemCell")

function AdventureCombineItemCell:Init()
    self:InitCells(5, "AdventureItemCell", AdventrueItemCell)
end
