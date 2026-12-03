-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/TargetActions/BTTargetMoveToPlayer.txt

BTTargetMoveToPlayer = class("BTTargetMoveToPlayer", BTTargetAction)
BTTargetMoveToPlayer.TypeName = "TargetMoveToPlayer"
BTDefine.RegisterAction(BTTargetMoveToPlayer.TypeName, BTTargetMoveToPlayer)
local curPos = LuaVector3
if curPos then
    curPos = LuaVector3.Zero()
end
local newPos = LuaVector3
if newPos then
    newPos = LuaVector3.Zero()
end

function BTTargetMoveToPlayer:ctor(config)
    BTTargetMoveToPlayer.super.ctor(self, config)
    self.speed = config.speed or 0
    self.offset = config.offset
        and LuaVector3.New(config.offset[1], config.offset[2], config.offset[3])
        or LuaVector3.Zero()
end

function BTTargetMoveToPlayer:Dispose()
    BTTargetMoveToPlayer.super.Dispose(self)
end

function BTTargetMoveToPlayer:Exec(time, deltaTime, context)
    local ret = BTTargetMoveToPlayer.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return 0
    end
    local myself = Game.Myself
    if not myself then
        return 0
    end
    local myPosition = myself:GetPosition()
    LuaVector3.Better_Add(myPosition, self.offset, newPos)
    local go = self.target.gameObject
    if self.speed == 0 then
        LuaGameObject.SetPositionGO(go, newPos[1], newPos[2], newPos[3])
    else
        local positionGO, positionGO2, positionGO3 = LuaGameObject.GetPositionGO(go)
        curPos[3] = positionGO3
        curPos[2] = positionGO2
        curPos[1] = positionGO
        LuaVector3.Better_MoveTowards(curPos, myPosition, newPos, deltaTime * self.speed)
        LuaGameObject.SetPositionGO(go, newPos[1], newPos[2], newPos[3])
        LuaUtils.SetRotation(go, newPos, myPosition)
    end
    return 0
end
