-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/PetResetSkillItemCell.txt

local BaseCell = autoImport("BaseCell")
PetResetSkillItemCell = class("PetResetSkillItemCell", BaseCell)

function PetResetSkillItemCell:Init()
    self.name = self:FindComponent("name", UILabel)
    self.num = self:FindComponent("num", UILabel)
    self.icon = self:FindComponent("Icon", UISprite)
    self:AddCellClickEvent()
end

function PetResetSkillItemCell:SetData(data)
    self.data = data
    if data == nil then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)
        PetResetSkillItemCell.super.SetData(self, data)
        if data.id == "Reset_Grey" then
            self.icon.color = ColorUtil.NGUIShaderGray
            self.num.text = "[c][ff0000]1[-][/c]"
        else
            self.icon.color = ColorUtil.NGUIWhite
            self.num.text = 1
        end
        self.name.text = data.staticData.NameZh
        IconManager:SetItemIcon(data.staticData.Icon, self.icon)
    end
end
