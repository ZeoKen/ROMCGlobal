-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/SkyWheelAcceptView.txt

SkyWheelAcceptView = class("SkyWheelAcceptView", ContainerView)
SkyWheelAcceptView.ViewType = UIViewType.TeamLayer

function SkyWheelAcceptView:OnExit()
    TimeTickManager.Me():ClearTick(self)
    SkyWheelAcceptView.super.OnExit(self)
end

function SkyWheelAcceptView:Init()
    self:FindObj()
    self:AddButtonEvt()
    self:AddViewEvt()
    self:InitShow()
end

function SkyWheelAcceptView:FindObj()
    self.content = self:FindGO("Content"):GetComponent(UILabel)
    self.acceptButton = self:FindGO("AcceptButton")
    self.countdown = self:FindGO("Countdown"):GetComponent(UILabel)
end

function SkyWheelAcceptView:AddButtonEvt()
    self:AddClickEvent(self.acceptButton,
        function()
            if not self.data then
                return
            end
            if self.totalCountdown == 0 then
                MsgManager.ShowMsgByIDTable(881)
            else
                ServiceCarrierCmdProxy.Instance:CallFerrisWheelProcessInviteCarrierCmd(self.data.targetid,
                    CarrierCmd_pb.EFERRISACTION_AGREE, self.data.id)
                self:CloseSelf()
            end
        end)
    local close = self:FindGO("CloseButton")
    self:AddClickEvent(close,
        function()
            ServiceCarrierCmdProxy.Instance:CallFerrisWheelProcessInviteCarrierCmd(self.data.targetid,
                CarrierCmd_pb.EFERRISACTION_DISAGREE, self.data.id)
            self:CloseSelf()
        end)
end

function SkyWheelAcceptView:AddViewEvt()
    self:AddListenEvt(SkyWheel.CloseAccept, self.CloseSelf)
end

function SkyWheelAcceptView:InitShow()
    if not self.viewdata.viewdata then
        return
    end
    self.data = self.viewdata.viewdata
    if not self.data.targetname then
        return
    end
    do
        local dateLand = Table_DateLand[self.data.id]
        local content = self.content
        local format = string.format
        local SkyWheel_Accept = ZhString.SkyWheel_Accept
        local targetname = self.data.targetname
        content.text = format(SkyWheel_Accept, targetname, dateLand.Name or "")
        self.totalCountdown = dateLand.countdown
        if self.timeTick == nil then
            self.timeTick = TimeTickManager.Me():CreateTick(0, 1000, self.UpdateCountDown, self)
        end
    end
end

function SkyWheelAcceptView:UpdateCountDown()
    local count = self.totalCountdown - 1
    if 0 <= count then
        self.totalCountdown = count
    else
        TimeTickManager.Me():ClearTick(self)
    end
    self.countdown.text = string.format(ZhString.SkyWheel_Countdown, tostring(self.totalCountdown))
end
