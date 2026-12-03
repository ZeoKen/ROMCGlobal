-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Decorators/BTIsLookingAt.txt

BTIsLookingAt = class("BTIsLookingAt", BTTargetCondition)
BTIsLookingAt.TypeName = "IsLookingAt"
BTDefine.RegisterDecorator(BTIsLookingAt.TypeName, BTIsLookingAt)
local tempPosition = LuaVector3
if tempPosition then
    tempPosition = LuaVector3.Zero()
end
local tempForward = LuaVector3
if tempForward then
    tempForward = LuaVector3.Zero()
end

function BTIsLookingAt:ctor(config)
    BTIsLookingAt.super.ctor(self, config)
    self.targetPosition = config.targetPosition
        and LuaVector3.New(config.targetPosition[1], config.targetPosition[2],
            config.targetPosition[3])
    self.tolerance = config.tolerance or 0.99
end

function BTIsLookingAt:Dispose()
    BTIsLookingAt.super.Dispose(self)
end

function BTIsLookingAt:Exec(time, deltaTime, context)
    local ret = BTIsLookingAt.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return 1, self.failRet
    end
    if not self.targetPosition then
        return 1, self.failRet
    end
    local positionGO, positionGO2, positionGO3 = LuaGameObject.GetPositionGO(self.target.gameObject)
    tempPosition[3] = positionGO3
    tempPosition[2] = positionGO2
    tempPosition[1] = positionGO
    local transformForward, transformForward2, transformForward3 = LuaGameObject.GetTransformForward(self.target)
    tempForward[3] = transformForward3
    tempForward[2] = transformForward2
    tempForward[1] = transformForward
    LuaVector3.Better_Sub(self.targetPosition, tempPosition, tempPosition)
    LuaVector3.Normalized(tempPosition)
    ret = LuaVector3.Dot(tempPosition, tempForward) > self.tolerance and 0 or 1
    ret = self:ProcessResult(ret)
    if ret == 0 then
        return ret, self.passRet
    else
        return ret, self.failRet
    end
end
