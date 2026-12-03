-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HairDyeCell.txt

local baseCell = autoImport("BaseCell")
HairDyeCell = class("HairDyeCell", baseCell)

function HairDyeCell:Init()
    HairDyeCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function HairDyeCell:FindObjs()
    self.empty = self:FindGO("empty")
    self.item = self:FindGO("Item")
    self.iconColor = self:FindGO("iconColor"):GetComponent(UISprite)
    self.iconFrame = self:FindComponent("iconFrame", UISprite, self.iconColor.gameObject)
    self.chooseImg = self:FindGO("chooseImg")
    self.equiped = self:FindGO("Equiped")
end

function HairDyeCell:SetData(data)
    self.data = data
    if self.data then
        self:SetActive(self.item, true)
        self:SetActive(self.empty, false)
        local hairColorData = Table_HairColor[data.hairColorID]
        if hairColorData then
            local color = hairColorData.Color
            if color then
                local result, c = ColorUtil.TryParseHexString(color)
                if result then
                    self.iconColor.color = c
                    self.iconFrame.color = c
                end
            end
        end
    else
        self:SetActive(self.item, false)
        self:SetActive(self.empty, true)
    end
    self.colorId = data and data.hairColorID or nil
    self:SetEquiped()
    self:UpdateChoose()
end

function HairDyeCell:SetChoose(id)
    self.chooseId = id
    self:UpdateChoose()
end

function HairDyeCell:UpdateChoose()
    if not self.data or not self.data.id or self.data.id ~= self.chooseId then
        self.chooseImg:SetActive(false)
    else
        self.chooseImg:SetActive(true)
    end
end

function HairDyeCell:SetEquiped()
    if not self.equiped then
        return
    end
    self.equiped:SetActive(self.colorId == ShopDressingProxy.Instance.originalHairColor)
end
