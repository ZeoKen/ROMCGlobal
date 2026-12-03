-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/TargetActions/BTTargetLookAt.txt

BTTargetLookAt = class("BTTargetLookAt", BTTargetAction)
BTTargetLookAt.TypeName = "TargetLookAt"
BTDefine.RegisterAction(BTTargetLookAt.TypeName, BTTargetLookAt)
local tempPos = LuaVector3
if tempPos then
    tempPos = LuaVector3.Zero()
end
local tempTargetRotation = LuaQuaternion
if tempTargetRotation then
    tempTargetRotation = LuaQuaternion.Identity()
end
local tempCurRotation = LuaQuaternion
if tempCurRotation then
    tempCurRotation = LuaQuaternion.Identity()
end

function BTTargetLookAt:ctor(config)
    BTTargetLookAt.super.ctor(self, config)
    self.targetPosition = config.targetPosition
        and LuaVector3.New(config.targetPosition[1], config.targetPosition[2],
            config.targetPosition[3])
    self.rotateSpeed = config.rotateSpeed or 0
end

function BTTargetLookAt:Dispose()
    BTTargetLookAt.super.Dispose(self)
end

function BTTargetLookAt:Exec(time, deltaTime, context)
    local ret = BTTargetLookAt.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return 0
    end
    if not self.targetPosition then
        return 0
    end
    local go = self.target.gameObject
    local positionGO, positionGO2, positionGO3 = LuaGameObject.GetPositionGO(go)
    tempPos[3] = positionGO3
    tempPos[2] = positionGO2
    tempPos[1] = positionGO
    if self.rotateSpeed == 0 then
        LuaUtils.SetRotation(go, tempPos, self.targetPosition)
    else
        LuaVector3.Better_Sub(self.targetPosition, tempPos, tempPos)
        LuaVector3.Normalized(tempPos)
        LuaQuaternion.Better_LookRotation(tempTargetRotation, tempPos)
        local rotationGO, rotationGO2, rotationGO3, rotationGO4 = LuaGameObject.GetRotationGO(go)
        tempCurRotation[4] = rotationGO4
        tempCurRotation[3] = rotationGO3
        tempCurRotation[2] = rotationGO2
        tempCurRotation[1] = rotationGO
        LuaQuaternion.Better_RotateTowards(tempCurRotation, tempTargetRotation, tempCurRotation,
            deltaTime * self.rotateSpeed)
        LuaGameObject.SetRotationGO(go, tempCurRotation[1], tempCurRotation[2], tempCurRotation[3],
            tempCurRotation[4])
    end
    return 0
end
