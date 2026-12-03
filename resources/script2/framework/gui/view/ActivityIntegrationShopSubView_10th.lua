-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivityIntegrationShopSubView_10th.txt

autoImport("ActivityIntegrationShopSubView")
autoImport("ActivityIntegrationShopItemCell_10th")
ActivityIntegrationShopSubView_10th = class("ActivityIntegrationShopSubView_10th",
    ActivityIntegrationShopSubView)

function ActivityIntegrationShopSubView_10th:FindObjs()
    ActivityIntegrationShopSubView_10th.super.FindObjs(self)
    if self.buyCell and self.buyCell.SetShowLimitAlways then
        self.buyCell:SetShowLimitAlways(true)
    end
end

function ActivityIntegrationShopSubView_10th:GetShopCellClass()
    return ActivityIntegrationShopItemCell_10th
end

function ActivityIntegrationShopSubView_10th:CreateShopListCtrl()
    ActivityIntegrationShopSubView_10th.super.CreateShopListCtrl(self)
    if self.shopListCtrl then
        self.shopListCtrl:AddEventListener(NewRechargeEvent.GoodsCell_ShowShopItemPurchaseDetail,
            self.ShowShopItemPurchaseDetail, self)
        self.shopListCtrl:AddEventListener(NewRechargeEvent.GoodsCell_ShowTip, self.ShowGoodsItemTip,
            self)
    end
end

function ActivityIntegrationShopSubView_10th:ShowShopItemPurchaseDetail(data)
    local shopItemData = data and data.info
    if shopItemData then
        self:HandleClickShopItem(shopItemData)
        return
    else
        return
    end
end

function ActivityIntegrationShopSubView_10th:HandleClickShopItem(param)
    local shopItemData = param
    if param and param.gameObject and param.data then
        if self.selectGo == param.gameObject then
            self.selectGo = nil
            self:HidePurchaseCell()
            return
        end
        self.selectGo = param.gameObject
        local shopItemData2 = param.data.shopItemData
        shopItemData = shopItemData2 or param.data
    end
    if not shopItemData or not shopItemData.id then
        return
    end
    local id = shopItemData.id
    local data = ShopProxy.Instance:GetShopItemDataByTypeId(self.shopType, self.shopId, id)
    if not data then
        return
    end
    if data:GetLock() then
        FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID, true)
        self:HidePurchaseCell()
        return
    end
    local _HappyShopProxy = HappyShopProxy
    local config = Table_NpcFunction[_HappyShopProxy.Instance:GetShopType()]
    if config == nil
        or not config.Parama
        or config.Parama.Source ~= _HappyShopProxy.SourceType.Guild
        or GuildProxy.Instance:CanIDoAuthority(GuildAuthorityMap.Shop) then
        HappyShopProxy.Instance:SetSelectId(id)
        self:ShowPurchaseCell(data)
        return
    end
    MsgManager.ShowMsgByID(3808)
    self:HidePurchaseCell()
end

function ActivityIntegrationShopSubView_10th:HidePurchaseCell()
    if self.buyCell then
        self.buyCell.gameObject:SetActive(false)
    end
    if self.giftCell then
        self.giftCell.gameObject:SetActive(false)
    end
end

function ActivityIntegrationShopSubView_10th:ShowPurchaseCell(data)
    local tbItem = Table_Item[data.goodsID]
    if tbItem and tbItem.ItemShow and 0 < tbItem.ItemShow and self.giftCell then
        self.buyCell.gameObject:SetActive(false)
        self.giftCell.gameObject:SetActive(true)
        self.giftCell:SetData(data);
        ((TipsView.Me())):HideCurrent()
        return
    end
    if self.giftCell then
        self.giftCell.gameObject:SetActive(false)
    end
    self.buyCell.gameObject:SetActive(true)
    self:UpdateBuyItemInfo(data)
end

local tbl = {}
local goodsTipOffset = { 0, -90 }

function ActivityIntegrationShopSubView_10th:ShowGoodsItemTip(itemConfID)
    if itemConfID ~= nil then
        tbl.itemdata = ItemData.new(nil, itemConfID)
        TipManager.Instance:ShowItemFloatTip(tbl, nil, NGUIUtil.AnchorSide.Center, goodsTipOffset)
    end
end

local ANNIV_RED_ID = SceneTip_pb.EREDSYS_SHOP_ANNIVERSARY

local function IsAnnivShopView(view)
    local paramsInte = view.staticData and view.staticData.Params_Inte
    return paramsInte ~= nil and paramsInte.RedTip == ANNIV_RED_ID
end

function ActivityIntegrationShopSubView_10th:GetShopItemSortPriority(item)
    if not item or item.depositID or not IsAnnivShopView(self) then
        return nil
    end
    return item.AddDate or 0
end

function ActivityIntegrationShopSubView_10th:OnEnter(id)
    if self.annivEnteredActId and self.annivEnteredActId ~= id then
        self:FlushAnnivRedTip()
    end
    self.annivShopNew = false
    ActivityIntegrationShopSubView_10th.super.OnEnter(self, id)
    self.annivEnteredActId = id
    self:CaptureAnnivRedTip()
end

function ActivityIntegrationShopSubView_10th:OnHide()
    self:FlushAnnivRedTip()
end

function ActivityIntegrationShopSubView_10th:CaptureAnnivRedTip()
    if not IsAnnivShopView(self) or not self.shopId or not Table_RedTip[ANNIV_RED_ID] then
        return
    end
    if RedTipProxy.Instance:IsNew(ANNIV_RED_ID, self.shopId) then
        self.annivShopNew = true
        self.annivSeenShopId = self.shopId
        self:UpdateShopInfo()
        return
    else
        return
    end
end

function ActivityIntegrationShopSubView_10th:FlushAnnivRedTip()
    local shopId = self.annivSeenShopId
    self.annivSeenShopId = nil
    if shopId then
        RedTipProxy.Instance:SeenNew(ANNIV_RED_ID, shopId)
        return
    else
        return
    end
end

function ActivityIntegrationShopSubView_10th:UpdateShopInfo()
    self:MarkAnnivNewGoods()
    ActivityIntegrationShopSubView_10th.super.UpdateShopInfo(self)
end

function ActivityIntegrationShopSubView_10th:MarkAnnivNewGoods()
    local shopData = ShopProxy.Instance:GetShopDataByTypeId(self.shopType, self.shopId)
    if not shopData then
        return
    end
    local startTime = self.startTime
    local enabled = self.annivShopNew and IsAnnivShopView(self) and startTime ~= nil
    local goods = shopData:GetGoods()
    if not goods then
        return
    end
    for _, item in pairs(goods) do
        local annivNewInstock
        if enabled then
            annivNewInstock = startTime < (item.AddDate or 0)
        else
            annivNewInstock = false
        end
        item.annivNewInstock = annivNewInstock
    end
end
