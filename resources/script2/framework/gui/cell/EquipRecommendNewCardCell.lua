-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EquipRecommendNewCardCell.txt

autoImport("BagCardCell")
EquipRecommendNewCardCell = class("EquipRecommendNewCardCell", BagCardCell)

function EquipRecommendNewCardCell:Init()
    EquipRecommendNewCardCell.super.Init(self)
    self:FindObjs()
    LuaGameObject.SetLocalScaleGO(self.gameObject, 0.9, 0.9, 1)
end

function EquipRecommendNewCardCell:FindObjs()
    self:AddCellClickEvent()
    self.widget = self.gameObject:GetComponent(UIWidget)
    self.frequencyLabel = self:FindComponent("frequency", UILabel)
end

function EquipRecommendNewCardCell:SetData(data)
    if not data or data == BagItemEmptyType.Empty then
        EquipRecommendNewCardCell.super.SetData(self, data)
        self.frequencyLabel.text = ""
    else
        EquipRecommendNewCardCell.super.SetData(self, data.itemData)
        if 0 < data.frequency then
            self.frequencyLabel.text = string.format("%d%%", data.frequency / 100)
        else
            self.frequencyLabel.text = ""
        end
    end
end
