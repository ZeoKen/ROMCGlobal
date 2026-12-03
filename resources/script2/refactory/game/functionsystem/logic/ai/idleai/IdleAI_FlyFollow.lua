-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/AI/IdleAI/IdleAI_FlyFollow.txt

IdleAI_FlyFollow = class("IdleAI_FlyFollow")
local Phase_None = 0
local Phase_Follow = 1
local Phase_Idle = 2
local RotateInterval = 0.5
local tempVector3 = LuaVector3.Zero()
local tempVector3_1 = LuaVector3.Zero()

function IdleAI_FlyFollow:ctor()
    self.phase = Phase_None
    self.dampVelocity = nil
    self.nextRotateTime = 0
    self.priority = 2
end

function IdleAI_FlyFollow:Clear(idleElapsed, time, deltaTime, creature)
    self.phase = Phase_None
    if nil ~= self.dampVelocity then
        LuaVector3.Destroy(self.dampVelocity)
        self.dampVelocity = nil
    end
    if nil ~= self.prevPosition then
        LuaVector3.Destroy(self.prevPosition)
        self.prevPosition = nil
    end
end

function IdleAI_FlyFollow:Prepare(idleElapsed, time, deltaTime, creature)
    return nil == creature.ai.parent
end

function IdleAI_FlyFollow:Start(idleElapsed, time, deltaTime, creature)
    self.closeFollow = creature.data:GetFollowType() == PartnerData.FollowType.CloseFollow
    self:_Follow(idleElapsed, time, deltaTime, creature)
end

function IdleAI_FlyFollow:End(idleElapsed, time, deltaTime, creature)
    self.phase = Phase_None
    if nil ~= self.dampVelocity then
        LuaVector3.Destroy(self.dampVelocity)
        self.dampVelocity = nil
    end
    self.nextRotateTime = 0
end

function IdleAI_FlyFollow:Update(idleElapsed, time, deltaTime, creature)
    local currentPosition = creature:GetPosition()
    if nil == currentPosition then
        self:_Idle(idleElapsed, time, deltaTime, creature)
        return true
    end
    local targetCreature = creature:Logic_GetFollowTarget()
    if nil == targetCreature then
        self:_Idle(idleElapsed, time, deltaTime, creature)
        return true
    end
    local targetPosition = targetCreature:GetPosition()
    if nil == targetPosition then
        self:_Idle(idleElapsed, time, deltaTime, creature)
        return true
    end
    local creatureData = creature.data
    local followPosition = tempVector3
    local followEP = creatureData:GetFollowEP()
    LuaVector3.Better_Set(followPosition, targetCreature.assetRole:GetEPOrRootPosition(followEP))
    local height = math.abs(currentPosition[2] - followPosition[2])
    local outterHeight = creatureData:GetOutterHeight()
    local distance, innerRange = nil
    if height - 0.01 < outterHeight then
        distance = VectorUtility.DistanceXZ(currentPosition, followPosition)
        innerRange = creatureData:GetInnerRange()
        if distance - 0.01 < innerRange then
            self:_Idle(idleElapsed, time, deltaTime, creature)
            return true
        end
        if creatureData:GetOutterRange() < distance then
            self:_Follow(idleElapsed, time, deltaTime, creature)
        end
    else
        self:_Follow(idleElapsed, time, deltaTime, creature)
    end
    if Phase_Follow ~= self.phase then
        return true
    end
    if nil == self.dampVelocity then
        local lerpT = nil
        if nil == distance then
            lerpT = 1 - outterHeight / height
        else
            lerpT = 1 - innerRange / distance
        end
        if nil == self.prevPosition then
            self.prevPosition = LuaVector3.LerpUnclamped(currentPosition, followPosition, lerpT)
        else
            LuaVector3.Better_LerpUnclamped(currentPosition, followPosition, self.prevPosition,
                lerpT)
        end
        creature.logicTransform:PlaceTo(self.prevPosition)
    else
        LuaVector3.Better_SmoothDamp(currentPosition, followPosition, tempVector3_1,
            self.dampVelocity, creatureData:GetDampDuration())
        creature.logicTransform:PlaceTo(tempVector3_1)
    end
    creature.logicTransform:RotateTo(followPosition)
    return true
end

function IdleAI_FlyFollow:_Rotate(idleElapsed, time, deltaTime, creature)
    local targetCreature = creature:Logic_GetFollowTarget()
    if nil == targetCreature then
        return
    end
    if self.closeFollow then
        creature.logicTransform:RotateTo(targetCreature:GetPosition())
    else
        creature.logicTransform:SetTargetAngleY(targetCreature:GetAngleY())
    end
    self.nextRotateTime = time + RotateInterval
end

function IdleAI_FlyFollow:_Follow(idleElapsed, time, deltaTime, creature)
    if Phase_Follow == self.phase then
        return
    end
    if self.closeFollow then
        if nil == self.prevPosition or LuaVector3.Equal(self.prevPosition, creature:GetPosition()) then
            if nil ~= self.dampVelocity then
                LuaVector3.Destroy(self.dampVelocity)
                self.dampVelocity = nil
            end
        elseif nil == self.dampVelocity then
            self.dampVelocity = LuaVector3.Zero()
        else
            LuaVector3.Better_Set(self.dampVelocity, 0, 0, 0)
        end
    elseif nil == self.dampVelocity then
        self.dampVelocity = LuaVector3.Zero()
    else
        LuaVector3.Better_Set(self.dampVelocity, 0, 0, 0)
    end
    self.phase = Phase_Follow
    creature:Logic_PlayAction_Move()
end

function IdleAI_FlyFollow:_Idle(idleElapsed, time, deltaTime, creature)
    if Phase_Idle == self.phase then
        if self.nextRotateTime < time then
            self:_Rotate(idleElapsed, time, deltaTime, creature)
        end
        return
    end
    if self.closeFollow then
        self.prevPosition = VectorUtility.Asign_3(self.prevPosition, creature:GetPosition())
    end
    self:_Rotate(idleElapsed, time, deltaTime, creature)
    self.phase = Phase_Idle
    creature:Logic_PlayAction_Idle()
end
