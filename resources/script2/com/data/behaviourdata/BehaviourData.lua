-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/BehaviourData/BehaviourData.txt

BehaviourData = class("BehaviourData")

function BehaviourData:ctor(creature)
    self.creature = creature
    self:Set(1)
end

function BehaviourData:Set(num)
    self.behaviour = num
end

function BehaviourData:Get(flag)
    return BitUtil.bandOneZero(self.behaviour, flag)
end

function BehaviourData:GetNonMoveable()
    return 0 < self:Get(0) and 0 or 1
end

function BehaviourData:GetSkillNonSelectable()
    return self:Get(10)
end

function BehaviourData:GetDamageAlways1()
    return self:Get(7)
end

function BehaviourData:IsFly()
    return 0 < self:Get(13)
end

function BehaviourData:IsGhost()
    return 0 < self:Get(11) or 0 < self:Get(19)
end

function BehaviourData:CanVisit()
    return 0 < self:Get(30)
end
