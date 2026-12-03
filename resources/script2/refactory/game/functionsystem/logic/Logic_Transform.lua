-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Logic_Transform.txt

autoImport("Logic_Transform_DirMove")
Logic_Transform = class("Logic_Transform")
local Thread_CheckThroughWall = 0.4
local IsCloseToWall = NavMeshUtils.IsCloseToWall
local tempVector3_1 = LuaVector3.New()
local tempAsign_V3 = LuaVector3.New()
local ApproachMaxDistance = 100
local ApproachRadiusList = { 0.5, 1, 1.5, 2, 2.4, 2.8 }
local ApproachDirCount = 12
local ApproachSampleRange = 1
local ApproachArriveRange = 0.3
local ApproachSameRequestSq = 0.01
local ApproachSameFromSq = 0.25
local ApproachFailInterval = 0.3
local ApproachDirCos = {}
local ApproachDirSin = {}
for i = 1, ApproachDirCount do
    local angle = 2 * math.pi * (i - 1) / ApproachDirCount
    ApproachDirCos[i] = math.cos(angle)
    ApproachDirSin[i] = math.sin(angle)
end
local tempApproachCandidate = LuaVector3.New()
local tempApproachSampled = LuaVector3.New()

local function _ApproachSameXZ(a, b, rangeSq)
    return nil ~= a and nil ~= b and VectorUtility.DistanceXZ_Square(a, b) < rangeSq
end

local function _CreateNavMeshPathAgent()
    local agent = NavMeshPathAgent()
    if not BackwardCompatibilityUtil.CompatibilityMode_V37 then
        agent.pathRadius = 0
    end
    return agent
end

function Logic_Transform:ctor()
    self.speed = { 1, 1, 1, 1, 1 }
    self.extraLogics = { DirMove = nil }
    self._alive = false
end

function Logic_Transform:SetOwner(owner)
    self.owner = owner
end

function Logic_Transform:Construct()
    if self._alive then
        return
    end
    self._alive = true
    self.targetPosition = nil
    self.targetAngleY = nil
    self.targetScale = nil
    self.currentPosition = LuaVector3.New(10000, 10000, 10000)
    self.currentAngleY = 0
    self.currentScale = LuaVector3.One()
    self.useNavMesh = nil
    self.navMeshPathAgent = nil
    self.nextCorner = nil
    self.cornerIndex = nil
    self.lockRotationValue = nil
    self.targetAngleX = nil
    self.approachActive = false
    self.approachRequestPos = nil
    self.approachPos = nil
    self.approachFailRequestPos = nil
    self.approachFailFromPos = nil
    self.approachFailTime = nil
end

function Logic_Transform:Deconstruct()
    if not self._alive then
        return
    end
    self.targetPosition = LuaVector3.Destroy(self.targetPosition)
    self.currentPosition = LuaVector3.Destroy(self.currentPosition)
    self.targetScale = LuaVector3.Destroy(self.targetScale)
    self.currentScale = LuaVector3.Destroy(self.currentScale)
    self.navMeshPathAgent = nil
    self.nextCorner = LuaVector3.Destroy(self.nextCorner)
    self.approachActive = false
    self.approachRequestPos = LuaVector3.Destroy(self.approachRequestPos)
    self.approachPos = LuaVector3.Destroy(self.approachPos)
    self.approachFailRequestPos = LuaVector3.Destroy(self.approachFailRequestPos)
    self.approachFailFromPos = LuaVector3.Destroy(self.approachFailFromPos)
    self.approachFailTime = nil
    if self.extraLogics.DirMove then
        self.extraLogics.DirMove:Destroy()
        self.extraLogics.DirMove = nil
    end
    self._alive = false
end

local tempExtraDirMoveArgs = {}

