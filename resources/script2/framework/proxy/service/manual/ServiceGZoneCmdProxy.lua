-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceGZoneCmdProxy.txt

autoImport("ServiceGZoneCmdAutoProxy")
ServiceGZoneCmdProxy = class("ServiceGZoneCmdProxy", ServiceGZoneCmdAutoProxy)
ServiceGZoneCmdProxy.Instance = nil
ServiceGZoneCmdProxy.NAME = "ServiceGZoneCmdProxy"

function ServiceGZoneCmdProxy:ctor(proxyName)
    if ServiceGZoneCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceGZoneCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceGZoneCmdProxy.Instance = self
end
