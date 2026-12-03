-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/PaySignProxy.txt

autoImport("PaySignInfoData")
autoImport("PaySignGlobalActData")
PaySignProxy = class("PaySignProxy", pm.Proxy)
PaySignProxy.Instance = nil
PaySignProxy.NAME = "PaySignProxy"
PaySignProxy.RECEIVE_REWARD_STATUS = { CANRECEIVE = 1, WAIT = 2, FINISHED = 3 }
local CEIL = math.ceil
local _ArrayFindIndex = TableUtility.ArrayFindIndex

function PaySignProxy:ctor(proxyName, data)
    self.proxyName = proxyName or PaySignProxy.NAME
    if PaySignProxy.Instance == nil then
        PaySignProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:InitData()
end

function PaySignProxy:SetGlobalAct(data)
    local gd = PaySignGlobalActData.new(data)
    local infoData = self.infoMap[gd.id]
    if infoData and infoData.isNovice then
        gd:SetNoviceMode(infoData.startTime, infoData.buyTime)
    end
    self.globalActMap[data.id] = gd
end

function PaySignProxy:GetActTime(id)
    local gAct = self.globalActMap[id]
    if gAct then
        local st = gAct.starttime
        local et = gAct.endtime
        local startMonth = os.date("%m", st)
        local startDay = os.date("%d", st)
        local endMonth = os.date("%m", et)
        local endDay = os.date("%d", et)
        return string.format(ZhString.PaySignRewardView_ReceiveTime, startMonth, startDay, endMonth,
            endDay)
    else
        return
    end
end

function PaySignProxy:GetLotteryTime(id)
    local gAct = self.globalActMap[id]
    if not gAct then
        return
    end
    if not gAct.configData:IsNoviceMode() then
        local date = os.date("%m", gAct.starttime)
        local date2 = os.date("%d", gAct.starttime)
        local date3 = os.date("%m", gAct.lotteryTime)
        local ed = os.date("%d", gAct.lotteryTime)
        return string.format(ZhString.PaySignEntryView_PurchaseTime, date, date2, date3, ed)
    end
    local day, hour, min, sec = ClientTimeUtil.GetFormatRefreshTimeStr(gAct.noviceBuyEndTime)
    if day and 0 < day then
        return string.format(ZhString.PaySignEntryView_PurchaseTime_NoviceMode, day)
    end
    if hour and 0 < hour then
        return string.format(ZhString.PaySignEntryView_PurchaseTime_NoviceModeHour, hour)
    end
    if min and 0 < min then
        return string.format(ZhString.PaySignEntryView_PurchaseTime_NoviceModeMin, min)
    end
    if not sec or not (0 < sec) then
        return
    else
        return string.format(ZhString.PaySignEntryView_PurchaseTime_NoviceModeMin, 1)
    end
end

function PaySignProxy:IsLotteryTimeValid(id)
    local gAct = self.globalActMap[id]
    if gAct then
        return gAct:IsLotteryTimeValid()
    else
        return
    end
end

function PaySignProxy:IsActTimeValid(id)
    local gAct = self.globalActMap[id]
    if gAct then
        return gAct:IsActTimeValid()
    else
        return
    end
end

function PaySignProxy:PreprocessPaySign()
    if nil ~= next(self.config_paySign) then
        return
    end
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    local serverID = curServer and curServer.linegroup or 1
    local itemdata = nil
    for activityID, tableList in pairs(Game.Config_PaySign) do
        local act_itemdata_list = {}
        for i = 1, #tableList do
            if not next(tableList[i].ServerID)
                or 0 < _ArrayFindIndex(tableList[i].ServerID, serverID) then
                act_itemdata_list = self.config_paySign[activityID]
                if not act_itemdata_list then
                    act_itemdata_list = {}
                    self.config_paySign[activityID] = act_itemdata_list
                end
                local itemcfg = tableList[i].FemaleItemID
                    and tableList[i].FemaleItemID ~= _EmptyTable
                    and ProtoCommon_pb.EGENDER_FEMALE == Game.Myself.data.userdata:Get(UDEnum.SEX)
                    and tableList[i].FemaleItemID
                    or tableList[i].ItemID
                itemdata = ItemData.new("reward", itemcfg.id)
                itemdata:SetItemNum(itemcfg.num)
                itemdata.index = tableList[i].Day
                act_itemdata_list[#act_itemdata_list + 1] = itemdata
                self.config_paySign[activityID] = act_itemdata_list
            end
        end
    end
    for activityID, act_itemdata_list in pairs(self.config_paySign) do
        table.sort(act_itemdata_list,
            function(l, r)
                return l.index < r.index
            end)
    end
end

function PaySignProxy:GetConfig_PaySign(id)
    return self.config_paySign[id]
end

function PaySignProxy:GetShopInfo(actid)
    if not GameConfig.PaySign
        or not GameConfig.PaySign[actid]
        or not GameConfig.PaySign[actid].ShopInfo then
        return
    else
        return GameConfig.PaySign[actid].ShopInfo
    end
end

function PaySignProxy:RecvPaySignNtfUser(infos)
    if nil == next(self.config_paySign) then
        self:PreprocessPaySign()
    end
    for i = 1, #infos do
        self:UpdatePayInfo(infos[i].activityid, infos[i])
    end
end

function PaySignProxy:UpdatePayInfo(id, server_info)
    local data = PaySignInfoData.new(server_info)
    self.infoMap[id] = data
    if data.isNovice and self.globalActMap[id] then
        self.globalActMap[id]:SetNoviceMode(data.startTime, data.buyTime)
    end
end

function PaySignProxy:InitData()
    self.infoMap = {}
    self.globalActMap = {}
    self.lotteryTime = {}
    self.config_paySign = {}
    self.novicePurchased = false
end

function PaySignProxy:IsNoviceModePurchased()
    return self.novicePurchased
end

function PaySignProxy:GetInfoMap(id)
    return self.infoMap[id]
end

function PaySignProxy:HasFreeReward(id)
    local data = self:GetInfoMap(id)
    return data and data:HasFreeReward() or false
end

function PaySignProxy:CheckPurchased(id)
    local info = self:GetInfoMap(id)
    if nil == info then
        return false
    else
        return info:CheckPurchased()
    end
end

function PaySignProxy:ActRealOpen(id)
    local purchased = self:CheckPurchased(id)
    if not purchased then
        return self:IsLotteryTimeValid(id)
    end
    local info = self:GetInfoMap(id)
    if info.isFree then
        local cfg = GameConfig.PaySign and GameConfig.PaySign[id]
        if not cfg or not cfg.ShopInfo then
            return self:IsLotteryTimeValid(id)
        else
            return self:IsActTimeValid(id)
        end
    else
        return info.status ~= PaySignProxy.RECEIVE_REWARD_STATUS.FINISHED
    end
end

function PaySignProxy:GetActStatus(id)
    local actData = self:GetInfoMap(id)
    return actData and actData.status
end
