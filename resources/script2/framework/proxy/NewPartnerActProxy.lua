-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/NewPartnerActProxy.txt

NewPartnerActProxy = class("NewPartnerActProxy", pm.Proxy)
NewPartnerActProxy.Instance = nil
NewPartnerActProxy.NAME = "NewPartnerActProxy"

function NewPartnerActProxy:ctor(proxyName, data)
    self.proxyName = proxyName or NewPartnerActProxy.NAME
    if NewPartnerActProxy.Instance == nil then
        NewPartnerActProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.newPartnerData = {}
end

function NewPartnerActProxy:NewPartnerData(serverData)
    if serverData then
        self.hasData = true
        self.actId = serverData.id
        self.starttime = serverData.starttime
        self.endTime = serverData.endtime
        return
    end
    redlog("has no server data")
end

function NewPartnerActProxy:GetConfigMap()
    if not GameConfig.NewPartnerAct or not self.hasData then
        return nil
    else
        return GameConfig.NewPartnerAct[self.actId]
    end
end

function NewPartnerActProxy:CallNewPartnerCmd()
    ServiceActivityCmdProxy.Instance:CallNewPartnerCmd()
end

function NewPartnerActProxy:IsRecellTimeEnd()
    local curServerTime = ServerTime.CurServerTime() / 1000
    return self.endTime < curServerTime
end

function NewPartnerActProxy:GetAcSatrtTime()
    return os.date("*t", self.starttime)
end

function NewPartnerActProxy:GetAcEndTime()
    return os.date("*t", self.endTime)
end

function NewPartnerActProxy:GetRecellEndTime()
    return os.date("*t", self.RecellEndtime)
end

function NewPartnerActProxy:GetLoginawarddid()
    if self.newPartnerData then
        return self.newPartnerData.awardid
    else
        return nil
    end
end

function NewPartnerActProxy:RecvUserInviteAwardCmd(data)
    if not data.awardid then
        return
    end
    for i = 1, #data.awardid do
        self.newPartnerData.awardid[i] = {}
        self.newPartnerData.awardid[i] = data.awardid[i]
    end
end

function NewPartnerActProxy:RecvNewPartnerCmd(data)
    if not data.awardid then
        return
    end
    self.newPartnerData.awardid = {}
    for i = 1, #data.awardid do
        self.newPartnerData.awardid[i] = {}
        self.newPartnerData.awardid[i] = data.awardid[i]
    end
end
