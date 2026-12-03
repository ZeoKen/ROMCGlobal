-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewRecharge/NewRechargeTDepositData.txt

NewRechargeTDepositData = class("NewRechargeTDepositData")
local table_Deposit = nil
local _ViewTab = 3

function NewRechargeTDepositData:ctor()
    if not table_Deposit then
        table_Deposit = Table_Deposit
    end
    self.ROBItemList = {}
    self.ZenyItemList = {}
    _Table_ShopShow = Table_ShopShow
    _NewRechargeProxy = NewRechargeProxy.Ins
end

NewRechargeTDepositData.ROBItemList = nil

local function shopIdComparer(x, y)
    return x.ShopID < y.ShopID
end

local infoMap = {}

function NewRechargeTDepositData:GetROBItemList(refresh)
    if not refresh then
        return self.ROBItemList
    end
    TableUtility.ArrayClear(self.ROBItemList)
    do
        local inner = GameConfig.NewRecharge.Tabs[_ViewTab].Inner
        local config = nil
        for _, v in pairs(inner) do
            if v.ID == 1 then
                config = v
                break
            end
        end
        if config.Params.ShopShowType == nil then
            for k, v in pairs(table_Deposit) do
                if v.Type == 3 and v.Switch == 1 then
                    table.insert(self.ROBItemList, { ShopID = k, confType = 1 })
                end
            end
            table.sort(self.ROBItemList,
                function(x, y)
                    local item = table_Deposit[x.ShopID]
                    local yData = table_Deposit[y.ShopID]
                    local xOrder = item and item.SortingOrder or math.huge
                    local yOrder = yData and yData.SortingOrder or math.huge
                    if xOrder == yOrder then
                        return shopIdComparer(x, y)
                    end
                    return xOrder < yOrder
                end)
        else
            for k, v in pairs(Table_ShopShow) do
                if v.Sort == config.Params.ShopShowType
                    and v.Type == 2
                    and self.IsDepositItem(v.ShopID)
                    and self.IsDepositItemCanShow(v.ShopID)
                    and self.IsDepositItemLimitDataReady(v.ShopID) then
                    Table_ShopShow[k].confType = 1
                    table.insert(self.ROBItemList, Table_ShopShow[k])
                    local info = _NewRechargeProxy:GenerateDepositGoodsInfo(v.ShopID)
                    infoMap[v.id] = info
                end
            end
            table.sort(self.ROBItemList,
                function(x, y)
                    local xSoldOut = infoMap[x.id]:IsSoldOut() and 0 or 1
                    local ySoldOut = infoMap[y.id]:IsSoldOut() and 0 or 1
                    if xSoldOut == ySoldOut then
                        local x_order = x.Order or 0
                        local y_order = y.Order or 0
                        if x_order == y_order then
                            return
                        end
                        return x_order < y_order
                    else
                        return ySoldOut < xSoldOut
                    end
                end)
        end
    end
    return self.ROBItemList
end

function NewRechargeTDepositData.IsDepositItem(depositItemId)
    return not not (Table_Deposit and Table_Deposit[depositItemId] ~= nil)
end

function NewRechargeTDepositData.IsDepositItemCanShow(depositItemId)
    local cfg = Table_Deposit[depositItemId]
    if not cfg then
        return false
    end
    if not cfg.ServerID or cfg.ServerID == _EmptyTable then
        return ShopProxy.Instance:IsThisItemCanBuyNow(depositItemId)
    end
    local server = ((FunctionLogin.Me())):getCurServerData()
    local serverID = server ~= nil and server.linegroup or 0
    if TableUtility.ArrayFindIndex(cfg.ServerID, serverID) <= 0 then
        return false
    else
        return ShopProxy.Instance:IsThisItemCanBuyNow(depositItemId)
    end
end

function NewRechargeTDepositData.IsDepositItemLimitDataReady(depositItemId)
    local cfg = Table_Deposit[depositItemId]
    if not cfg then
        return false
    end
    local isLimited = cfg.LimitType ~= 6 and cfg.MonthLimit ~= nil and 0 < cfg.MonthLimit
    local result
    if isLimited then
        result = ((NewRechargeDepositItemCtrl.Ins())):IsChargeCntQueryFinished()
    else
        result = true
    end
    return result
end

NewRechargeTDepositData.ZenyItemList = nil

function NewRechargeTDepositData:GetZenyItemList(refresh)
    if not refresh then
        return self.ZenyItemList
    end
    TableUtility.ArrayClear(self.ZenyItemList)
    do
        local inner = GameConfig.NewRecharge.Tabs[_ViewTab].Inner
        local config = nil
        for _, v in pairs(inner) do
            if v.ID == 2 then
                config = v
                break
            end
        end
        if not config or config.Params.ShopShowType == nil then
            for k, v in pairs(table_Deposit) do
                if v.Type == 1 and v.Switch == 1 and v.ActivityDiscount ~= 1 then
                    table.insert(self.ZenyItemList, { ShopID = k, confType = 1 })
                end
            end
            table.sort(self.ZenyItemList, shopIdComparer)
        else
            for k, v in pairs(Table_ShopShow) do
                if v.Sort == config.Params.ShopShowType
                    and v.Type == 2
                    and self.IsDepositItem(v.ShopID)
                    and self.IsDepositItemCanShow(v.ShopID)
                    and self.IsDepositItemLimitDataReady(v.ShopID) then
                    Table_ShopShow[k].confType = 1
                    table.insert(self.ZenyItemList, Table_ShopShow[k])
                    local info = _NewRechargeProxy:GenerateDepositGoodsInfo(v.ShopID)
                    infoMap[v.id] = info
                end
            end
            table.sort(self.ZenyItemList,
                function(x, y)
                    local xSoldOut = infoMap[x.id]:IsSoldOut() and 0 or 1
                    local ySoldOut = infoMap[y.id]:IsSoldOut() and 0 or 1
                    if xSoldOut == ySoldOut then
                        local x_order = x.Order or 0
                        local y_order = y.Order or 0
                        if x_order == y_order then
                            return
                        end
                        return x_order < y_order
                    else
                        return ySoldOut < xSoldOut
                    end
                end)
        end
    end
    return self.ZenyItemList
end
