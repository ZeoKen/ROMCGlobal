-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BFSecretContentCell.txt

local BaseCell = autoImport("BaseCell")
BFSecretContentCell = class("BFSecretContentCell", BaseCell)

function BFSecretContentCell:Init()
    self:FindObjs()
end

function BFSecretContentCell:FindObjs()
    self.num = self:FindComponent("Num", UILabel)
    self.content = self:FindComponent("Content", UILabel)
end

function BFSecretContentCell:SetData(data)
    self.num.text = data.id
    self.content.text = data.content
end
