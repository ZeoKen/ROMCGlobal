-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/BTAbort.txt

BTAbort = class("BTAbort", BTAbort)
BTAbort.TypeName = "Abort"
BTDefine.RegisterAction(BTAbort.TypeName, BTAbort)

function BTAbort:ctor(config)
    BTAbort.super.ctor(self, config)
end

function BTAbort:Dispose()
    BTAbort.super.Dispose(self)
end

function BTAbort:Exec(time, deltaTime, context)
    local ret = BTAbort.super.Exec(self, time, deltaTime, context)
    if ret == 0 then
        context.enabled = false
        return 0
    else
        return ret
    end
end
