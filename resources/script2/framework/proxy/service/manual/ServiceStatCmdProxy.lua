-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceStatCmdProxy.txt

autoImport("ServiceStatCmdAutoProxy")
ServiceStatCmdProxy = class("ServiceStatCmdProxy", ServiceStatCmdAutoProxy)
ServiceStatCmdProxy.Instance = nil
ServiceStatCmdProxy.NAME = "ServiceStatCmdProxy"

function ServiceStatCmdProxy:ctor(proxyName)
    if ServiceStatCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceStatCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceStatCmdProxy.Instance = self
end
