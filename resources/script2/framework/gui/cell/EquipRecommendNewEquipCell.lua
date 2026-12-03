-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EquipRecommendNewEquipCell.txt

autoImport("BagItemCell")
EquipRecommendNewEquipCell = class("EquipRecommendNewEquipCell", BagItemCell)

function EquipRecommendNewEquipCell:Init()
    EquipRecommendNewEquipCell.super.Init(self)
    self:FindObjs()
    LuaGameObject.SetLocalScaleGO(self.gameObject, 0.9, 0.9, 1)
end

function EquipRecommendNewEquipCell:FindObjs()
    self:AddCellClickEvent()
    self.widget = self.gameObject:GetComponent(UIWidget)
    self.frequencyLabel = self:FindComponent("frequency", UILabel)
end

function EquipRecommendNewEquipCell:SetData(data)
    if not data or data == BagItemEmptyType.Empty then
        EquipRecommendNewEquipCell.super.SetData(self, data)
        self.frequencyLabel.text = ""
    else
        EquipRecommendNewEquipCell.super.SetData(self, data.itemData)
        self:SetInvalid(false)
        if 0 < data.frequency then
            self.frequencyLabel.text = string.format("%d%%", data.frequency / 100)
        else
            self.frequencyLabel.text = ""
        end
    end
end
