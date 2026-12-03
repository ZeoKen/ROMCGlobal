-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceRecordCmdProxy.txt

autoImport("ServiceRecordCmdAutoProxy")
ServiceRecordCmdProxy = class("ServiceRecordCmdProxy", ServiceRecordCmdAutoProxy)
ServiceRecordCmdProxy.Instance = nil
ServiceRecordCmdProxy.NAME = "ServiceRecordCmdProxy"

function ServiceRecordCmdProxy:ctor(proxyName)
    if ServiceRecordCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceRecordCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceRecordCmdProxy.Instance = self
end
