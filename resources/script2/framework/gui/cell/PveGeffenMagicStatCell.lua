-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PveGeffenMagicStatCell.txt

local BaseCell = autoImport("BaseCell")
PveGeffenMagicStatCell = class("PveGeffenMagicStatCell", BaseCell)

function PveGeffenMagicStatCell:Init()
    self.nameLab = self:FindComponent("Name", UILabel)
    self.valueLab = self:FindComponent("Value", UILabel)
    self.scoreLab = self:FindComponent("Score", UILabel)
    self.titleIcon = self:FindComponent("TitleIcon", UISprite)
end

function PveGeffenMagicStatCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.nameLab.text = data.desc
    if not data.atlas or not data.icon then
        self:Hide(self.titleIcon)
    else
        self:Show(self.titleIcon)
        self.titleIcon.atlas = RO.AtlasMap.GetAtlas(data.atlas)
        self.titleIcon.spriteName = data.icon
        self.titleIcon:MakePixelPerfect()
    end
    self.scoreLab.text = data.score
    self.valueLab.text = data.value or ""
end
