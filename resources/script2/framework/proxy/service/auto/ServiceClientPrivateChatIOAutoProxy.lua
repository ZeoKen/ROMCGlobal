-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/auto/ServiceClientPrivateChatIOAutoProxy.txt

ServiceClientPrivateChatIOAutoProxy = class("ServiceClientPrivateChatIOAutoProxy", ServiceProxy)
ServiceClientPrivateChatIOAutoProxy.Instance = nil
ServiceClientPrivateChatIOAutoProxy.NAME = "ServiceClientPrivateChatIOAutoProxy"

function ServiceClientPrivateChatIOAutoProxy:ctor(proxyName)
    if ServiceClientPrivateChatIOAutoProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceClientPrivateChatIOAutoProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceClientPrivateChatIOAutoProxy.Instance = self
end

function ServiceClientPrivateChatIOAutoProxy:Init()

end

function ServiceClientPrivateChatIOAutoProxy:onRegister()

end

ServiceEvent = _G.ServiceEvent or {}
