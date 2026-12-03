-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/BoothProxy.txt

autoImport("BoothData")
autoImport("ShopMallItemData")
autoImport("ExchangeLogData")
BoothProxy = class("BoothProxy", pm.Proxy)
BoothProxy.Instance = nil
BoothProxy.NAME = "BoothProxy"
BoothProxy.OperEnum = {
    Open = SceneUser2_pb.EBOOTHOPER_OPEN,
    Close = SceneUser2_pb.EBOOTHOPER_CLOSE,
    Update = SceneUser2_pb.EBOOTHOPER_UPDATE
}
BoothProxy.TradeType = {
    All = SceneItem_pb.ETRADETYPE_ALL,
    Exchange = SceneItem_pb.ETRADETYPE_TRADE,
    Booth = SceneItem_pb.ETRADETYPE_BOOTH
}
local _ArrayPushBack = TableUtility.ArrayPushBack
local _ArrayClear = TableUtility.ArrayClear

local function _JumpBoothMainView(playerID)
    local Instance = GameFacade.Instance
    local sendNotification = Instance.sendNotification
    local JumpPanel = UIEvent.JumpPanel
    local tbl = { view = PanelConfig.BoothMainView }
    tbl.viewdata = playerID and { playerID = playerID } or nil
    sendNotification(Instance, JumpPanel, tbl)
end

function BoothProxy:ctor(proxyName, data)
    self.proxyName = proxyName or BoothProxy.NAME
    if BoothProxy.Instance == nil then
        BoothProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function BoothProxy:Init()
    self.bagSell = {}
    self.itemPool = LuaLRUKeyTable.new(5, 50)
    self.boothSellRecordList = {}
    self.boothRecieveRecord = {}
    self.tableTakeLog = {}
end

function BoothProxy:RecvBoothReqUserCmd(serverData)
    if serverData.success ~= true then
        return
    end
    do
        local oper = serverData.oper
        local myself = Game.Myself
        if oper == self.OperEnum.Open then
            FunctionSystem.InterruptMyselfAI()
            myself:Client_NoMove(true)
            self:SetSimulateMode()
        elseif oper == self.OperEnum.Close then
            myself:Client_NoMove(false)
            myself:DestroyBooth()
        end
    end
end

function BoothProxy:RecvBoothInfoSyncUserCmd(serverData)
    local oper = serverData.oper
    local player = NSceneUserProxy.Instance:Find(serverData.charid)
    if player == nil then
        return
    end
    if oper == self.OperEnum.Open or oper == self.OperEnum.Update then
        player:UpdateBooth(serverData.info)
        if oper == self.OperEnum.Open then
            EventManager.Me():DispatchEvent(BoothEvent.OpenBooth, player)
        end
    elseif oper == self.OperEnum.Close then
        player:DestroyBooth()
        EventManager.Me():DispatchEvent(BoothEvent.CloseBooth, player)
    end
end

function BoothProxy:RecvBoothPlayerPendingListCmd(serverData)
    local charid = serverData.charid
    local element = self.itemPool:TryGetValueNoRemove(charid)
    if element == nil then
        element = {}
        self.itemPool:Add(charid, element)
    else
        _ArrayClear(element)
    end
    for i = 1, #serverData.lists do
        local itemData = ShopMallItemData.new(serverData.lists[i])
        _ArrayPushBack(element, itemData)
    end
end

function BoothProxy:RecvUpdateOrderTradeCmd(serverData)
    local charid = serverData.charid
    local element = self.itemPool:TryGetValueNoRemove(charid)
    if element == nil then
        return
    end
    do
        local info = serverData.info
        local orderId = info.order_id
        local item = nil
        for i = 1, #element do
            item = element[i]
            if item.orderId == orderId then
                item:SetData(info)
                break
            end
        end
        if item == nil then
            local itemData = ShopMallItemData.new(info)
            _ArrayPushBack(element, itemData)
        end
    end
end

function BoothProxy:ClearMyselfBooth()
    local _ServiceNUserProxy = ServiceNUserProxy.Instance
    local _OperClose = self.OperEnum.Close
    local data = ReusableTable.CreateTable()
    data.oper = _OperClose
    data.success = true
    _ServiceNUserProxy:RecvBoothReqUserCmd(data)
    ReusableTable.DestroyTable(data)
