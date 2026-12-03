-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallCatchUpShopCell.txt

autoImport("BaseCell")
autoImport("NewRechargeDepositGoodsData")
RecallCatchUpShopCell = class("RecallCatchUpShopCell", BaseCell)
RecallCatchUpShopCell.depositSprite = "mall_bg_07"
local tempV3 = LuaVector3()

function RecallCatchUpShopCell:Init()
    RecallCatchUpShopCell.super.Init(self)
    self:AddCellClickEvent()
    self.name = self:FindGO("Title"):GetComponent(UILabel)
    self.count = self:FindGO("Count"):GetComponent(UILabel)
    self.itemicon = self:FindGO("Icon"):GetComponent(UISprite)
    self.priceBtn = self:FindGO("PriceBtn")
    self.priceSprite = self.priceBtn:GetComponent(UISprite)
    self.priceLabel = self:FindComponent("Price", UILabel)
    self.priceIcon = self:FindComponent("PriceIcon", UISprite)
    self.pricePos = self:FindGO("PricePosHolder")
    self.desMark = self:FindGO("DesMark")
    self.desc = self:FindComponent("Des", UILabel)
    self.mask = self:FindGO("Mask")
    self.limit = self:FindGO("Limit"):GetComponent(UILabel)
    self.soldOutLabel = self:FindGO("SoldOutLabel"):GetComponent(UILabel)
    self:AddClickEvent(self.priceBtn,
        function()
            if not self:CheckValidTime() then
                return
            end
            if self.leftCount and 0 < self.leftCount then
                self:Purchase()
            end
        end)
    self:AddClickEvent(self.itemicon.gameObject,
        function()
            local sdata = {
                itemdata = ItemData.new("recallcatchupitem", self.itemid),
                funcConfig = {},
                callback = callback
            }
            TipManager.Instance:ShowItemFloatTip(sdata, stick, NGUIUtil.AnchorSide.Left, { -220, 0 })
        end)
end

function RecallCatchUpShopCell:CheckValidTime()
    return true
end

function RecallCatchUpShopCell:SetData(data)
    self.data = data
    self.depositData = nil
    self.shopItemData = data and data.shopItemData
    if not data then
        return
    end
    if self.shopItemData then
        self:SetShopData(data)
    else
        self:SetDepositData(data)
    end
end

function RecallCatchUpShopCell:Purchase()
    if self.shopItemData then
        self:Purchase_Shop()
    else
        self:Purchase_Deposit()
    end
end

function RecallCatchUpShopCell:Purchase_Deposit()
    self:RequestQueryChargeVirgin()
    local couldPurchaseWithActivity = true

    local function doPurchase()
        if self:Exec_Deposit_Purchase() then
            self.isActivity = couldPurchaseWithActivity
        end
    end

    if BranchMgr.IsJapan() or BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
        self:Invoke_DepositConfirmPanel(doPurchase)
    else
        doPurchase()
    end
end

function RecallCatchUpShopCell:RequestQueryChargeVirgin()
    ServiceSessionSocialityProxy.Instance:CallQueryChargeVirginCmd()
end

function RecallCatchUpShopCell:Exec_Deposit_Purchase()
    local productConf = self.depositData.productConf
    local productID = productConf.ProductID
    if ApplicationInfo.IsPcWebPay() then
        if productConf.PcEnable == 1 then
            MsgManager.ConfirmMsgByID(43467,
                function()
                    ApplicationInfo.OpenPCRechargeUrl()
                end,
                nil, nil, nil)
        else
            MsgManager.ShowMsgByID(43466)
        end
        return
    end
    if PurchaseDeltaTimeLimit.Instance():IsEnd(productID) then
        local callbacks = {}
        callbacks[1] = function(str_result)
            local str_result2 = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPaySuccess, " .. str_result2)
            if not BranchMgr.IsJapan() then
                EventManager.Me():PassEvent(ChargeLimitPanel.RefreshZenyCell)
                return
            end
            local currency = productConf and productConf.Rmb or 0
            ChargeComfirmPanel:ReduceLeft(tonumber(currency))
            EventManager.Me():PassEvent(ChargeLimitPanel.RefreshZenyCell)
            LogUtility.Warning("OnPaySuccess")
            NewRechargeProxy.CDeposit:SetFPRFlag2(productID)
            xdlog(NewRechargeProxy.CDeposit:IsFPR(productID))
            EventManager.Me():PassEvent(ChargeLimitPanel.RefreshZenyCell)
        end
        callbacks[2] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPayFail, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[3] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPayTimeout, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[4] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPayCancel, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[5] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPayFail_NoProduct, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[6] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("RecallCatchUpShopCell:OnPayPaying, " .. strResult)
        end
        FuncPurchase.Instance():Purchase(productConf.id, callbacks)
        local interval = GameConfig.PurchaseMonthlyVIP.interval / 1000
        PurchaseDeltaTimeLimit.Instance():Start(productID, interval)
        return true
    end
    MsgManager.ShowMsgByID(49)
    return false
end

