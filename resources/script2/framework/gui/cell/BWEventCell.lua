-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BWEventCell.txt

local BaseCell = autoImport("BaseCell")
BWEventCell = class("BWEventCell", BaseCell)

function BWEventCell:Init()
    self.symbol = self:FindComponent("Symbol", UISprite)
    self.name = self:FindComponent("Name", UILabel)
    self.progress = self:FindComponent("Progress", UILabel)
    self:AddCellClickEvent()
end

function BWEventCell:SetData(data)
    if data then
        IconManager:SetUIIcon(data:GetSymbol(), self.symbol)
        self.name.text = data:GetName()
        return
    end
    self.gameObject:SetActive(true)
end
