-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TechTreeAttributeCombineCell.txt

autoImport("TechTreePageCombineCell")
autoImport("TechTreeAttributeCell")
TechTreeAttributeCombineCell = class("TechTreeAttributeCombineCell", TechTreePageCombineCell)

function TechTreeAttributeCombineCell:Init()
    TechTreeAttributeCombineCell.super.Init(self)
    self:InitCells(TechTreeAttributePage.ColumnNum, "TechTreeAttributeCell", TechTreeAttributeCell,
        self.grid)
end
