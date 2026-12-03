-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSysMsgProxy.txt

autoImport("ServiceSysMsgAutoProxy")
ServiceSysMsgProxy = class("ServiceSysMsgProxy", ServiceSysMsgAutoProxy)
ServiceSysMsgProxy.Instance = nil
ServiceSysMsgProxy.NAME = "ServiceSysMsgProxy"

function ServiceSysMsgProxy:ctor(proxyName)
    if ServiceSysMsgProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSysMsgProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSysMsgProxy.Instance = self
end
