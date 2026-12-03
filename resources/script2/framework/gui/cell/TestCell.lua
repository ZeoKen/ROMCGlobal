-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TestCell.txt

local baseCell = import(".BaseCell")
local TestCell = class("TestCell", baseCell)

function TestCell:Init()

end

function TestCell:SetData(obj)
    local c1 = Game.GameObjectUtil:DeepFindChild(obj, "cell1")
    local testLab = c1.transform:Find("Label")
    local lab = testLab.gameObject:GetComponent(UILabel)
    lab.text = tostring(self.data)
end

return TestCell
