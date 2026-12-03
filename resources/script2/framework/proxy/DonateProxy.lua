-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/DonateProxy.txt

autoImport("DonateMatData")
autoImport("ExchangeActivityData")
DonateProxy = class("DonateProxy", pm.Proxy)
DonateProxy.Instance = nil
DonateProxy.NAME = "DonateProxy"

function DonateProxy:ctor(proxyName, data)
    self.proxyName = proxyName or DonateProxy.NAME
    if DonateProxy.Instance == nil then
        DonateProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.npcFuncMap = {}
    self.activityMap = {}
end

function DonateProxy:AddActivity(actType, actId, startTime, endTime)
    local activityData = self.activityMap[actId]
    if activityData then
        activityData:UpdateInfo(nil, startTime, endTime)
    else
        activityData = ActivityData.new(actType, nil, startTime, endTime)
        self.activityMap[actId] = activityData
        local npcFuncId = Table_ActivityNew[actId]
            and Table_ActivityNew[actId].Misc
            and Table_ActivityNew[actId].Misc.npcfunction
        if npcFuncId then
            self.npcFuncMap[npcFuncId] = actId
        end
    end
end

function DonateProxy:GetActivityIDByNpcFunctionId(npcFunctionId)
    return self.npcFuncMap[npcFunctionId]
end

function DonateProxy:CheckActivityValid(npcFunctionId)
    local activeId = self.npcFuncMap[npcFunctionId]
    if not activeId then
        return false
    end
    local activityData = self.activityMap[activeId]
    if activityData then
        return activityData:InRunningTime()
    else
        return false
    end
end

function DonateProxy:InitByAct(npcFunctionId)
    local activeId = self.npcFuncMap[npcFunctionId]
    if not activeId then
        return
    end
    local config = Table_ActivityNew[activeId]
    if not config or not config.Misc then
        return
    end
    local cfgStatic = {}
    for k, v in pairs(Table_DonateActivity) do
        if v.ActivityID == activeId then
            local donateData = DonateMatData.new(v)
            cfgStatic[#cfgStatic + 1] = donateData
        end
    end
    self.curActivity = activeId
    self.donateActivityName = config.Misc.donate_name
    self.donateTotalCount = config.Misc.donate_limit
    self.bgTex = config.Misc.donate_background
    self.donateActivity = cfgStatic
end

function DonateProxy:ResetParam()
    self.curActivityDay = nil
    self.curActivity = nil
end

function DonateProxy:RemoveActivity(activeId)
    local act = self.activityMap[activeId]
    if act then
        act:Destroy()
    end
    self.activityMap[activeId] = nil
end

function DonateProxy:GetDonateMatByDay(day)
    local result = {}
    for i = 1, #self.donateActivity do
        if self.donateActivity[i].day == day then
            result[#result + 1] = self.donateActivity[i]
        end
    end
    return result
end

local DAY_SECOND = 86400

function DonateProxy:SetQueryActivityDay()
    self.curActivityDay = nil
    local actData = self:GetCurActivityData()
    if nil ~= actData then
        local st, et = actData:GetDuringTime()
        local now = ServerTime.CurServerTime() / 1000
        local interval = now - st
        if interval < DAY_SECOND then
            self.curActivityDay = 1
        else
            self.curActivityDay = math.ceil(interval / DAY_SECOND)
        end
        helplog("当前活动第几天： ", self.curActivityDay)
    end
    return nil ~= self.curActivityDay
end

function DonateProxy:GetCurActivityData()
    local curActivity = self.curActivity
    if curActivity then
        return self.activityMap[curActivity]
    else
        return nil
    end
end

function DonateProxy:DoQueryDonateTime()
    ServiceNUserProxy.Instance:CallActivityDonateQueryUserCmd(self.curActivity)
end

function DonateProxy:HandleRecvDonateTime(data)
    self.curDonateCount = data.times
end

function DonateProxy:GetDonateCount()
    return self.curDonateCount or 0
end

function DonateProxy:GetDonateTotalCount()
    return self.donateTotalCount or 0
end

function DonateProxy:DoDonate(itemId, count)
    local oldActivityDay = self.curActivityDay
    if nil == oldActivityDay then
        return false
    end
    self:SetQueryActivityDay()
    local nowActivityDay = self.curActivityDay
    if nil == nowActivityDay or oldActivityDay ~= nowActivityDay then
        MsgManager.ShowMsgByID(41467)
        return false
    end
    if self:GetDonateCount() >= self:GetDonateTotalCount() then
        MsgManager.ShowMsgByID(3702)
        return
    end
    local activeId = self.curActivity
    local iteminfo = { id = itemId, count = count }
    ServiceNUserProxy.Instance:CallActivityDonateRewardUserCmd(activeId, iteminfo)
    return true
end

function DonateProxy:HandleRecvDonate(data)
    if data.success then
        self.curDonateCount = data.times
        return
    else
        return
    end
end

function DonateProxy:HandleActivityExchangeGiftsQueryUserCmd(data)
    if not self.exchangeActivityMap then
        self.exchangeActivityMap = {}
    end
    self.exchangeActivityMap[data.activityid] = ExchangeActivityData.new(data)
end

function DonateProxy:GetExchangeGifts(activityid)
    if not activityid or not self.exchangeActivityMap or not self.exchangeActivityMap[activityid] then
        return
    else
        return self.exchangeActivityMap[activityid]:GetMaterials()
    end
end

function DonateProxy:GetExchangeCount(activityid)
    return (not activityid
        or not self.exchangeActivityMap
        or not self.exchangeActivityMap[activityid])
        and 0
        or self.exchangeActivityMap[activityid].times
end

function DonateProxy:GetExchangeLimit(activityid)
    if not activityid then
        return 0
    end
    local actConfig = Table_ActivityNew[activityid]
    if actConfig and actConfig.Misc then
        return actConfig.Misc.ExchangeNumPerDay
    end
    actConfig = Table_ActPersonalTimer[activityid]
    return (not actConfig or not actConfig.Misc) and 0 or actConfig.Misc.ExchangeNumPerDay
end

function DonateProxy:GetActivityName(activityid)
    if not activityid then
        return ""
    end
    local actConfig = Table_ActivityNew[activityid]
    if actConfig then
        return actConfig.TitleName
    end
    actConfig = Table_ActPersonalTimer[activityid]
    if actConfig then
        return actConfig.Name
    else
        return ""
    end
end
