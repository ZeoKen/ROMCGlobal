-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivityIntegrationShopSubView.txt

ActivityIntegrationShopSubView = class("ActivityIntegrationShopSubView", SubView)
autoImport("ActivityIntegrationShopItemCell")
autoImport("NewRechargeGiftTipCell")
autoImport("NewHappyShopBuyItemCell")
local viewPath = ResourcePathHelper.UIView("ActivityIntegrationShopSubView")
local picIns = PictureManager.Instance
local tempVector3 = LuaVector3.Zero()
local coinPackageCheck = nil

local function GetCoinPackageCheck()
    if not coinPackageCheck then
        coinPackageCheck = { BagProxy.BagType.MainBag, BagProxy.BagType.Wallet }
    end
    return coinPackageCheck
end

function ActivityIntegrationShopSubView:Init()
    if self.inited then
        return
    end
    self:FindObjs()
    self:AddViewEvts()
    self:AddMapEvts()
    self:InitDatas()
    self.inited = true
end

function ActivityIntegrationShopSubView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container, true)
    obj.name = "ActivityIntegrationShopSubView"
end

function ActivityIntegrationShopSubView:FindObjs()
    self:LoadSubView()
    self.gameObject = self:FindGO("ActivityIntegrationShopSubView")
    self.titleLabel = self:FindGO("TitleLabel", self.gameObject):GetComponent(UILabel)
    self.timeLabel = self:FindGO("TimeLabel", self.gameObject):GetComponent(UILabel)
    self.helpBtn = self:FindGO("HelpBtn", self.gameObject)
    self.shopScrollView = self:FindGO("ShopScrollView", self.gameObject):GetComponent(UIScrollView)
    self.shopGrid = self:FindGO("Grid", self.gameObject):GetComponent(UIGrid)
    self:CreateShopListCtrl()
    self.goGachaCoinBalance = self:FindGO("GachaCoinBalance", self.gameObject)
    self.goLabGachaCoinBalance = self:FindGO("Lab", self.goGachaCoinBalance)
    self.labGachaCoinBalance = self.goLabGachaCoinBalance:GetComponent(UILabel)
    self.spGachaCoin = self:FindGO("Icon", self.goGachaCoinBalance):GetComponent(UISprite)
    self.goGachaCoinBalance2 = self:FindGO("GachaCoinBalance2", self.gameObject)
    self.goLabGachaCoinBalance2 = self:FindGO("Lab", self.goGachaCoinBalance2)
    self.labGachaCoinBalance2 = self.goLabGachaCoinBalance2:GetComponent(UILabel)
    self.spGachaCoin2 = self:FindGO("Icon", self.goGachaCoinBalance2):GetComponent(UISprite)
    self.goBGGachaCoinBalance = self:FindGO("BG", self.goGachaCoinBalance)
    self.goBGGachaCoinBalance2 = self:FindGO("BG", self.goGachaCoinBalance2)
    self.uiCamera = NGUIUtil:GetCameraByLayername("UI")
    self:InitBuyItemCell()
    self:InitGiftItemCell()
end

function ActivityIntegrationShopSubView:GetShopCellClass()
    return ActivityIntegrationShopItemCell
end

function ActivityIntegrationShopSubView:GetShopCellPrefab()
    return "NewRechargeCommonGoodsCellType2"
end

function ActivityIntegrationShopSubView:CreateShopListCtrl()
    if self.shopListCtrl then
        self.shopListCtrl:Destroy()
        self.shopListCtrl = nil
    end
    self.shopListCtrl = UIGridListCtrl.new(self.shopGrid, self:GetShopCellClass(),
        self:GetShopCellPrefab())
    self.shopListCtrl:SetAddCellHandler(self.HandleAddShopItemCell, self)
    self.shopListCtrl:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
end

