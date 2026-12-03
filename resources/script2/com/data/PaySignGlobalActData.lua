-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PaySignGlobalActData.txt

autoImport("PaySignConfig")
PaySignGlobalActData = class("PaySignGlobalActData")

function PaySignGlobalActData:ctor(data)
    self.id = data.id
    self.configData = PaySignConfig.new(data.id)
    self.isNoviceMode = self.configData:IsNoviceMode()
    self.open = data.open
    self.starttime = data.starttime
    self.endtime = data.endtime
    self.type = data.type
    if nil == data.params or 1 ~= #data.params then
        redlog("付费签到开启时间未配置，globalActivityID : ", data.id)
        return
    end
    self.lotteryTime = data.params[1]
end

function PaySignGlobalActData:IsActTimeValid()
    if self.isNoviceMode then
        return self:CheckNoviceModeStart()
    end
    local curTime = ServerTime.CurServerTime() / 1000
    local open = self.open
    if not open then
        return open
    end
    return self.starttime < curTime and curTime < self.endtime
end

function PaySignGlobalActData:IsLotteryTimeValid()
    local curTime = ServerTime.CurServerTime() / 1000
    if self.isNoviceMode then
        local open = self.open
        if not open then
            return open
        end
        open = self:CheckNoviceModeStart()
        if not open then
            return open
        end
        return self.noviceBuyTime == 0
            and self.noviceStartTime < curTime
            and curTime < self.noviceBuyEndTime
    end
    local open = self.open
    if not open then
        return open
    end
    return self.starttime < curTime and curTime < self.lotteryTime
end

function PaySignGlobalActData:SetNoviceMode(st, bt)
    if not self.isNoviceMode then
        return
    end
    self.noviceStartTime = st
    self.noviceBuyEndTime = st + self.lotteryTime
    self.noviceBuyTime = bt or 0
end

function PaySignGlobalActData:CheckNoviceModeStart()
    local noviceStartTime = self.noviceStartTime
    if not noviceStartTime then
        return noviceStartTime
    end
    return 0 < self.noviceStartTime
end
