-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ShopSaleBagCell.txt

autoImport("BaseItemCell")
ShopSaleBagCell = class("ShopSaleBagCell", BaseItemCell)

function ShopSaleBagCell:Init()
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    ShopSaleBagCell.super.Init(self)
    self.cantSale = self:FindGO("cantSale")
end

function ShopSaleBagCell:SetData(data)
    ShopSaleBagCell.super.SetData(self, data)
    if data then
        self.cantSale:SetActive(not ShopSaleProxy.Instance:IsThisItemCanSale(data.id))
    else
        self.cantSale:SetActive(false)
    end
end
