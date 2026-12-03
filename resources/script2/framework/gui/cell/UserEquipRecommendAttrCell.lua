-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/UserEquipRecommendAttrCell.txt

UserEquipRecommendAttrCell = class("UserEquipRecommendAttrCell", BaseCell)

function UserEquipRecommendAttrCell:Init()
    self:FindObjs()
end

function UserEquipRecommendAttrCell:FindObjs()
    self.nameLabel = self:FindComponent("name", UILabel)
    self.valueLabel = self:FindComponent("value", UILabel)
end

function UserEquipRecommendAttrCell:SetData(data)
    if not data then
        return
    end
    do
        local prop = data.prop
        local value = data.value
        if not prop or not value then
            return
        end
        self.nameLabel.text = prop.propVO.displayName
        if prop.propVO.IsClientPercent then
            value = string.format("%s%%", value * 100)
        else
            value = math.floor(value)
        end
        self.valueLabel.text = value
    end
end
