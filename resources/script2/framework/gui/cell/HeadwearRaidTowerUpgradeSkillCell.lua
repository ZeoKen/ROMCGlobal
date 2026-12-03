-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HeadwearRaidTowerUpgradeSkillCell.txt

HeadwearRaidTowerUpgradeSkillCell = class("HeadwearRaidTowerUpgradeSkillCell", BaseCell)
local cellPfbName = "PetSkillCell"

function HeadwearRaidTowerUpgradeSkillCell:Init()
    self.skillCellParent = self:FindGO("skillCellParent")
    self.skillDesc = self:FindComponent("skillDesc", UILabel)
    self.skillDescsv = self:FindComponent("skillDescScrollview", UIScrollView)
end

function HeadwearRaidTowerUpgradeSkillCell:SetData(data)
    if self.skillcell then
        self.skillcell:SetData(data)
        self.skillcell.level.text = ""
        self.skillDesc.text = self:GetDesc(data)
        self.skillDescsv:ResetPosition()
        return
    end
    do
        local cellpfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(cellPfbName))
        if cellpfb == nil then
            error("can not find cellpfb" .. cellPfbName)
        end
        cellpfb.transform:SetParent(self.skillCellParent.transform, false)
        self.skillcell = PetSkillCell.new(cellpfb)
        self.skillcell:SetData(data)
        self.skillcell.level.text = ""
        self.skillDesc.text = self:GetDesc(data)
        self.skillDescsv:ResetPosition()
    end
end

function HeadwearRaidTowerUpgradeSkillCell:GetDesc(data)
    local desc = ""
    local config = nil
    data = Table_Skill[data]
    for i = 1, #data.Desc do
        config = data.Desc[i]
        if Table_SkillDesc[config.id] and Table_SkillDesc[config.id].Desc then
            if config.params then
                local value = desc
                local format = string.format(Table_SkillDesc[config.id].Desc, unpack(config.params))
                desc = value .. format .. (i ~= #data.Desc and "\n" or "")
            else
                local value = desc
                local Desc = Table_SkillDesc[config.id].Desc
                desc = value .. Desc .. (i ~= #data.Desc and "\n" or "")
            end
        end
    end
    return desc
end