end

function BoothProxy:GetScoreLevel(score)
    local _ScoreConfig = GameConfig.Booth.score
    local index = 0
    for i = 0, #_ScoreConfig do
        if not (_ScoreConfig[i].num <= score) then
            break
        end
        index = i
    end
    return index
end

function BoothProxy:GetQuota(price, publicityId)
    if publicityId == nil then
        return 0
    end
    local _BoothConfig = GameConfig.Booth
    local quota = nil
    if publicityId == 0 then
        quota = price / _BoothConfig.quota_exchange_rate
    else
        quota = price / _BoothConfig.quota_exchange_rate_pub
    end
    if _BoothConfig.quota_cost_max < quota then
        quota = _BoothConfig.quota_cost_max
    end
    return math.floor(quota)
end

function BoothProxy:GetValidQuota(quota)
    local lockQuota = MyselfProxy.Instance:GetQuotaLock()
    if lockQuota < quota then
        return lockQuota, true
    else
        return quota, false
    end
end

function BoothProxy:GetDiscountMoney(money)
    return money - math.floor(money * 1 / GameConfig.Booth.quota_zeny_discount)
end

function BoothProxy:GetExchangeBagSell()
    TableUtility.ArrayClear(self.bagSell)
    self:GetExchangeBagSellByBagType(BagProxy.BagType.MainBag)
    self:GetExchangeBagSellByBagType(BagProxy.BagType.Barrow)
    self:GetExchangeBagSellByBagType(BagProxy.BagType.PersonalStorage)
    self:GetExchangeBagSellByBagType(BagProxy.BagType.Wallet)
    return self.bagSell
end

function BoothProxy:GetExchangeBagSellByBagType(bagType)
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bagData = BagProxy.Instance.bagMap[bagType]
    if not bagData then
        return
    end
    do
        local items = bagData:GetItems()
        for i = 1, #items do
            local itemData = items[i]
            if self:CanItemBooth(itemData) then
                table.insert(self.bagSell, itemData)
            end
        end
    end
end

function BoothProxy:CanItemBooth(itemdata)
    if itemdata == nil then
        return false
    end
    if not itemdata.enchantInfo or not itemdata.enchantInfo:HasAttri() then
        return itemdata:CanTrade()
    else
        return false
    end
end

function BoothProxy:CanMapBooth()
    if self:IsUnLockMenu() == false then
        return false
    else
        return self:IsInBoothMap()
    end
end

function BoothProxy:IsUnLockMenu()
    local config = GameConfig.SystemOpen_MenuId
    local menuid = config and config.BoothShopping or 9
    return FunctionUnLockFunc.Me():CheckCanOpen(menuid)
end

function BoothProxy:IsInBoothMap()
    local map = Game.MapManager:GetMapID()
    local allowMaps = GameConfig.Booth.map_ids
    for k, v in pairs(allowMaps) do
        if map == v then
            return true
        end
    end
    return false
end

function BoothProxy:GetItemList(charid)
    return self.itemPool:TryGetValueNoRemove(charid) or {}
end

function BoothProxy:FilterItemList(charid)
    local list = self:GetItemList(charid)
    for i = #list, 1, -1 do
        if list[i].count == 0 then
            table.remove(list, i)
        end
    end
end

function BoothProxy:IsMaintenance()
    return GameConfig.Booth.booth_maintenance == 1
end

function BoothProxy:SetSimulateMode(isSimulate, name)
    self.isSimulate = isSimulate
    self.simulateName = name
end

function BoothProxy:IsSimulateMode()
    return self.isSimulate
end

function BoothProxy:GetName(playerID)
    if playerID == nil then
        return nil
    end
    if self.isSimulate and playerID == Game.Myself.data.id then
        return self.simulateName
    end
    local player = NSceneUserProxy.Instance:Find(playerID)
    if player == nil then
        return
    end
    local boothData = player.data.boothData
    if boothData == nil then
        return
    else
        return boothData:GetName()
    end
end

