-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EyeLensesCombineItemCell.txt

autoImport("DressingCombineItemCell")
autoImport("EyeLensesCell")
local baseCell = autoImport("BaseCell")
EyeLensesCombineItemCell = class("EyeLensesCombineItemCell", DressingCombineItemCell)

function EyeLensesCombineItemCell:FindObjs()
    self.childrenObjs = {}
    local go = nil
    for i = 1, self.childNum do
        go = self:FindChild("EyeLensesCell" .. i)
        self.childrenObjs[i] = EyeLensesCell.new(go)
    end
end
