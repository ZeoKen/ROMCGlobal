-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DyeHairCombineItemCell.txt

autoImport("DressingCombineItemCell")
autoImport("HairDyeCell")
local baseCell = autoImport("BaseCell")
DyeHairCombineItemCell = class("DyeHairCombineItemCell", DressingCombineItemCell)

function DyeHairCombineItemCell:FindObjs()
    self.childrenObjs = {}
    local go = nil
    for i = 1, self.childNum do
        go = self:FindChild("HairDyeCell" .. i)
        self.childrenObjs[i] = HairDyeCell.new(go)
    end
end
