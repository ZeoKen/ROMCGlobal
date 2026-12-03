-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ERProfessionCell.txt

local BaseCell = autoImport("BaseCell")
ERProfessionCell = class("ERProfessionCell", BaseCell)

function ERProfessionCell:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function ERProfessionCell:FindObjs()
    self.professionName = self:FindComponent("professionName", UILabel)
end

function ERProfessionCell:SetData(data)
    self.data = data
    self.professionName.text = data.genre
end
