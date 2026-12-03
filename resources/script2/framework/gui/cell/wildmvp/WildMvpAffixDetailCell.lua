-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WildMvp/WildMvpAffixDetailCell.txt

local BaseCell = autoImport("BaseCell")
WildMvpAffixDetailCell = class("WildMvpAffixDetailCell", BaseCell)

function WildMvpAffixDetailCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
    self.title = self:FindComponent("Title", UILabel)
    self.desc = self:FindComponent("Desc", UILabel)
end

function WildMvpAffixDetailCell:SetData(data)
    self.data = data
    if not data or not data.staticData then
        return
    end
    do
        local staticData = data.staticData
        self.title.text = staticData.Name or ""
        self.desc.text = staticData.Desc or ""
        NGUITools.UpdateWidgetCollider(self.desc.gameObject)
        if staticData.Icon then
            IconManager:SetSkillIcon(staticData.Icon, self.icon)
            self.icon:SetMaskPath(UIMaskConfig.SkillMask)
            self.icon.OpenMask = true
            self.icon.OpenCompress = true
        end
    end
end
