-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/CD/TimerCDCtrlRefresher.txt

autoImport("FunctionCD")
TimerCDCtrlRefresher = class("TimerCDCtrlRefresher", FunctionCD)

function TimerCDCtrlRefresher:ctor(interval)
    TimerCDCtrlRefresher.super.ctor(self, interval)
    self:Reset()
    self:SetEnable(true)
end

function TimerCDCtrlRefresher:Add(cell)
    if not cell.data or not cell.gameObject then
        error("cd刷新ctrl类中的元素未找到id")
    else
        self.objs[cell] = cell
    end
end

function TimerCDCtrlRefresher:Remove(cell)
    if not cell or not cell.gameObject then
        self.objs[cell] = nil
        return
    end
    do
        local removed = self.objs[cell]
        if removed and removed.ClearCD then
            removed:ClearCD()
        end
        self.objs[cell] = nil
    end
end

function TimerCDCtrlRefresher:RemoveAll()
    for k, v in pairs(self.objs) do
        self:Remove(v)
    end
    TimerCDCtrlRefresher.super.RemoveAll(self)
end

function TimerCDCtrlRefresher:Update(deltaTime)
    local now, max, f = nil
    for k, v in pairs(self.objs) do
        now = v:GetCD()
        max = v:GetMaxCD()
        f = 0
        if max ~= 0 then
            f = now / max
        end
        if v:RefreshCD(f) or now == 0 then
            self.objs[k] = nil
        end
    end
end

ShotCutSkillCDRefresher = class("ShotCutSkillCDRefresher", TimerCDCtrlRefresher)

function ShotCutSkillCDRefresher:Update(deltaTime)
    local now, max, f, cdCount, paused = nil
    for k, v in pairs(self.objs) do
        if v.GetPaused then
            paused = v:GetPaused()
        end
        if v.GetCD then
            if not paused then
                now, max, cdCount = v:GetCD()
                if not max or max == 0 then
                    f = 0
                else
                    local num = now / max
                    f = num or 0
                end
                if (v:RefreshCD(f) or now == 0) and cdCount == 0 then
                    self.objs[k] = nil
                end
            end
        elseif not paused then
            now = v:GetCD()
            max = v:GetMaxCD()
            f = 0
            if max ~= 0 then
                f = now / max
            end
            if v:RefreshCD(f) or now == 0 then
                self.objs[k] = nil
            end
        end
    end
end

function ShotCutSkillCDRefresher:Remove(cell)
    if not cell or not cell.gameObject then
        self.objs[cell] = nil
        return
    end
    do
        local removed = self.objs[cell]
        if removed and removed.ClearCD then
            removed:ClearCD()
        end
        self.objs[cell] = nil
    end
end

SkillCountdownRefresher = class("SkillCountdownRefresher", TimerCDCtrlRefresher)

function SkillCountdownRefresher:Remove(cell)
    self.objs[cell] = nil
end

function SkillCountdownRefresher:Update(deltaTime)
    for k, v in pairs(self.objs) do
        if v:RefreshCountdown(deltaTime) then
            self.objs[k] = nil
        end
    end
end

ShotCutSkillCountdownRefresher = class("ShotCutSkillCountdownRefresher", SkillCountdownRefresher)
ShotCutSkillForgetRefresher = class("ShotCutSkillForgetRefresher", TimerCDCtrlRefresher)

function ShotCutSkillForgetRefresher:Remove(cell)
    self.objs[cell] = nil
end

function ShotCutSkillForgetRefresher:Update(deltaTime)
    for k, v in pairs(self.objs) do
        if v:RefreshForget(deltaTime) then
            self.objs[k] = nil
        end
    end
end
