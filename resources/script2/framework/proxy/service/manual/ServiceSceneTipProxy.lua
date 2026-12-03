-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneTipProxy.txt

autoImport("ServiceSceneTipAutoProxy")
ServiceSceneTipProxy = class("ServiceSceneTipProxy", ServiceSceneTipAutoProxy)
ServiceSceneTipProxy.Instance = nil
ServiceSceneTipProxy.NAME = "ServiceSceneTipProxy"

function ServiceSceneTipProxy:ctor(proxyName)
    if ServiceSceneTipProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneTipProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneTipProxy.Instance = self
end

function ServiceSceneTipProxy:RecvGameTipCmd(data)
    RedTipProxy.Instance:RecvGameTipCmd(data)
    self:Notify(ServiceEvent.SceneTipGameTipCmd, data)
end

function ServiceSceneTipProxy:RecvBrowseRedTipCmd(data)

end

function ServiceSceneTipProxy:CallAddRedTip(red)
    if RedTipProxy.Instance:InRedTip(red) then
        return
    else
        return
    end
end

function ServiceSceneTipProxy:CallBrowseRedTipCmd(red, tipid)
    ServiceSceneTipProxy.super.CallBrowseRedTipCmd(self, red, tipid)
end
