-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceGuildSCmdProxy.txt

autoImport("ServiceGuildSCmdAutoProxy")
ServiceGuildSCmdProxy = class("ServiceGuildSCmdProxy", ServiceGuildSCmdAutoProxy)
ServiceGuildSCmdProxy.Instance = nil
ServiceGuildSCmdProxy.NAME = "ServiceGuildSCmdProxy"

function ServiceGuildSCmdProxy:ctor(proxyName)
    if ServiceGuildSCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceGuildSCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceGuildSCmdProxy.Instance = self
end
