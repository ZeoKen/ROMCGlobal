-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceGateSuperProxy.txt

autoImport("ServiceGateSuperAutoProxy")
ServiceGateSuperProxy = class("ServiceGateSuperProxy", ServiceGateSuperAutoProxy)
ServiceGateSuperProxy.Instance = nil
ServiceGateSuperProxy.NAME = "ServiceGateSuperProxy"

function ServiceGateSuperProxy:ctor(proxyName)
    if ServiceGateSuperProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceGateSuperProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceGateSuperProxy.Instance = self
end
