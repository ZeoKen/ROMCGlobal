-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/BTSystemManager.txt

BTSystemManager = class("BTSystemManager")

function BTSystemManager:ctor(obj, config)
    self.btSystems = nil
    self:Init(obj, config)
end

function BTSystemManager:Init(obj, config)
    self.targetObject = obj
    if not config.btRoots then
        return
    end
    self.btSystems = {}
    for _, v in pairs(config.btRoots) do
        if v then
            local btSys = BTSystem.new(obj, v)
            if btSys then
                table.insert(self.btSystems, btSys)
            end
        end
    end
end

function BTSystemManager:Dispose()
    if not self.btSystems then
        return
    end
    for _, v in pairs(self.btSystems) do
        if v then
            v:Dispose()
        end
    end
    self.btSystems = nil
end

function BTSystemManager:Update(time, deltaTime)
    if not self.btSystems then
        return
    end
    for _, v in pairs(self.btSystems) do
        v:Update(time, deltaTime)
    end
end
