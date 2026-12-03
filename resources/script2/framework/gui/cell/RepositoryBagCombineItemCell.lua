-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RepositoryBagCombineItemCell.txt

autoImport("BaseCombineCell")
RepositoryBagCombineItemCell = class("RepositoryBagCombineItemCell", BaseCombineCell)
autoImport("RepositoryBagCell")

function RepositoryBagCombineItemCell:Init()
    self:InitCells(5, "BagItemCell", RepositoryBagCell)
    if not self.childCells then
        return
    end
    for i = 1, #self.childCells do
        self.childCells[i]:UpdateEquipUpgradeTip()
        self.childCells[i]:RemoveUnuseObj("upgradeTip")
    end
end

function RepositoryBagCombineItemCell:SetData(data)
    RepositoryBagCombineItemCell.super.SetData(self, data)
end
