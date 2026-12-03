-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/AutoBattle/AutoBattleManager.txt

autoImport("AutoQuickItems")
AutoBattleManager = class("AutoBattleManager")
AutoBattleManagerEvent = {
    StateChanged = "E_AutoBattleManager_StateChanged",
    RefreshStatus = "E_AutoBattleManager_RefreshStatus"
}

function AutoBattleManager:ctor(defaultController)
    self.on = false
    self.defaultController = defaultController
    self.controller = defaultController
end

function AutoBattleManager:SetController(newController)
    local oldController = self.controller
    if oldController == newController then
        return
    end
    if nil == newController then
        self.controller = self.defaultController
    else
        self.controller = newController
    end
    if nil ~= oldController then
        oldController:AutoBattleLost()
    end
    if self.on then
        self.controller:AutoBattleOn()
    else
        self.controller:AutoBattleOff()
    end
end

function AutoBattleManager:ClearController(controller, off)
    if self.controller ~= controller then
        return
    end
    if off then
        self:AutoBattleOff()
    end
    self:SetController(nil)
end

function AutoBattleManager:AutoBattleOn()
    if self.on then
        return
    end
    if SkillProxy.Instance:GetRandomSkillID() == nil then
        self.on = true
        local fakeDeadSkillID = SkillProxy.Instance:GetFakeDeadSkill(ShortCutProxy.Instance:GetCurrentAuto())
        Game.Myself:Client_SetAutoFakeDead(fakeDeadSkillID)
        self.controller:AutoBattleOn()
        local eventManager = EventManager.Me()
        eventManager:DispatchEvent(AutoBattleManagerEvent.StateChanged, self)
        self:NotifyState()
        return
    else
        return
    end
end

function AutoBattleManager:AutoBattleOff()
    if self.on then
        self.on = false
        Game.Myself:Client_SetAutoFakeDead(0)
        self.controller:AutoBattleOff()
        local eventManager = EventManager.Me()
        eventManager:DispatchEvent(AutoBattleManagerEvent.StateChanged, self)
        self:NotifyState()
        return
    else
        return
    end
end

function AutoBattleManager:NotifyState()
    if not self.notifyValidStamp or self.notifyValidStamp < ServerTime.CurServerTime() / 1000 then
        self.notifyValidStamp = ServerTime.CurServerTime() / 1000 + 0.5
        ServiceUserEventProxy.Instance:CallSwitchAutoBattleUserEvent(self.on)
    else
        TimeTickManager.Me():CreateOnceDelayTick(500,
            function()
                self.notifyValidStamp = ServerTime.CurServerTime() / 1000 + 0.5
                ServiceUserEventProxy.Instance:CallSwitchAutoBattleUserEvent(self.on)
            end,
            self, 1)
    end
end
