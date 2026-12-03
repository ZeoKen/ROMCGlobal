-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceComodoCmdProxy.txt

autoImport("ServiceComodoCmdAutoProxy")
ServiceComodoCmdProxy = class("ServiceComodoCmdProxy", ServiceComodoCmdAutoProxy)
ServiceComodoCmdProxy.Instance = nil
ServiceComodoCmdProxy.NAME = "ServiceComodoCmdProxy"

function ServiceComodoCmdProxy:ctor(proxyName)
    if ServiceComodoCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceComodoCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceComodoCmdProxy.Instance = self
end