function Logic_Transform:ExtraDirMove(dirAngleY, distance, speed, callback, callbackArg, dirPoint,
    ignoreTerrain, allowMergeMove)
    tempExtraDirMoveArgs[1] = dirAngleY
    tempExtraDirMoveArgs[2] = distance
    tempExtraDirMoveArgs[3] = speed
    tempExtraDirMoveArgs[4] = callback
    tempExtraDirMoveArgs[5] = callbackArg
    tempExtraDirMoveArgs[6] = dirPoint
    tempExtraDirMoveArgs[7] = ignoreTerrain
    tempExtraDirMoveArgs[8] = allowMergeMove
    if self.extraLogics.DirMove then
        self.extraLogics.DirMove:Destroy()
    end
    self.extraLogics.DirMove = Logic_Transform_DirMove.Create(tempExtraDirMoveArgs)
end

function Logic_Transform:SetMoveSpeed(v)
    self.speed[1] = v
end

function Logic_Transform:GetMoveSpeed()
    return self.speed[1]
end

function Logic_Transform:GetMoveSpeedWithFastForward()
    return self.speed[1] * self.speed[4]
end

function Logic_Transform:SetFastForwardSpeed(v)
    self.speed[4] = v
end

function Logic_Transform:GetFastForwardSpeed()
    return self.speed[4]
end

function Logic_Transform:SetTargetPosition(p)
    local newP = self:RaycastAndSlideWall(self.currentPosition, p)
    self.targetPosition = VectorUtility.Asign_3(self.targetPosition, newP)
    return newP
end

function Logic_Transform:RaycastAndSlideWall(startPos, targetPos)
    if not self.owner then
        return targetPos, false
    end
    local roadblock_map = GameConfig.GvgNewConfig.roadblock_map
    local mapId
    if roadblock_map and TableUtility.ArrayFindIndex(roadblock_map, mapId) <= 0 then
        return targetPos, false
    end
    local dir = LuaVector3.New()
    LuaVector3.Better_Sub(targetPos, startPos, dir)
    local distance = LuaVector3.Magnitude(dir)
    LuaVector3.Normalized(dir)
    local isHit, hitInfo = Physics.Raycast(startPos, dir, LuaOut, distance, 1 << Game.ELayer.Barrage)
    local newPos = targetPos
    if not isHit then
        LuaVector3.Destroy(dir)
        return newPos, isHit
    end
    local collider = hitInfo and hitInfo.collider
    if not collider or collider.name ~= "RoadBlock" then
        LuaVector3.Destroy(dir)
        return newPos, isHit
    end
    do
        local distanceToHit = hitInfo.distance
        local moveThreshold = self:GetMoveSpeedWithFastForward() * 0.1
        if distanceToHit < moveThreshold * 2 then
            local hitPoint = hitInfo.point
            local normal = hitInfo.normal
            local projectionDir = LuaVector3.New()
            local dot = LuaVector3.Dot(dir, normal)
            if 0.1 < math.abs(dot) then
                local tempV = LuaVector3.New()
                LuaVector3.Better_Mul(normal, dot, tempV)
                LuaVector3.Better_Sub(dir, tempV, projectionDir)
                LuaVector3.Destroy(tempV)
                local projectionLength = LuaVector3.Magnitude(projectionDir)
                if 0.01 < projectionLength then
                    LuaVector3.Better_Div(projectionDir, projectionLength, projectionDir)
                    local remainingDistance = (distance - distanceToHit) * 0.95
                    local moveOffset = LuaVector3.New()
                    LuaVector3.Better_Mul(projectionDir, remainingDistance, moveOffset)
                    local safeSlide, slideHitInfo = Physics.Raycast(hitPoint, projectionDir, LuaOut,
                        remainingDistance, 1 << Game.ELayer.Barrage)
                    if safeSlide then
                        LuaVector3.Better_Mul(projectionDir, slideHitInfo.distance * 0.9, moveOffset)
                    end
                    newPos = LuaVector3.New()
                    LuaVector3.Better_Add(hitPoint, moveOffset, newPos)
                    local normalOffset = LuaVector3.New()
                    LuaVector3.Better_Mul(normal, 0.05, normalOffset)
                    LuaVector3.Better_Add(newPos, normalOffset, newPos)
                    LuaVector3.Destroy(normalOffset)
                    LuaVector3.Destroy(moveOffset)
                else
                    local normalOffset = LuaVector3.New()
                    LuaVector3.Better_Mul(normal, 0.1, normalOffset)
                    newPos = LuaVector3.New()
                    LuaVector3.Better_Add(hitPoint, normalOffset, newPos)
                    LuaVector3.Destroy(normalOffset)
                end
                LuaVector3.Destroy(projectionDir)
            else
                local normalOffset = LuaVector3.New()
                LuaVector3.Better_Mul(normal, 0.05, normalOffset)
                newPos = LuaVector3.New()
                LuaVector3.Better_Add(hitPoint, normalOffset, newPos)
                LuaVector3.Destroy(normalOffset)
            end
        else
            local offsetDir = LuaVector3.New()
            LuaVector3.Better_Mul(dir, -0.1, offsetDir)
            newPos = LuaVector3.New()
            LuaVector3.Better_Add(hitInfo.point, offsetDir, newPos)
            LuaVector3.Destroy(offsetDir)
        end
        LuaVector3.Destroy(dir)
    end
    return newPos, isHit
