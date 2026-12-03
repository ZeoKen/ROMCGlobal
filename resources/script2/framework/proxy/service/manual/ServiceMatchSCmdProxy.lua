-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceMatchSCmdProxy.txt

autoImport("ServiceMatchSCmdAutoProxy")
ServiceMatchSCmdProxy = class("ServiceMatchSCmdProxy", ServiceMatchSCmdAutoProxy)
ServiceMatchSCmdProxy.Instance = nil
ServiceMatchSCmdProxy.NAME = "ServiceMatchSCmdProxy"

function ServiceMatchSCmdProxy:ctor(proxyName)
    if ServiceMatchSCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceMatchSCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceMatchSCmdProxy.Instance = self
end
