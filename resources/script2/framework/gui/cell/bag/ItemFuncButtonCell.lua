-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/ItemFuncButtonCell.txt

local BaseCell = autoImport("BaseCell")
ItemFuncButtonCell = class("ItemFuncButtonCell", BaseCell)

function ItemFuncButtonCell:Init()
    self.bg = self:FindComponent("Background", UILabel)
    self.label = self:FindComponent("Label", UILabel)
    self:AddCellClickEvent()
end

function ItemFuncButtonCell:SetData(data)
    if not data then
        return
    end
    self.data = data
    if data.name then
        self.label.text = tostring(data.name)
    end
end
