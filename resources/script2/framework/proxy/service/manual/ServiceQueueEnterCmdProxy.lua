-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceQueueEnterCmdProxy.txt

autoImport("ServiceQueueEnterCmdAutoProxy")
ServiceQueueEnterCmdProxy = class("ServiceQueueEnterCmdProxy", ServiceQueueEnterCmdAutoProxy)
ServiceQueueEnterCmdProxy.Instance = nil
ServiceQueueEnterCmdProxy.NAME = "ServiceQueueEnterCmdProxy"

function ServiceQueueEnterCmdProxy:ctor(proxyName)
    if ServiceQueueEnterCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceQueueEnterCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceQueueEnterCmdProxy.Instance = self
end

function ServiceQueueEnterCmdProxy:RecvQueueEnterRetCmd(data)
    GvgProxy.Instance:RecvQueueEnterRetCmd(data)
    self:Notify(ServiceEvent.QueueEnterCmdQueueEnterRetCmd, data)
end

function ServiceQueueEnterCmdProxy:RecvQueueUpdateCountCmd(data)
    GvgProxy.Instance:RecvQueueUpdateCountCmd(data)
    self:Notify(ServiceEvent.QueueEnterCmdQueueUpdateCountCmd, data)
end
