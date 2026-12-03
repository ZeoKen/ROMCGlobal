-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CharactorPanel/ProfessionSkillCDCell.txt

autoImport("BaseCDCell")
ProfessionSkillCDCell = class("ProfessionSkillCDCell", BaseCDCell)

function ProfessionSkillCDCell:Init()
    self:SetcdCtl(FunctionCDCommand.Me():GetCDProxy(ShotCutSkillCDRefresher))
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
    self.cdMask = Game.GameObjectUtil:DeepFindChild(self.gameObject, "CDMask"):GetComponent(UISprite)
    self:AddCellClickEvent()
end

function ProfessionSkillCDCell:SetData(obj)
    if not obj then
        return
    end
    self:ResetCdEffect()
    do
        local profession = obj[1]
        self.skillid = obj[2]
        local professionData = Table_Class[profession]
        local professionType = professionData and professionData.Type
            or MyselfProxy.Instance:GetMyProfessionType()
        local skillData = Table_Skill[self.skillid]
        if skillData then
            if profession then
                IconManager:SetSkillIconByProfess(skillData.Icon, self.icon, professionType, true)
            else
                IconManager:SetSkillIcon(skillData.Icon, self.icon)
            end
            self:Show(self.icon.gameObject)
        else
            self.icon.spriteName = nil
            errorLog("can't find skillData in table Skill,Skill id:", obj)
        end
        self.updateCdLb = obj[5]
        self.skillEnable = obj[4]
        if not obj[3] or not obj[4] then
            self:RefreshCD(0)
            self:SetTextureGrey(self.gameObject)
        else
            self.data = obj[3]
            self:TryStartCd()
            self:SetTextureWhite(self.gameObject)
        end
    end
end

function ProfessionSkillCDCell:RefreshCD(f)
    self.cdMask.fillAmount = f
    if not self.updateCdLb then
        return
    end
    if not self.data or not self.skillEnable then
        self.updateCdLb.text = ""
    else
        local curCd = self:GetCD() or 0
        self.updateCdLb.text = curCd <= 0 and ZhString.AdventurePanel_UseEffectSkill_CanUse
            or string.format(ZhString.SkillTip_CDTime.normal, math.ceil(curCd))
    end
end

function ProfessionSkillCDCell:TryStartCd()
    if self.data == nil or self.data.staticData == nil or self.data.shadow then
        self:ResetCdEffect()
    elseif 0 < self:GetCD() then
        self.cdCtrl:Add(self)
    else
        self:ResetCdEffect()
    end
end

function ProfessionSkillCDCell:ResetCdEffect()
    self.cdCtrl:Remove(self)
    self:RefreshCD(0)
end

function ProfessionSkillCDCell:GetCD()
    return self.data and CDProxy.Instance:GetSkillItemDataCD(self.data)
end

function ProfessionSkillCDCell:GetMaxCD()
    if not self.data then
        return
    end
    local cdData = CDProxy.Instance:GetSkillInCD(self.data.sortID)
    local communalData = CDProxy.Instance:GetSkillInCD(CDProxy.CommunalSkillCDSortID)
    if self.data
        and self.data.staticData
        and self.data.staticData.id == Game.Myself.data:GetAttackSkillIDAndLevel() then
        return 1
    end
    if cdData == nil or not cdData.cdMax then
        if communalData then
            return communalData:GetCdMax()
        else
            return 1
        end
    elseif communalData == nil then
        return cdData:GetCdMax()
    else
        return math.max(cdData:GetCdMax(), communalData:GetCdMax())
    end
end

function ProfessionSkillCDCell:ClearCD(f)
    self:RefreshCD(0)
end

function ProfessionSkillCDCell:OnRemove()
    self:ResetCdEffect()
end