end

function Logic_Transform:NavMeshMoveTo(p, sampleRange, allowApproach)
    if self.useNavMesh
        and nil ~= self.targetPosition
        and VectorUtility.AlmostEqual_3(self.targetPosition, p) then
        return true
    end
    if allowApproach
        and self.approachActive
        and self.useNavMesh
        and nil ~= self.targetPosition
        and _ApproachSameXZ(self.approachRequestPos, p, ApproachSameRequestSq) then
        return true
    end
    local ret, newP = NavMeshUtility.Better_Sample(p, tempVector3_1, sampleRange)
    if not ret then
        return false
    end
    self.useNavMesh = true
    if nil == self.currentPosition then
        self:PlaceTo(newP)
        return true
    end
    if allowApproach then
        newP = self:_TryRedirectToApproach(newP)
    else
        self.approachActive = false
    end
    self:SetTargetPosition(newP)
    if nil == self.navMeshPathAgent then
        self.navMeshPathAgent = _CreateNavMeshPathAgent()
    else
        self.navMeshPathAgent:Clear()
    end
    if self:_CalcNavMeshPath() then
        return true
    end
    if not self.approachActive then
        self:StopMove()
        return false
    end
    self.navMeshPathAgent = _CreateNavMeshPathAgent()
    if self:_CalcNavMeshPath() then
        return true
    end
    self:StopMove()
    return false
end

function Logic_Transform:_TryRedirectToApproach(p)
    self.approachActive = false
    if nil == self.owner then
        return p
    end
    local currentPosition = self.currentPosition
    if VectorUtility.DistanceXZ_Square(currentPosition, p) > ApproachMaxDistance
        * ApproachMaxDistance then
        return p
    end
    if _ApproachSameXZ(self.approachFailRequestPos, p, ApproachSameRequestSq)
        and _ApproachSameXZ(self.approachFailFromPos, currentPosition, ApproachSameFromSq) then
        return p
    end
    if _ApproachSameXZ(self.approachRequestPos, p, ApproachSameRequestSq)
        and nil ~= self.approachPos
        and NavMeshUtils.CanArrived(currentPosition, self.approachPos, ApproachArriveRange, false) then
        self.approachActive = true
        return self.approachPos
    end
    if NavMeshUtils.CanArrived(currentPosition, p, ApproachArriveRange, false) then
        return p
    end
    local now = UnityTime or 0
    if nil ~= self.approachFailTime and now - self.approachFailTime < ApproachFailInterval then
        return p
    end
    if self:_FindApproachPoint(p) then
        self.approachRequestPos = VectorUtility.Asign_3(self.approachRequestPos, p)
        self.approachActive = true
        self.approachFailTime = nil
        return self.approachPos
    end
    self.approachFailRequestPos = VectorUtility.Asign_3(self.approachFailRequestPos, p)
    self.approachFailFromPos = VectorUtility.Asign_3(self.approachFailFromPos, currentPosition)
    self.approachFailTime = now
    return p
end