function ActivityIntegrationShopSubView:AddViewEvts()
    self:AddClickEvent(self.helpBtn,
        function()
            self.container:HandleClickHelpBtn(self.staticData.HelpID)
        end)
    if self.goBGGachaCoinBalance then
        NGUITools.AddWidgetCollider(self.goBGGachaCoinBalance)
        self:AddClickEvent(self.goBGGachaCoinBalance,
            function()
                self:ShowCoinItemTip(self.shopItemID,
                    self.goBGGachaCoinBalance:GetComponent(UIWidget) or self.spGachaCoin)
            end)
    end
    if self.goBGGachaCoinBalance2 then
        NGUITools.AddWidgetCollider(self.goBGGachaCoinBalance2)
        self:AddClickEvent(self.goBGGachaCoinBalance2,
            function()
                self:ShowCoinItemTip(self.shopItemID2,
                    self.goBGGachaCoinBalance2:GetComponent(UIWidget) or self.spGachaCoin2)
            end)
    end
    self:AddListenEvt(ServiceEvent.ItemGetCountItemCmd, self.RecvItemGetCount)
end

function ActivityIntegrationShopSubView:RecvItemGetCount(note)
    if self.buyCell and note and note.data then
        self.buyCell:SetItemGetCount(note.data)
    end
end

function ActivityIntegrationShopSubView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.SessionShopBuyShopItem, self.RecvQueryShopConfig)
    self:AddListenEvt(ServiceEvent.SessionShopShopDataUpdateCmd, self.RecvQueryShopConfig)
    self:AddListenEvt(ServiceEvent.SessionShopUpdateShopConfigCmd, self.RecvQueryShopConfig)
    self:AddListenEvt(ServiceEvent.SessionShopQueryShopConfigCmd, self.RecvQueryShopConfig)
    self:AddListenEvt(ServiceEvent.UserEventQueryChargeCnt, self.RecvQueryShopConfig)
    self:AddListenEvt(MyselfEvent.MyDataChange, self.UpdateBalance)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateBalance)
    self:AddListenEvt(ServiceEvent.NUserUpdateShopGotItem, self.UpdateBalance)
end

function ActivityIntegrationShopSubView:HandleAddShopItemCell(cell)
    if cell and cell.SetBuyLimitFirst then
        cell:SetBuyLimitFirst(true)
    end
end

function ActivityIntegrationShopSubView:InitDatas()

end

function ActivityIntegrationShopSubView:LoadCellPfb(cName)
    local cellpfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(cName))
    if cellpfb == nil then
        error("can not find cellpfb" .. cName)
    end
    cellpfb.transform:SetParent(self.gameObject.transform, false)
    return cellpfb
end

function ActivityIntegrationShopSubView:RefreshPage(id)
    self.titleLabel.text = self.staticData.TitleName
    local helpID = self.staticData.HelpID
    self.helpBtn:SetActive(helpID ~= nil)
    local isTF = EnvChannel.IsTFBranch()
    local duration = isTF and self.staticData.TFDuration or self.staticData.Duration
    if duration then
        self.startTime = duration[1] and KFCARCameraProxy.Instance:GetSelfCustomDate(duration[1])
        self.endTime = duration[2] and KFCARCameraProxy.Instance:GetSelfCustomDate(duration[2])
    else
        local startTime, endTime = LoopActIntegrationProxy.Instance:GetActivityTime(self.staticData)
        self.endTime = endTime
        self.startTime = startTime
    end
    self.timeLabel.gameObject:SetActive(true)
    TimeTickManager.Me():ClearTick(self, 1)
    TimeTickManager.Me():CreateTick(0, 10000, self.UpdateLeftTime, self)
    if self.shopItemID then
        local itemData = Table_Item[self.shopItemID]
        IconManager:SetItemIcon(itemData.Icon, self.spGachaCoin)
    end
    self.goGachaCoinBalance2:SetActive(self.shopItemID2 ~= nil)
    if self.shopItemID2 then
        local itemData = Table_Item[self.shopItemID2]
        IconManager:SetItemIcon(itemData.Icon, self.spGachaCoin2)
    end
    self:UpdateBalance()
    self:UpdateShopInfo()
end

function ActivityIntegrationShopSubView:UpdateLeftTime()
    if self.endTime then
        local leftTime = self.endTime - ServerTime.CurServerTime() / 1000
        if 0 < leftTime then
            local day, hour, min, sec = ClientTimeUtil.FormatTimeBySec(leftTime)
            if 0 < day then
                timeText = string.format(ZhString.PlayerTip_ExpireTime, day)
                self.timeLabel.text = timeText .. ZhString.PlayerTip_Day
            else
                timeText = string.format("%02d:%02d:%02d", hour, min, sec)
                self.timeLabel.text = string.format(ZhString.PlayerTip_ExpireTime, timeText)
            end
        else
            TimeTickManager.Me():ClearTick(self, 1)
            self.timeLabel.gameObject:SetActive(false)
        end
    else
        TimeTickManager.Me():ClearTick(self, 1)
        self.timeLabel.gameObject:SetActive(false)
    end
