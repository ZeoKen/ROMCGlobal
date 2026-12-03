-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteShopView.txt

autoImport("ReturnInviteShopCell")
autoImport("ReturnInviteBuyItemCell")
autoImport("NewHappyShopBuyItemCell")
ReturnInviteShopView = class("ReturnInviteShopView", SubView)
local viewPath = ResourcePathHelper.UIView("ReturnInviteShopView")

function ReturnInviteShopView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:InitBuyItemCell()
    self:AddEvts()
    self:AddMapEvts()
    self:InitShow()
end

function ReturnInviteShopView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container.shopPageObj, true)
    obj.name = "ReturnInviteShopView"
    self.gameObject = self:FindGO("ReturnInviteShopView")
end

function ReturnInviteShopView:FindObjs()
    self.shopScrollView = self:FindGO("GoodsScrollView", self.gameObject):GetComponent(UIScrollView)
    self.shopGrid = self:FindGO("GoodsGrid", self.gameObject):GetComponent(UIGrid)
    self.shopCtrl = UIGridListCtrl.new(self.shopGrid, ReturnInviteShopCell, "ReturnInviteShopCell")
    self.shopCtrl:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
    self.coinLabel = self:FindGO("Coin", self.gameObject):GetComponent(UILabel)
    self.coinIcon = self:FindGO("CoinIcon", self.gameObject):GetComponent(UISprite)
    self.coinPlusBtn = self:FindGO("CoinPlusBtn", self.gameObject)
    local bg = self:FindGO("bgTexture", self.gameObject)
    if bg then
        ReturnActivityProxy.Instance:ApplyInviteBg("ShopBg", bg:GetComponent(UITexture),
            "10th_yaoyue_shopbg")
    end
end

function ReturnInviteShopView:AddEvts()

end

function ReturnInviteShopView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
    local exchangeEvt = ServiceEvent.ActivityCmdUserReturnInviteExchangeCmd
    if exchangeEvt then
        self:AddListenEvt(exchangeEvt, self.OnExchangeRet)
    end
    self:AddListenEvt(ServiceEvent.SessionShopQueryShopConfigCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.SessionShopShopDataUpdateCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.SessionShopUpdateShopConfigCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.SessionShopBuyShopItem, self.OnShopBuyRet)
    self:AddListenEvt(ServiceEvent.NUserUpdateShopGotItem, self.Refresh)
end

function ReturnInviteShopView:InitShow()
    self:EnsureShopQuery()
    self:UpdateMoney()
    self:Refresh()
end

function ReturnInviteShopView:EnsureShopQuery()
    local shopType, shopID = ReturnActivityProxy.Instance:GetInviteShopInfo()
    if shopType == self.shopType and shopID == self.shopID then
        return
    end
    self.shopType, self.shopID = shopType, shopID
    if not shopType or not shopID then
        return
    end
    HappyShopProxy.Instance:InitShop(nil, shopID, shopType)
end

function ReturnInviteShopView:Refresh()
    if self.shopCtrl then
        self:EnsureShopQuery()
        local list = ReturnActivityProxy.Instance:GetInviteShopList()
        self.shopCtrl:ResetDatas(list)
        self.shopScrollView:ResetPosition()
        self:UpdateMoney()
        return
    else
        return
    end
end

function ReturnInviteShopView:UpdateMoney()
    local proxy = ReturnActivityProxy.Instance
    self.coinLabel.text = StringUtil.NumThousandFormat(proxy:GetInviteCurrentCoin())
    local coinItem = Table_Item[proxy:GetInviteCoinItemID()]
    if coinItem then
        IconManager:SetItemIcon(coinItem.Icon, self.coinIcon)
    end
end

function ReturnInviteShopView:InitBuyItemCell()
    self.exchangeBuyCell = self:CreateBuyCell(ReturnInviteBuyItemCell)
    self.paidBuyCell = self:CreateBuyCell(NewHappyShopBuyItemCell)
    self.exchangeBuyCell:AddEventListener(ItemTipEvent.ClickItemUrl, self.OnClickItemUrl, self)
    self.paidBuyCell:AddEventListener(ItemTipEvent.ClickItemUrl, self.OnClickItemUrl, self)
