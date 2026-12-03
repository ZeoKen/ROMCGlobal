-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/ItemCommand/FunctionItemTrade.txt

FunctionItemTrade = class("FunctionItemTrade")
FunctionItemTrade.IntervalTime = 60000
autoImport("ItemData")

function FunctionItemTrade.Me()
    if nil == FunctionItemTrade.me then
        FunctionItemTrade.me = FunctionItemTrade.new()
    end
    return FunctionItemTrade.me
end

function FunctionItemTrade:ctor()
    self.tradePriceMap = {}
end

function FunctionItemTrade:CombineItemKey(itemData)
    local itemid = itemData.staticData.id
    local refinelv = 0
    local damage = 0
    local equiplv = 0
    if itemData.equipInfo then
        refinelv = itemData.equipInfo.refinelv
        damage = itemData.equipInfo.damage and 1 or 0
        local equiplv2 = itemData.equipInfo.equiplv
        equiplv = equiplv2 or 0
    end
    local enchant = "0"
    if itemData.enchantInfo then
        local attris = itemData.enchantInfo:GetEnchantAttrs()
        if 0 < #attris then
            enchant = itemData.enchantInfo.enchantType .. "-"
            for i = 1, #attris do
                local attriStr = string.format("%s-%s", attris[i].type, attris[i].serverValue)
                if i < #attris then
                    attriStr = attriStr .. "-"
                end
                enchant = enchant .. attriStr
            end
            local combineEffect = itemData.enchantInfo:GetCombineEffects()
            if 0 < #combineEffect then
                enchant = enchant .. "-"
                for i = 1, #combineEffect do
                    local effectStr = string.format("%s-%s", combineEffect[i].configid,
                        combineEffect[i].buffid)
                    if i < #combineEffect then
                        enchant = enchant .. "-"
                    end
                    enchant = enchant .. effectStr
                end
            end
        end
    end
    local cardLv = 0
    local collector = 0
    if not itemData:IsCard() then
        return itemid .. "_" .. refinelv .. "_" .. damage .. "_" .. enchant .. "_" .. equiplv .. "_"
            .. cardLv .. "_" .. collector
    end
    cardLv = itemData.cardLv or 0
    collector = (not itemData.IsCollectorCard or not itemData:IsCollectorCard()) and 0 or 1
    return itemid .. "_" .. refinelv .. "_" .. damage .. "_" .. enchant .. "_" .. equiplv .. "_"
        .. cardLv .. "_" .. collector
end

function FunctionItemTrade:SetTradePrice(serverItem, price)
    local tempItem = ItemData.new()
    tempItem:ParseFromServerData(serverItem)
    local combineKey = self:CombineItemKey(tempItem)
    local cacheData = self.tradePriceMap[combineKey]
    if not cacheData then
        cacheData = {}
        self.tradePriceMap[combineKey] = cacheData
    end
    cacheData.id = combineKey
    cacheData.itemid = tempItem.staticData.id
    cacheData.price = price
    EventManager.Me():DispatchEvent(ItemTradeEvent.TradePriceChange, cacheData)
end

function FunctionItemTrade:GetTradePrice(itemData, forceRequire, issell, tradeType)
    local result = 0
    if not itemData then
        return result
    end
    local combineKey = self:CombineItemKey(itemData)
    local value = ServerTime.CurServerTime()
    local deltatime = 0
    local cacheData = self.tradePriceMap[combineKey]
    if not cacheData then
        cacheData = {}
        self.tradePriceMap[combineKey] = cacheData
        cacheData.lastUpdateTime = value
        self:CallServerTradePrice(itemData, issell, tradeType)
        return result
    end
    deltatime = value - cacheData.lastUpdateTime
    result = cacheData.price or 0
    cacheData.lastRequireTime = value
    if FunctionItemTrade.IntervalTime < deltatime or forceRequire then
        cacheData.lastUpdateTime = value
        self:CallServerTradePrice(itemData, issell, tradeType)
    end
    return result
end

function FunctionItemTrade:CallServerTradePrice(itemData, issell, tradeType)
    if itemData.exchangeForbid then
        return
    end
    if not ItemData.CheckItemCanTrade(itemData.staticData.id) then
        return
    end
    if not itemData.petEggInfo or itemData.petEggInfo:CanExchange() then
        ServiceRecordTradeProxy.Instance:CallReqServerPriceRecordTradeCmd(Game.Myself.data.id,
            itemData, nil, issell, nil, nil, nil, nil, tradeType)
        return
    else
        return
    end
end

function FunctionItemTrade:IsRequireOverTime(itemData)
    local combineKey = self:CombineItemKey(itemData)
    local CurServerTime = ServerTime.CurServerTime()
    local deltatime = 0
    local cacheData = self.tradePriceMap[combineKey]
    if not cacheData then
        return true
    end
    do
        local lastUpdateTime = cacheData.lastUpdateTime or 0
        deltatime = CurServerTime - lastUpdateTime
    end
    return FunctionItemTrade.IntervalTime < deltatime
end

function FunctionItemTrade:GetTradePriceCache(itemData)
    local success = not self:IsRequireOverTime(itemData)
    local combineKey = self:CombineItemKey(itemData)
    local cache = self.tradePriceMap[combineKey]
    local price = cache and cache.price or 0
    return success, price
end

function FunctionItemTrade:SetTradePriceCache(serverItem, price)
    local tempItem = ItemData.new()
    tempItem:ParseFromServerData(serverItem)
    local combineKey = self:CombineItemKey(tempItem)
    local cache = self.tradePriceMap[combineKey]
    if not cache then
        cache = {}
        cache.id = combineKey
        cache.itemid = tempItem.staticData.id
        self.tradePriceMap[combineKey] = cache
    end
    cache.price = price
    local nowServerTime = ServerTime.CurServerTime()
    cache.lastUpdateTime = nowServerTime
end

function FunctionItemTrade:QueryCardListPrice(list)
    ServiceRecordTradeProxy.Instance:CallQueryItemPriceRecordTradeCmd(list)
end
