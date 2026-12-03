-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/StageItemCell.txt

autoImport("BaseItemCell")
StageItemCell = class("StageItemCell", ItemCell)

function StageItemCell:Init()
    self.super.Init(self)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.iconColor = self:FindGO("iconColor"):GetComponent(GradientUISprite)
    self:AddCellClickEvent()
    local longPress = self.gameObject:GetComponent(UILongPress)
    if longPress then
        function longPress.pressEvent(obj, state)
            if self.dType == "hairColor" then
                return
            end
            local data = {
                itemdata = self.data,
                funcConfig = {},
                noSelfClose = false,
                hideGetPath = true
            }
            TipManager.Instance:ShowItemFloatTip(data, self.icon, NGUIUtil.AnchorSide.Left,
                { -250, 0 })
        end
    end
end

function StageItemCell:SetData(data)
    self:SetMydata(data)
    self:UpdateChoose()
    self:SetMainColorPalette(data, self._MainColorPaletteCellPartLoader)
end

function StageItemCell:_MainColorPaletteCellPartLoader()
    local go = self:LoadPreferb_ByFullPath(ResourcePathHelper.UICell("ItemCellParts/ItemCell_MainColorPalette"),
        self.icon.gameObject)
    local ws = UIUtil.GetAllComponentsInChildren(go, UIWidget)
    if not ws then
        return go
    end
    do
        local iconDepth = self.icon.depth
        for i = 1, #ws do
            ws[i].depth = ws[i].depth + iconDepth
        end
    end
    return go
end

function StageItemCell:SetMydata(data)
    self.data = data
    local cellGO = self.item or self.gameObject
    if type(data) ~= "number" then
        if data == nil or data.staticData == nil then
            if self.empty then
                self.empty:SetActive(true)
                if self.empty_hideIcon and self.empty_hideIcon.activeSelf then
                    self.empty_hideIcon:SetActive(false)
                end
            end
            if cellGO then
                cellGO:SetActive(false)
            end
            return
        end
    end
    if cellGO then
        cellGO:SetActive(true)
    end
    if type(data) == "number" then
        self.id = data
        self:Hide(self.icon)
        self:Show(self.iconColor)
        local hairColorData = Table_HairColor[data]
        if not hairColorData then
            return
        end
        do
            local topColor = hairColorData.ColorH
            local buttomColor = hairColorData.ColorD
            if topColor then
                local result, value = ColorUtil.TryParseHexString(topColor)
                if result then
                    self.iconColor.gradientTop = value
                end
            end
            if not buttomColor then
                self.dType = "hairColor"
                return
            end
            local result, value = ColorUtil.TryParseHexString(buttomColor)
            if result then
                self.iconColor.gradientBottom = value
            end
            self.dType = "hairColor"
        end
        return
    end
    if data then
        self.id = data.staticData.id
        self.dType = data.staticData.Type
    end
    if self.icon then
        self.icon.color = LuaGeometry.GetTempColor()
        local setSuc = false
        self:Hide(self.iconColor)
        if self.dType == 821 or self.dType == 822 then
            local hairstyleID = ShopDressingProxy.Instance:GetHairStyleIDByItemID(self.id)
            local hairTableData = Table_HairStyle[hairstyleID]
            if hairTableData and hairTableData.Icon then
                setSuc = IconManager:SetHairStyleIcon(hairTableData.Icon, self.icon)
            end
        elseif self.dType == 823 or self.dType == 824 then
            local csvData = Table_Eye[self.id]
            if csvData and csvData.Icon then
                setSuc = IconManager:SetHairStyleIcon(csvData.Icon, self.icon)
                local csvColor = csvData.EyeColor
                if csvColor and 0 < #csvColor then
                    local hasColor = false
                    local TryParseFromNumber, TryParseFromNumber2 = ColorUtil.TryParseFromNumber(csvColor[1])
                    eyeColor = TryParseFromNumber2
                    self.icon.color = eyeColor
                end
            end
        else
            setSuc = IconManager:SetItemIcon(data.staticData.Icon, self.icon)
            if not setSuc then
                setSuc = IconManager:SetItemIcon("item_45001", self.icon)
                redlog("self.id", self.id)
            end
            self.icon.transform.localScale = LuaGeometry.GetTempVector3(1, 1, 1)
        end
        if setSuc then
            self.icon.gameObject:SetActive(true)
            self.icon:MakePixelPerfect()
            self.icon.transform.localScale = LuaGeometry.GetTempVector3(1, 1, 1)
        else
            self.icon.gameObject:SetActive(false)
        end
    end
    if self.nameLab then
        self.nameLab.text = self.data:GetName()
    end
end

function StageItemCell:SetChooseId(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function StageItemCell:UpdateChoose()
    if not self.chooseSymbol then
        return
    end
    if not self.chooseId or not self.id or self.id ~= self.chooseId then
        self.chooseSymbol:SetActive(false)
    else
        self.chooseSymbol:SetActive(true)
    end
end

function StageItemCell:SetGrey()
    if self.dType == "eyeColor" then
        if self.iconColor then
            self.iconColor.gradientTop = ColorUtil.NGUIBlack
            self.iconColor.gradientBottom = ColorUtil.NGUIWhite
        end
    elseif self.icon then
        self.icon.color = Color(0.00392156862745098, 0.00784313725490196, 0.011764705882352941)
    end
end

function StageItemCell:DeGrey()
    if self.dType == "eyeColor" then
        local hairColorData = Table_HairColor[self.id]
        if hairColorData then
            local topColor = hairColorData.ColorH
            local buttomColor = hairColorData.ColorD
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
    elseif self.dType == 823 or self.dType == 824 then
        local csvData = Table_Eye[self.id]
        if csvData and csvData.Icon then
            local csvColor = csvData.EyeColor
            if csvColor and 0 < #csvColor then
                local hasColor = false
                local TryParseFromNumber, TryParseFromNumber2 = ColorUtil.TryParseFromNumber(csvColor[1])
                eyeColor = TryParseFromNumber2
                self.icon.color = eyeColor
            end
        end
    elseif self.icon then
        self.icon.color = Color(1, 1, 1)
    end
end
