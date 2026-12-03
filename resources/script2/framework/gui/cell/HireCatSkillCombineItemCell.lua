-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HireCatSkillCombineItemCell.txt

autoImport("BaseCombineCell")
HireCatSkillCombineItemCell = class("HireCatSkillCombineItemCell", BaseCombineCell)
autoImport("HireCatSkillCell")

function HireCatSkillCombineItemCell:Init()
    self:InitCells(4, "HireCatSkillCell", HireCatSkillCell)
end
