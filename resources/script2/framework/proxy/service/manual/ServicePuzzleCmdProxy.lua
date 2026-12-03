-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServicePuzzleCmdProxy.txt

autoImport("ServicePuzzleCmdAutoProxy")
ServicePuzzleCmdProxy = class("ServicePuzzleCmdProxy", ServicePuzzleCmdAutoProxy)
ServicePuzzleCmdProxy.Instance = nil
ServicePuzzleCmdProxy.NAME = "ServicePuzzleCmdProxy"

function ServicePuzzleCmdProxy:ctor(proxyName)
    if ServicePuzzleCmdProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServicePuzzleCmdProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServicePuzzleCmdProxy.Instance = self
end

function ServicePuzzleCmdProxy:RecvQueryActPuzzleCmd(data)
    ActivityPuzzleProxy.Instance:HandleRecvActivityPuzzleDataCmd(data)
    self:Notify(ServiceEvent.PuzzleCmdQueryActPuzzleCmd, data)
end

function ServicePuzzleCmdProxy:RecvActUpdatePuzzleCmd(data)
    ActivityPuzzleProxy.Instance:HandleRecvActivityIdUpdateCmd(data)
    self:Notify(ServiceEvent.PuzzleCmdActUpdatePuzzleCmd, data)
end

function ServicePuzzleCmdProxy:RecvPuzzleItemNtf(data)
    ActivityPuzzleProxy.Instance:HandleRecvUpdatePuzzleItemCmd(data)
    self:Notify(ServiceEvent.PuzzleCmdPuzzleItemNtf, data)
end

function ServicePuzzleCmdProxy:RecvActivePuzzleCmd(data)
    self:Notify(ServiceEvent.PuzzleCmdActivePuzzleCmd, data)
    EventManager.Me():DispatchEvent(ServiceEvent.PuzzleCmdActivePuzzleCmd, data)
end
