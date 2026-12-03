-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceBossSCmdProxy.txt

autoImport("ServiceBossSCmdAutoProxy")
ServiceBossSCmdProxy = class("ServiceBossSCmdProxy", ServiceBossSCmdAutoProxy)
ServiceBossSCmdProxy.Instance = nil
ServiceBossSCmdProxy.NAME = "ServiceBossSCmdProxy"

function ServiceBossSCmdProxy:ctor(proxyName)
    if ServiceBossSCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceBossSCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceBossSCmdProxy.Instance = self
end
