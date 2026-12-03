-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceGMToolsProxy.txt

autoImport("ServiceGMToolsAutoProxy")
ServiceGMToolsProxy = class("ServiceGMToolsProxy", ServiceGMToolsAutoProxy)
ServiceGMToolsProxy.Instance = nil
ServiceGMToolsProxy.NAME = "ServiceGMToolsProxy"

function ServiceGMToolsProxy:ctor(proxyName)
    if ServiceGMToolsProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceGMToolsProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceGMToolsProxy.Instance = self
end