end

function ActivityIntegrationShopSubView:RecvQueryShopConfig(note)
    self:UpdateShopInfo()
end

function ActivityIntegrationShopSubView:GetShopItemSortPriority(item)
    return nil
end

function ActivityIntegrationShopSubView:UpdateShopInfo()
    if self.shopItems then
        TableUtility.ArrayClear(self.shopItems)
    else
        self.shopItems = {}
    end
    if self.depositIDs and 0 < #self.depositIDs then
        for i = 1, #self.depositIDs do
            if ShopProxy.Instance:GetDepositItemCanBuy(self.depositIDs[i]) then
                local info = NewRechargeProxy.Ins:GenerateDepositGoodsInfo(self.depositIDs[i])
                local tempData = {
                    depositID = self.depositIDs[i],
                    info = info,
                    ShopOrder = self.depositIDs[i],
                    id = self.depositIDs[i]
                }
                TableUtility.ArrayPushBack(self.shopItems, tempData)
            end
        end
    end
    local shopData = ShopProxy.Instance:GetShopDataByTypeId(self.shopType, self.shopId)
    local _HappyShopProxy
    if not shopData then
        _HappyShopProxy = HappyShopProxy.Instance
        table.sort(self.shopItems,
            function(l, r)
                local lPriority = self:GetShopItemSortPriority(l)
                local rPriority = self:GetShopItemSortPriority(r)
                if not lPriority or not rPriority or lPriority == rPriority then
                    local l_DepositID = l.depositID or 999
                    local r_DepositID = r.depositID or 999
                    local lCanByCount = 999
                    local rCanByCount = 999
                    if l.depositID then
                        lCanByCount = l.info:IsSoldOut() and 0 or 999
                    else
                        local canBuyCount = _HappyShopProxy:GetCanBuyCount(l)
                        lCanByCount = canBuyCount or 999
                    end
                    if r.depositID then
                        rCanByCount = r.info:IsSoldOut() and 0 or 999
                    else
                        local canBuyCount = _HappyShopProxy:GetCanBuyCount(r)
                        rCanByCount = canBuyCount or 999
                    end
                    if not lCanByCount or not rCanByCount then
                        if l_DepositID == r_DepositID then
                            return
                        end
                        return l_DepositID < r_DepositID
                    elseif not (0 < lCanByCount) or not (0 < rCanByCount) then
                        return rCanByCount < lCanByCount
                    elseif l_DepositID == r_DepositID then
                        if l.ShopOrder == r.ShopOrder then
                            return l.id < r.id
                        else
                            return l.ShopOrder < r.ShopOrder
                        end
                    else
                        return l_DepositID < r_DepositID
                    end
                else
                    return rPriority < lPriority
                end
            end)
        self.shopListCtrl:ResetDatas(self.shopItems)
        self.shopScrollView:ResetPosition()
        return
    end
    do
        local config = shopData:GetGoods()
        for k, v in pairs(config) do
            TableUtility.ArrayPushBack(self.shopItems, v)
        end
        _HappyShopProxy = HappyShopProxy.Instance
        table.sort(self.shopItems,
            function(l, r)
                local lPriority = self:GetShopItemSortPriority(l)
                local rPriority = self:GetShopItemSortPriority(r)
                if not lPriority or not rPriority or lPriority == rPriority then
                    local l_DepositID = l.depositID or 999
                    local r_DepositID = r.depositID or 999
                    local lCanByCount = 999
                    local rCanByCount = 999
                    if l.depositID then
                        lCanByCount = l.info:IsSoldOut() and 0 or 999
                    else
                        local canBuyCount = _HappyShopProxy:GetCanBuyCount(l)
                        lCanByCount = canBuyCount or 999
                    end
                    if r.depositID then
                        rCanByCount = r.info:IsSoldOut() and 0 or 999
                    else
                        local canBuyCount = _HappyShopProxy:GetCanBuyCount(r)
                        rCanByCount = canBuyCount or 999
                    end
                    if not lCanByCount or not rCanByCount then
                        if l_DepositID == r_DepositID then
                            return
                        end
                        return l_DepositID < r_DepositID
                    elseif not (0 < lCanByCount) or not (0 < rCanByCount) then
                        return rCanByCount < lCanByCount
                    elseif l_DepositID == r_DepositID then
                        if l.ShopOrder == r.ShopOrder then
                            return l.id < r.id
                        else
                            return l.ShopOrder < r.ShopOrder
                        end
                    else
                        return l_DepositID < r_DepositID
                    end
                else
                    return rPriority < lPriority
                end
            end)
        self.shopListCtrl:ResetDatas(self.shopItems)
        self.shopScrollView:ResetPosition()
    end