function Logic_Transform:_FindApproachPoint(targetPos)
    local maxRadius = ApproachRadiusList[#ApproachRadiusList]
    local maxDistSq = maxRadius * maxRadius
    local bestDistSq = nil
    for r = 1, #ApproachRadiusList do
        local radius = ApproachRadiusList[r]
        for i = 1, ApproachDirCount do
            LuaVector3.Better_Set(tempApproachCandidate, targetPos[1] + radius * ApproachDirCos[i],
                targetPos[2], targetPos[3] + radius * ApproachDirSin[i])
            if NavMeshUtility.Better_Sample(tempApproachCandidate, tempApproachSampled,
                ApproachSampleRange) then
                local distSq = VectorUtility.DistanceXZ_Square(tempApproachSampled, targetPos)
                if distSq <= maxDistSq then
                    if (nil == bestDistSq or distSq < bestDistSq)
                        and NavMeshUtils.CanArrived(self.currentPosition, tempApproachSampled,
                            ApproachArriveRange, false) then
                        bestDistSq = distSq
                        self.approachPos = VectorUtility.Asign_3(self.approachPos,
                            tempApproachSampled)
                    end
                end
            end
        end
        if nil ~= bestDistSq then
            return true
        end
    end
    return false
end

function Logic_Transform:GetNavMeshRequestPosition()
    if not self.approachActive
        or not self.useNavMesh
        or nil == self.targetPosition
        or nil == self.approachRequestPos then
        return self.targetPosition
    else
        return self.approachRequestPos
    end
end

function Logic_Transform:IsAtNavMeshApproach(targetPos, maxDistance)
    if nil == self.approachPos
        or not _ApproachSameXZ(self.approachRequestPos, targetPos, ApproachSameRequestSq) then
        return false
    end
    if VectorUtility.DistanceXZ_Square(self.approachPos, targetPos) >= maxDistance * maxDistance then
        return false
    end
    return VectorUtility.DistanceXZ_Square(self.currentPosition, self.approachPos) < 0.25
end

function Logic_Transform:MoveTo(p, rotateToP)
    self.useNavMesh = false
    local newP = self:SetTargetPosition(p)
    self:RotateTo(rotateToP or newP)
end

function Logic_Transform:NavMeshPlaceTo(p, sampleRange)
    self.targetPosition = LuaVector3.Destroy(self.targetPosition)
    LuaVector3.Better_Set(self.currentPosition, p[1], p[2], p[3])
    NavMeshUtility.SelfSample(self.currentPosition, sampleRange or 1)
end

function Logic_Transform:PlaceTo(p)
    self.targetPosition = LuaVector3.Destroy(self.targetPosition)
    LuaVector3.Better_Set(self.currentPosition, p[1], p[2], p[3])
end

function Logic_Transform:SamplePosition(sampleRange)
    NavMeshUtility.SelfSample(self.currentPosition, sampleRange)
end

function Logic_Transform:StopMove()
    self.cornerIndex = 0
    self.targetPosition = LuaVector3.Destroy(self.targetPosition)
end

function Logic_Transform:SetRotateSpeed(v)
    self.speed[2] = v
end

function Logic_Transform:GetRotateSpeed()
    return self.speed[2]
end

function Logic_Transform:GetRotateSpeedWithScale()
    return self.speed[2] * self.speed[5]
end

function Logic_Transform:SetRotateSpeedScale(v)
    self.speed[5] = v
end

function Logic_Transform:GetRotateSpeedScale()
    return self.speed[5]
end

function Logic_Transform:RotateTo(p)
    if not p then
        return
    end
    if self:IsLockRotation() then
        return
    end
    if nil == self.currentAngleY then
        self.currentAngleY = VectorHelper.GetAngleByAxisY(self.currentPosition, p)
        return
    end
    if not VectorUtility.AlmostEqual_3_XZ(self.currentPosition, p) then
        self.targetAngleY = VectorHelper.GetAngleByAxisY(self.currentPosition, p)
    end
end

function Logic_Transform:LookAt(p)
    if self:IsLockRotation() then
        return
    end
    self.targetAngleY = nil
    self.currentAngleY = VectorHelper.GetAngleByAxisY(self.currentPosition, p)
end

function Logic_Transform:SetTargetAngleY(v)
    if self:IsLockRotation() then
        return
    end
    if nil == self.currentAngleY then
        self.currentAngleY = v
        return
    end
    self.targetAngleY = v
end

function Logic_Transform:SetAngleY(v, force)
    if force then
        self.targetAngleY = nil
        self.currentAngleY = v
        return
    end
    if self:IsLockRotation() then
        return
    end
    if self.targetPosition then
        self:RotateTo(self.nextCorner)
        return
    end
    self.targetAngleY = nil
    self.currentAngleY = v
end

function Logic_Transform:StopRotation()
    self.targetAngleY = nil
end

function Logic_Transform:SetScaleSpeed(v)
    self.speed[3] = v
end

function Logic_Transform:GetScaleSpeed()
    return self.speed[3]
end

function Logic_Transform:ScaleTo(v)
    if nil == self.targetScale then
        self.targetScale = LuaVector3.New(v, v, v)
    else
        LuaVector3.Better_Set(self.targetScale, v, v, v)
    end
end

function Logic_Transform:SetScale(v)
    self.targetScale = LuaVector3.Destroy(self.targetScale)
    LuaVector3.Better_Set(self.currentScale, v, v, v)
end

function Logic_Transform:ScaleToXYZ(x, y, z)
    if nil == self.targetScale then
        self.targetScale = LuaVector3.New(x, y, z)
    else
        LuaVector3.Better_Set(self.targetScale, x, y, z)
    end
end

function Logic_Transform:SetScaleXYZ(x, y, z)
    self.targetScale = LuaVector3.Destroy(self.targetScale)
    LuaVector3.Better_Set(self.currentScale, x, y, z)
end

function Logic_Transform:StopScaling()
    self.targetScale = LuaVector3.Destroy(self.targetScale)
end

function Logic_Transform:_MoveToNextCorner()
    self.cornerIndex = self.cornerIndex + 1
    local ret, x, y, z = self.navMeshPathAgent:GetCorner(self.cornerIndex)
    if not ret then
        return ret
    end
    LuaVector3.Better_Set(tempAsign_V3, x, y, z)
    do
        local newP = self:RaycastAndSlideWall(self.currentPosition, tempAsign_V3)
        if nil == self.nextCorner then
            self.nextCorner = LuaVector3.New(newP[1], newP[2], newP[3])
        else
            LuaVector3.Better_Set(self.nextCorner, newP[1], newP[2], newP[3])
        end
        self:RotateTo(self.nextCorner)
        if nil ~= self.owner then
            self.owner:Logic_OnMoveToNextCorner(self.nextCorner)
        end
    end
    return ret
end

local function Path_Equal(p1, p2)
    if p1 == nil or p2 == nil then
        return false
    end
    if #p1 ~= #p2 then
        return false
    end
    for i = 1, #p1 do
        if p1[i][1] ~= p2[i][1] or p1[i][2] ~= p2[i][2] or p1[i][3] ~= p2[i][3] then
            return false
        end
    end
    return true
end

function Logic_Transform:_TryCalcNavMeshPath(currentPosition, targetPosition)
    local ret, x, y, z = self.navMeshPathAgent:Calc(self.currentPosition, self.targetPosition)
    if self._samePathCount == nil then
        self._samePathCount = 0
    end
    if ret then
        local samePath
        if self.cacheCornors == nil then
            samePath = false
        else
            samePath = self.navMeshPathAgent:CompareToCurrentPath(self.cacheCornors)
        end
        if samePath then
            self._samePathCount = self._samePathCount + 1
        elseif 0 < self._samePathCount then
            self._samePathCount = 0
            self.cacheCornors = nil
        else
            self.cacheCornors = self.navMeshPathAgent.corners
        end
    else
        self._samePathCount = 0
        self.cacheCornors = nil
    end
    return ret, x, y, z, 1 < self._samePathCount
end

function Logic_Transform:_CalcNavMeshPath()
    local ret, x, y, z, samePath = self:_TryCalcNavMeshPath(self.currentPosition,
        self.targetPosition)
    if not ret then
        return ret
    end
    if self.navMeshPathAgent.complete or self.navMeshPathAgent.completePartial then
        LuaVector3.Better_Set(tempAsign_V3, x, y, z)
        self:SetTargetPosition(tempAsign_V3)
        if not samePath or self.cornerIndex == nil then
            self.cornerIndex = 0
        end
        if not self:_MoveToNextCorner() then
            ret = false
        end
    elseif self.navMeshPathAgent.invalid then
        ret = false
    end
    return ret
end

function Logic_Transform:LockRotation(isLock)
    self.lockRotationValue = (self.lockRotationValue or 0) + (isLock and 1 or -1)
end

function Logic_Transform:IsLockRotation()
    local lockRotationValue = self.lockRotationValue
    if not lockRotationValue then
        return lockRotationValue
    end
    return 0 < self.lockRotationValue
end

function Logic_Transform:Update(time, deltaTime)
    if nil ~= self.targetPosition then
        if not self.extraLogics.DirMove
            or self.extraLogics.DirMove.args[9]
            or not (self:GetMoveSpeedWithFastForward() < self.extraLogics.DirMove.args[3]) then
            if self.useNavMesh then
                if self.navMeshPathAgent.idle then
                    if not self:_CalcNavMeshPath() then
                        self:StopMove()
                    end
                elseif self.navMeshPathAgent.complete or self.navMeshPathAgent.completePartial then
                    local deltaDistance = self:GetMoveSpeedWithFastForward() * deltaTime
                    LuaVector3.SelfMoveTowards(self.currentPosition, self.nextCorner, deltaDistance)
                    if VectorUtility.AlmostEqual_3(self.currentPosition, self.nextCorner)
                        and not self:_MoveToNextCorner() then
                        VectorUtility.Asign_3(self.currentPosition, self.nextCorner)
                        self:StopMove()
                    end
                elseif self.navMeshPathAgent.invalid then
                    self:StopMove()
                end
            else
                local deltaDistance = self:GetMoveSpeedWithFastForward() * deltaTime
                if Thread_CheckThroughWall < deltaDistance
                    and IsCloseToWall(self.currentPosition, Thread_CheckThroughWall) then
                    deltaDistance = 0.2
                end
                LuaVector3.SelfMoveTowards(self.currentPosition, self.targetPosition, deltaDistance)
                if VectorUtility.AlmostEqual_3(self.currentPosition, self.targetPosition) then
                    VectorUtility.Asign_3(self.currentPosition, self.targetPosition)
                    self:StopMove()
                end
            end
        end
    end
    if nil ~= self.targetAngleY then
        local deltaAngle = self:GetRotateSpeedWithScale() * deltaTime
        self.currentAngleY = NumberUtility.MoveTowardsAngle(self.currentAngleY, self.targetAngleY,
            deltaAngle)
        if NumberUtility.AlmostEqualAngle(self.currentAngleY, self.targetAngleY) then
            self.currentAngleY = self.targetAngleY
            self:StopRotation()
        end
    end
    if nil ~= self.targetScale then
        local deltaScale = self.speed[3] * deltaTime
        LuaVector3.SelfMoveTowards(self.currentScale, self.targetScale, deltaScale)
        if VectorUtility.AlmostEqual_3(self.currentScale, self.targetScale) then
            VectorUtility.Asign_3(self.currentScale, self.targetScale)
            self:StopScaling()
        end
    end
    if not self.extraLogics.DirMove then
        return
    end
    self.extraLogics.DirMove:Update(self, time, deltaTime)
    if not self.extraLogics.DirMove.running then
        self.extraLogics.DirMove:Destroy()
        self.extraLogics.DirMove = nil
    end
end

function Logic_Transform:SetAngleX(v)
    if self:IsLockRotation() then
        return
    end
    self.targetAngleX = v
end

function Logic_Transform:GetAngleX()
    return self.targetAngleX
end

function Logic_Transform:LookAtTargetPos()
    if not self.targetPosition then
        return
    end
    self:RotateTo(self.nextCorner or self.targetPosition)
end

function Logic_Transform:GetCurAngleY()
    return self.currentAngleY or 0
end

function Logic_Transform:IsRotating()
    return self.targetAngleY
end
