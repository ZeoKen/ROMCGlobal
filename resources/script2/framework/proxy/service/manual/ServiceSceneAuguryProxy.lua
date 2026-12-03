-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneAuguryProxy.txt

autoImport("ServiceSceneAuguryAutoProxy")
ServiceSceneAuguryProxy = class("ServiceSceneAuguryProxy", ServiceSceneAuguryAutoProxy)
ServiceSceneAuguryProxy.Instance = nil
ServiceSceneAuguryProxy.NAME = "ServiceSceneAuguryProxy"

function ServiceSceneAuguryProxy:ctor(proxyName)
    if ServiceSceneAuguryProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneAuguryProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneAuguryProxy.Instance = self
end

function ServiceSceneAuguryProxy:RecvAuguryInviteReply(data)
    AuguryProxy.Instance:SetNpcId(data.npcguid)
    self:sendNotification(UIEvent.CloseUI, UIViewType.DialogLayer)
    if data.type == SceneAugury_pb.EReplyType_Refuse then
        MsgManager.ShowMsgByID(867)
    end
    self:Notify(ServiceEvent.SceneAuguryAuguryInviteReply, data)
end

function ServiceSceneAuguryProxy:RecvAuguryTitle(data)
    AuguryProxy.Instance:RecvAuguryTitle(data)
    if not data.titleid then
        self:Notify(ServiceEvent.SceneAuguryAuguryTitle, data)
        return
    end
    do
        local tb = AuguryProxy.Instance:GetTable()
        if not tb then
            self:Notify(ServiceEvent.SceneAuguryAuguryTitle, data)
            return
        end
        local staticData = tb[data.titleid]
        if not staticData or staticData.Type ~= 1 then
            self:Notify(ServiceEvent.SceneAuguryAuguryTitle, data)
            return
        end
        local npcId = AuguryProxy.Instance:GetNpcId()
        if not npcId then
            self:Notify(ServiceEvent.SceneAuguryAuguryTitle, data)
            return
        end
        local npc = NSceneNpcProxy.Instance:Find(npcId)
        local squareRange = GameConfig.Augury.Range * GameConfig.Augury.Range
        if not npc
            or not (VectorUtility.DistanceXZ_Square(Game.Myself:GetPosition(), npc:GetPosition())
                <= squareRange) then
            ServiceSceneAuguryProxy.Instance:CallAuguryQuit()
        else
            self:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.AuguryView, viewdata = { isNpcFuncView = true } })
        end
        self:Notify(ServiceEvent.SceneAuguryAuguryTitle, data)
    end
end

function ServiceSceneAuguryProxy:RecvAuguryChat(data)
    AuguryProxy.Instance:RecvAuguryChat(data)
    self:Notify(ServiceEvent.SceneAuguryAuguryChat, data)
end

function ServiceSceneAuguryProxy:RecvAuguryAstrologyInfo(data)
    self:sendNotification(UIEvent.JumpPanel,
        {
            view = PanelConfig.AstrolotyResultView,
            viewdata = { id = data.id, buffid = data.buffid }
        })
    self:Notify(ServiceEvent.SceneAuguryAuguryAstrologyInfo, data)
end