end

function ActivityIntegrationShopSubView:InitBuyItemCell()
    local go = self:LoadCellPfb("NewHappyShopBuyItemCell")
    self.buyCell = NewHappyShopBuyItemCell.new(go)
    self.buyCell:AddEventListener(ItemTipEvent.ClickItemUrl, self.OnClickItemUrl, self)
    self.buyCell:AddCloseWhenClickOtherPlaceCallBack(self)
    self.CloseWhenClickOtherPlace = self.buyCell.closeWhenClickOtherPlace
    self.buyCell.gameObject:SetActive(false)
end

function ActivityIntegrationShopSubView:InitGiftItemCell()
    local go = self:LoadCellPfb("NewRechargeGiftTipCell")
    self.giftCell = NewRechargeGiftTipCell.new(go)
    self.giftCell:AddEventListener(ItemTipEvent.ClickItemUrl, self.OnClickItemUrl, self)
    self.giftCell.gameObject:SetActive(false)
end

function ActivityIntegrationShopSubView:HandleClickItem(cellctl)
    if self.currentItem ~= cellctl then
        if self.currentItem then

        end
        self.currentItem = cellctl
    end
    local data = cellctl.data
    if not data or not data.depositID then
        self:HandleClickShopItem(cellctl)
    else
        self:HandleClickDepositItem(cellctl)
    end
end

function ActivityIntegrationShopSubView:HandleClickDepositItem(cellctl)
    local depositID = cellctl.depositID
    local info = cellctl.data and cellctl.data.info

    local function cbfunc(count)
        local leftTime = self.endTime - ServerTime.CurServerTime() / 1000
        if 0 < leftTime then
            self:PurchaseDeposit(count)
        end
    end

    local function m_funcRmbBuy(count)
        if BranchMgr.IsJapan() or BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
            self:Invoke_DepositConfirmPanel(cbfunc)
        else
            cbfunc(count)
        end
    end

    local tbItem = Table_Item[info.itemID]
    if tbItem == nil or tbItem.ItemShow == nil or not (0 < tbItem.ItemShow) then
        self.buyCell.gameObject:SetActive(true)
        self:UpdateBuyItemInfo(info, m_funcRmbBuy)
    else
        self.giftCell.gameObject:SetActive(true)
        self.giftCell:SetData(info, m_funcRmbBuy)
    end
end

function ActivityIntegrationShopSubView:PurchaseDeposit(count)
    if not self.currentItem then
        return
    end
    local depositInfo = self.currentItem.data and self.currentItem.data.info
    local productConf = depositInfo.productConf
    local productID
    if depositInfo then
        productID = depositInfo.productConf
        if productID then
            productID = depositInfo.productConf.ProductID
        end
    else
        productID = depositInfo
    end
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
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPaySuccess, " .. str_result2)
            local currency = productConf and productConf.Rmb or 0
            ChargeComfirmPanel:ReduceLeft(tonumber(currency))
            EventManager.Me():PassEvent(ChargeLimitPanel.RefreshZenyCell)
            LogUtility.Warning("OnPaySuccess")
            NewRechargeProxy.CDeposit:SetFPRFlag2(productConf.id)
            xdlog(NewRechargeProxy.CDeposit:IsFPR(productID))
            EventManager.Me():PassEvent(ChargeLimitPanel.RefreshZenyCell)
            NewRechargeProxy.Instance:CallClientPayLog(113)
        end
        callbacks[2] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPayFail, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[3] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPayTimeout, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[4] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPayCancel, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[5] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPayProductIllegal, " .. strResult)
            PurchaseDeltaTimeLimit.Instance():End(productID)
        end
        callbacks[6] = function(str_result)
            local strResult = str_result or "nil"
            LogUtility.Info("NewRechargeRecommendTShopGoodsCell:OnPayPaying, " .. strResult)
        end
        FuncPurchase.Instance():Purchase(productConf.id, callbacks, count)
        local interval = GameConfig.PurchaseMonthlyVIP.interval / 1000
        PurchaseDeltaTimeLimit.Instance():Start(productID, interval)
        return true
    end
    MsgManager.ShowMsgByID(49)
