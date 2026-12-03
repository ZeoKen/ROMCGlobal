-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallContractSelectCell.txt

local baseCell = autoImport("BaseCell")
RecallContractSelectCell = class("RecallContractSelectCell", baseCell)

function RecallContractSelectCell:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function RecallContractSelectCell:FindObjs()
    self.name = self:FindGO("Name"):GetComponent(UILabel)
end

function RecallContractSelectCell:SetData(data)
    self.data = data
    self.gameObject:SetActive(data ~= nil)
    if data then
        self.name.text = data:GetName()
    end
end
