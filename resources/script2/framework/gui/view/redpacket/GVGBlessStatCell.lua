-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RedPacket/GVGBlessStatCell.txt

GVGBlessStatCell = class("GVGBlessStatCell", BaseCell)

function GVGBlessStatCell:Init()
    self:FindObjs()
end

function GVGBlessStatCell:FindObjs()
    self.colider = self.gameObject:GetComponent(BoxCollider)
    self.dataLabel = {}
    self.maxStar = {}
    self.data_cnt = #GvgStatData.SortableKeys
    for i = 1, self.data_cnt do
        self.dataLabel[i] = self:FindComponent("Data" .. i + 1, UILabel)
        self.maxStar[i] = self:FindGO("IsTop" .. i + 1, self.dataLabel.gameObject)
    end
end

function GVGBlessStatCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    for i = 1, self.data_cnt do
        local dataLabel = self.dataLabel[i]
        dataLabel.text = data.GetValueByIndex and data:GetValueByIndex(i) or 0
        local maxStar = self.maxStar[i]
        maxStar:SetActive(data.IsStarByIndex and data:IsStarByIndex(i) or false)
    end
end

function GVGBlessStatCell:SetColider(var)
    self.colider.enabled = var
end
