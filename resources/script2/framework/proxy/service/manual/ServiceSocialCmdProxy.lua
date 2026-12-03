-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSocialCmdProxy.txt

autoImport("ServiceSocialCmdAutoProxy")
ServiceSocialCmdProxy = class("ServiceSocialCmdProxy", ServiceSocialCmdAutoProxy)
ServiceSocialCmdProxy.Instance = nil
ServiceSocialCmdProxy.NAME = "ServiceSocialCmdProxy"

function ServiceSocialCmdProxy:ctor(proxyName)
    if ServiceSocialCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSocialCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSocialCmdProxy.Instance = self
end
