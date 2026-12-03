-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/auto/ServiceSysMsgAutoProxy.txt

ServiceSysMsgAutoProxy = class("ServiceSysMsgAutoProxy", ServiceProxy)
ServiceSysMsgAutoProxy.Instance = nil
ServiceSysMsgAutoProxy.NAME = "ServiceSysMsgAutoProxy"

function ServiceSysMsgAutoProxy:ctor(proxyName)
    if ServiceSysMsgAutoProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSysMsgAutoProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSysMsgAutoProxy.Instance = self
end

function ServiceSysMsgAutoProxy:Init()

end

function ServiceSysMsgAutoProxy:onRegister()

end

ServiceEvent = _G.ServiceEvent or {}
