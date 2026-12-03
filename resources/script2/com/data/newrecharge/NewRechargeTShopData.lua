-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewRecharge/NewRechargeTShopData.txt

NewRechargeTShopData = class("NewRechargeTShopData")
local _ViewTab = 1

function NewRechargeTShopData:ctor()
    self.shopItemList = {}
    self.cacheSortMap = {}
end

function NewRechargeTShopData:GetShopItemList(sort)
    TableUtility.ArrayClear(self.shopItemList)
    local inner = GameConfig.NewRecharge.Tabs[_ViewTab].Inner
    local config = nil
    for _, v in pairs(inner) do
        if v.ID == sort then
            config = v
            break
        end
    end
    for k, v in pairs(Table_ShopShow) do
        if config.Params.ShopShowType ~= nil and v.Sort == config.Params.ShopShowType then
            if v.Type ~= 2
                or not self.IsDepositItem(v.ShopID)
                or not self.IsDepositItemCanShow(v.ShopID) then
                if v.Type == 1 and self.IsShopItem(v.ShopID) and self.IsShopItemCanShow(v.ShopID) then
                    Table_ShopShow[k].confType = 2
                    table.insert(self.shopItemList, Table_ShopShow[k])
                end
            else
                Table_ShopShow[k].confType = 1
                table.insert(self.shopItemList, Table_ShopShow[k])
            end
        end
    end
    if NewRechargeProxy.Instance.useLastSort then
        table.sort(self.shopItemList,
            function(x, y)
                if not x or not y then
                    return false
                end
                local x_sortid = self.cacheSortMap[x.id]
                local y_sortid = self.cacheSortMap[y.id]
                if not x_sortid or not y_sortid then
                    return false
                end
                return x_sortid < y_sortid
            end)
    else
        table.sort(self.shopItemList,
            function(x, y)
                if x.confType ~= 2 or y.confType ~= 2 then
                    if x == nil or y == nil then
                        return false
                    end
                    return x.Order < y.Order
                end
                local info_x = NewRechargeProxy.Ins:GenerateShopGoodsInfo(x.ShopID)
                local info_y = NewRechargeProxy.Ins:GenerateShopGoodsInfo(y.ShopID)
                local count_x = info_x:GetLimitCanBuyCount()
                local count_y = info_y:GetLimitCanBuyCount()
                local isSoldOut_x = not not (count_x and count_x <= 0)
                local isSoldOut_y = not not (count_y and count_y <= 0)
                if isSoldOut_x ~= isSoldOut_y then
                    return not isSoldOut_x
                end
                return x.Order < y.Order
            end)
        for i = 1, #self.shopItemList do
            self.cacheSortMap[self.shopItemList[i].id] = i
        end
    end
    if sort == 1 then

    end
    return self.shopItemList
end

function NewRechargeTShopData.IsDepositItem(depositItemId)
    return not not (Table_Deposit and Table_Deposit[depositItemId] ~= nil)
end

function NewRechargeTShopData.IsShopItem(shopItemId)
    return true
end

function NewRechargeTShopData.IsDepositItemCanShow(depositItemId)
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

function NewRechargeTShopData.IsShopItemCanShow(shopItemId)
    autoImport("NewRechargeTHotData")
    return NewRechargeTHotData.IsShopItemCanShow(shopItemId)
end
