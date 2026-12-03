-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ItemCell_Gift.txt

autoImport("ItemCell")
ItemCell_Gift = class("ItemCell_Gift", ItemCell)

function ItemCell_Gift:InitItemCell()
    ItemCell_Gift.super.InitItemCell(self)
    self.check = self:FindGO("Check")
end

function ItemCell_Gift:SetData(data)
    ItemCell_Gift.super.SetData(self, data)
    self.check:SetActive(data.isReceived or false)
end
