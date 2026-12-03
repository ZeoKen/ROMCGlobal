-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/QuickBuy/QuickBuyItemData.txt

autoImport("ShopItemData")
QuickBuyItemData = class("QuickBuyItemData")

function QuickBuyItemData:ctor(data)
    self:SetData(data)
end

function QuickBuyItemData:SetData(data)
    if data then
        self.id = data.id
        self.needCount = data.count
        self.price = 0
        self.totalCount = 0
        self.canChoose = false
        self.isChoose = false
    end
end

function QuickBuyItemData:SetNeedCount(needCount)
    self.needCount = needCount
    if self.itemData then
        self.itemData.num = needCount
    end
end

function QuickBuyItemData:SetExchangeInfo(data)
    if not data then
        return
    end
    self.origin = QuickBuyOrigin.Exchange
    self.moneyType = QuickBuyMoney.Zeny
    self.price = data.price
    self.totalCount = data.count
    self.orderId = data.order_id
    self.publicityId = data.publicity_id
    do
        local itemData = data.item_data
        if itemData and itemData.base and itemData.base.id ~= 0 then
            self.itemData = ItemData.new(itemData.base.guid, itemData.base.id)
            self.itemData:ParseFromServerData(itemData)
            self.itemData.num = 1
        end
    end
end

function QuickBuyItemData:SetShopInfo(data, isCommonShop)
    if not data then
        return
    end
    self.origin = isCommonShop and QuickBuyOrigin.Shop or QuickBuyOrigin.BlackMarket
    self.shopItemData = ShopItemData.new(data)
    if self.shopItemData.LimitType == 0 then
        local goodsCount = self.shopItemData.goodsCount
        if goodsCount ~= nil and 1 < goodsCount then
            self.needCount = math.ceil(self.needCount / goodsCount) * goodsCount
        end
        self.totalCount = self.needCount
    else
        local boughtCount = 0
        local cachedHaveBoughtItemCount = HappyShopProxy.Instance:GetCachedHaveBoughtItemCount()
        boughtCount = cachedHaveBoughtItemCount ~= nil
            and cachedHaveBoughtItemCount[self.shopItemData.id]
            or 0
        local limitCount = self.shopItemData.LimitNum - boughtCount
        if limitCount < self.needCount then
            self.totalCount = limitCount
        else
            self.totalCount = self.needCount
        end
    end
    self.price = self.shopItemData:GetBuyFinalPrice(data.moneycount, 1)
    self.moneyType = data.moneyid
    self.haveShopBuyCount = 0
    self.publicityId = 0
    self.reason = nil
    if not self.itemData then
        return
    end
    self.itemData.num = self.needCount < self.totalCount and self.needCount or self.totalCount
end

function QuickBuyItemData:SetBuyResult(data)
    if data then
        self.buyResult = data
    end
end

function QuickBuyItemData:SetRecordId(recordId)
    self.recordId = recordId
end

function QuickBuyItemData:SetReason()
    if self.totalCount == 0 then
        self.reason = QuickBuyReason.NotExist
    elseif self.overHoldLimit then
        self.reason = QuickBuyReason.OverHoldLimit
        self.canChoose = false
        self.isChoose = false
    elseif not self.publicityId or self.publicityId == 0 then
        if self.needCount > self.totalCount then
            self.reason = QuickBuyReason.NotEnough
            self.canChoose = true
            self.isChoose = true
        elseif self.shopItemData == nil or not self.shopItemData:GetLock() then
            self.canChoose = true
            self.isChoose = true
        end
    else
        self.reason = QuickBuyReason.Publicity
    end
end

function QuickBuyItemData:SetChoose()
    self.isChoose = not self.isChoose
end

function QuickBuyItemData:SetCompareEquipPrice(price)
    if not self.isCompareEquip then
        return
    end
    if price < self.price then
        self.reason = QuickBuyReason.PriceHigher
    elseif self.price < price then
        self.reason = QuickBuyReason.PriceLower
    end
end

function QuickBuyItemData:SetShopBuyCount(count)
    if count ~= nil then
        self.haveShopBuyCount = self.haveShopBuyCount + count
    end
end

function QuickBuyItemData:GetItemData()
    if self.itemData ~= nil then
        return self.itemData
    end
    self.itemData = ItemData.new("QuickBuy", self.id)
    if self.totalCount == 0 then
        self.itemData.num = self.needCount
    else
        self.itemData.num = self.needCount < self.totalCount and self.needCount or self.totalCount
    end
    if self.itemData.equipInfo then
        self.itemData.equipInfo.extra_refine_value = 0
    end
    return self.itemData
end

function QuickBuyItemData:GetTotalCost()
    return self.price * self:GetNeedCount()
end

function QuickBuyItemData:GetCompareEquipPrice()
    if not self.canChoose or not ItemData.CheckItemCanTrade(self.id) then
        return nil
    end
    local site = RoleEquipBagData.GetEquipSiteByItemid(self.id)
    local siteEquip = BagProxy.Instance.roleEquip:GetEquipBySite(site)
    if siteEquip == nil or siteEquip.staticData.id ~= self.id then
        return nil
    end
    self.isCompareEquip = true
    return siteEquip
end

function QuickBuyItemData:GetNeedCount()
    if self.shopItemData ~= nil then
        local goodsCount = self.shopItemData.goodsCount
        if goodsCount ~= nil and 1 <= goodsCount then
            if self.needCount > self.totalCount then
                return self.totalCount / goodsCount
            else
                return self.needCount / goodsCount
            end
        end
    end
    if self.needCount > self.totalCount then
        return self.totalCount
    else
        return self.needCount
    end
end

function QuickBuyItemData:GetShopBuyCount()
    local count = self:GetNeedCount() - self.haveShopBuyCount
    if 999 < count then
        count = 999
    end
    return count
end

function QuickBuyItemData:IsBuySuccess()
    return self.buyResult == true
end

function QuickBuyItemData:CheckExchangeAvailable()
    local orderId = self.orderId
    if not orderId then
        return orderId
    end
    return self.reason == nil
end

function QuickBuyItemData:PreCheckShopAvailable(goods)
    local boughtCount = 0
    local cachedHaveBoughtItemCount = HappyShopProxy.Instance:GetCachedHaveBoughtItemCount()
    boughtCount = cachedHaveBoughtItemCount ~= nil and cachedHaveBoughtItemCount[goods.id] or 0
    if goods.maxcount == 0 then
        return true
    end
    local limitCount = goods.maxcount - boughtCount
    return not (limitCount < self.needCount)
end

function QuickBuyItemData:ClearInfo()
    self.totalCount = 0
    self.price = 0
    if self.itemData and self.itemData.equipInfo then
        self.itemData.equipInfo.refinelv = 0
    end
end

function QuickBuyItemData:CheckMaterialLevel()
    if not self.itemData or not self.itemData.equipInfo or not self.itemData.equipInfo.refinelv then
        return true
    end
    return self.itemData.equipInfo.refinelv <= GameConfig.Item.material_max_refine
end

function QuickBuyItemData:CheckHoldedTradeCount()
    local holdedList = QuickBuyProxy.Instance.holdedTradeItem
    return (not holdedList or not holdedList[self.id]) and 0 or holdedList[self.id]
end
