-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/DecomposeItemNewCell.txt

autoImport("ItemNewCell")
DecomposeItemNewCell = class("DecomposeItemNewCell", ItemNewCell)

function DecomposeItemNewCell:Init()
    DecomposeItemNewCell.super.Init(self)
    self:AddCellClickEvent()
end

function DecomposeItemNewCell:SetData(data)
    DecomposeItemNewCell.super.SetData(self, data)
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
