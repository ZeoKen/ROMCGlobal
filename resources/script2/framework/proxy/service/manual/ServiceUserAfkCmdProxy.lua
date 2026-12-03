-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceUserAfkCmdProxy.txt

autoImport("ServiceUserAfkCmdAutoProxy")
ServiceUserAfkCmdProxy = class("ServiceUserAfkCmdProxy", ServiceUserAfkCmdAutoProxy)
ServiceUserAfkCmdProxy.Instance = nil
ServiceUserAfkCmdProxy.NAME = "ServiceUserAfkCmdProxy"

function ServiceUserAfkCmdProxy:ctor(proxyName)
    if ServiceUserAfkCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceUserAfkCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceUserAfkCmdProxy.Instance = self
end

function ServiceUserAfkCmdProxy:RecvSyncStatInfoAfkCmd(data)
    AfkProxy.Instance:ShowAfkMsgInSystemChat(data)
    self.super:RecvSyncStatInfoAfkCmd(data)
end
