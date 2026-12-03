-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ShopSaleSellItemCell.txt

autoImport("ShopItemInfoCell")
ShopSaleSellItemCell = class("ShopSaleSellItemCell", ShopItemInfoCell)

function ShopSaleSellItemCell:CanShowSellPriceButton(itemData)
    return false
end

function ShopSaleSellItemCell:SetData(data)
    if not data then
        ShopSaleSellItemCell.super.SetData(self, data)
        return
    end
    self.data = data
    do
        local moneytype = data.moneytype
        self.moneycount = ShopSaleProxy.Instance:GetPrice(data)
        self.maxcount = data.maxcount
        IconManager:SetMoneyIcon(moneytype, self.priceIcon)
        IconManager:SetMoneyIcon(moneytype, self.totalPriceIcon)
        local pureCost = ShopSaleProxy.Instance:GetDiscountPurePrice(self.data)
        local discount, discountCount = ShopSaleProxy.Instance:GetTotalSellDiscount(pureCost)
        self.discountCount = discountCount
        self.discount = discount
        if self.discount == 0 then
            self.salePrice:SetActive(false)
        else
            self.salePrice:SetActive(true)
            self:UpdateSale(self.discount, self.discountCount)
        end
        ShopSaleSellItemCell.super.SetData(self, data)
    end
end

function ShopSaleSellItemCell:TryInitItemCell(container, pfbName, control)
    ShopSaleSellItemCell.super.super.TryInitItemCell(self, container, pfbName, control)
end

function ShopSaleSellItemCell:Confirm()
    local nums = self.count
    if 0 < nums then
        self:CalcTotalPrice(nums)
        ShopSaleProxy.Instance:AddToWaitSaleItems(self.data.id, nums, self.totalCost)
        self:PassEvent(ShopSaleEvent.SaleSuccess)
    end
    ShopSaleSellItemCell.super.Confirm(self)
end

function ShopSaleSellItemCell:CalcTotalPrice(count)
    self.totalCost = ShopSaleSellItemCell.super.CalcTotalPrice(self, count)
    local pureCost = ShopSaleProxy.Instance:GetDiscountPurePrice(self.data)
    local discount, discountCount = ShopSaleProxy.Instance:GetTotalSellDiscount(pureCost)
    self.discountCount = discountCount
    self.discount = discount
    self.discountCount = self.discountCount * count
    self.discountTotal = self.discountCount + self.totalCost
end

function ShopSaleSellItemCell:UpdateSale(discount, totalCost)
    self.salePriceTip.text = string.format(ZhString.ShopSale_SellExpensive, discount * 100,
        StringUtil.NumThousandFormat(totalCost))
end
