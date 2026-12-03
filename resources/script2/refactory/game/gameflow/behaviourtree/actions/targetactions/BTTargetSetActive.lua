-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/TargetActions/BTTargetSetActive.txt

BTTargetSetActive = class("BTTargetSetActive", BTTargetAction)
BTTargetSetActive.TypeName = "TargetSetActive"
BTDefine.RegisterAction(BTTargetSetActive.TypeName, BTTargetSetActive)

function BTTargetSetActive:ctor(config)
    BTTargetSetActive.super.ctor(self, config)
    self.active = config.active and true or false
end

function BTTargetSetActive:Dispose()
    BTTargetSetActive.super.Dispose(self)
end

function BTTargetSetActive:Exec(time, deltaTime, context)
    local ret = BTTargetSetActive.super.Exec(self, time, deltaTime, context)
    if ret == 0 then
        self.target.gameObject:SetActive(self.active)
        return 0
    else
        return 0
    end
end
