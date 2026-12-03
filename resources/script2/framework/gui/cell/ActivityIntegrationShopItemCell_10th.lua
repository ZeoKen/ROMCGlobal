-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ActivityIntegrationShopItemCell_10th.txt

autoImport("NewRechargePrototypeGoodsCell")
autoImport("NewRechargeNormalTShopGoodsCell")
autoImport("NewRechargeShopGoodsData")
ActivityIntegrationShopItemCell_10th = class("ActivityIntegrationShopItemCell_10th",
    NewRechargeNormalTShopGoodsCell)
local SoldOutTickId = 1002
local SoldOutTickInterval = 60000

function ActivityIntegrationShopItemCell_10th:FindObjs()
    NewRechargeNormalTShopGoodsCell.FindObjs(self)
    self.u_newInstockMark = self:FindGO("NewInstockMark", self.gameObject)
    local labelGO = self:FindGO("BuyCountLimitLabel")
    self.buyCountLimitLabel = labelGO and labelGO:GetComponent(UILabel)
    if self.buyCountLimitLabel then
        self.buyCountLimitLabel.gameObject:SetActive(false)
    end
    self.soldOutLabel = self:FindSoldOutLabel()
    if self.soldOutLabel then
        self.soldOutDefaultText = self.soldOutLabel.text
    end
    if self.u_itemPricePH then
        local pos = self.u_itemPricePH.transform.localPosition
        self.u_itemPricePHOriginPos = { x = pos.x, y = pos.y, z = pos.z }
    end
end

function ActivityIntegrationShopItemCell_10th:FindSoldOutLabel()
    if self.soldOutLabel == nil then
        local labelGO = nil
        if self.u_soldOutMark then
            labelGO = self:FindGO("uiTxtOut", self.u_soldOutMark)
        end
        if not labelGO then
            labelGO = self:FindGO("uiTxtOut")
        end
        self.soldOutLabel = labelGO and labelGO:GetComponent(UILabel) or false
        if self.soldOutLabel and self.soldOutLabel.supportEncoding ~= nil then
            self.soldOutLabel.supportEncoding = true
        end
        return self.soldOutLabel or nil
    else
        return self.soldOutLabel or nil
    end
end

function ActivityIntegrationShopItemCell_10th:GetGoodsType()
    if not self.data or not self.data.confType then
        return NewRechargePrototypeGoodsCell.GoodsTypeEnum.Shop
    else
        return self.data.confType
    end
end

function ActivityIntegrationShopItemCell_10th:SetData(data)
    if self.u_newInstockMark then
        self.u_newInstockMark:SetActive(false)
    end
    if data and data.depositID then
        self.depositID = data.depositID
        self.shopItemData = nil
        NewRechargeNormalTShopGoodsCell.SetData(self,
            {
                confType = NewRechargePrototypeGoodsCell.GoodsTypeEnum.Deposit,
                ShopID = data.depositID,
                depositID = data.depositID,
                info = data.info
            })
        return
    end
    local shopItemData = self:GetShopItemDataFromCellData(data)
    self.depositID = nil
    if shopItemData then
        self.shopItemData = shopItemData
        local displayData = {
            confType = NewRechargePrototypeGoodsCell.GoodsTypeEnum.Shop,
            shopItemData = shopItemData
        }
        self:ApplyShopShowData(displayData, shopItemData.id)
        NewRechargeNormalTShopGoodsCell.SetData(self, displayData)
        return
    end
    if self.buyCountLimitLabel then
        self.buyCountLimitLabel.gameObject:SetActive(false)
    end
end

function ActivityIntegrationShopItemCell_10th:GetShopItemDataFromCellData(data)
    if not data then
        return nil
    end
    if data.shopItemData then
        return data.shopItemData
    end
    if not data.isGoodData or not data.id then
        return nil
    else
        return data
    end
end

function ActivityIntegrationShopItemCell_10th:ApplyShopShowData(displayData, shopID)
    if not Table_ShopShow or not shopID then
        return
    end
    for _, shopShowData in pairs(Table_ShopShow) do
        if shopShowData.ShopID == shopID then
            displayData.Picture = shopShowData.Picture
            displayData.IconScale = shopShowData.IconScale
            displayData.SuperValue = shopShowData.SuperValue
            displayData.IconTip = shopShowData.IconTip
            break
        end
    end
end

