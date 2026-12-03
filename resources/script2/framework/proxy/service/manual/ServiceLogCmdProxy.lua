-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceLogCmdProxy.txt

autoImport("ServiceLogCmdAutoProxy")
ServiceLogCmdProxy = class("ServiceLogCmdProxy", ServiceLogCmdAutoProxy)
ServiceLogCmdProxy.Instance = nil
ServiceLogCmdProxy.NAME = "ServiceLogCmdProxy"

function ServiceLogCmdProxy:ctor(proxyName)
    if ServiceLogCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceLogCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceLogCmdProxy.Instance = self
end
