-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceGTeamCmdProxy.txt

autoImport("ServiceGTeamCmdAutoProxy")
ServiceGTeamCmdProxy = class("ServiceGTeamCmdProxy", ServiceGTeamCmdAutoProxy)
ServiceGTeamCmdProxy.Instance = nil
ServiceGTeamCmdProxy.NAME = "ServiceGTeamCmdProxy"

function ServiceGTeamCmdProxy:ctor(proxyName)
    if ServiceGTeamCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceGTeamCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceGTeamCmdProxy.Instance = self
end
