-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/BTAction.txt

BTAction = class("BTAction", BTNode)
BTAction.TypeName = "EmptyAction"
BTDefine.RegisterAction(BTAction.TypeName, BTAction)

function BTAction:ctor(config)
    BTAction.super.ctor(self, config)
    self.preConditionOutput = nil
    self.enable = true
end

function BTAction:Dispose()
    BTAction.super.Dispose(self)
end

function BTAction:Exec(time, deltaTime, context)
    if not self.enabled then
        return 1
    end
    if self.service then
        self.service:Exec(time, deltaTime, context)
    end
    local ret = 0
    if self.preCondition then
        local result, preConditionOutput = self.preCondition:Exec(time, deltaTime, context)
        self.preConditionOutput = preConditionOutput
        ret = result
    end
    return ret
end
