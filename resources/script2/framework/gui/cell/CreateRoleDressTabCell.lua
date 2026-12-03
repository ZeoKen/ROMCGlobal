-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CreateRoleDressTabCell.txt

local baseCell = autoImport("BaseCell")
CreateRoleDressTabCell = class("CreateRoleDressTabCell", baseCell)

function CreateRoleDressTabCell:Init()
    self.arrow = self:FindGO("Arrow")
    self.content = self:FindGO("Content")
end

function CreateRoleDressTabCell:SetData(data)
    self.data = data
end

function CreateRoleDressTabCell:SetSelected(b)

end
