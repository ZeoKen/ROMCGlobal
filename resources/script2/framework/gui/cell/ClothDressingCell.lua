-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ClothDressingCell.txt

local BaseCell = autoImport("BaseCell")
ClothDressingCell = class("ClothDressingCell", BaseCell)
local _shopType, _shopID = nil

function ClothDressingCell:Init()
    _shopType = ShopDressingProxy.Instance.shopType
    _shopID = ShopDressingProxy.Instance.shopID
    ClothDressingCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function ClothDressingCell:FindObjs()
    self.empty = self:FindGO("empty")
    self.item = self:FindGO("Item")
    self.chooseImg = self:FindGO("chooseImg")
    self.lockFlag = self:FindGO("lockFlag")
    self.iconColor = self:FindGO("iconColor"):GetComponent(GradientUISprite)
end

function ClothDressingCell:SetChoose(id)
    self.chooseId = id
    self:UpdateChoose()
end

function ClothDressingCell:UpdateChoose()
    if not self.data or not self.data.id or self.data.id ~= self.chooseId then
        self.chooseImg:SetActive(false)
    else
        self.chooseImg:SetActive(true)
    end
end

function ClothDressingCell:SetData(data)
    self.data = data
    if not data or not data.id then
        self:Hide(self.item)
        self:Show(self.empty)
    else
        self:Show(self.item)
        self:Hide(self.empty)
        local tableData = ShopProxy.Instance:GetShopItemDataByTypeId(_shopType, _shopID, data.id)
        if nil ~= tableData then
            local clothColorID = tableData.clothColorID
            local csvData = clothColorID and Table_Couture[clothColorID]
            if csvData then
                local unlock = 0 == data.MenuID or FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID)
                self.lockFlag:SetActive(not unlock)
                local topColor = csvData.ColorH
                local buttomColor = csvData.ColorD
                if topColor then
                    local result, value = ColorUtil.TryParseHexString(topColor)
                    if result then
                        self.iconColor.gradientTop = value
                    end
                end
                if buttomColor then
                    local result, value = ColorUtil.TryParseHexString(buttomColor)
                    if result then
                        self.iconColor.gradientBottom = value
                    end
                end
            end
        end
        self:UpdateChoose()
    end
end
