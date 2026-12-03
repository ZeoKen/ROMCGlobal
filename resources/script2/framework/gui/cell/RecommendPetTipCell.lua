-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecommendPetTipCell.txt

local BaseCell = autoImport("BaseCell")
RecommendPetTipCell = class("RecommendPetTipCell", BaseCell)

function RecommendPetTipCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
    self.descLab = self:FindComponent("Desc", UILabel)
    self.table = self.gameObject:GetComponent(UITable)
end

function RecommendPetTipCell:SetData(data)
    self.conditionID = data
    if not self.conditionID then
        return
    end
    do
        local staticData = Table_Pet_AdventureCond[self.conditionID]
        if not staticData then
            self.table:Reposition()
            self.table.repositionNow = true
            return
        end
        local Instance = OverSea.LangManager.Instance()
        local desc = Instance:GetLangByKey(staticData.Desc or "") or ""
        local typeId = staticData.TypeID
        if "Race" == typeId then
            self.descLab.text = desc
            IconManager:SetUIIcon(staticData.Icon, self.icon)
        elseif "Nature" == typeId then
            self.descLab.text = desc
            IconManager:SetUIIcon(staticData.Icon, self.icon)
        elseif "Friendly" == typeId then
            local friendly = staticData.Param[1]
            self.descLab.text = string.format(desc, friendly)
            IconManager:SetUIIcon(staticData.Icon, self.icon)
        elseif "Skill" == typeId then
            local skillID = staticData.Param[1]
            skillID = skillID * 1000 + 1
            local limit = staticData.Param[2]
            local skillName = Table_Skill[skillID].NameZh
            self.descLab.text = string.format(desc, limit, skillName)
            IconManager:SetSkillIcon(staticData.Icon, self.icon)
        elseif "PetID" == typeId then
            if 1 < #staticData.Param then
                local Instance2 = OverSea.LangManager.Instance()
                local typeName = Instance2:GetLangByKey(staticData.Type or "") or ""
                self.descLab.text = string.format(desc, typeName)
            elseif string.find(desc, "%%s") then
                local petName = Table_Monster[ staticData.Param[1] ].NameZh
                self.descLab.text = string.format(desc, petName)
            else
                self.descLab.text = desc
            end
            IconManager:SetFaceIcon(staticData.Icon, self.icon)
        elseif "PvpPet" == typeId then
            self.descLab.text = desc
            IconManager:SetUIIcon(staticData.Icon, self.icon)
        end
        self.table:Reposition()
        self.table.repositionNow = true
    end
end
