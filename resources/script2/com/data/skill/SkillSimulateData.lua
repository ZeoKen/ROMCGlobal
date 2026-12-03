-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Skill/SkillSimulateData.txt

SkillSimulateData = class("SkillSimulateData")

function SkillSimulateData:ctor(sourceSkillData, isMaster)
    self:ResetSource(sourceSkillData, isMaster)
end

function SkillSimulateData:ResetSource(sourceSkillData, isMaster)
    self.sourceSkill = sourceSkillData
    self.sortID = self.sourceSkill.sortID
    self.profession = self.sourceSkill.profession
    self:SetID(self.sourceSkill.id)
    self:SetLearned(self.sourceSkill.learned)
    self.isMaster = isMaster
end

function SkillSimulateData:Reset()
    self:SetID(self.sourceSkill.id)
    self:SetLearned(self.sourceSkill.learned)
end

function SkillSimulateData:SetID(id)
    if id == nil then
        return
    end
    if self.id ~= id then
        self.id = id
        if self.data == nil then
            self.data = SkillItemData.new(self.id, 0, 0, self.profession, 0)
        else
            self.data:Reset(self.id, 0, 0, self.profession, 0)
        end
        self.data:SetExtraLevel(self.sourceSkill:GetExtraLevel())
    end
    if not self.data then
        return
    end
    do
        local nextID = self.data:GetNextID(MyselfProxy.Instance:HasJobBreak(), nil,
            MyselfProxy.Instance:HasJobNewBreak())
        if nextID then
            self.nextStaticData = Table_Skill[nextID]
        else
            self.nextStaticData = nil
        end
    end
end

function SkillSimulateData:SetLearned(v)
    self.learned = v
    if self.data then
        self.data.learned = v
    end
end

function SkillSimulateData:SetUnlockSimulate(data, unlockID)
    self.unlockSimulateData = data
    self.unlockID = unlockID
end

function SkillSimulateData:Upgrade(delta)
    if not delta then
        delta = 1
    end
    local changed = false
    local realDelta = 0
    local realBaseDelta = 0
    for i = 1, delta do
        if self.id ~= self.sourceSkill.id or self.learned ~= false then
            local nextID = self.data:GetNextID(MyselfProxy.Instance:HasJobBreak(), nil,
                MyselfProxy.Instance:HasJobNewBreak())
            if nextID then
                self:SetID(nextID)
                realDelta = realDelta + (self.data.staticData.Cost or 0)
                if self.data:GetBreakLevel() == 0 then
                    realBaseDelta = realBaseDelta + (self.data.staticData.Cost or 0)
                end
                changed = true
            end
        else
            self:SetLearned(true)
            realDelta = realDelta + (self.sourceSkill.staticData.Cost or 0)
            if self.data:GetBreakLevel() == 0 then
                realBaseDelta = realBaseDelta + (self.data.staticData.Cost or 0)
            end
            changed = true
        end
    end
    return changed, realDelta, realBaseDelta
end

function SkillSimulateData:Downgrade(delta)
    if not delta then
        delta = 1
    end
    local changed = false
    local realDelta = 0
    local realBaseDelta = 0
    local previous = nil
    local id = self.id
    local staticData = nil
    for i = 1, delta do
        previous = math.max(id - 1, self.sourceSkill.id)
        local value, value2
        if previous == id then
            if self.sourceSkill.learned == false and self.learned then
                if previous == id and self.learned then
                    self:SetLearned(false)
                end
                value = Table_Skill[id].Cost or 0
                realDelta = realDelta - value
                changed = true
                id = previous
                staticData = Table_Skill[id]
                if staticData.PeakLevel == nil then
                    value2 = staticData.Cost or 0
                    realBaseDelta = realBaseDelta - value2
                end
            end
        else
            if previous == id and self.learned then
                self:SetLearned(false)
            end
            value = Table_Skill[id].Cost or 0
            realDelta = realDelta - value
            changed = true
            id = previous
            staticData = Table_Skill[id]
            if staticData.PeakLevel == nil then
                value2 = staticData.Cost or 0
                realBaseDelta = realBaseDelta - value2
            end
        end
    end
    if changed then
        self:SetID(previous)
    end
    return changed, realDelta, realBaseDelta
