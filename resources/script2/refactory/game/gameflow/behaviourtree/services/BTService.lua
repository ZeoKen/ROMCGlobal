-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Services/BTService.txt

BTService = class("BTService", BTNode)

function BTService:ctor(config)
    BTService.super.ctor(self, config)
    self.domain = config.domain
    local name
    if config then
        name = config.name or config.type or "BTService"
    else
        name = "BTService"
    end
    self.name = name
    self.dirty = false
end

function BTService:Dispose()

end
