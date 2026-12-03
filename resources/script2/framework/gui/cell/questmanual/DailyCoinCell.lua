-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QuestManual/DailyCoinCell.txt

local baseCell = autoImport("BaseCell")
DailyCoinCell = class("DailyCoinCell", baseCell)

function DailyCoinCell:Init()
    self:initView()
end

function DailyCoinCell:initView()
    self.icon = self:FindComponent("Icon", UISprite)
    self.back = self:FindComponent("back", UISprite)
end

function DailyCoinCell:SetData(data)
    self.data = data
    local setSuc
    if data.isShow and not setSuc then
        IconManager:SetItemIcon("item_45001", self.icon)
    end
    self.icon.gameObject:SetActive(data.isShow)
    self.back.gameObject:SetActive(not data.isShow)
end
