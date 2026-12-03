-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/SkillSubSelectMountCell.txt

autoImport("SkillSubCell")
SkillSubSelectMountCell = class("SkillSubSelectMountCell", SkillSubCell)

function SkillSubSelectMountCell:UpdateCell(data)
    local itemData = BagProxy.Instance:GetItemByGuid(data)
    if itemData == nil then
        return
    end
    IconManager:SetItemIcon(GameConfig.Pet.PetMountIcon[itemData.staticData.id]
            or itemData.staticData.Icon,
        self.icon)
end
