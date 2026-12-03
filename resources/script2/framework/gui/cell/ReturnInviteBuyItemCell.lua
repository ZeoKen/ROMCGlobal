-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteBuyItemCell.txt

autoImport("HappyShopBuyItemCell")
autoImport("NewHappyShopBuyItemCell")
ReturnInviteBuyItemCell = class("ReturnInviteBuyItemCell", NewHappyShopBuyItemCell)

function ReturnInviteBuyItemCell:Init()
    ReturnInviteBuyItemCell.super.Init(self)
    if self.m_uiBtnMax then
        self:AddClickEvent(self.m_uiBtnMax,
            function()
                self:UpdateTotalPrice(self.maxcount or 1)
            end)
    end
end

function ReturnInviteBuyItemCell:SetData(cfg, onConfirm)
    self.exchangeCfg = cfg
    self.onConfirm = onConfirm
    if not cfg then
        self.gameObject:SetActive(false)
        return
    end
    local itemData = ItemData.new("ReturnInvite", cfg.ItemID)
    local num = cfg.ItemCount or 1
    itemData.num = num
    local limit = cfg.LimitCount or 0
    local coinItemID = ReturnActivityProxy.Instance:GetInviteCoinItemID()
    local shopdata = {
        id = cfg.id,
        goodsID = cfg.ItemID,
        goodsCount = itemData.num,
        ItemID = coinItemID
    }
    shopdata.ItemCount = cfg.Cost or 0
    shopdata.LimitNum = 0
    shopdata.maxlimitnum = 0
    shopdata.discountMax = 0
    shopdata.actDiscount = 0
    shopdata.soldCount = 0

    function shopdata.CheckLimitType()
        return false
    end

    function shopdata.GetItemData()
        return itemData
    end

    function shopdata.GetTotalBuyDiscount()
        return 0, 0, 0
    end

    function shopdata.GetBuyFinalPrice(_, moneycount, count)
        local total = moneycount or 0
        total = total * count
        return total, total
    end

    function shopdata.GetBuyDiscountPrice(_, moneycount, count)
        return (moneycount or 0) * count, 100
    end

    self.data = itemData
    self.shopdata = shopdata
    self.moneycount = cfg.Cost or 0
    HappyShopBuyItemCell.SetData(self, shopdata)
    self.priceTitle.transform.parent.gameObject:SetActive(false)
    self.countBg.transform.localPosition = LuaGeometry.GetTempVector3(0, -137)
    self.totalPrice.transform.parent.localPosition = LuaGeometry.GetTempVector3(0, -195)
    if 0 < limit then
        local bought = ReturnActivityProxy.Instance:GetInviteExchangeCount(cfg.id)
        self.maxcount = math.max(1, limit - bought)
    else
        self.maxcount = 999
    end
    self.countInput.value = 1
    self:InputOnChange()
end

function ReturnInviteBuyItemCell:UpdateConfirmState()
    if not self.confirmSprite then
        return
    end
    local proxy = ReturnActivityProxy.Instance
    local cfg = self.exchangeCfg
    local limit = cfg and cfg.LimitCount or 0
    local soldOut = 0 < limit and limit <= proxy:GetInviteExchangeCount(cfg.id)
    local canBuy
    if soldOut then
        canBuy = false
    else
        canBuy = (self.moneycount or 0) * (self.count or 1) <= proxy:GetInviteCurrentCoin()
    end
    if self.confirmLabel then
        self.confirmLabel.text = soldOut and ZhString.HappyShop_SoldOut or ZhString.HappyShop_Buy
        self.confirmLabel.effectStyle = canBuy and UILabel.Effect.Outline or UILabel.Effect.None
    end
    self.confirmSprite.CurrentState = canBuy and 0 or 1
end

function ReturnInviteBuyItemCell:UpdateTotalPrice(count)
    ReturnInviteBuyItemCell.super.UpdateTotalPrice(self, count)
    self:UpdateConfirmState()
end

function ReturnInviteBuyItemCell:Confirm()
    local cfg = self.exchangeCfg
    if not cfg or not self.onConfirm then
        self:Cancel()
        return
    end
    if self.confirmSprite and self.confirmSprite.CurrentState ~= 0 then
        return
    end
    self.onConfirm(cfg, self.count or 1)
    self:Cancel()
end
