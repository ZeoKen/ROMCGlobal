-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/AAA/Bat.txt

Bat = class("Bat")

function Bat:ctor(interval, func, owner)
    self.timerInterval = interval
    self.timerFunc = func
    self.timerFuncOwner = owner
    self:Init()
end

function Bat:Init()

end

function Bat:StartRecording(delay)
    if self:IsRecording() then
        self:StopRecording()
    end
    if not delay then
        delay = self.timerInterval
    end
    self.timeTick = TimeTickManager.Me():CreateTick(delay, self.timerInterval,
        function()
            self.timerFunc(self.timerFuncOwner)
            return true
        end,
        self)
end

function Bat:StopRecording()
    if self:IsRecording() then
        TimeTickManager.Me():ClearTick(self)
        self.timeTick = nil
        return
    else
        return
    end
end

function Bat:IsRecording()
    return self.timeTick ~= nil
end

function Bat:SetTimerInterval(interval)
    if not interval then
        interval = 5000
    end
    self.timerInterval = interval
    if self:IsRecording() then
        self:StartRecording()
    end
end

function Bat:SetTimerFunc(func, owner)
    if not func or not owner then
        return
    end
    self.timerFunc = func
    self.timerFuncOwner = owner
end
