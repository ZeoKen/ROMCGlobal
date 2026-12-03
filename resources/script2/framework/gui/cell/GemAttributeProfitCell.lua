-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GemAttributeProfitCell.txt

GemAttributeProfitCell = class("GemAttributeProfitCell", CoreView)

function GemAttributeProfitCell:ctor(obj)
    GemAttributeProfitCell.super.ctor(self, obj)
    self:Init()
end

function GemAttributeProfitCell:Init()
    self.label = self:FindComponent("Name", UILabel)
    self.valueLabel = self:FindComponent("Value", UILabel)
end

function GemAttributeProfitCell:SetData(nameValueData)
    local flag = nameValueData ~= nil and next(nameValueData) ~= nil
    self.gameObject:SetActive(flag)
    if not flag then
        self.data = nil
        return
    end
    self.data = nameValueData
    self.label.text = nameValueData.name or ""
    self.valueLabel.text = nameValueData.value or ""
end