function ActivityIntegrationShopItemCell_10th:SetData_Shop()
    local shopItemData = self.shopItemData
    if not shopItemData or not shopItemData.goodsID then
        self.info = { itemConf = nil, shopItemData = shopItemData }
        self.shopGoodsInfo = self.info
        return
    end
    if not self.info or self.info.class ~= NewRechargeShopGoodsData then
        self.info = NewRechargeShopGoodsData.new()
    end
    self.info:ResetData(shopItemData)
    self.info.isDeposit = false
    self.shopGoodsInfo = self.info
end

function ActivityIntegrationShopItemCell_10th:SetCell_Shop()
    if self.u_itemPriceIcon then
        self.u_itemPriceIcon.gameObject:SetActive(true)
    end
    if self.u_itemPricePH then
        self.u_itemPricePH:SetActive(true)
        local originPos = self.u_itemPricePHOriginPos
        if originPos then
            self.u_itemPricePH.transform.localPosition = LuaGeometry.GetTempVector3(originPos.x,
                originPos.y, originPos.z)
        end
    end
    if self.u_itemPrice then
        self.u_itemPrice.alpha = 1
    end
    if self.u_itemPriceIcon then
        self.u_itemPriceIcon.alpha = 1
    end
    NewRechargeNormalTShopGoodsCell.SetCell_Shop(self)
    if not self.u_newInstockMark then
        self:UpdateBuyLimitLabel()
        self:RefreshSoldOutText()
        return
    end
    self.u_newInstockMark:SetActive(self.shopItemData ~= nil
        and self.shopItemData.annivNewInstock == true)
    self:UpdateBuyLimitLabel()
    self:RefreshSoldOutText()
end

function ActivityIntegrationShopItemCell_10th:SetData_Deposit()
    self.info = self.data and self.data.info
end

function ActivityIntegrationShopItemCell_10th:SetCell_Deposit()
    local info = self.info
    if not info or not info.productConf then
        return
    end
    self:StopSoldOutTick()
    if self.SetAlpha then
        self:SetAlpha(1)
    end
    if self.u_itemPrice then
        self.u_itemPrice.alpha = 1
    end
    if self.u_itemPriceIcon then
        self.u_itemPriceIcon.alpha = 1
    end
    if self.u_itemOriPrice then
        self.u_itemOriPrice.alpha = 1
    end
    if self.u_discountMark then
        self.u_discountMark:SetActive(false)
    end
    if self.u_newMark then
        self.u_newMark:SetActive(false)
    end
    if self.u_desMark then
        self.u_desMark:SetActive(false)
    end
    if self.u_itemOriPrice then
        self.u_itemOriPrice.gameObject:SetActive(false)
    end
    local itemData = Table_Item[info.productConf.ItemId]
    if itemData then
        IconManager:SetItemIcon(itemData.Icon, self.u_spItemIcon)
        self.u_spItemIcon:MakePixelPerfect()
        self.u_labProductName.text = itemData.NameZh
    end
    self.u_labProductNum.text = ""
    self.u_itemPrice.text = info.productConf.priceStr
        or info.productConf.CurrencyType .. " "
            .. FunctionNewRecharge.FormatMilComma(info.productConf.Rmb)
    self.u_itemPricePH.transform.localPosition = LuaGeometry.GetTempVector3(-16.7, 0, 0)
    self.u_itemPriceIcon.gameObject:SetActive(false)
    self.u_itemPriceIcon:ResetAndUpdateAnchors()
    local purchasedTimes = info.purchaseTimes or 0
    local purchaseLimitTimes = info.purchaseLimit_N or 0
    local formatString = info.purchaseLimitStr
    if self.buyCountLimitLabel then
        local showLimit = formatString ~= nil
            and 0 < purchaseLimitTimes
            and purchaseLimitTimes < 9999
        self.buyCountLimitLabel.gameObject:SetActive(showLimit)
        if showLimit then
            self.buyCountLimitLabel.text = string.format(formatString, purchasedTimes,
                purchaseLimitTimes)
        end
    end
    self.isForbidPurchase = 0 < purchaseLimitTimes and purchaseLimitTimes <= purchasedTimes
    local isSaleOut = info:IsSoldOut()
    self.u_soldOutMark:SetActive(isSaleOut)
    self.u_itemPricePH:SetActive(not isSaleOut)
    local soldOutLabel = self:FindSoldOutLabel()
    if soldOutLabel and self.soldOutDefaultText then
        soldOutLabel.text = self.soldOutDefaultText
    end
    if not self.m_goSuperValue then
        return
    end
    self.m_goSuperValue.gameObject:SetActive(false)
    local pairs2 = pairs
    local value = Table_ShopShow or {}
    for _, shopShowData in pairs2(value) do
        if shopShowData.ShopID == self.data.depositID then
            if shopShowData.SuperValue then
                self.m_goSuperValue.gameObject:SetActive(true)
                self.m_uiTxtSuperValueNum.text = shopShowData.SuperValue .. "%"
                break
            else
                break
            end
        end
    end
