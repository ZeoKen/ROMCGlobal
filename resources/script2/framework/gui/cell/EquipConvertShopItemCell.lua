-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EquipConvertShopItemCell.txt

autoImport("ShopItemCell")
EquipConvertShopItemCell = class("EquipConvertShopItemCell", ShopItemCell)

function EquipConvertShopItemCell:SetData(data)
    EquipConvertShopItemCell.super.SetData(self, data)
    data = self:GetShopItemData(data)
    if data then
        local itemData = data:GetItemData()
        self.buyCondition.text = ItemUtil.GetItemTypeName(itemData.staticData)
    end
end
