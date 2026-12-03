-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureFoodRecipeCell.txt

local baseCell = autoImport("BaseCell")
AdventureFoodRecipeCell = class("AdventureFoodRecipeCell", baseCell)

function AdventureFoodRecipeCell:Init()
    self:initView()
end

function AdventureFoodRecipeCell:initView()
    self.text = self:FindComponent("text", UILabel)
end

function AdventureFoodRecipeCell:SetData(data)
    local starLv = data.lv
    local num = data.count
    self.text.text = string.format(ZhString.AdventureFoodPage_RecipeCellText, starLv, num)
end
