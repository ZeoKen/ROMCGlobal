-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/ServiceErrorProxy.txt

local ServiceErrorProxy = class("ServiceErrorProxy", ServiceProxy)
ServiceErrorProxy.Instance = nil
ServiceErrorProxy.NAME = "ServiceErrorProxy"

function ServiceErrorProxy:ctor(proxyName)
    if ServiceErrorProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceErrorProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    ServiceErrorProxy.Instance = self
end

function ServiceErrorProxy:onRegister()
    self:Listen(1, 4,
        function(data)
            MsgManager.ShowMsgByID(data.id)
            self:Notify(ServiceEvent.Error)
        end)
end

return ServiceErrorProxy
