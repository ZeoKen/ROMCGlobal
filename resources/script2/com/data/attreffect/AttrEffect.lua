-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/AttrEffect/AttrEffect.txt

AttrEffect = class("AttrEffect")

function AttrEffect:ctor()
    self:Set(0)
end

function AttrEffect:Set(num)
    self.behaviour = num
end

function AttrEffect:Get(flag)
    return BitUtil.bandOneZero(self.behaviour, flag)
end

function AttrEffect:MagicDamageInvincible()
    return 0 < self:Get(0)
end

function AttrEffect:PhysicDamageInvincible()
    return 0 < self:Get(1)
end

function AttrEffect:HpDisableRecover()
    return 0 < self:Get(2)
end

function AttrEffect:MpDisableRecover()
    return 0 < self:Get(3)
end

function AttrEffect:SingDisableInterrupt()
    return 0 < self:Get(4)
end

function AttrEffect:IgnoreRaceDamage()
    return 0 < self:Get(5)
end

function AttrEffect:IgnoreShapeDamage()
    return 0 < self:Get(6)
end

function AttrEffect:IgnoreAttrDamage()
    return 0 < self:Get(7)
end

function AttrEffect:IgnoreJinzhanDamage()
    return 0 < self:Get(8)
end

function AttrEffect:DefiniteHitAndCritical()
    return 0 < self:Get(9)
end

function AttrEffect:InvincibleState()
    return 0 < self:Get(19)
end

AttrEffectB = class("AttrEffectB")

function AttrEffectB:ctor()
    self:Reset()
end

function AttrEffectB:Reset()
    self.value = 0
end

function AttrEffectB:Set(value)
    self.value = value
end

function AttrEffectB:NextPointTargetSkillLargeLaunchRange()
    return 0 < self.value & 2
end

function AttrEffectB:NextSkillNoReady()
    return 0 < self.value & 128
end

function AttrEffectB:CanNotBeSkillTargetByEnemy()
    return 0 < self.value & 32768
end

function AttrEffectB:IsInMagicMachine()
    return 0 < BitUtil.bandOneZero(self.value, 19)
end

function AttrEffectB:IsOnWolf()
    return 0 < BitUtil.bandOneZero(self.value, 17)
end

function AttrEffectB:IsHideCancelTransformBtn()
    return 0 < BitUtil.bandOneZero(self.value, 26)
end

function AttrEffectB:IsEatBeing()
    return 0 < BitUtil.bandOneZero(self.value, 28)
end

AttrEffectC = class("AttrEffectC")

function AttrEffectC:ctor()
    self:Reset()
end

function AttrEffectC:Reset()
    self.value = 0
end

function AttrEffectC:Set(value)
    self.value = value
end

function AttrEffectC:Get(flag)
    return BitUtil.bandOneZero(self.value, flag)
end

function AttrEffectC:HideMyself()
    return self:Get(6)
end

function AttrEffectC:NextTargetSkillLargeLaunchRange()
    return 0 < self:Get(14)
end

function AttrEffectC:BlindnessState()
    return 0 < self:Get(16)
end
