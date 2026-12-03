-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/NoviceRechargeProxy.txt

NoviceRechargeProxy = class("NoviceRechargeProxy", pm.Proxy)

function NoviceRechargeProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "NoviceRechargeProxy"
    if NoviceRechargeProxy.Instance == nil then
        NoviceRechargeProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

NoviceRechargeProxy.redtipID = SceneTip_pb.EREDSYS_NOVICE_CHARGE

function NoviceRechargeProxy:Init()
    self.loginStatus = {}
    self:InitCurrencyType()
end

function NoviceRechargeProxy:InitCurrencyType()
    if not Table_NoviceCharge then
        return
    end
    for _, config in pairs(Table_NoviceCharge) do
        local reward = config.Reward
        for i = 1, #reward do
            if reward[i].Deposit then
                local depositID = nil
                if type(reward[i].Deposit) == "table" then
                    depositID = reward[i].Deposit[1]
                elseif type(reward[i].Deposit) == "number" then
                    depositID = reward[i].Deposit
                end
                local depositConfig = Table_Deposit[depositID]
                if depositConfig then
                    if depositConfig.CurrencyType and depositConfig.CurrencyType ~= "" then
                        self.currencyType = depositConfig.CurrencyType
                        break
                    end
                else
                    redlog("no deposit", reward[i].Deposit)
                end
            end
        end
    end
end

function NoviceRechargeProxy:GetEndDate()
    return self.end_time
end

function NoviceRechargeProxy:GetActValid()
    local endTime = self:GetEndDate()
    return not (not endTime or not (ServerTime.CurServerTime() / 1000 < endTime))
end

function NoviceRechargeProxy:GetCurrencyType()
    return self.currencyType
end

function NoviceRechargeProxy:GetLoginStatus(index)
    if not self.loginStatus then
        return
    end
    if self.loginStatus[index] then
        return self.loginStatus[index]
    else
        return
    end
end

function NoviceRechargeProxy:CheckRedtip()
    if not self.loginStatus then
        return
    end
    local hasRedtip = false
    for k, v in pairs(self.loginStatus) do
        if v.login_day > v.reward_day then
            hasRedtip = true
        end
    end
    if hasRedtip then
        RedTipProxy.Instance:UpdateRedTip(NoviceRechargeProxy.redtipID)
    else
        RedTipProxy.Instance:RemoveWholeTip(NoviceRechargeProxy.redtipID)
    end
end

function NoviceRechargeProxy:RecvNoviceChargeSyncCmd(data)
    self.activityID = data.act_id
    self.end_time = data.end_time
    local items = data.items
    TableUtility.TableClear(self.loginStatus)
    if not items or not (0 < #items) then
        self:CheckRedtip()
        return
    end
    for i = 1, #items do
        local single = items[i]
        local data2 = { login_day = single.login_day, reward_day = single.reward_day }
        if 3 < data2.login_day then
            data2.login_day = 3
        end
        table.insert(self.loginStatus, data2)
        self.loginStatus[tostring(single.item_id)] = data2
    end
    self:CheckRedtip()
end

function NoviceRechargeProxy:RecvNoviceChargeReward(data)
    local itemid = data.item_id
    local status = self.loginStatus[tostring(itemid)]
    if not status then
        return
    end
    status.reward_day = status.login_day
    if 3 < status.reward_day then
        status.reward_day = 3
    end
    self:CheckRedtip()
end
