-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EyeLensesCell.txt

local BaseCell = autoImport("BaseCell")
EyeLensesCell = class("EyeLensesCell", BaseCell)
local _shopType, _shopID = nil

function EyeLensesCell:Init()
    _shopType = ShopDressingProxy.Instance.shopType2
    _shopID = ShopDressingProxy.Instance.shopID2
    EyeLensesCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function EyeLensesCell:FindObjs()
    self.empty = self:FindGO("empty")
    self.item = self:FindGO("Item")
    self.chooseImg = self:FindGO("chooseImg")
    self.icon = self:FindComponent("iconColor", UISprite)
    self.lockFlag = self:FindGO("lockFlag")
    self.equiped = self:FindGO("Equiped")
end

function EyeLensesCell:SetChoose(eyeid)
    self.chooseStyleID = eyeid and Table_Eye[eyeid] and Table_Eye[eyeid].StyleID or nil
    self:UpdateChoose()
end

function EyeLensesCell:UpdateChoose()
    self.chooseImg:SetActive(self.eyeID == self.chooseStyleID)
end

local eyeColor = nil

function EyeLensesCell:SetData(data)
    self.data = data
    self.eyeID = nil
    if not data or not data.id then
        self:Hide(self.item)
        self:Hide(self.empty)
    else
        self:Show(self.item)
        self:Hide(self.empty)
        local eyeID = data.goodsID
        if eyeID then
            local csvData = Table_Eye[eyeID]
            if csvData and csvData.Icon then
                self.styleID = eyeID
                self.eyeID = eyeID
                IconManager:SetHairStyleIcon(csvData.Icon, self.icon)
                self.icon:MakePixelPerfect()
                local unlock = ShopDressingProxy.Instance:bActived(eyeID,
                    ShopDressingProxy.DressingType.EYE)
                if unlock then
                    self:Hide(self.lockFlag)
                    self:SetTextureWhite(self.icon.gameObject)
                    local csvColor = csvData.EyeColor
                    if csvColor and 0 < #csvColor then
                        local hasColor = false
                        local TryParseFromNumber, TryParseFromNumber2 = ColorUtil.TryParseFromNumber(csvColor[1])
                        eyeColor = TryParseFromNumber2
                        self.icon.color = eyeColor
                    end
                else
                    self:Show(self.lockFlag)
                    self:SetTextureGrey(self.icon.gameObject)
                end
            end
        end
    end
    self:UpdateChoose()
    self:SetEquiped()
end

function EyeLensesCell:UpdateUnlock()
    if not self.eyeID then
        return
    end
    local unlock = ShopDressingProxy.Instance:bActived(self.eyeID,
        ShopDressingProxy.DressingType.EYE)
    if self.unlock == unlock then
        return
    end
    self.unlock = unlock
    if unlock then
        self:Hide(self.lockFlag)
        self:SetTextureWhite(self.icon.gameObject)
    else
        self:Show(self.lockFlag)
        self:SetTextureGrey(self.icon.gameObject)
    end
end

function EyeLensesCell:SetEquiped()
    if not self.equiped then
        return
    end
    local styleId = self.eyeID and Table_Eye[self.eyeID] and Table_Eye[self.eyeID].StyleID or nil
    do
        local originalEye = ShopDressingProxy.Instance.originalEye
        local originalEyeStyleID = Table_Eye[originalEye].StyleID
        self.equiped:SetActive(styleId == originalEyeStyleID)
    end
end