end

function ActivityIntegrationShopItemCell_10th:Purchase_Deposit()
    self:PassEvent(MouseEvent.MouseClick, self)
end

function ActivityIntegrationShopItemCell_10th:UpdateSoldOutText()
    local data = self.info and self.info.shopItemData
    self:UpdateBuyLimitLabel()
    local label = self:FindSoldOutLabel()
    if not label then
        return
    end
    local tip = HappyShopProxy.Instance:GetItemRestockTip(data)
    label.text = tip or self.soldOutDefaultText or label.text
end

function ActivityIntegrationShopItemCell_10th:RefreshSoldOutText()
    self:UpdateSoldOutText()
    self:StopSoldOutTick()
    local label = self:FindSoldOutLabel()
    if not label or Slua.IsNull(label) then
        return
    end
    if HappyShopProxy.Instance:GetItemRestockTip(self.info and self.info.shopItemData) then
        TimeTickManager.Me():CreateTick(0, SoldOutTickInterval, self.UpdateSoldOutText, self,
            SoldOutTickId)
    end
end

function ActivityIntegrationShopItemCell_10th:StopSoldOutTick()
    TimeTickManager.Me():ClearTick(self, SoldOutTickId)
end

function ActivityIntegrationShopItemCell_10th:OnCellDestroy()
    self:StopSoldOutTick()
    NewRechargeNormalTShopGoodsCell.OnCellDestroy(self)
end

function ActivityIntegrationShopItemCell_10th:GetAccPeriodLimit(data)
    if not data then
        return nil
    end
    local accMax = data.accMaxBuyLimitNum or 0
    if accMax <= 0 then
        return nil
    end
    if data:CheckLimitType(HappyShopProxy.LimitType.AccWeek) then
        local AccWeek = HappyShopProxy.LimitType.AccWeek
        return AccWeek, data.accAreadyBuyCount or 0, accMax
    end
    if not data:CheckLimitType(HappyShopProxy.LimitType.AccMonth) then
        return nil
    end
    local AccMonth = HappyShopProxy.LimitType.AccMonth
    return AccMonth, data.accAreadyBuyCount or 0, accMax
end

function ActivityIntegrationShopItemCell_10th:ResolveBuyLimit()
    local data = self.info and self.info.shopItemData
    if not data then
        return nil
    end
    local tierEntry = data.GetCurTimeLimitEntry and data:GetCurTimeLimitEntry()
    if not tierEntry or not (0 < tierEntry.limitNum) then
        local accLimitType, accBought, accMax = self:GetAccPeriodLimit(data)
        if accLimitType then
            return NewRechargeShopGoodsData.GetLimitStr()[accLimitType], accBought, accMax
        end
        local canBuyCount, limitType = HappyShopProxy.Instance:GetCanBuyCount(data)
        if canBuyCount == nil or limitType == nil then
            return nil
        end
        local max = data.maxlimitnum and 0 < data.maxlimitnum and data.maxlimitnum
            or data.LimitNum
            or 0
        if max <= 0 then
            return nil
        end
        local bought = max - canBuyCount
        if bought < 0 then
            bought = 0
        end
        return NewRechargeShopGoodsData.GetLimitStr()[limitType], bought, max
    end
    local remain = HappyShopProxy.Instance:GetCanBuyCount(data) or 0
    return ZhString.NewRecharge_BuyLimit_Acc_Ever, tierEntry.limitNum - remain, tierEntry.limitNum
end

function ActivityIntegrationShopItemCell_10th:UpdateBuyLimitLabel()
    if not self.buyCountLimitLabel then
        return
    end
    if self.u_itemOriPrice and self.u_itemOriPrice.gameObject.activeSelf then
        self.buyCountLimitLabel.gameObject:SetActive(false)
        return
    end
    local limitStr, bought, max = self:ResolveBuyLimit()
    if not limitStr or not max or max <= 0 then
        self.buyCountLimitLabel.gameObject:SetActive(false)
        return
    end
    self.buyCountLimitLabel.gameObject:SetActive(true)
    self.buyCountLimitLabel.text = string.format(limitStr, bought, max)
end
