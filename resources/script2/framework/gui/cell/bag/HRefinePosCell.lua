-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/HRefinePosCell.txt

autoImport("ItemCell")
HRefinePosCell = class("HRefinePosCell", ItemCell)
HRPC_Type_IconMap = { [1] = "121", [5] = "126" }

function HRefinePosCell:Init()
    self.posBg = self:FindComponent("PosBg", UISprite)
    self.icon = self:FindComponent("Icon", UISprite)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self:AddCellClickEvent()
end

function HRefinePosCell:SetData(data)
    self.data = data
    if not data or not data.pos then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)
        local spriteName = "bag_equip_" .. data.pos
        if data.pos == 5 then
            spriteName = "bag_equip_6"
        end
        IconManager:SetUIIcon(spriteName, self.icon)
    end
end

function HRefinePosCell:SetChoose(pos)
    if not self.data or not self.data.pos then
        self.chooseSymbol:SetActive(false)
    else
        self.chooseSymbol:SetActive(self.data.pos == pos)
    end
end
