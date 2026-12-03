-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteShopCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteShopCell = class("ReturnInviteShopCell", BaseCell)

function ReturnInviteShopCell:Init()
    ReturnInviteShopCell.super.Init(self)
    self:FindObjs()
    self:SetEvent(self.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function ReturnInviteShopCell:FindObjs()
    self.titleLabel = self:FindGO("Title"):GetComponent(UILabel)
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
    self.countLabel = self:FindGO("Count"):GetComponent(UILabel)
    self.priceBtn = self:FindGO("PriceBtn")
    self.priceLabel = self:FindGO("Price", self.priceBtn):GetComponent(UILabel)
    self.priceIcon = self:FindGO("PriceIcon", self.priceBtn):GetComponent(UISprite)
    self.oriPrice = self:FindGO("OriPrice", self.priceBtn)
    self.marks = self:FindGO("Marks")
    self.discountMark = self:FindGO("DiscountMark")
    self.superValueMark = self:FindGO("SuperValueMark")
    self.soldOutMark = self:FindGO("SoldOutMark")
    self.mask = self:FindGO("Mask")
    self.buyCountLimitLabel = self:FindGO("BuyCountLimitLabel"):GetComponent(UILabel)
end

function ReturnInviteShopCell:SetData(data)
    self.data = data
    if not data then
        self:SetItemCount(0)
        return
    end
    if data.isInviteExchange then
        self:SetExchangeData(data)
    else
        self:SetShopData(data)
    end
end

function ReturnInviteShopCell:SetItemCount(count)
    local show = count and 1 < count
    self.countLabel.gameObject:SetActive(show)
    self.countLabel.text = show and "x" .. count or ""
end

function ReturnInviteShopCell:SetExchangeData(data)
    local itemData = Table_Item[data.ItemID]
    if itemData then
        self.titleLabel.text = itemData.NameZh or ""
        IconManager:SetItemIcon(itemData.Icon, self.icon)
    end
    self:SetItemCount(data.ItemCount)
    local proxy = ReturnActivityProxy.Instance
    self.priceLabel.text = StringUtil.NumThousandFormat(data.Cost or 0)
    local coinItemID = proxy:GetInviteCoinItemID(data.InviteMode == ReturnActivityProxy.MODE_INVITER)
    local coinItem = coinItemID and Table_Item[coinItemID]
    if coinItem then
        IconManager:SetItemIcon(coinItem.Icon, self.priceIcon)
    end
    self.oriPrice:SetActive(false)
    self.discountMark:SetActive(false)
    self.superValueMark:SetActive(false)
    local limit = data.LimitCount or 0
    local bought = proxy:GetInviteExchangeCount(data.id)
    local soldOut = 0 < limit and limit <= bought
    if self.mask then
        self.mask:SetActive(soldOut)
    end
    self.soldOutMark:SetActive(soldOut)
    if soldOut then
        self.soldOutMark:GetComponent(UILabel).text = ZhString.HappyShop_SoldOut
    end
    self.priceBtn:SetActive(not soldOut)
    if 0 < limit then
        self.buyCountLimitLabel.gameObject:SetActive(true)
        self.buyCountLimitLabel.text = string.format(ZhString.NewRecharge_BuyLimit_Acc_Ever, bought,
            limit)
    else
        self.buyCountLimitLabel.gameObject:SetActive(false)
    end
end

function ReturnInviteShopCell:SetShopData(data)
    local itemData = Table_Item[data.goodsID]
    if itemData then
        self.titleLabel.text = itemData.NameZh or ""
        IconManager:SetItemIcon(itemData.Icon, self.icon)
    end
    local count = data:GetGoodsCount()
    self:SetItemCount(count)
    local unitPrice = data.ItemCount or 0
    if data.changeCost then
        local changeCost = data:GetChangeCost((data.sum_count or 0) + 1)
        if changeCost then
            unitPrice = changeCost
        end
    end
    local finalPrice = data:GetBuyFinalPrice(unitPrice, 1)
    self.priceLabel.text = StringUtil.NumThousandFormat(finalPrice)
    local coinItem = Table_Item[data.ItemID]
    if coinItem then
        IconManager:SetItemIcon(coinItem.Icon, self.priceIcon)
    end
    local hasDiscount = finalPrice ~= unitPrice
    self.oriPrice:SetActive(hasDiscount)
    if hasDiscount then
        self.oriPrice:GetComponent(UILabel).text = StringUtil.NumThousandFormat(unitPrice)
    end
    self.discountMark:SetActive(false)
    self.superValueMark:SetActive(false)
    local canBuyCount = HappyShopProxy.Instance:GetCanBuyCount(data)
    local soldOut = canBuyCount ~= nil and canBuyCount <= 0
    if self.mask then
        self.mask:SetActive(soldOut)
    end
    self.soldOutMark:SetActive(soldOut)
    if soldOut then
        self.soldOutMark:GetComponent(UILabel).text = ZhString.HappyShop_SoldOut
    end
    self.priceBtn:SetActive(not soldOut)
    local maxLimit = data.LimitNum or 0
    if data.maxlimitnum and 0 < data.maxlimitnum then
        maxLimit = data.maxlimitnum
    end
    if canBuyCount == nil or not (0 < maxLimit) then
        self.buyCountLimitLabel.gameObject:SetActive(false)
    else
        self.buyCountLimitLabel.gameObject:SetActive(true)
        self.buyCountLimitLabel.text = string.format(ZhString.NewRecharge_BuyLimit_Acc_Ever,
            maxLimit - canBuyCount, maxLimit)
    end
end
