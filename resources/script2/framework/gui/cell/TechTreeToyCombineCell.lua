-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TechTreeToyCombineCell.txt

autoImport("TechTreePageCombineCell")
autoImport("TechTreeToyCell")
TechTreeToyCombineCell = class("TechTreeToyCombineCell", TechTreePageCombineCell)

function TechTreeToyCombineCell:Init()
    TechTreeToyCombineCell.super.Init(self)
    self:InitCells(TechTreeToyPage.ColumnNum, "TechTreeToyCell", TechTreeToyCell, self.grid)
end
