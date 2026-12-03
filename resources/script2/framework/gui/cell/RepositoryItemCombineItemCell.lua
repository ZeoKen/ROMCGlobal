-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RepositoryItemCombineItemCell.txt

autoImport("BaseCombineCell")
RepositoryItemCombineItemCell = class("RepositoryItemCombineItemCell", BaseCombineCell)
autoImport("RepositoryItemCell")

function RepositoryItemCombineItemCell:Init()
    self:InitCells(5, "BagItemCell", RepositoryItemCell)
    if not self.childCells then
        return
    end
    for i = 1, #self.childCells do
        self.childCells[i]:UpdateEquipUpgradeTip()
        self.childCells[i]:RemoveUnuseObj("upgradeTip")
    end
end
