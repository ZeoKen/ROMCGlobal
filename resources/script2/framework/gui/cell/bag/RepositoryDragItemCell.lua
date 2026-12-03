-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/RepositoryDragItemCell.txt

autoImport("BagItemCell")
autoImport("DragDropCell")
RepositoryDragItemCell = class("RepositoryDragItemCell", BagItemCell)

function RepositoryDragItemCell:Init()
    local itemCell = self:FindGO("Common_ItemCell")
    if not itemCell then
        local go = self:LoadPreferb("cell/ItemCell", self.gameObject)
        go.name = "Common_ItemCell"
    end
    RepositoryDragItemCell.super.Init(self)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.emptyTip = self:FindGO("EmptyTip")
end

function RepositoryDragItemCell:SetData(data)
    RepositoryDragItemCell.super.SetData(self, data)
    self:UpdateChoose()
end

function RepositoryDragItemCell:SetChooseId(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function RepositoryDragItemCell:UpdateChoose()
    if not self.chooseSymbol then
        return
    end
    if not self.chooseId or not self.data or self.data.id ~= self.chooseId then
        self.chooseSymbol:SetActive(false)
    else
        self.chooseSymbol:SetActive(true)
    end
end
