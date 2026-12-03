-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LineChartTipCell.txt

local baseCell = autoImport("BaseCell")
LineChartTipCell = class("LineChartTipCell", baseCell)

function LineChartTipCell:Init()
    self:FindObjs()
end

function LineChartTipCell:FindObjs()
    self.label = self.gameObject:GetComponent(UILabel)
end

function LineChartTipCell:SetData(data)
    self.data = data
    if data then
        self.label.text = data
    end
end
