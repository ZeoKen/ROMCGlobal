-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/TalentSkillCell.txt

autoImport("SkillCell")
autoImport("SkillItemData")
TalentSkillCell = class("TalentSkillCell", SkillCell)

function TalentSkillCell:SetData(data)
    self.layer = data.layer
    self.maxLevel = data.maxLevel
    TalentSkillCell.super.SetData(self, data.skill)
    self:SetLevel(data.level)
    self:EnableGray(false)
end

function TalentSkillCell:UpdateName(skillData)
    if not skillData then
        skillData = self.data.staticData
    end
    if self.skillName ~= skillData.NameZh then
        local name = OverSea.LangManager.Instance():GetLangByKey(skillData.NameZh)
        self.skillName.text = name
        UIUtil.WrapLabel(self.skillName)
    end
end

function TalentSkillCell:SetLevel(curLevel)
    TalentSkillCell.super.SetLevel(self, curLevel, nil, false)
    self.curLevel = curLevel
    self.simulateLevel = curLevel
    self:SetLevelText()
end

function TalentSkillCell:ResetLevel()
    self.simulateLevel = self.curLevel
    self:SetLevelText()
end

function TalentSkillCell:GetCurLevel()
    return self.curLevel
end

function TalentSkillCell:GetSimulateLevel()
    return self.simulateLevel
end

function TalentSkillCell:SetLevelText()
    local color = self.simulateLevel > self.curLevel and "[54B30AFF]" or "[000000]"
    self.skillLevel.text = string.format("%s%d[-]/%d", color, self.simulateLevel, self.maxLevel)
end

function TalentSkillCell:TrySimulateUpgrade()
    if not (self.simulateLevel < self.maxLevel) then
        return false
    end
    self.simulateLevel = self.simulateLevel + 1
    self:SetLevelText()
    if self.simulateLevel >= self.maxLevel then
        self:ShowUpgrade(false)
    end
    self:ShowDowngrade(true)
    return true
end

function TalentSkillCell:TrySimulateDowngrade()
    if not (self.simulateLevel > self.curLevel) then
        return false
    end
    self.simulateLevel = self.simulateLevel - 1
    self:SetLevelText()
    if self.simulateLevel <= self.curLevel then
        self:ShowDowngrade(false)
    end
    self:ShowUpgrade(true)
    return true
end

function TalentSkillCell:SetCellEnable(isEnable)
    self:ShowUpgrade(isEnable and self.simulateLevel < self.maxLevel)
    self:ShowDowngrade(isEnable and self.simulateLevel > self.curLevel)
    if isEnable then
        self:SetTextureWhite(self.gameObject)
    else
        self:ResetLevel()
        self:SetTextureGrey(self.gameObject)
    end
end

function TalentSkillCell:IsChanged()
    return self.simulateLevel > self.curLevel
end

function TalentSkillCell:SetDisableOperate()
    self:ShowUpgrade(false)
    self:ShowDowngrade(false)
    self:EnableGray(self.simulateLevel < 1)
end

function TalentSkillCell:TryGetSimulateSkillID()
    if not self:IsChanged() then
        return nil
    end
    local id = self.data.id
    local skillData = nil
    for i = math.max(self.curLevel, 1), self.simulateLevel - 1 do
        skillData = Table_Skill[id]
        if skillData and skillData.NextID then
            id = skillData.NextID
        end
    end
    return id
end

function TalentSkillCell:GetSimulateSkillItemData()
    if not self:IsChanged() then
        return self.data
    end
    local simulateID = self:TryGetSimulateSkillID()
    if self.simulateData then
        if self.simulateData.id ~= simulateID then
            self.simulateData:Reset(simulateID, 0, 0, self.data.profession, nil, nil, nil,
                self.data.extraMaxLevel)
        end
    else
        self.simulateData = SkillItemData.new(simulateID, 0, 0, self.data.profession, nil, nil, nil,
            self.data.extraMaxLevel)
        self.simulateData:SetLearned(0 < self.simulateLevel)
    end
    return self.simulateData
end
