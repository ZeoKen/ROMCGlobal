-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSystemCmdProxy.txt

autoImport("ServiceSystemCmdAutoProxy")
ServiceSystemCmdProxy = class("ServiceSystemCmdProxy", ServiceSystemCmdAutoProxy)
ServiceSystemCmdProxy.Instance = nil
ServiceSystemCmdProxy.NAME = "ServiceSystemCmdProxy"

function ServiceSystemCmdProxy:ctor(proxyName)
    if ServiceSystemCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSystemCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSystemCmdProxy.Instance = self
end