function RecallCatchUpShopCell:Invoke_DepositConfirmPanel(cb)
    local depositInfo = self.depositData
    local productConf = depositInfo and depositInfo.productConf
    local productID = productConf and productConf.ProductID
    if not productID then
        return
    end
    do
        local productName = OverSea.LangManager.Instance():GetLangByKey(Table_Item[productConf.ItemId].NameZh)
        local productPrice = productConf.Rmb
        local productCount = productConf.Count
        local currencyType = productConf.CurrencyType
        local productDesc = OverSea.LangManager.Instance():GetLangByKey(Table_Deposit[productConf.id].Desc)
        local productD = " [0075BCFF]" .. productCount .. "[-] " .. productName
        if BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
            productD = " [0075BCFF]" .. productDesc .. "[-] "
        end
        OverseaHostHelper:FeedXDConfirm(string.format("[262626FF]" .. ZhString.ShopConfirmTitle
                    .. "[-]",
                productD, currencyType, FunctionNewRecharge.FormatMilComma(productPrice)),
            ZhString.ShopConfirmDes, productName, productPrice,
            function()
                if cb then
                    cb()
                end
            end)
    end
end

function RecallCatchUpShopCell:GetDepositID()
    return self.data and self.data.depositID or nil
end

function RecallCatchUpShopCell:GetIndex()
    return self.data and self.data.index or nil
end

function RecallCatchUpShopCell:SetDepositData(data)
    self.depositData = NewRechargeDepositGoodsData.new()
    self.depositData:ResetData(data.depositID)
    self.itemid = self.depositData.productConf.ItemId
    local item = Table_Item[self.itemid]
    if item then
        IconManager:SetItemIcon(item.Icon, self.itemicon)
        self.name.text = item.NameZh
        self.itemicon:MakePixelPerfect()
    end
    local extraDes = self.depositData.productConf.ExtraDes
    if not extraDes or extraDes == "" then
        self.desMark:SetActive(false)
    else
        self.desMark:SetActive(true)
        self.desc.text = extraDes
    end
    self.count.text = "x " .. tostring(self.depositData.productConf.Count)
    local purchasedTimes = self.depositData.purchaseTimes or 0
    local purchaseLimitTimes = self.depositData.purchaseLimit_N or 0
    self.leftCount = purchaseLimitTimes - purchasedTimes
    self.limit.gameObject:SetActive(true)
    self.limit.text = string.format(ZhString.NoviceShop_BuyLimit, purchasedTimes, purchaseLimitTimes)
    self.mask:SetActive(self.leftCount < purchaseLimitTimes)
    local gameObject = self.soldOutLabel.gameObject
    gameObject:SetActive(self.leftCount <= 0)
    self.pricePos:SetActive(0 < self.leftCount)
    self.priceIcon.gameObject:SetActive(false)
    self.priceSprite.spriteName = self.depositSprite
    self.priceLabel.text = self.depositData.productConf.priceStr
        or self.depositData.productConf.CurrencyType
            .. FunctionNewRecharge.FormatMilComma(self.depositData.productConf.Rmb)
    local lLen = self.priceIcon.gameObject.activeSelf and self.priceIcon.width or 0
    local rLen = self.priceLabel.width
    self.pricePos.transform.localPosition = LuaGeometry.GetTempVector3(lLen / 2 - rLen / 2, 0, 0)
end

function RecallCatchUpShopCell:SetShopData(data)
    local shopItemData = self.shopItemData
    self.itemid = shopItemData.goodsID
    local item = Table_Item[self.itemid]
    if item then
        IconManager:SetItemIcon(item.Icon, self.itemicon)
        self.name.text = item.NameZh
        self.itemicon:MakePixelPerfect()
    end
    self.desMark:SetActive(false)
    self.count.text = "x " .. tostring(shopItemData.goodsCount or 1)
    local canBuyCount = HappyShopProxy.Instance:GetCanBuyCount(shopItemData)
    self.leftCount = canBuyCount or 1
    local isSaleOut = not not (canBuyCount and canBuyCount <= 0)
    local gameObject = self.limit.gameObject
    gameObject:SetActive(canBuyCount ~= nil)
    if canBuyCount ~= nil then
        local limit = self.limit
        local format = string.format
        local NewRecharge_BuyLimit_Acc_Ever = ZhString.NewRecharge_BuyLimit_Acc_Ever
        local num = (shopItemData.LimitNum or 0) - canBuyCount
        limit.text = format(NewRecharge_BuyLimit_Acc_Ever, num, shopItemData.LimitNum or 0)
    end
    self.mask:SetActive(isSaleOut)
    self.soldOutLabel.gameObject:SetActive(isSaleOut)
    self.pricePos:SetActive(not isSaleOut)
    local moneyItem = Table_Item[shopItemData.ItemID]
    local gameObject2 = self.priceIcon.gameObject
    gameObject2:SetActive(moneyItem ~= nil)
    if moneyItem then
        IconManager:SetItemIcon(moneyItem.Icon, self.priceIcon)
        self.priceIcon:ResetAndUpdateAnchors()
    end
    self.priceLabel.text = StringUtil.NumThousandFormat(shopItemData.ItemCount or 0)
    local lLen = self.priceIcon.gameObject.activeSelf and self.priceIcon.width or 0
    local rLen = self.priceLabel.width
    self.pricePos.transform.localPosition = LuaGeometry.GetTempVector3(lLen / 2 - rLen / 2, 0, 0)
end

function RecallCatchUpShopCell:Purchase_Shop()
    if not self.data or not self.shopItemData then
        return
    end
    HappyShopProxy.Instance:InitShop(nil, self.data.shopID or RecallCatchUpProxy.ShopID,
        self.data.shopType or RecallCatchUpProxy.ShopType)
    HappyShopProxy.Instance:SetSelectId(self.shopItemData.id)
    HappyShopProxy.Instance:BuyItemByShopItemData(self.shopItemData, 1)
end
