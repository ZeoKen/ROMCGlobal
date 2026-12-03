-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneChatProxy.txt

autoImport("ServiceSceneChatAutoProxy")
ServiceSceneChatProxy = class("ServiceSceneChatProxy", ServiceSceneChatAutoProxy)
ServiceSceneChatProxy.Instance = nil
ServiceSceneChatProxy.NAME = "ServiceSceneChatProxy"

function ServiceSceneChatProxy:ctor(proxyName)
    if ServiceSceneChatProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneChatProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneChatProxy.Instance = self
end
