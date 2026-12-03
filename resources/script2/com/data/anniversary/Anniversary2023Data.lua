-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Anniversary/Anniversary2023Data.txt

autoImport("GameConfigActivityData")
autoImport("Anniversary2023CellData")
Anniversary2023Data = class("Anniversary2023Data", GameConfigActivityData)

function Anniversary2023Data:ctor(activityData)
    self.globalConfig = Table_AnniversaryLive
    Anniversary2023Data.super.ctor(self, activityData)
end

function Anniversary2023Data:SetData(activityData)
    if not Anniversary2023Data.super.SetData(self, activityData) then
        return false
    end
    local config = self:GetConfig()
    if not config then
        return
    end
    if EnvChannel.IsTFBranch() then
        self.signinStartTime = StringUtil.FormatTime2TimeStamp2(config.TfSignInDuration[1])
        self.signinStartDate = self.signinStartTime and os.date("*t", self.signinStartTime)
        self.signinEndTime = StringUtil.FormatTime2TimeStamp2(config.TfSignInDuration[2])
        self.signinEndDate = self.signinEndTime and os.date("*t", self.signinEndTime)
        self.liveStartTime = StringUtil.FormatTime2TimeStamp2(config.TFLiveDuration[1])
        self.liveEndTime = StringUtil.FormatTime2TimeStamp2(config.TFLiveDuration[2])
    else
        self.signinStartTime = StringUtil.FormatTime2TimeStamp2(config.SignInDuration[1])
        self.signinStartDate = self.signinStartTime and os.date("*t", self.signinStartTime)
        self.signinEndTime = StringUtil.FormatTime2TimeStamp2(config.SignInDuration[2])
        self.signinEndDate = self.signinEndTime and os.date("*t", self.signinEndTime)
        self.liveStartTime = StringUtil.FormatTime2TimeStamp2(config.LiveDuration[1])
        self.liveEndTime = StringUtil.FormatTime2TimeStamp2(config.LiveDuration[2])
    end
    return true
end

function Anniversary2023Data:UpdateServerData(serverData)
    local config = self:GetConfig()
    if not config then
        return
    end
    if not self.dataList then
        self.dataList = {}
    end
    self.scrollToIndex = 1
    local newCount = #serverData.sign_ins
    for i, v in ipairs(serverData.sign_ins) do
        local data = self.dataList[i]
        if data then
            data:SetData(v, config)
        else
            data = Anniversary2023CellData.new(v, config)
            self.dataList[i] = data
        end
        if data:IsRewarded() then
            self.scrollToIndex = i
        end
    end
    if self.scrollToIndex == newCount then
        self.scrollToIndex = nil
    end
    for i = #self.dataList, newCount + 1, -1 do
        table.remove(self.dataList, i)
    end
    if self.extraData then
        self.extraData:SetData(serverData.share_data, config, true)
    else
        self.extraData = Anniversary2023CellData.new(serverData.share_data, config, true)
    end
end

function Anniversary2023Data:HasUntakenReward()
    if self.extraData and self.extraData:CanTakeReward() then
        return true
    end
    if not self.dataList then
        return false
    end
    for _, data in ipairs(self.dataList) do
        if data:CanTakeReward() then
            return true
        end
    end
    return false
end

function Anniversary2023Data:GetSigninPeriodStr()
    if not self.signinStartDate or not self.signinEndDate then
        return ""
    else
        return string.format(ZhString.TimePeriodFormat3, self.signinStartDate.month,
            self.signinStartDate.day, self.signinStartDate.hour, self.signinStartDate.min,
            self.signinEndDate.month, self.signinEndDate.day, self.signinEndDate.hour,
            self.signinEndDate.min)
    end
end

function Anniversary2023Data:IsSigninEnd()
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    return not (not self.signinEndTime or not (self.signinEndTime <= serverTime))
end

function Anniversary2023Data:IsInLivePeriod()
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    return not (not self.liveStartTime
        or not self.liveEndTime
        or not (self.liveStartTime <= serverTime)
        or not (serverTime <= self.liveEndTime))
end

function Anniversary2023Data:HasLiveEnded()
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    return not (not self.liveEndTime or not (self.liveEndTime < serverTime))
end

function Anniversary2023Data:GetLiveCD()
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    if self.liveStartTime then
        return self.liveStartTime - serverTime
    else
        return
    end
end

function Anniversary2023Data:GetCellData(index)
    return self.dataList and self.dataList[index]
end

function Anniversary2023Data:GetLuckyNumStr(pattern, delimiter)
    local tempArray = {}
    if self.extraData and self.extraData:IsLuckyNumValid() then
        table.insert(tempArray, string.format(pattern, self.extraData.luckyNum))
    end
    if not self.dataList then
        return table.concat(tempArray, delimiter)
    end
    for _, data in ipairs(self.dataList) do
        if data and data:IsLuckyNumValid() then
            table.insert(tempArray, string.format(pattern, data.luckyNum))
        end
    end
    return table.concat(tempArray, delimiter)
end
