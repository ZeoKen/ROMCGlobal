-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/AutoBattle/FakeDeadLogic.txt

FakeDeadLogic = class("FakeDeadLogic")
local Hp_Max = 90.0
local Sp_Max = 90.0
local TryUseSkillInterval = 1
local On_Condition = { HasSkill = 1 }
local FitAll_On = 0
for k, v in pairs(On_Condition) do
    FitAll_On = FitAll_On + v
end

function FakeDeadLogic:ctor(creature)
    self.AutoBattleManager = Game.AutoBattleManager
    self.creature = creature
    self.on = 0
    self.nextTryTime = 0
end

function FakeDeadLogic:Update(time, deltaTime)
    if self.on ~= FitAll_On or not self.creature:IsFakeDead() or not self.AutoBattleManager.on then
        return
    end
    local props = self.creature.data.props
    if nil == props then
        return
    end
    local maxHP = ((props:GetPropByName("MaxHp"))):GetValue()
    local HP = ((props:GetPropByName("Hp"))):GetValue()
    local maxSP = ((props:GetPropByName("MaxSp"))):GetValue()
    local SP = ((props:GetPropByName("Sp"))):GetValue()
    if not (Hp_Max / 100.0 * maxHP <= HP)
        or not (Sp_Max / 100.0 * maxSP <= SP)
        or self.skillID == nil
        or not (0 < self.skillID)
        or not SkillProxy.Instance:SkillCanBeUsedByID(self.skillID) then
        return
    end
    self:_TryUseSkill(time, TryUseSkillInterval)
    return true
end

function FakeDeadLogic:_TryUseSkill(time, interval)
    if time < self.nextTryTime then
        return
    end
    self.nextTryTime = time + interval
    FunctionSkill.Me():TryUseSkill(self.skillID)
end

function FakeDeadLogic:SetSkill(skillID)
    self.skillID = skillID or 0
    if self.skillID == nil or not (0 < self.skillID) then
        self:_SetOn(On_Condition.HasSkill, false)
    else
        self:_SetOn(On_Condition.HasSkill, true)
    end
end

function FakeDeadLogic:_SetOn(condition, on)
    if on then
        if self.on & condition <= 0 then
            self.on = self.on + condition
        end
    elseif 0 < self.on & condition then
        self.on = self.on - condition
    end
end