end

function ActivityIntegrationShopSubView:Invoke_DepositConfirmPanel(cb)
    local depositInfo = self.currentItem.data and self.currentItem.data.info
    local productConf = depositInfo.productConf
    local productID = depositInfo and depositInfo.productConf and depositInfo.productConf.ProductID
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
        if BranchMgr.IsKorea() then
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

function ActivityIntegrationShopSubView:HandleClickShopItem(cellctl)
    local id = cellctl and cellctl.data and cellctl.data.id
    local data = ShopProxy.Instance:GetShopItemDataByTypeId(self.shopType, self.shopId, id)
    local go = cellctl.gameObject
    if self.selectGo == go then
        self.selectGo = nil
        return
    end
    self.selectGo = go
    if not data then
        return
    end
    if data:GetLock() then
        FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID, true)
        self.buyCell.gameObject:SetActive(false)
        return
    end
    do
        local _HappyShopProxy = HappyShopProxy
        local config = Table_NpcFunction[_HappyShopProxy.Instance:GetShopType()]
        if config ~= nil
            and config.Parama.Source == _HappyShopProxy.SourceType.Guild
            and not GuildProxy.Instance:CanIDoAuthority(GuildAuthorityMap.Shop) then
            MsgManager.ShowMsgByID(3808)
            self.buyCell.gameObject:SetActive(false)
            return
        end
        if not HappyShopProxy.Instance:isGuildMaterialType() then
            HappyShopProxy.Instance:SetSelectId(id)
            self:UpdateBuyItemInfo(data)
            return
        end
        local npcdata = HappyShopProxy.Instance:GetNPC()
        if npcdata then
            self:CameraReset()
            self:CameraFocusAndRotateTo(npcdata.assetRole.completeTransform,
                CameraConfig.GuildMaterial_Choose_ViewPort,
                CameraConfig.GuildMaterial_Choose_Rotation)
        end
        HappyShopProxy.Instance:SetSelectId(id)
        self:UpdateBuyItemInfo(data)
    end
end

function ActivityIntegrationShopSubView:GetScreenTouchedPos()
    local positionX, positionY, positionZ = LuaGameObject.GetMousePosition()
    LuaVector3.Better_Set(tempVector3, positionX, positionY, positionZ)
    if UIUtil.IsScreenPosValid(positionX, positionY) then
        positionX, positionY, positionZ = LuaGameObject.ScreenToWorldPointByVector3(self.uiCamera,
            tempVector3)
        LuaVector3.Better_Set(tempVector3, positionX, positionY, positionZ)
        local InverseTransformPointByVector3, InverseTransformPointByVector32, InverseTransformPointByVector33 = LuaGameObject.InverseTransformPointByVector3(self.gameObject.transform,
            tempVector3)
        positionY = InverseTransformPointByVector32
        positionX = InverseTransformPointByVector3
        return positionX, positionY
    end
    LogUtility.Error(string.format("HarpView MousePosition is Invalid! x: %s, y: %s", positionX,
        positionY))
    return 0, 0
end

function ActivityIntegrationShopSubView:UpdateBuyItemInfo(data, funcBuy)
    if data then
        local itemType = data.itemtype
        local positionX, positionY = self:GetScreenTouchedPos()
        if 0 < positionX then
            self.buyCell:updateLocalPostion(-217)
        else
            self.buyCell:updateLocalPostion(300)
        end
        self.buyCell:SetData(data, funcBuy);
        ((TipsView.Me())):HideCurrent()
    else
        self.buyCell.gameObject:SetActive(false)
    end
