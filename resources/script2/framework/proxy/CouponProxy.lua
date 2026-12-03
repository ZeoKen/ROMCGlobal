-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/CouponProxy.txt

CouponProxy = class("CouponProxy", pm.Proxy)
CouponProxy.Instance = nil
CouponProxy.NAME = "CouponProxy"
CouponProxy.COUPON_TYPE = SceneItem_pb.EITEMTYPE_COUPON
CouponProxy.EXCHANGE_STR_VALUE = "coupon_exchange"

function CouponProxy:ctor(proxyName, data)
    self.proxyName = proxyName or CouponProxy.NAME
    if CouponProxy.Instance == nil then
        CouponProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
end

function CouponProxy:GetItems(cost)
    local result = tonumber(cost)
    cost = result or 0
    local list = {}
    local items = BagProxy.Instance.bagData:GetItems()
    if items == nil then
        return list
    end
    for i = 1, #items do
        local d = items[i]
        if 0 < d.num and d.staticData and d.staticData.Type == self.COUPON_TYPE then
            list[#list + 1] = d
        end
    end
    table.sort(list,
        function(l, r)
            local result = self:IsUsable(l, cost)
            local rUsable = self:IsUsable(r, cost)
            if result ~= rUsable then
                return result
            end
            local reduceMoney = self:GetReduceMoney(l.staticData.id)
            local rReduce = self:GetReduceMoney(r.staticData.id)
            if reduceMoney == rReduce then
                local leftSec = self:GetLeftSec(l)
                local rLeft = self:GetLeftSec(r)
                if leftSec == nil then
                    return false
                end
                if rLeft == nil then
                    return true
                end
                return leftSec < rLeft
            else
                return rReduce < reduceMoney
            end
        end)
    return list
end

function CouponProxy:GetItemByGuid(guid)
    if guid == nil or guid == "" then
        return nil
    end
    local d = BagProxy.Instance:GetItemByGuid(guid)
    if d == nil or d.staticData == nil or d.staticData.Type ~= self.COUPON_TYPE then
        return nil
    else
        return d
    end
end

function CouponProxy:GetConfig(itemStaticId)
    if itemStaticId == nil or Table_Coupon == nil then
        return nil
    else
        return Table_Coupon[itemStaticId]
    end
end

function CouponProxy:GetReduceMoney(itemStaticId)
    local c = self:GetConfig(itemStaticId)
    return c and c.ReduceMoney or 0
end

function CouponProxy:GetUseMinMoney(itemStaticId)
    local c = self:GetConfig(itemStaticId)
    return c and c.UseMinMoney or 0
end

function CouponProxy:GetExchangeCoinItemId()
    local cfg = GameConfig.Item and GameConfig.Item.CouponExchange
    return cfg and cfg.ItemID
end

function CouponProxy:GetExchangeCoinNum(itemStaticId, num)
    local cfg = GameConfig.Item and GameConfig.Item.CouponExchange
    if cfg == nil or cfg.Rate == nil then
        return 0
    end
    local floor = math.floor
    local num2 = self:GetReduceMoney(itemStaticId) * cfg.Rate
    return floor(num2 * (tonumber(num) or 1))
end

function CouponProxy:ExchangeCoupon(itemData, num)
    if itemData == nil or not self:IsValid(itemData) or self:GetExchangeCoinItemId() == nil then
        return
    end
    num = math.max(1, math.min(tonumber(num) or 1, itemData.num or 1))
    ServiceItemProxy.Instance:CallItemUse(itemData, nil, num, nil, nil, self.EXCHANGE_STR_VALUE)
end

function CouponProxy:GetLeftSec(itemData)
    if itemData == nil or itemData.deltime == nil or itemData.deltime <= 0 then
        return nil
    else
        return itemData.deltime - ServerTime.CurServerTime() / 1000
    end
end

function CouponProxy:FormatLeftTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local day, hour, min, secLeft = ClientTimeUtil.FormatTimeBySec(sec)
    if 0 < day then
        return string.format(ZhString.CouponChoosePopUp_LeftTime_Day, day, hour)
    end
    if 0 < hour then
        return string.format(ZhString.CouponChoosePopUp_LeftTime_Hour, hour, min)
    else
        return string.format(ZhString.CouponChoosePopUp_LeftTime_Min, min, secLeft)
    end
end

function CouponProxy:IsExpired(itemData)
    local left = self:GetLeftSec(itemData)
    return left ~= nil and left <= 0
end

function CouponProxy:IsValid(itemData)
    local ok
    if itemData == nil or itemData.staticData == nil then
        ok = false
    else
        ok = not self:IsExpired(itemData)
    end
    return ok
end

function CouponProxy:HasValid(cost)
    local list = self:GetItems(cost)
    for i = 1, #list do
        if self:IsValid(list[i]) then
            return true
        end
    end
    return false
end

function CouponProxy:IsUsable(itemData, cost)
    if not self:IsValid(itemData) then
        return false
    end
    local value = tonumber(cost) or 0
    return self:GetUseMinMoney(itemData.staticData.id) <= value
end

function CouponProxy:GetMaxReduce(cost)
    local result = tonumber(cost)
    cost = result or 0
    local list = self:GetItems(cost)
    for i = 1, #list do
        local d = list[i]
        if self:IsUsable(d, cost) then
            return self:GetReduceMoney(d.staticData.id)
        end
    end
    return 0
end

function CouponProxy:GetFinalCost(cost, guid)
    local result = tonumber(cost)
    cost = result or 0
    local d = self:GetItemByGuid(guid)
    if d == nil then
        return cost
    else
        return math.max(0, cost - self:GetReduceMoney(d.staticData.id))
    end
end

function CouponProxy:ChooseOrSkip(cost, cb)
    local result = tonumber(cost)
    cost = result or 0
    if not (cost <= 0) and self:HasValid(cost) then
        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
            {
                viewname = "CouponChoosePopUp",
                cost = cost,
                confirmHandler = function(guid)
                    if cb then
                        cb(guid)
                    end
                end
            })
        return
    end
    if cb then
        cb(nil)
    end
end
