-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewRecharge/NewRechargeTHotData.txt

NewRechargeTHotData = class("NewRechargeTHotData")
local _Table_ShopShow, _NewRechargeProxy = nil
local _ViewTab = 4

function NewRechargeTHotData:ctor()
    self.shopItemList = {}
    self.cacheSortMap = {}
    _Table_ShopShow = Table_ShopShow
    _NewRechargeProxy = NewRechargeProxy.Ins
    NewRechargeTHotData.GeneratePreBuyInfo()
end

local infoMap = {}

function NewRechargeTHotData:GetShopItemList(sort)
    TableUtility.ArrayClear(self.shopItemList)
    local inner = GameConfig.NewRecharge.Tabs[_ViewTab].Inner
    local config = nil
    for _, v in pairs(inner) do
        if v.ID == sort then
            config = v
            break
        end
    end
    if not _Table_ShopShow then
        autoImport(Table_ShopShow)
        _Table_ShopShow = Table_ShopShow
    end
    for k, v in pairs(_Table_ShopShow) do
        if config
            and config.Params
            and config.Params.ShopShowType ~= nil
            and v.Sort == config.Params.ShopShowType then
            if v.Type ~= 2
                or not self.IsDepositItem(v.ShopID)
                or not self.IsDepositItemCanShow(v.ShopID) then
                if v.Type == 1 and self.IsShopItem(v.ShopID) and self.IsShopItemCanShow(v.ShopID) then
                    v.confType = 2
                    table.insert(self.shopItemList, v)
                    infoMap[v.id] = _NewRechargeProxy:GenerateShopGoodsInfo(v.ShopID)
                end
            else
                v.confType = 1
                local info = _NewRechargeProxy:GenerateDepositGoodsInfo(v.ShopID)
                local pre_post_check = true
                if self.IsDepositItem_PreBuy(v.ShopID) then
                    pre_post_check = not info:IsSoldOut()
                elseif self.IsDepositItem_PostBuy(v.ShopID) then
                    local preId = self.depositPreBuyInfoRev[v.ShopID]
                    local pre_info = _NewRechargeProxy:GenerateDepositGoodsInfo(preId)
                    if pre_info then
                        pre_post_check = pre_info:IsSoldOut()
                    else
                        pre_post_check = true
                    end
                end
                if pre_post_check then
                    table.insert(self.shopItemList, v)
                    infoMap[v.id] = info
                end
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
                    if x.confType ~= 1 or y.confType ~= 1 then
                        if not x or not y then
                            return false
                        end
                        return x.Order < y.Order
                    end
                    local xSoldOut = infoMap[x.id]:IsSoldOut() and 0 or 1
                    local ySoldOut = infoMap[y.id]:IsSoldOut() and 0 or 1
                    if xSoldOut == ySoldOut then
                        local x_purchaseState = infoMap[x.id].purchaseState or 1
                        local y_purchaseState = infoMap[y.id].purchaseState or 1
                        if x_purchaseState == y_purchaseState then
                            if x_purchaseState == 0 then
                                local xBatchIsBatch = infoMap[x.id].batch_is_Batch and 1 or 0
                                local yBatchIsBatch = infoMap[y.id].batch_is_Batch and 1 or 0
                                return yBatchIsBatch < xBatchIsBatch
                            else
                                return x.Order < y.Order
                            end
                        else
                            return y_purchaseState < x_purchaseState
                        end
                    else
                        return ySoldOut < xSoldOut
                    end
                end
                local count_x = infoMap[x.id]:GetLimitCanBuyCount()
                local count_y = infoMap[y.id]:GetLimitCanBuyCount()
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
    TableUtility.TableClear(infoMap)
    return self.shopItemList
end

function NewRechargeTHotData.IsDepositItem(depositItemId)
    return not not (Table_Deposit and Table_Deposit[depositItemId] ~= nil)
end

function NewRechargeTHotData.IsShopItem(shopItemId)
    return true
end

function NewRechargeTHotData.IsDepositItemCanShow(depositItemId)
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

function NewRechargeTHotData.IsShopItemCanShow(shopItemId)
    local shopItem = NewRechargeProxy.Instance:GetShopItemData(shopItemId)
    if not shopItem then
        return false
    end
    if not shopItem:IsCycleGift() then
        return true
    end
    local canBuyCount = HappyShopProxy.Instance:GetCanBuyCount(shopItem) or 0
    if shopItem:HasPreUnlockId() then
        local preCanBuyCount = 0
        local preShopItem = NewRechargeProxy.Instance:GetShopItemData(shopItem.unlockpreid or 0)
        if preShopItem then
            preCanBuyCount = HappyShopProxy.Instance:GetCanBuyCount(preShopItem)
        end
        return preCanBuyCount <= 0
    end
    if not shopItem:HasNextUnlockId() then
        return true
    end
    return 0 < canBuyCount
end

function NewRechargeTHotData:Append_BattlePassUpgradeDeposit(shopItemList)
    for _, v in pairs(Table_Deposit) do
        if BattlePassProxy.Instance:IsBattlePassUpgradeItem(v.id)
            and not BattlePassProxy.Instance:CheckBattlePassUpgradeDepositForbidShow(v.id)
            and ShopProxy.Instance:IsThisItemCanBuyNow(v.id) then
            table.insert(shopItemList, { ShopID = v.id, confType = 1, Sort = 1 })
        end
    end
end

function NewRechargeTHotData:Append_NoviceBattlePassUpgradeDeposit(shopItemList)
    local depositId = GameConfig.NoviceBattlePass and GameConfig.NoviceBattlePass.DepositId
    local depositData = Table_Deposit[depositId]
    if depositData
        and NoviceBattlePassProxy.Instance:IsUpgradeCanShow()
        and ShopProxy.Instance:IsThisItemCanBuyNow(depositId) then
        table.insert(shopItemList, { ShopID = depositId, confType = 1, Sort = 1 })
    end
end

function NewRechargeTHotData:Append_ReturnBattlePassUpgradeDeposit(shopItemList)
    local depositId = NoviceBattlePassProxy.Instance.returnDepositID
    if depositId
        and Table_Deposit[depositId]
        and NoviceBattlePassProxy.Instance:IsReturnUpgradeCanShow()
        and ShopProxy.Instance:IsThisItemCanBuyNow(depositId) then
        table.insert(shopItemList, { ShopID = depositId, confType = 1, Sort = 1 })
    end
end

function NewRechargeTHotData.GeneratePreBuyInfo()
    if NewRechargeTHotData.depositPreBuyInfo then
        return
    end
    NewRechargeTHotData.depositPreBuyInfo = {}
    NewRechargeTHotData.depositPreBuyInfoRev = {}
    local preInfo
    for k, v in pairs(Table_Deposit) do
        if v.PreBuyID
            and string.find(string.lower(v.ProductID), "battlepass") == nil
            and string.find(string.lower(v.DbColumn), "battlepass") == nil
            and string.find(string.lower(v.Picture), "battlepass") == nil
            and preInfo
            and NewRechargeTHotData.depositPreBuyInfo[v.PreBuyID] == nil then
            NewRechargeTHotData.depositPreBuyInfo[v.PreBuyID] = k
            NewRechargeTHotData.depositPreBuyInfoRev[k] = v.PreBuyID
        end
    end
end

function NewRechargeTHotData.IsDepositItem_PreBuy(depositId)
    return NewRechargeTHotData.depositPreBuyInfo[depositId]
end

function NewRechargeTHotData.IsDepositItem_PostBuy(depositId)
    return NewRechargeTHotData.depositPreBuyInfoRev[depositId]
end
