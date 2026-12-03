-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureBaseAttrCell.txt

local BaseCell = autoImport("BaseCell")
AdventureBaseAttrCell = class("AdventureBaseAttrCell", BaseCell)

function AdventureBaseAttrCell:Init()
    self:initView()
end

function AdventureBaseAttrCell:initView()
    self.name = self:FindComponent("Name", UILabel)
    self.value = self:FindComponent("Value", UILabel)
end

function AdventureBaseAttrCell:SetData(data)
    self.name.text = data.name
    self.value.text = data.value
end
