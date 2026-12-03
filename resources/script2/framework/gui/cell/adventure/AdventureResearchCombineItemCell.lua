-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureResearchCombineItemCell.txt

autoImport("BaseCombineCell")
AdventureResearchCombineItemCell = class("AdventureResearchCombineItemCell", BaseCombineCell)
autoImport("AdventrueResearchItemCell")

function AdventureResearchCombineItemCell:Init()
    self:InitCells(5, "AdventrueResearchItemCell", AdventrueResearchItemCell)
end
