-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/TargetActions/BTTargetMoveTo.txt

BTTargetMoveTo = class("BTTargetMoveTo", BTTargetAction)
BTTargetMoveTo.TypeName = "TargetMoveTo"
BTDefine.RegisterAction(BTTargetMoveTo.TypeName, BTTargetMoveTo)
local curPos = LuaVector3
if curPos then
    curPos = LuaVector3.Zero()
end
local newPos = LuaVector3
if newPos then
    newPos = LuaVector3.Zero()
end

function BTTargetMoveTo:ctor(config)
    BTTargetMoveTo.super.ctor(self, config)
    self.targetPosition = config.targetPosition
        and LuaVector3.New(config.targetPosition[1], config.targetPosition[2],
            config.targetPosition[3])
    self.speed = config.speed or 0
end

function BTTargetMoveTo:Dispose()
    BTTargetMoveTo.super.Dispose(self)
end

function BTTargetMoveTo:Exec(time, deltaTime, context)
    local ret = BTTargetMoveTo.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return 0
    end
    if not self.targetPosition then
        return 0
    end
    local go = self.target.gameObject
    local positionGO, positionGO2, positionGO3 = LuaGameObject.GetPositionGO(go)
    curPos[3] = positionGO3
    curPos[2] = positionGO2
    curPos[1] = positionGO
    LuaUtils.SetRotation(go, curPos, self.targetPosition)
    if self.speed == 0 then
        LuaGameObject.SetPositionGO(go, self.targetPosition[1], self.targetPosition[2],
            self.targetPosition[3])
    else
        LuaVector3.Better_MoveTowards(curPos, self.targetPosition, newPos, deltaTime * self.speed)
        LuaGameObject.SetPositionGO(go, newPos[1], newPos[2], newPos[3])
    end
    return 0
end
