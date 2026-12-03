-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/RepositoryItemCell.txt

autoImport("RepositoryDragItemCell")
RepositoryItemCell = class("RepositoryItemCell", RepositoryDragItemCell)

function RepositoryItemCell:SetData(data)
    RepositoryItemCell.super.SetData(self, data)
    self:SetCellLock()
end

function RepositoryItemCell:IsLock()
    return not RepositoryViewProxy.Instance:CanTakeOut()
end

function RepositoryItemCell:SetCellLock()
    if self.data then
        self:SetIconGrey(self:IsLock())
    end
end
