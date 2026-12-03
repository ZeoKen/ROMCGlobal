-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceRedisProxy.txt

autoImport("ServiceRedisAutoProxy")
ServiceRedisProxy = class("ServiceRedisProxy", ServiceRedisAutoProxy)
ServiceRedisProxy.Instance = nil
ServiceRedisProxy.NAME = "ServiceRedisProxy"

function ServiceRedisProxy:ctor(proxyName)
    if ServiceRedisProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceRedisProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceRedisProxy.Instance = self
end
