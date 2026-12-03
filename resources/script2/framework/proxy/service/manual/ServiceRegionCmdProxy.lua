-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceRegionCmdProxy.txt

autoImport("ServiceRegionCmdAutoProxy")
ServiceRegionCmdProxy = class("ServiceRegionCmdProxy", ServiceRegionCmdAutoProxy)
ServiceRegionCmdProxy.Instance = nil
ServiceRegionCmdProxy.NAME = "ServiceRegionCmdProxy"

function ServiceRegionCmdProxy:ctor(proxyName)
    if ServiceRegionCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceRegionCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceRegionCmdProxy.Instance = self
end
