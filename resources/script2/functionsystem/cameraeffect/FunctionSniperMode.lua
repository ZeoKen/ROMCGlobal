-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/CameraEffect/FunctionSniperMode.txt

FunctionSniperMode = class("FunctionSniperMode")

function FunctionSniperMode.Me()
    if nil == FunctionSniperMode.me then
        FunctionSniperMode.me = FunctionSniperMode.new()
    end
    return FunctionSniperMode.me
end

function FunctionSniperMode:Launch(buffeffect)
    if not self.isWorking then
        Game.InputManager.disableMove = Game.InputManager.disableMove + 1
        Game.Myself:Client_NoMove(true)
        Game.Myself:Client_SetAutoBattleStanding(true)
        GameFacade.Instance:sendNotification(MyselfEvent.EnterSniperMode)
    end
    if self.ViewInstance then
        self.ViewInstance:RefreshBuffEffect(buffeffect)
    else
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.SniperView, viewdata = buffeffect })
    end
    self.isWorking = true
end

function FunctionSniperMode:Shutdown()
    if self.isWorking then
        self.isWorking = nil
        Game.InputManager.disableMove = Game.InputManager.disableMove - 1
        Game.Myself:Client_NoMove(false)
        Game.Myself:Client_SetAutoBattleStanding(false)
        GameFacade.Instance:sendNotification(MyselfEvent.ExitSniperMode)
    end
    if self.ViewInstance then
        self.ViewInstance:CloseSelf()
    end
end

function FunctionSniperMode:EnterScene()
    if self.isWorking and not self.ViewInstance then
        FunctionUtility.Me():DelayCall(function()
                if self.isWorking then
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.SniperView })
                    return
                else
                    return
                end
            end,
            1, self)
    end
end

function FunctionSniperMode:LeaveScene()
    if self.ViewInstance then
        self.ViewInstance:CloseSelf()
    end
end

function FunctionSniperMode:IsWorking()
    return self.isWorking == true
end

function FunctionSniperMode:SetSniperViewInstance(view)
    self.ViewInstance = view
end

function FunctionSniperMode:GetCenterPosition()
    if not self:IsWorking() or not self.ViewInstance then
        return
    else
        return self.ViewInstance.vecCurCameraPos
    end
end

function FunctionSniperMode:SetExtraInputPosition(position)
    local prevHaveExPos = self.exInputPosition ~= nil
    self.exInputPosition = position
    if not self.ViewInstance then
        return
    end
    do
        local curHaveExPos = position ~= nil
        if prevHaveExPos ~= curHaveExPos then
            self.ViewInstance:OnExInputStatusChange(curHaveExPos)
        end
    end
end

function FunctionSniperMode:GetExtraInputPosition()
    return self.exInputPosition
end

function FunctionSniperMode:SetCurMaxAttackRange(distance)
    self.curMaxAtkDistance = distance
end

function FunctionSniperMode:GetCurMaxAttackRange()
    return self.curMaxAtkDistance or 0
end
