-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CharactorPanel/PetSkillCell.txt

local baseCell = autoImport("BaseCell")
autoImport("FunctionPet")
PetSkillCell = class("PetSkillCell", baseCell)
local _ContractBg = "pet_bg_skillqiyue_bg02"

function PetSkillCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
    self.lockIcon = self:FindGO("LockIcon")
    self.level = self:FindComponent("SkillLevel", UILabel)
    self.choose = self:FindComponent("Choose", UIMultiSprite)
    self.choose.gameObject:SetActive(false)
    self.contractBgTexture = self:FindComponent("ContractBg", UITexture)
    if self.contractBgTexture then
        PictureManager.Instance:SetUI(_ContractBg, self.contractBgTexture)
    end
    self.effectContainer = self:FindGO("EffectContainer")
    self.upgradeBtn = self:FindGO("UpgradeBtn")
    if self.upgradeBtn then
        self:AddClickEvent(self.upgradeBtn,
            function()
                if type(self.data) == "table" and self.data.canUpgradeContract and self.data.petid then
                    FunctionPet.Me():TryContractSkillLevelUp(self.data.petid)
                end
            end)
    end
    self:SetEvent(self.icon.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function PetSkillCell:SetData(data)
    self.data = data
    self:SetSelect(false)
    local sid, skill_sdata = nil
    if type(data) == "number" then
        sid = data
        skill_sdata = Table_Skill[sid]
    elseif type(data) == "table" then
        if data.skillId then
            sid = data.skillId
            skill_sdata = Table_Skill[sid]
        elseif data.staticData then
            skill_sdata = data.staticData
            self.skillStaticData = skill_sdata
            IconManager:SetSkillIcon(data.staticData.Icon, self.icon)
            self.level.text = data.Level
            if self.upgradeBtn then
                self.upgradeBtn:SetActive(false)
            end
            if self.icon then
                self.icon.color = ColorUtil.NGUIWhite
            end
            return
        end
    end
    self.skillStaticData = skill_sdata
    if skill_sdata then
        IconManager:SetSkillIcon(skill_sdata.Icon, self.icon)
        if type(data) ~= "table" or not data.level then
            self.level.text = skill_sdata.Level
        else
            self.level.text = data.level
        end
    end
    if type(data) ~= "table" or not data.skillId then
        if self.upgradeBtn then
            self.upgradeBtn:SetActive(false)
            if self.icon then
                self.icon.color = ColorUtil.NGUIWhite
            end
        end
    else
        if not data.inactive or not self.icon then
            if self.icon then
                self.icon.color = ColorUtil.NGUIWhite
            end
        else
            self.icon.color = ColorUtil.NGUIShaderGray
        end
        if self.lockIcon then
            self.lockIcon:SetActive(data.inactive == true)
        end
        if self.upgradeBtn then
            self.upgradeBtn:SetActive(data.canUpgradeContract == true)
        end
    end
    if not self.contractBgTexture then
        return
    end
    if type(data) ~= "table" or not data.isContract then
        self:Hide(self.contractBgTexture)
    else
        self:Show(self.contractBgTexture)
    end
end

function PetSkillCell:SetSelect(state)
    local gameObject = self.choose.gameObject
    gameObject:SetActive(state == true)
    if not state then
        return
    end
    do
        local skillType = GameConfig.SkillType[self.skillStaticData.SkillType]
        self.choose.CurrentState = skillType.isPassive and 1 or 0
    end
end

function PetSkillCell:PlayResetEffect()
    self:PlayUIEffect(EffectMap.UI.Pet_SkillUp, self.effectContainer, true)
end

local scale = LuaVector3.One()

function PetSkillCell:SetScale(size)
    if self.gameObject then
        LuaVector3.Better_Set(scale, 1, 1, 1)
        LuaVector3.Mul(scale, size)
        self.gameObject.transform.localScale = scale
    end
end

function PetSkillCell:OnCellDestroy()
    if self.contractBgTexture then
        PictureManager.Instance:UnLoadUI(_ContractBg, self.contractBgTexture)
    end
end
