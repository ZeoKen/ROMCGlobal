-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/DecomposeItemCell.txt

autoImport("ItemCell")
DecomposeItemCell = class("DecomposeItemCell", ItemCell)

function DecomposeItemCell:Init()
    DecomposeItemCell.super.Init(self)
    self:AddCellClickEvent()
end

function DecomposeItemCell:SetData(data)
    DecomposeItemCell.super.SetData(self, data)
    if not data then
        return
    end
    if not self.numLab then
        self.numLab = self:FindComponent("NumLabel", UILabel)
    end
    if data.minrate or data.maxrate then
        local minrate = data.minrate or 0
        local maxrate = data.maxrate or 0
        self.numLab.text = minrate .. "~" .. maxrate
    else
        self.numLab.text = data.num
    end
end
