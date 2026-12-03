-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneTradeProxy.txt

autoImport("ServiceSceneTradeAutoProxy")
ServiceSceneTradeProxy = class("ServiceSceneTradeProxy", ServiceSceneTradeAutoProxy)
ServiceSceneTradeProxy.Instance = nil
ServiceSceneTradeProxy.NAME = "ServiceSceneTradeProxy"

function ServiceSceneTradeProxy:ctor(proxyName)
    if ServiceSceneTradeProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneTradeProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneTradeProxy.Instance = self
end
