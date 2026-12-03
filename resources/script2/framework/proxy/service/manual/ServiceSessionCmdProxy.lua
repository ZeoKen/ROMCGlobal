-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSessionCmdProxy.txt

autoImport("ServiceSessionCmdAutoProxy")
ServiceSessionCmdProxy = class("ServiceSessionCmdProxy", ServiceSessionCmdAutoProxy)
ServiceSessionCmdProxy.Instance = nil
ServiceSessionCmdProxy.NAME = "ServiceSessionCmdProxy"

function ServiceSessionCmdProxy:ctor(proxyName)
    if ServiceSessionCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSessionCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSessionCmdProxy.Instance = self
end
