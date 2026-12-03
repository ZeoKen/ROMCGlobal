-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Shop/ShopData.txt

autoImport("ShopItemData")
ShopData = class("ShopData")
local tempTable = {}

function ShopData:ctor(data)
    self.goods = {}
    self:SetData(data)
end

function ShopData:SetData(data)
    if not data then
        return
    end
    self.type = data.shoptype
    self.shopID = data.shopid
    self.screen = data.screen
    self.tab = data.tab
    self.quality = nil
    TableUtility.TableClear(tempTable)
    for i = 1, #data.goods do
        local goods = data.goods[i]
        if goods.quality and 0 < goods.quality then
            if not self.quality or self.quality == 0 then
                self.quality = goods.quality
            end
        end
        self:AddShopItemData(goods)
        local id = goods.id
        tempTable[id] = id
    end
    for k, v in pairs(self.goods) do
        if tempTable[k] == nil then
            self.goods[k] = nil
        end
    end
end

function ShopData:SetNextValidTime(time)
    self.callTime = UnityUnscaledTime + time
end

function ShopData:AddShopItemData(data)
    local id = data.id
    if id == nil then
        return
    end
    if self.goods[id] == nil then
        self.goods[id] = ShopItemData.new(data)
    else
        self.goods[id]:SetData(data)
    end
end

function ShopData:RemoveShopItemData(id)
    if id ~= nil then
        self.goods[id] = nil
    end
end

function ShopData:GetNextValidTime()
    return self.callTime
end

function ShopData:GetGoods()
    return self.goods
end

function ShopData:CheckScreen()
    return self.screen == 1
end

function ShopData:CheckTab()
    return self.tab
end

function ShopData:CheckQuality()
    local quality = self.quality
    if not quality then
        return quality
    end
    return 0 < self.quality
end

function ShopData:UpdateMenu()
    if not self.goods then
        return
    end
    for k, v in pairs(self.goods) do
        v:_SetMenu()
    end
end

function ShopData:UpdateGiftState(id, isReceived)
    if self.goods[id] then
        self.goods[id]:SetGiftState(isReceived)
    end
end
