-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ActivityPaySignProxy.txt

ActivityPaySignProxy = class("ActivityPaySignProxy", pm.Proxy)
ActivityPaySignProxy.Instance = nil
ActivityPaySignProxy.NAME = "ActivityPaySignProxy"
local ADV_UPGRADE = 1
local SUPER_UPGRADE = 2

function ActivityPaySignProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ActivityPaySignProxy.NAME
    if ActivityPaySignProxy.Instance == nil then
        ActivityPaySignProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ActivityPaySignProxy:Init()
    self.signDatas = {}
end

function ActivityPaySignProxy:InitSignDatas()
    for act_id, config in pairs(Game.Config_ActPaySign) do
        local signData = self.signDatas[act_id]
        if not signData then
            signData = {}
            signData.act_id = act_id
            signData.staticData = {}
            self.signDatas[act_id] = signData
        end
        local templateData = config[0]
        if templateData then
            signData.params = nil
            for day, v in pairs(templateData) do
                signData.staticData[day] = v
                if not signData.params then
                    signData.params = v.Params
                end
            end
        end
    end
end

function ActivityPaySignProxy:BatchSignDatas(act_id, batch_id)
    self:InitSignDatas()
    local signData = self.signDatas[act_id]
    if not signData then
        signData = {}
        signData.act_id = act_id
        signData.staticData = {}
        self.signDatas[act_id] = signData
    end
    local config = Game.Config_ActPaySign[act_id]
    if not config then
        redlog("ActPaySign表中无活动数据：", act_id)
        return
    end
    local batchData = config[batch_id]
    if not batchData then
        return
    end
    signData.params = nil
    for day, v in pairs(batchData) do
        signData.staticData[day] = v
        if not signData.params then
            signData.params = v.Params
        end
    end
    signData.batch_id = batch_id
end

function ActivityPaySignProxy:UpdatePaySignDatas(serverData)
    if not serverData then
        return
    end
    self:BatchSignDatas(serverData.act_id, serverData.batch_id)
    do
        local signData = self.signDatas[serverData.act_id]
        signData.signed_day = serverData.signed_count or 0
        signData.rewarded_normal_day = serverData.rewarded_normal_day or 0
        signData.rewarded_pro_day = serverData.rewarded_pro_day or 0
        signData.rewarded_super_day = serverData.rewarded_super_day or 0
        signData.is_pro = serverData.is_pro or false
        signData.is_super = serverData.is_super or false
    end
end

function ActivityPaySignProxy:GetSignDayConfig(act_id, day)
    local signData = self.signDatas[act_id]
    return signData and signData.staticData and signData.staticData[day]
end

function ActivityPaySignProxy:GetCurSignedDay(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.signed_day or 0
end

function ActivityPaySignProxy:GetRewardedNormalDay(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.rewarded_normal_day or 0
end

function ActivityPaySignProxy:GetRewardedProDay(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.rewarded_pro_day or 0
end

function ActivityPaySignProxy:GetRewardedSuperDay(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.rewarded_super_day or 0
end

function ActivityPaySignProxy:IsPro(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.is_pro or false
end

function ActivityPaySignProxy:IsSuper(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.is_super or false
end

function ActivityPaySignProxy:IsFullPay(act_id)
    if self:HasAnySuperReward(act_id) then
        return self:IsSuper(act_id)
    else
        return self:IsPro(act_id)
    end
end

function ActivityPaySignProxy:GetNextImportantDay(act_id, day)
    local staticData = self.signDatas[act_id] and self.signDatas[act_id].staticData
    if not staticData then
        return
    end
    day = math.max(day or 1, 1)
    for i = day, #staticData do
        local data = staticData[i]
        if data and data.Important == 1 then
            return i
        end
    end
end

function ActivityPaySignProxy:GetMaxSignDay(act_id)
    local staticData = self.signDatas[act_id] and self.signDatas[act_id].staticData
    if staticData then
        return #staticData
    else
        return 0
    end
end

function ActivityPaySignProxy:IsNormalRewardReceived(act_id, day)
    return day <= self:GetRewardedNormalDay(act_id)
end

function ActivityPaySignProxy:IsProRewardReceived(act_id, day)
    return day <= self:GetRewardedProDay(act_id)
end

function ActivityPaySignProxy:IsSuperRewardReceived(act_id, day)
    return day <= self:GetRewardedSuperDay(act_id)
end

function ActivityPaySignProxy:IsNormalRewardLocked(act_id, day)
    local curDay = self:GetCurSignedDay(act_id)
    return curDay < day
end

function ActivityPaySignProxy:IsProRewardLocked(act_id, day)
    local curDay = self:GetCurSignedDay(act_id)
    return not self:IsPro(act_id) or curDay < day
end

function ActivityPaySignProxy:IsSuperRewardLocked(act_id, day)
    local curDay = self:GetCurSignedDay(act_id)
    return not self:IsSuper(act_id) or curDay < day
end

function ActivityPaySignProxy:HasSuperReward(act_id, day)
    local config = self:GetSignDayConfig(act_id, day)
    return not not (config and config.SuperRewardItems and 0 < #config.SuperRewardItems)
end

function ActivityPaySignProxy:HasAnySuperReward(act_id)
    local maxSignDay = self:GetMaxSignDay(act_id)
    for i = 1, maxSignDay do
        if self:HasSuperReward(act_id, i) then
            return true
        end
    end
    return false
end

function ActivityPaySignProxy:IsHaveAvailableReward(act_id)
    local curDay = self:GetCurSignedDay(act_id)
    local isProAvailable, isSuperAvailable
    for i = 1, curDay do
        local isNormalAvailable = not self:IsNormalRewardReceived(act_id, i)
        if isNormalAvailable then
            return true
        end
        if self:IsPro(act_id) and isProAvailable then
            return true
        end
        if self:IsSuper(act_id) and self:HasSuperReward(act_id, i) and isSuperAvailable then
            return true
        end
    end
    return false
end

function ActivityPaySignProxy:GetUpgradeParams(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.params
end

function ActivityPaySignProxy:GetUpgradeInfo(act_id, isSuper)
    local params = self:GetUpgradeParams(act_id)
    if not params then
        return
    end
    local show = isSuper and SUPER_UPGRADE or ADV_UPGRADE
    local depositID = isSuper and params.SuperDepositID or params.DepositID
    if depositID then
        return { Show = show, DepositeId = depositID }
    end
    local shopId = isSuper and params.SuperShopId or params.ShopId
    local shopType = isSuper and params.SuperShopType or params.ShopType
    local shopItemId = isSuper and params.SuperShopItemId or params.ShopItemId
    if not shopId or not shopType or not shopItemId then
        return
    else
        return { Show = show, ShopId = shopId, ShopType = shopType, ShopItemId = shopItemId }
    end
end

function ActivityPaySignProxy:GetBatchID(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.batch_id or 0
end

function ActivityPaySignProxy:IsPaySignAvailable(act_id)
    local signData = self.signDatas[act_id]
    local curTime = ServerTime.CurServerTime() / 1000
    local startTime = signData and signData.startTime
    local endTime = signData and signData.endTime
    if not startTime or not endTime then
        return false
    end
    return startTime <= curTime and curTime < endTime
end

function ActivityPaySignProxy:UpdateGlobalActTime(act_id, startTime, endTime)
    local signData = self.signDatas[act_id]
    if signData then
        signData.startTime = startTime
        signData.endTime = endTime
    end
end

function ActivityPaySignProxy:GetGlobalActTime(act_id)
    local signData = self.signDatas[act_id]
    return signData and signData.startTime, signData and signData.endTime
end
