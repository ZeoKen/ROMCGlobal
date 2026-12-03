-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/InheritSkillCostPointAttrDetailCell.txt

InheritSkillCostPointAttrDetailCell = class("InheritSkillCostPointAttrDetailCell", BaseCell)

function InheritSkillCostPointAttrDetailCell:Init()
    self:FindObjs()
end

function InheritSkillCostPointAttrDetailCell:FindObjs()
    self.nameLabel = self:FindComponent("Name", UILabel)
    self.curValueLabel = self:FindComponent("CurValue", UILabel)
    self.nextValueLabel = self:FindComponent("NextValue", UILabel)
end

function InheritSkillCostPointAttrDetailCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.nameLabel.text = data.name
    self.curValueLabel.text = data.curValue
    local gameObject = self.nextValueLabel.gameObject
    gameObject:SetActive(data.nextValue ~= nil)
    if data.nextValue then
        self.nextValueLabel.text = data.nextValue
    end
    do
        local x, y, z = LuaGameObject.GetLocalPositionGO(self.curValueLabel.gameObject)
        x = data.nextValue and -59 or 48
        LuaGameObject.SetLocalPositionGO(self.curValueLabel.gameObject, x, y, z)
    end
end
