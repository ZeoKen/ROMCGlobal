-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceAchieveCmdProxy.txt

autoImport("ServiceAchieveCmdAutoProxy")
ServiceAchieveCmdProxy = class("ServiceAchieveCmdProxy", ServiceAchieveCmdAutoProxy)
ServiceAchieveCmdProxy.Instance = nil
ServiceAchieveCmdProxy.NAME = "ServiceAchieveCmdProxy"

function ServiceAchieveCmdProxy:ctor(proxyName)
    if ServiceAchieveCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceAchieveCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceAchieveCmdProxy.Instance = self
end

function ServiceAchieveCmdProxy:RecvQueryUserResumeAchCmd(data)
    AdventureAchieveProxy.Instance:QueryUserResumeAchCmd(data)
    self:Notify(ServiceEvent.AchieveCmdQueryUserResumeAchCmd, data)
end

function ServiceAchieveCmdProxy:RecvQueryAchieveDataAchCmd(data)
    AdventureAchieveProxy.Instance:QueryAchieveDataAchCmd(data)
    self:Notify(ServiceEvent.AchieveCmdQueryAchieveDataAchCmd, data)
end

function ServiceAchieveCmdProxy:RecvNewAchieveNtfAchCmd(data)
    AdventureAchieveProxy.Instance:QueryAchieveDataAchCmd(data)
    FloatAwardView.gmAddAchievementDatasToShow(data)
    self:Notify(ServiceEvent.AchieveCmdNewAchieveNtfAchCmd, data)
end

function ServiceAchieveCmdProxy:RecvNewNpcAchieveNtfAchCmd(data)
    AchieveRewardProxy.Instance:RecvNewNpcAchieveNtfAchCmd(data)
    self:Notify(ServiceEvent.AchieveCmdNewNpcAchieveNtfAchCmd, data)
end

function ServiceAchieveCmdProxy:RecvUpdateNpcAchieveAchCmd(data)
    AchieveRewardProxy.Instance:RecvUpdateNpcAchieveAchCmd(data)
    self:Notify(ServiceEvent.AchieveCmdUpdateNpcAchieveAchCmd, data)
end
