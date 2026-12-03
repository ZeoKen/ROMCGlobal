-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityIntegrationLotteryRaidShopGoodsCell.txt

autoImport("NewRechargeNormalTShopGoodsCell")
autoImport("NewRechargeShopGoodsData")
ActivityIntegrationLotteryRaidShopGoodsCell = class("ActivityIntegrationLotteryRaidShopGoodsCell",
    NewRechargeNormalTShopGoodsCell)

function ActivityIntegrationLotteryRaidShopGoodsCell:FindObjs()
    ActivityIntegrationLotteryRaidShopGoodsCell.super.FindObjs(self)
    self.u_itemPricePH = self:FindGO("PricePosHolder", self.gameObject)
    self.bgSprite = self:FindComponent("BgSprite", UIMultiSprite, self.gameObject)
end

function ActivityIntegrationLotteryRaidShopGoodsCell:SetData_Shop()
    local shopItemData = self.data and self.data.shopItemData
    if not shopItemData
        and self.data
        and self.data.shopType
        and self.data.shopId
        and self.data.ShopID then
        shopItemData = ShopProxy.Instance:GetShopItemDataByTypeId(self.data.shopType,
            self.data.shopId, self.data.ShopID)
    end
    if shopItemData then
        local itemID = shopItemData.goodsID
        if not itemID or not Table_Item[itemID] then
            self.info = { itemConf = nil, itemID = itemID, shopItemData = shopItemData }
            self.shopGoodsInfo = self.info
            return
        end
        if not self.info or not self.info.ResetData then
            self.info = NewRechargeShopGoodsData.new()
        end
        self.info:ResetData(shopItemData)
        self.shopGoodsInfo = self.info
        return
    end
    local info = { itemConf = nil }
    info.itemID = self.data and self.data.ShopID
    self.info = info
    self.shopGoodsInfo = self.info
end

function ActivityIntegrationLotteryRaidShopGoodsCell:SetCell()
    ActivityIntegrationLotteryRaidShopGoodsCell.super.SetCell(self)
    self:UpdateKeyShow()
end

function ActivityIntegrationLotteryRaidShopGoodsCell:UpdateKeyShow()
    if not self.bgSprite then
        return
    end
    local state = self.data and self.data.KeyShow == 1 and 1 or 0
    self.bgSprite.CurrentState = state
end

function ActivityIntegrationLotteryRaidShopGoodsCell:Purchase_Shop()
    if not self.info or not self.info.shopItemData then
        return
    end
    ActivityIntegrationLotteryRaidShopGoodsCell.super.Purchase_Shop(self)
end
