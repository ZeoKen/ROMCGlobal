-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Activity/GameConfigActivityData.txt

GameConfigActivityData = class("GameConfigActivityData")

function GameConfigActivityData:ctor(activityData)
    self:SetData(activityData)
end

function GameConfigActivityData:SetData(activityData)
    if not activityData then
        return false
    end
    self.id = activityData.id
    self.activityType = activityData.type
    self.startTime = activityData.starttime
    self.startDate = self.startTime and os.date("*t", self.startTime)
    self.endTime = activityData.endtime
    self.endDate = self.endTime and os.date("*t", self.endTime)
    return true
end

function GameConfigActivityData:GetTimePeriodStr()
    if not self.startDate or not self.endDate then
        return ""
    else
        return string.format(ZhString.TimePeriodFormat3, self.startDate.month, self.startDate.day,
            self.startDate.hour, self.startDate.min, self.endDate.month, self.endDate.day,
            self.endDate.hour, self.endDate.min)
    end
end

function GameConfigActivityData:GetGlobalConfig()
    return self.globalConfig
end

function GameConfigActivityData:GetConfig()
    local id = self.id
    if not id then
        return id
    end
    return self.globalConfig and self.globalConfig[self.id]
end

function GameConfigActivityData:IsActive()
    if not self:GetConfig() then
        return false
    end
    if config.MenuID
        and config.MenuID ~= 0
        and not FunctionUnLockFunc.Me():CheckCanOpen(config.MenuID) then
        return false
    end
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    return not (not self.startTime
        or not self.endTime
        or serverTime < self.startTime
        or self.endTime < serverTime)
end
