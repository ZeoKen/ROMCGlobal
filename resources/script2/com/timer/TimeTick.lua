-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Timer/TimeTick.txt

TimeTick = class("TimeTick")

function TimeTick:ctor(delay, interval, updateFunc, owner, id, rawSecond, loopCount, from, to,
    timeTotal)
    self.isTicking = false
    self:ResetData(delay, interval, updateFunc, owner, id, rawSecond, loopCount, from, to, timeTotal)
end

function TimeTick:ResetData(delay, interval, updateFunc, owner, id, rawSecond, loopCount, fromValue,
    toValue, timeTotal)
    self.updateFun = updateFunc
    self.owner = owner
    self.id = id
    self.delay = delay
    self.interval = interval
    self.duration = interval
    self.rawSecond = rawSecond
    self.loopCount = loopCount or -1
    self.fromValue = fromValue or nil
    self.toValue = toValue or nil
    self.timeTotal = timeTotal or 0
    self.diffValue = fromValue and toValue and toValue - fromValue or 0
    self.curValue = nil
    self.firstIn = true
    self.timeCounter = 0
    self.timePassed = 0
    self.isCallUpdateFunc = true
    self.isComplete = false
    self.completeFunc = nil
    self.needDestroy = false
    self.errorMsg = nil
end

function TimeTick:Restart()
    self:StopTick()
    self:StartTick()
end

function TimeTick:StartTick()
    if self.isTicking then
        return
    end
    self.isTicking = true
    self.timeCounter = 0
end

function TimeTick:StopTick()
    self.isTicking = false
end

function TimeTick:ContinueTick()
    if self.needDestroy then
        return
    end
    self.isTicking = true
end

function TimeTick:ClearTick()
    self:StopTick()
    self.needDestroy = true
end

function TimeTick:Destroy()
    self:ClearTick()
end

function TimeTick:_CallUpdateFunc(intervalTime, curValue)
    if self.updateFun == nil then
        return
    end
    self.updateFun(self.owner, self.rawSecond and intervalTime / 1000 or intervalTime,
        curValue ~= nil and curValue or self.curValue)
end

local function safeCallUpdateFunc(self)
    self:_CallUpdateFunc(self.timeCounter, self.curValue)
end

function TimeTick:Update(time, deltaTime)
    if not self.isTicking then
        return
    end
    self.timeCounter = self.timeCounter + deltaTime * 1000
    local timeCounter = self.timeCounter
    if not ((self.firstIn and self.delay or self.interval) <= timeCounter) then
        return
    end
    self.firstIn = false
    if self.diffValue == 0 or self.timeTotal == 0 then
        self.isCallUpdateFunc = self.fromValue == nil or self.toValue == nil or false
    else
        self.isCallUpdateFunc = true
        self.timePassed = self.timePassed + self.timeCounter
        self.curValue = self.fromValue + self.diffValue * self.timePassed / self.timeTotal
        if self.timePassed >= self.timeTotal then
            self.curValue = 0 < self.diffValue and math.min(self.curValue, self.toValue)
                or math.max(self.curValue, self.toValue)
            self.isComplete = true
        end
    end
    if self.isCallUpdateFunc then
        local success, errorMsg = xpcall(safeCallUpdateFunc, debug.traceback, self)
        if not success then
            if ApplicationInfo.IsRunOnEditor() then
                LogUtility.Error(errorMsg)
            elseif self.errorMsg ~= errorMsg then
                self.errorMsg = errorMsg
                Debug.LogError(errorMsg)
            end
        end
    end
    self.timeCounter = 0
    if 0 < self.loopCount then
        self.loopCount = self.loopCount - 1
    end
    if self.loopCount ~= 0 and not self.isComplete then
        return
    end
    self:Destroy()
    if not self.completeFunc then
        return
    end
    do
        local success, errorMsg = xpcall(self.completeFunc, debug.traceback, self.owner, self.id)
        if success then
            return
        end
        if ApplicationInfo.IsRunOnEditor() then
            LogUtility.Error(errorMsg)
        elseif self.errorMsg ~= errorMsg then
            self.errorMsg = errorMsg
            Debug.LogError(errorMsg)
        end
    end
end

function TimeTick:SetCompleteFunc(completeFunc)
    self.completeFunc = completeFunc
end
