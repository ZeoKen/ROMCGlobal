-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceTeamCmdProxy.txt

autoImport("ServiceTeamCmdAutoProxy")
ServiceTeamCmdProxy = class("ServiceTeamCmdProxy", ServiceTeamCmdAutoProxy)
ServiceTeamCmdProxy.Instance = nil
ServiceTeamCmdProxy.NAME = "ServiceTeamCmdProxy"

function ServiceTeamCmdProxy:ctor(proxyName)
    if ServiceTeamCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceTeamCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceTeamCmdProxy.Instance = self
end
