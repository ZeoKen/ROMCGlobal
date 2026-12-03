-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ShopMall/ShopMallItemData.txt

ShopMallItemData = class("ShopMallItemData")

function ShopMallItemData:ctor(data)
    self:SetData(data)
end

function ShopMallItemData:SetData(data)
    self.itemid = data.itemid
    self.price = data.price
    self.count = data.count
    self.orderId = data.order_id
    self.overlap = data.overlap
    self.isExpired = data.is_expired
    if data.refine_lv then
        self.refineLv = data.refine_lv
    end
    if data.item_data and data.item_data.base and data.item_data.base.id ~= 0 then
        self.itemData = ItemData.new(data.item_data.base.guid, data.item_data.base.id)
        self.itemData:ParseFromServerData(data.item_data)
        if self.itemData.equipInfo then
            self.itemData.equipInfo.extra_refine_value = 0
        end
        local equip = data.item_data.equip
        if equip ~= nil then
            self.refineLv = equip.refinelv
        end
    end
    self.publicityId = data.publicity_id
    self.endTime = data.end_time
    self.charid = data.charid
    self.name = data.name
    self.type = data.type
    self.isBooth = data.type == BoothProxy.TradeType.Booth
    self.upRate = data.up_rate
    self.downRate = data.down_rate
    self.add_time = data.add_time
    self:UpdateItemData()
end

function ShopMallItemData:CanExchange()
    if self.itemid then
        return ItemData.CheckItemCanTrade(self.itemid)
    else
        return false
    end
end

function ShopMallItemData:HasQuench()
    if self.itemData then
        return self.itemData:HasQuench()
    else
        return false
    end
end

function ShopMallItemData:UpdateItemData()
    if self.itemData == nil then
        return
    end
    self.itemData.num = self.count
    if self.refineLv and self.itemData.equipInfo then
        self.itemData.equipInfo.refinelv = self.refineLv
    end
end

function ShopMallItemData:GetItemData()
    if self.itemData == nil then
        self.itemData = ItemData.new("Booth", self.itemid)
        self:UpdateItemData()
    end
    return self.itemData
end

function ShopMallItemData:GetPriceRate()
    return 1 + self.upRate / 1000 - self.downRate / 1000
end

function ShopMallItemData:GetPrice()
    return self.isBooth and math.floor(self.price * self:GetPriceRate()) or self.price
end

function ShopMallItemData:HasCardLv()
    if self.itemData then
        return self.itemData:HasCardLv()
    else
        return false
    end
end
