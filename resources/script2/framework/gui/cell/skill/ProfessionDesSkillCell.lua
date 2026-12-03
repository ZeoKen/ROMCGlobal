-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/ProfessionDesSkillCell.txt

local baseCell = autoImport("BaseCell")
ProfessionDesSkillCell = class("ProfessionDesSkillCell", baseCell)

function ProfessionDesSkillCell:Init()
    self:initView()
end

function ProfessionDesSkillCell:initView()
    self.Icon = self:FindChild("Icon"):GetComponent(UISprite)
    self.Name = self:FindChild("Name"):GetComponent(UILabel)
    self.Des = self:FindChild("Des"):GetComponent(UILabel)
end

function ProfessionDesSkillCell:SetData(data)
    local tableData = Table_Skill[tonumber(data)]
    IconManager:SetSkillIconByProfess(tostring(tableData.Icon), self.Icon,
        MyselfProxy.Instance:GetMyProfessionType())
    self.Name.text = tableData.NameZh
    self.Des.text = self:GetDesc(tableData)
end

function ProfessionDesSkillCell:GetDesc(data)
    local desc = ""
    local config = nil
    for i = 1, #data.Desc do
        config = data.Desc[i]
        local value = desc
        local format = string.format(Table_SkillDesc[config.id].Desc, unpack(config.params))
        desc = value .. format .. (i ~= #data.Desc and "\n" or "")
    end
    return desc
end
