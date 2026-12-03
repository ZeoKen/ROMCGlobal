-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureProfessionCell.txt

local baseCell = autoImport("BaseCell")
AdventureProfessionCell = class("AdventureProfessionCell", baseCell)

function AdventureProfessionCell:Init()
    self:initView()
end

function AdventureProfessionCell:initView()
    self.icon = self:FindGO("icon"):GetComponent(UISprite)
    self.level = self:FindGO("level"):GetComponent(UILabel)
end

function AdventureProfessionCell:SetData(data)
    IconManager:SetNewProfessionIcon(data.professionData.icon, self.icon)
    self.level.text = data:GetLevelText()
end
