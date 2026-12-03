-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecommendEquipCell.txt

local BaseCell = autoImport("BaseCell")
RecommendEquipCell = class("RecommendEquipCell", BaseCell)

function RecommendEquipCell:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function RecommendEquipCell:FindObjs()
    self.item = self:FindGO("ItemCell")
    self.itemCell = ItemCell.new(self.item)
end

function RecommendEquipCell:SetData(data)
    self.data = data
    self.itemCell:SetData(data)
end
