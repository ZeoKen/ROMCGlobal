-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BagCombineDragItemCell.txt

autoImport("BaseCombineCell")
BagCombineDragItemCell = class("BagCombineDragItemCell", BaseCombineCell)
autoImport("BagDragItemCell")

function BagCombineDragItemCell:Init()
    self:InitCells(5, "BagItemCell", BagDragItemCell)
end

function BagCombineDragItemCell:SetData(data)
    if not self.childCells then
        BagCombineDragItemCell.super.SetData(self, data)
        return
    end
    for k, v in pairs(self.childCells) do
        v:AddOrRemoveGuideId(v.gameObject)
    end
    BagCombineDragItemCell.super.SetData(self, data)
end
