-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceClientPrivateChatIOProxy.txt

autoImport("ServiceClientPrivateChatIOAutoProxy")
ServiceClientPrivateChatIOProxy = class("ServiceClientPrivateChatIOProxy",
    ServiceClientPrivateChatIOAutoProxy)
ServiceClientPrivateChatIOProxy.Instance = nil
ServiceClientPrivateChatIOProxy.NAME = "ServiceClientPrivateChatIOProxy"

function ServiceClientPrivateChatIOProxy:ctor(proxyName)
    if ServiceClientPrivateChatIOProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceClientPrivateChatIOProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceClientPrivateChatIOProxy.Instance = self
end
