-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/MyselfActions/BTUserActionNtf.txt

BTUserActionNtf = class("BTUserActionNtf", BTAction)
BTUserActionNtf.TypeName = "UserActionNtf"
BTDefine.RegisterAction(BTUserActionNtf.TypeName, BTUserActionNtf)

function BTUserActionNtf:ctor(config)
    BTUserActionNtf.super.ctor(self, config)
    self.actionId = config.actionId
    self.loop = config.loop
end

function BTUserActionNtf:Dispose()
    BTUserActionNtf.super.Dispose(self)
end

function BTUserActionNtf:Exec(time, deltaTime, context)
    local ret = BTUserActionNtf.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return ret
    end
    if not self.actionId then
        return 0
    end
    local myself = Game.Myself
    if myself then
        myself:Client_PlayHolyActionAndNotifyServer(self.actionId, self.loop)
        return 0
    else
        return 0
    end
end
