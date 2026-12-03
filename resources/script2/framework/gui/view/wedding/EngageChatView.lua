-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Wedding/EngageChatView.txt

EngageChatView = class("EngageChatView", SubView)
local channel = 2
local _ChatRoomProxy = ChatRoomProxy.Instance

function EngageChatView:OnEnter()
    EngageChatView.super.OnEnter(self)
    self.barrage = _ChatRoomProxy:GetBarrageState(channel)
    _ChatRoomProxy:SetBarrageState(channel, BarrageStateEnum.On)
end

function EngageChatView:OnExit()
    _ChatRoomProxy:SetBarrageState(channel, self.barrage)
    EngageChatView.super.OnExit(self)
end

function EngageChatView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

function EngageChatView:FindObjs()
    self.gameObject = self:FindGO("ChatRoot")
    self.contentInput = self:FindGO("ContentInput"):GetComponent(UIInput)
    UIUtil.LimitInputCharacter(self.contentInput, 39)
end

function EngageChatView:AddEvts()
    local sendButton = self:FindGO("SendButton")
    self:AddClickEvent(sendButton,
        function()
            self:ClickSendBtn()
        end)
end

function EngageChatView:AddViewEvts()
    self:AddListenEvt(ServiceEvent.SessionTeamEnterTeam, self.UpdateShow)
    self:AddListenEvt(ServiceEvent.SessionTeamExitTeam, self.UpdateShow)
end

function EngageChatView:InitShow()
    self:UpdateShow()
end

function EngageChatView:UpdateShow()
    self.gameObject:SetActive(TeamProxy.Instance:IHaveTeam())
end

function EngageChatView:ClickSendBtn()
    local content = self.contentInput.value
    if not content or not (0 < #content) then
        MsgManager.FloatMsgTableParam(nil, ZhString.Chat_send)
    elseif self.lastTime == nil or 2 < UnityRealtimeSinceStartup - self.lastTime then
        ServiceChatCmdProxy.Instance:CallChatCmd(channel, content)
        self.lastTime = UnityRealtimeSinceStartup
        self.contentInput.value = ""
    else
        MsgManager.FloatMsgTableParam(nil, ZhString.Chat_inputTooFrequently)
    end
end