end

function SkillSimulateData:GetLimitLevel()
    return self.sourceSkill.id
end

function SkillSimulateData:GetBreakLevel()
    if not self.data or not self.data.staticData then
        return 0
    end
    return self.data.staticData.PeakLevel or 0
end

function SkillSimulateData:HasNextLevel()
    return self.data:HasNextID(SkillProxy.Instance:GetSkillCanBreak()
            or SimulateSkillProxy.Instance:GetSkillCanBreak(),
        nil, MyselfProxy.Instance:HasJobNewBreak())
end

function SkillSimulateData:SetRequiredSimulate(data)
    self.requiredSimulateData = data
end

function SkillSimulateData:HasPreviousLevel()
    if not (self.id <= self.sourceSkill.id) then
        return true
    end
    if self.sourceSkill.level ~= 1 then
        return false
    end
    return self.learned and not self.sourceSkill.learned
end

function SkillSimulateData:FitNextJobLevel(jobLevel)
    local needLv = nil
    if self.data.learned == false then
        needLv = self.data.staticData.Contidion.joblv
    elseif self.nextStaticData and self.nextStaticData.Contidion then
        needLv = self.nextStaticData.Contidion.joblv
    end
    if not needLv then
        return true, 0
    end
    return needLv <= jobLevel, needLv
end

function SkillSimulateData:FitRequiredSkill()
    if not self.requiredSimulateData then
        return true
    end
    local learned
    if self.requiredSimulateData.id >= self.sourceSkill.requiredSkillID then
        learned = self.requiredSimulateData.learned
    else
        learned = false
    end
    return learned
end

function SkillSimulateData:FitMultiRequiredSkills()
    if not self.multiRequiredData or not self.sourceSkill.requiredSkills then
        return true
    end
    local requiredSimulateData, skillID, sortID = nil
    for i = 1, #self.sourceSkill.requiredSkills do
        skillID = self.sourceSkill.requiredSkills[i]
        sortID = skillID // 1000
        requiredSimulateData = self.multiRequiredData[sortID]
        if not requiredSimulateData.learned then
            return false
        end
        if requiredSimulateData.id < skillID then
            return false
        end
    end
    return true
end

function SkillSimulateData:AddMultiRequirements(data)
    if not data then
        return
    end
    if not self.multiRequiredData then
        self.multiRequiredData = {}
    end
    local sortID = data.id // 1000
    self.multiRequiredData[sortID] = data
end

function SkillSimulateData:FitNextSkillPointCost(points)
    local needPoint = self:UpgradeCost()
    return needPoint <= points, needPoint
end

function SkillSimulateData:FitExtraSkill(extraEnable)
    if self.sortID * 1000 + 1 == GameConfig.ExtraSkill.skillid then
        return extraEnable
    else
        return not extraEnable
    end
end

function SkillSimulateData:IsExtraSkill()
    return self.sortID * 1000 + 1 == GameConfig.ExtraSkill.skillid
end

function SkillSimulateData:UpgradeCost()
    local cost = 0
    if self.data.learned == false then
        cost = self.data.staticData.Cost
    elseif self.nextStaticData then
        cost = self.nextStaticData.Cost
    end
    return cost
end

function SkillSimulateData:IsSimulating()
    if self.id ~= self.sourceSkill.id then
        return true
    end
    return self.learned ~= self.sourceSkill.learned
end

function SkillSimulateData:GetSimulateLevel()
    if not self.data or not self.data.staticData then
        return 0
    end
    return self.data.staticData.Level or 0
end
