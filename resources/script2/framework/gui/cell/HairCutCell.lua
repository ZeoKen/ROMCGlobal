-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HairCutCell.txt

local BaseCell = autoImport("BaseCell")
HairCutCell = class("HairCutCell", BaseCell)
local _shopType, _shopID = nil

function HairCutCell:Init()
    _shopType = ShopDressingProxy.Instance.shopType
    _shopID = ShopDressingProxy.Instance.shopID
    HairCutCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function HairCutCell:FindObjs()
    self.empty = self:FindGO("empty")
    self.item = self:FindGO("Item")
    self.chooseImg = self:FindGO("chooseImg")
    self.icon = self:FindComponent("icon", UISprite)
    self.lockFlag = self:FindGO("lockFlag")
    self.equiped = self:FindGO("Equiped")
end

function HairCutCell:SetChoose(id)
    self.chooseId = id
    self:UpdateChoose()
end

function HairCutCell:UpdateChoose()
    if not self.data or not self.data.id or self.data.id ~= self.chooseId then
        self.chooseImg:SetActive(false)
    else
        self.chooseImg:SetActive(true)
    end
end

function HairCutCell:SetData(data)
    self.data = data
    if not data or not data.id then
        self:Hide(self.item)
        self:Show(self.empty)
        return
    end
    self:Show(self.item)
    self:Hide(self.empty)
    do
        local tableData = ShopProxy.Instance:GetShopItemDataByTypeId(_shopType, _shopID, data.id)
        if nil == tableData or not tableData.goodsID then
            self:UpdateChoose()
            return
        end
        local hairstyleID = ShopDressingProxy.Instance:GetHairStyleIDByItemID(tableData.goodsID)
        if nil == hairstyleID then
            return
        end
        self.hairstyleID = hairstyleID
        self:UpdateUnlock()
        local hairTableData = Table_HairStyle[hairstyleID]
        self:SetEquiped()
        local success
        if not hairTableData or not hairTableData.Icon or success then

        end
        self:UpdateChoose()
    end
end

function HairCutCell:UpdateUnlock()
    if not self.hairstyleID then
        return
    end
    local unlock = ShopDressingProxy.Instance:bActived(self.hairstyleID,
        ShopDressingProxy.DressingType.HAIR)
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

function HairCutCell:SetEquiped()
    if not self.equiped then
        return
    end
    self.equiped:SetActive(self.hairstyleID == ShopDressingProxy.Instance.originalHair)
end
