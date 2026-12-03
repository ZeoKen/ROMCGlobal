-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceWeddingSCmdProxy.txt

autoImport("ServiceWeddingSCmdAutoProxy")
ServiceWeddingSCmdProxy = class("ServiceWeddingSCmdProxy", ServiceWeddingSCmdAutoProxy)
ServiceWeddingSCmdProxy.Instance = nil
ServiceWeddingSCmdProxy.NAME = "ServiceWeddingSCmdProxy"

function ServiceWeddingSCmdProxy:ctor(proxyName)
    if ServiceWeddingSCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceWeddingSCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceWeddingSCmdProxy.Instance = self
end
