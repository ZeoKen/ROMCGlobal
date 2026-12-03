-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceCarrierCmdProxy.txt

autoImport("ServiceCarrierCmdAutoProxy")
ServiceCarrierCmdProxy = class("ServiceCarrierCmdProxy", ServiceCarrierCmdAutoProxy)
ServiceCarrierCmdProxy.Instance = nil
ServiceCarrierCmdProxy.NAME = "ServiceCarrierCmdProxy"

function ServiceCarrierCmdProxy:ctor(proxyName)
    if ServiceCarrierCmdProxy.Instance ~= nil then
        NetProtocol.NeedCacheReceive(16, 2)
        NetProtocol.NeedCacheReceive(16, 13)
        return
    end
    self.proxyName = proxyName or ServiceCarrierCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceCarrierCmdProxy.Instance = self
    NetProtocol.NeedCacheReceive(16, 2)
    NetProtocol.NeedCacheReceive(16, 13)
end

function ServiceCarrierCmdProxy:RecvCarrierInfoUserCmd(data)
    helplog("ServiceCarrierCmdProxy:RecvCarrierInfoUserCmd")
    SceneCarrierProxy.Instance:InfoAdd(data)
end

function ServiceCarrierCmdProxy:RecvCreateCarrierUserCmd(data)
    SceneCarrierProxy.Instance:CreateMyCarrier(data)
end

function ServiceCarrierCmdProxy:RecvJoinCarrierUserCmd(data)
    if SceneCarrierProxy.Instance:GetMyCarrier() == nil then
        local data2 = {
            type = InviteType.Carrier,
            playerid = data.masterid,
            msgId = 405,
            msgParama = { data.mastername, Table_Bus[data.carrierid].NameZh },
            yesevt = function(id)
                ServiceCarrierCmdProxy.Instance:CallJoinCarrierUserCmd(id, nil, nil, true)
            end,
            noevt = function(id)
                ServiceCarrierCmdProxy.Instance:CallJoinCarrierUserCmd(id, nil, nil, false)
            end
        }
        self:Notify(InviteConfirmEvent.AddInvite, data2)
    else
        self:CallJoinCarrierUserCmd(data.masterid, nil, nil, false)
    end
end

function ServiceCarrierCmdProxy:RecvFerrisWheelInviteCarrierCmd(data)
    local myself = Game.Myself
    local handed, imhander = myself:IsHandInHand()
    if not handed or data.targetid ~= myself:GetHandInHandPartnerID() then
        local inviteData = {
            type = InviteType.FerrisWheel,
            playerid = data.targetid,
            time = Table_DateLand[data.id].invite_overtime,
            msgId = 871,
            msgParama = { data.targetname },
            yesevt = function(id)
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.SkyWheelAcceptView, viewdata = data })
            end,
            noevt = function(id)
                ServiceCarrierCmdProxy.Instance:CallFerrisWheelProcessInviteCarrierCmd(id,
                    CarrierCmd_pb.EFERRISACTION_DISAGREE, data.id)
                GameFacade.Instance:sendNotification(SkyWheel.CloseAccept)
            end,
            endevt = function()
                ServiceCarrierCmdProxy.Instance:CallFerrisWheelProcessInviteCarrierCmd(data.targetid,
                    CarrierCmd_pb.EFERRISACTION_DISAGREE, data.id)
            end
        }
        self:Notify(InviteConfirmEvent.AddInvite, inviteData)
        return
    end
    ServiceCarrierCmdProxy.Instance:CallFerrisWheelProcessInviteCarrierCmd(data.targetid,
        CarrierCmd_pb.EFERRISACTION_AGREE, data.id)
end

function ServiceCarrierCmdProxy:RecvRetJoinCarrierUserCmd(data)
    SceneCarrierProxy.Instance:MemberAgree(data)
    self:Notify(ServiceEvent.CarrierCmdRetJoinCarrierUserCmd, data)
end

function ServiceCarrierCmdProxy:RecvLeaveCarrierUserCmd(data)
    SceneCarrierProxy.Instance:LeaveCarrier(data)
end

function ServiceCarrierCmdProxy:RecvReachCarrierUserCmd(data)
    SceneCarrierProxy.Instance:ReachCarrier(data)
end

function ServiceCarrierCmdProxy:RecvCarrierMoveUserCmd(data)
    SceneCarrierProxy.Instance:SyncCarrierMove(data)
end

function ServiceCarrierCmdProxy:RecvCarrierStartUserCmd(data)
    SceneCarrierProxy.Instance:CarrierStart(data)
end

function ServiceCarrierCmdProxy:RecvCarrierWaitListUserCmd(data)
    SceneCarrierProxy.Instance:CarrierWaitMembers(data.masterid, data.members)
    self:Notify(ServiceEvent.CarrierCmdCarrierWaitListUserCmd, data)
end

function ServiceCarrierCmdProxy:CallLeaveCarrierUserCmd(pos)
    if NetConfig.PBC then
        local msgId = ProtoReqInfoList.LeaveCarrierUserCmd.id
        local msgParam = {}
        if pos then
            pos = pos * 1000
            msgParam.pos = {}
            msgParam.pos.x = pos.x
            msgParam.pos.y = pos.y
            msgParam.pos.z = pos.z
        end
        self:SendProto2(msgId, msgParam)
    else
        local msg = CarrierCmd_pb.LeaveCarrierUserCmd()
        if pos then
            pos = pos * 1000
            msg.pos.x = pos.x
            msg.pos.y = pos.y
            msg.pos.z = pos.z
        end
        self:SendProto(msg)
    end
end

function ServiceCarrierCmdProxy:CallCarrierMoveUserCmd(pos, progress)
    if NetConfig.PBC then
        local msgId = ProtoReqInfoList.CarrierMoveUserCmd.id
        local msgParam = {}
        if pos then
            pos = pos * 1000
            msgParam.pos = {}
            msgParam.pos.x = pos.x
            msgParam.pos.y = pos.y
            msgParam.pos.z = pos.z
        end
        if progress ~= nil then
            msgParam.progress = progress
        end
        self:SendProto2(msgId, msgParam)
    else
        local msg = CarrierCmd_pb.CarrierMoveUserCmd()
        if pos then
            pos = pos * 1000
            msg.pos.x = pos.x
            msg.pos.y = pos.y
            msg.pos.z = pos.z
        end
        if progress ~= nil then
            msg.progress = progress
        end
        self:SendProto(msg)
    end
end

function ServiceCarrierCmdProxy:CallReachCarrierUserCmd(pos, masterid)
    if NetConfig.PBC then
        local msgId = ProtoReqInfoList.ReachCarrierUserCmd.id
        local msgParam = {}
        if pos then
            pos = pos * 1000
            msgParam.pos = {}
            msgParam.pos.x = pos.x
            msgParam.pos.y = pos.y
            msgParam.pos.z = pos.z
        end
        if masterid ~= nil then
            msgParam.masterid = masterid
        end
        self:SendProto2(msgId, msgParam)
    else
        local msg = CarrierCmd_pb.ReachCarrierUserCmd()
        if pos then
            pos = pos * 1000
            msg.pos.x = pos.x
            msg.pos.y = pos.y
            msg.pos.z = pos.z
        end
        if masterid ~= nil then
            msg.masterid = masterid
        end
        self:SendProto(msg)
    end
end

function ServiceCarrierCmdProxy:RecvChangeCarrierUserCmd(data)
    SceneCarrierProxy.Instance:ChangeCarrier(data.masterid, data.carrierid)
end