function BoothProxy:JumpBoothView()
    local isInGagTime, time = MyselfProxy.Instance:IsInGagTime()
    if isInGagTime then
        MsgManager.ShowMsgByID(91, math.floor(time / 60))
        return
    end
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.BoothNameView })
end

function BoothProxy:SafeJumpBoothMainView(playerID)
    FunctionSecurity.Me():TryDoRealNameCentify(_JumpBoothMainView, playerID)
end

function BoothProxy:RecvExchangeRecord(data)
    TableUtility.ArrayClear(self.boothSellRecordList)
    for i = 1, #data.log_list do
        local logData = data.log_list[i]
        if logData.itemid ~= 0 then
            local itemData = ExchangeLogData.new(logData)
            if BoothProxy.IsSell(itemData.type) then
                table.insert(self.boothSellRecordList, itemData)
                if itemData.type ~= ShopMallLogTypeEnum.PublicityBuying
                    and itemData.status == ShopMallLogReceiveEnum.ReceiveGive
                    and not self:IsExistLog(self.boothRecieveRecord, itemData.id, itemData.type) then
                    TableUtility.ArrayPushBack(self.boothRecieveRecord, itemData)
                end
            end
        end
    end
    table.sort(self.boothSellRecordList,
        function(l, r)
            return l.tradetime > r.tradetime
        end)
end

function BoothProxy:RecvTakeLog(data)
    if not data.success or not data.log then
        return
    end
    do
        local id = data.log.id
        local type = data.log.logtype
        if id and type then
            self:_TakeLog(id, type)
        end
    end
end

function BoothProxy:RecvTakeAllLog(data)
    local info = nil
    local _TradeType = BoothProxy.TradeType.Booth
    for i = 1, #data.infos do
        info = data.infos[i]
        if info.tradetype == _TradeType then
            self:_TakeLog(info.id, info.logtype)
        end
    end
end

function BoothProxy:_TakeLog(id, type)
    for i = 1, #self.boothSellRecordList do
        if not (self.boothSellRecordList[i].id ~= id or self.boothSellRecordList[i].type ~= type) then
            self.boothSellRecordList[i]:SetStatus(ShopMallLogReceiveEnum.Receive)
            for j = #self.boothRecieveRecord, 1, -1 do
                local receiveData = self.boothRecieveRecord[j]
                if receiveData.id == id and receiveData.type == type then
                    table.remove(self.boothRecieveRecord, j)
                    break
                end
            end
            break
        end
    end
end

function BoothProxy:RecvAddNewLog(serverData)
    if serverData.log and serverData.log.id then
        local itemData = ExchangeLogData.new(serverData.log)
        if itemData:CanReceive() and itemData.type == ShopMallLogTypeEnum.NormalBuy then
            TableUtility.TableClear(self.tableTakeLog)
            self.tableTakeLog.id = itemData.id
            self.tableTakeLog.logtype = itemData.type
            self.tableTakeLog.trade_type = itemData.tradeType or BoothProxy.TradeType.Booth
            ServiceRecordTradeProxy.Instance:CallTakeLogCmd(self.tableTakeLog)
        end
        if BoothProxy.IsSell(itemData.type)
            and not self:IsExistLog(self.boothSellRecordList, data.log.id, data.log.type) then
            TableUtility.ArrayPushFront(self.boothSellRecordList, itemData)
        end
    end
    local count = #self.boothSellRecordList
    if GameConfig.Exchange.PageNumber < count then
        table.remove(self.boothSellRecordList, count)
    end
end

function BoothProxy:RecvCanTakeCount(data)
    if data and data.count then
        self.boothRecieveRecordCount = data.count
    end
end

function BoothProxy:GetBoothSellRecordReceiveCount()
    return self.boothRecieveRecordCount or 0
end

function BoothProxy:GetBoothSellRecordList()
    return self.boothSellRecordList
end

function BoothProxy.IsSell(itemType)
    return itemType
        and (itemType == ShopMallLogTypeEnum.NormalSell
            or itemType == ShopMallLogTypeEnum.PublicitySellSuccess)
end

function BoothProxy:IsExistLog(list, logId, type)
    for i = 1, #list do
        local data = list[i]
        if data.id == logId and data.type == type then
            return true
        end
    end
    return false
end