end

local itemClickUrlTipData = {}

function ActivityIntegrationShopSubView:OnClickItemUrl(id)
    if not next(itemClickUrlTipData) then
        itemClickUrlTipData.itemdata = ItemData.new()
    end
    itemClickUrlTipData.itemdata:ResetData("itemClickUrl", id)

    function itemClickUrlTipData.clickItemUrlCallback(tip, itemid)
        TipManager.Instance:CloseTip()
        itemClickUrlTipData.itemdata:ResetData("itemClickUrl", itemid)
        self:ShowClickItemUrlTip(itemClickUrlTipData)
    end

    self:ShowClickItemUrlTip(itemClickUrlTipData)
end

local clickItemUrlTipOffset = { 196, 0 }

function ActivityIntegrationShopSubView:ShowClickItemUrlTip(data)
    local tip = self:ShowItemTip(data, self.buyCell.bg, NGUIUtil.AnchorSide.Right,
        clickItemUrlTipOffset)
    if tip then
        tip:AddEventListener(ItemTipEvent.ShowFashionPreview, self.OnTipFashionPreviewShow, self)
        tip:AddEventListener(FashionPreviewEvent.Close, self.OnTipFashionPreviewClose, self)
    end
end

function ActivityIntegrationShopSubView:ShowCoinItemTip(shopItemID, stick)
    if not shopItemID or not Table_Item[shopItemID] then
        return
    end
    local tipData = { itemdata = ItemData.new("activityShopCoin", shopItemID) }
    self:ShowItemTip(tipData, stick, NGUIUtil.AnchorSide.Left, { -200, -10 })
end

function ActivityIntegrationShopSubView:OnTipFashionPreviewShow(preview)
    self.CloseWhenClickOtherPlace:AddTarget(preview.gameObject.transform)
end

function ActivityIntegrationShopSubView:OnTipFashionPreviewClose()
    self.CloseWhenClickOtherPlace:ReCalculateBound()
end

function ActivityIntegrationShopSubView:UpdateBalance()
    local coinNum = BagProxy.Instance:GetItemNumByStaticID(self.shopItemID, GetCoinPackageCheck())
    local milCommaBalance = FunctionNewRecharge.FormatMilComma(coinNum)
    if milCommaBalance then
        self.labGachaCoinBalance.text = milCommaBalance
    end
    if not self.shopItemID2 then
        return
    end
    coinNum = BagProxy.Instance:GetItemNumByStaticID(self.shopItemID2, GetCoinPackageCheck())
    local FormatMilComma = FunctionNewRecharge.FormatMilComma(coinNum)
    milCommaBalance = FormatMilComma or 0
    if milCommaBalance then
        self.labGachaCoinBalance2.text = milCommaBalance
    end
end

function ActivityIntegrationShopSubView:OnEnter(id)
    self.staticData = Table_ActivityIntegration[id] or Table_ActivityNew[id]
    if not self.staticData then
        redlog("Table_ActivityIntegration或Table_ActivityNew缺少配置", id)
        return
    end
    local params = self.staticData.Params or self.staticData.Misc
    self.shopType = params and params.ShopType and params.ShopType or self.staticData.ShopType
    self.shopId = params and params.ShopId and params.ShopId or self.staticData.ShopId
    self.shopItemID = params and params.ShopItemID or 151
    self.shopItemID2 = params and params.ShopItemID2
    local depositIDs = params and params.DepositIDs
    if self.depositIDs then
        TableUtility.ArrayClear(self.depositIDs)
    else
        self.depositIDs = {}
    end
    if depositIDs and 0 < #depositIDs then
        TableUtility.ArrayShallowCopy(self.depositIDs, depositIDs)
        ServiceUserEventProxy.Instance:CallQueryChargeCnt()
    end
    ShopProxy.Instance:CallQueryShopConfig(self.shopType, self.shopId)
    HappyShopProxy.Instance:InitShop(nil, self.shopId, self.shopType)
    self:RefreshPage(id)
    ActivityIntegrationShopSubView.super.OnEnter(self)
end

function ActivityIntegrationShopSubView:OnExit()
    TimeTickManager.Me():ClearTick(self)
    ActivityIntegrationShopSubView.super.OnExit(self)
end
