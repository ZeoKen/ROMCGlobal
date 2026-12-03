-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureResearchCombineItemCellForER.txt

autoImport("BaseCombineCell")
AdventureResearchCombineItemCellForER = class("AdventureResearchCombineItemCellForER",
    BaseCombineCell)
autoImport("AdventrueResearchItemCell")
autoImport("AdventrueResearchItemCellForER")

function AdventureResearchCombineItemCellForER:Init()
    self:InitCells(10, "AdventrueResearchItemCellForER", AdventrueResearchItemCellForER)
end
