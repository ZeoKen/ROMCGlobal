-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SaveAttrInfoCell.txt

local baseCell = autoImport("BaseCell")
SaveAttrInfoCell = class("SaveAttrInfoCell", baseCell)

function SaveAttrInfoCell:Init()
    self:initView()
end

function SaveAttrInfoCell:initView()
    self.name = self:FindGO("name"):GetComponent(UILabel)
    self.value = self:FindGO("value"):GetComponent(UILabel)
end

function SaveAttrInfoCell:SetData(data)
    self.name.text = data.name .. ":"
    self.value.text = "[ff8a00]" .. data.value .. "[-]"
end
