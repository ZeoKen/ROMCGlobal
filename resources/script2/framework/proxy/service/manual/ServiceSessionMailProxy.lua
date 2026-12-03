-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSessionMailProxy.txt

autoImport("ServiceSessionMailAutoProxy")
ServiceSessionMailProxy = class("ServiceSessionMailProxy", ServiceSessionMailAutoProxy)
ServiceSessionMailProxy.Instance = nil
ServiceSessionMailProxy.NAME = "ServiceSessionMailProxy"

function ServiceSessionMailProxy:ctor(proxyName)
    if ServiceSessionMailProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSessionMailProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSessionMailProxy.Instance = self
end

function ServiceSessionMailProxy:RecvQueryAllMail(data)
    PostProxy.Instance:AddUpdatePostDatas(data.datas)
    self:Notify(ServiceEvent.SessionMailQueryAllMail, data)
end

function ServiceSessionMailProxy:RecvMailUpdate(data)
    PostProxy.Instance:HandlePostUpdate(data.updates, data.dels)
end