end

function ReturnInviteShopView:CreateBuyCell(cls)
    local pfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell("NewHappyShopBuyItemCell"))
    if pfb == nil then
        error("can not find cellpfb NewHappyShopBuyItemCell")
    end
    pfb.transform:SetParent(self.gameObject.transform, false)
    local panel = pfb:GetComponent(UIPanel)
    local parentPanel = self.gameObject:GetComponent(UIPanel)
    local cell
    if not panel then
        cell = cls.new(pfb)
        cell.gameObject:SetActive(false)
        return cell
    end
    panel.depth = (parentPanel and parentPanel.depth or 0) + 20
    do
        local nestedPanelPaths = { "ScrollView", "CardPreviewPos/CardScrollView", "tipPanel" }
        for i = 1, #nestedPanelPaths do
            local node = pfb.transform:Find(nestedPanelPaths[i])
            local nestedPanel = node and node:GetComponent(UIPanel)
            if nestedPanel then
                nestedPanel.depth = panel.depth + 1
            end
        end
        cell = cls.new(pfb)
        cell.gameObject:SetActive(false)
    end
    return cell
end

function ReturnInviteShopView:HandleClickItem(cellCtrl)
    local cfg = cellCtrl and cellCtrl.data
    if not cfg then
        return
    end
    self.exchangeBuyCell:closeUrlTips()
    self.paidBuyCell:closeUrlTips()
    if cfg.isInviteExchange then
        self.paidBuyCell.gameObject:SetActive(false)
        self.exchangeBuyCell.gameObject:SetActive(true)
        self.exchangeBuyCell:SetData(cfg,
            function(exchangeCfg, count)
                ReturnActivityProxy.Instance:CallInviteExchange(exchangeCfg.id, count)
            end)
        return
    end
    self.exchangeBuyCell.gameObject:SetActive(false)
    if cfg:GetLock() then
        FunctionUnLockFunc.Me():CheckCanOpen(cfg.MenuID, true)
        return
    end
    HappyShopProxy.Instance:SetSelectId(cfg.id)
    self.paidBuyCell.gameObject:SetActive(true)
    self.paidBuyCell:SetData(cfg)
end

local itemClickUrlTipData = {}

function ReturnInviteShopView:OnClickItemUrl(id)
    if not id then
        return
    end
    local cell = self.exchangeBuyCell
    if not cell.gameObject.activeSelf then
        cell = self.paidBuyCell
    end
    if not next(itemClickUrlTipData) then
        itemClickUrlTipData.itemdata = ItemData.new()
    end
    itemClickUrlTipData.itemdata:ResetData("itemClickUrl", id)

    function itemClickUrlTipData.clickItemUrlCallback(tip, itemid)
        itemClickUrlTipData.itemdata:ResetData("itemClickUrl", itemid)
        cell:onShowClickItemUrlTip(itemClickUrlTipData)
    end

    cell:onShowClickItemUrlTip(itemClickUrlTipData)
end

function ReturnInviteShopView:OnExchangeRet(note)
    local data = note and note.body
    if not data or not data.success then
        MsgManager.FloatMsg(nil, ZhString.ReturnInvite_Shop_ExchangeFailed)
    end
    ReturnActivityProxy.Instance:CallInviteInfo()
end

function ReturnInviteShopView:OnShopBuyRet(note)
    local data = note and note.body
    if data and data.success and self.shopType and self.shopID then
        ShopProxy.Instance:CallQueryShopConfig(self.shopType, self.shopID, true)
    end
    self:Refresh()
end

function ReturnInviteShopView:OnEnter()
    ReturnInviteShopView.super.OnEnter(self)
    self:EnsureShopQuery()
    self:Refresh()
end
