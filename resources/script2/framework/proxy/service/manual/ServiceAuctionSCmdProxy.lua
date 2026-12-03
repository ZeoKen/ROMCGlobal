-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceAuctionSCmdProxy.txt

autoImport("ServiceAuctionSCmdAutoProxy")
ServiceAuctionSCmdProxy = class("ServiceAuctionSCmdProxy", ServiceAuctionSCmdAutoProxy)
ServiceAuctionSCmdProxy.Instance = nil
ServiceAuctionSCmdProxy.NAME = "ServiceAuctionSCmdProxy"

function ServiceAuctionSCmdProxy:ctor(proxyName)
    if ServiceAuctionSCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceAuctionSCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceAuctionSCmdProxy.Instance = self
end
