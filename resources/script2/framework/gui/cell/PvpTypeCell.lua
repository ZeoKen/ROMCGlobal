-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PvpTypeCell.txt

local baseCell = autoImport("BaseCell")
PvpTypeCell = class("PvpTypeCell", baseCell)

function PvpTypeCell:Init()
    self:FindObj()
    self:AddCellClickEvent()
end

function PvpTypeCell:FindObjs()

end

function PvpTypeCell:SetData(data)

end
