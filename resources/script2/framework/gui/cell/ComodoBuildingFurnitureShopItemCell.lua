-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ComodoBuildingFurnitureShopItemCell.txt

autoImport("ShopItemCell")
ComodoBuildingFurnitureShopItemCell = class("ComodoBuildingFurnitureShopItemCell", ShopItemCell)
local shopIns, buildingIns = nil

function ComodoBuildingFurnitureShopItemCell:Init()
    if not shopIns then
        shopIns = HappyShopProxy.Instance
        buildingIns = ComodoBuildingProxy.Instance
    end
    ComodoBuildingFurnitureShopItemCell.super.Init(self)
    self.itemDesc = self:FindComponent("ItemDesc", UILabel)
    self.itemIcon = self:FindComponent("ItemIcon", UISprite)
    self.itemNumLabel = self:FindComponent("ItemNumLabel", UILabel)
    self:AddClickEvent(self.itemIcon.gameObject,
        function()
            self:PassEvent(HappyShopEvent.SelectIconSprite, self)
        end)
end

function ComodoBuildingFurnitureShopItemCell:SetData(data)
    local id = data
    data = self:GetShopItemData(id)
    self.gameObject:SetActive(data ~= nil)
    if not data then
        self.data = id
        return
    end
    do
        local itemData = data:GetItemData()
        local setSuc = IconManager:SetItemIcon(itemData.staticData.Icon, self.itemIcon)
        if not setSuc then
            IconManager:SetItemIcon("item_45001", self.itemIcon)
        end
        self.itemDesc.text = itemData.staticData.Desc
        local goodsCount = data.goodsCount
        self.itemNumLabel.text = goodsCount ~= nil and 1 < goodsCount and tostring(goodsCount) or ""
        local goodsID = data.goodsID
        local isLock = data:GetLock()
        if goodsID ~= nil then
            self:Show(self.itemName.gameObject)
            local goodsData = Table_Item[goodsID]
            if goodsData then
                self.itemName.text = goodsData.NameZh
                    .. (isLock and ZhString.HappyShop_LockSuffix or "")
            end
        end
        self.lock:SetActive(isLock)
        self.costGrid.gameObject:SetActive(not isLock)
        self.itemIcon.alpha = isLock and 0.5 or 1
        if goodsCount and 1 < goodsCount then
            itemData.num = goodsCount
        end
        self.choose:SetActive(false)
        if data.ItemCount and data.ItemID and not isLock then
            for i = 1, #self.costMoneySprite do
                local temp = i
                if temp == 1 then
                    temp = ""
                end
                local moneyId = data["ItemID" .. temp]
                local icon = Table_Item[moneyId] and Table_Item[moneyId].Icon
                local isGuildMat = data.LimitType == HappyShopProxy.LimitType.GuildMaterialWeek
                    and moneyId == GameConfig.MoneyId.Quota
                if not icon or isGuildMat then
                    self.costMoneySprite[i].gameObject:SetActive(false)
                else
                    self.costMoneySprite[i].gameObject:SetActive(true)
                    IconManager:SetItemIcon(icon, self.costMoneySprite[i])
                    local price = data:GetBuyDiscountPrice(data["ItemCount" .. temp], 1)
                    local priceStr = StringUtil.NumThousandFormat(price)
                    if price <= shopIns:GetItemNum(moneyId) then
                        self.costMoneyNums[i].text = priceStr
                    else
                        self.costMoneyNums[i].text = string.format("[c][fb725f]%s[-][/c]", priceStr)
                    end
                end
            end
            TimeTickManager.Me():CreateOnceDelayTick(16,
                function(self)
                    self.costGrid:Reposition()
                    self.costGrid.repositionNow = true
                end,
                self)
        end
        local soldout = self.soldout
        local SetActive = soldout.SetActive
        local ok
        if isLock then
            ok = false
        else
            ok = shopIns:GetCanBuyCount(data) == 0
                or not buildingIns:CheckFavoredItemCanBuy(goodsID)
        end
        SetActive(soldout, ok)
        self.data = id
    end
end
