-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ShopSaleProxy.txt

ShopSaleProxy = class("ShopSaleProxy", pm.Proxy)
ShopSaleProxy.Instance = nil
ShopSaleProxy.NAME = "ShopSaleProxy"

function ShopSaleProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ShopSaleProxy.NAME
    if ShopSaleProxy.Instance == nil then
        ShopSaleProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

ShopSaleProxy.Operation = { AddToWaitSaleLst = 1, RemoveFromWaitSaleLst = 2 }

function ShopSaleProxy:Init()
    self.bagItemDatas = {}
    self.waitSaleItems = {}
    self.waitSaleItemsDic = {}
    self.bagData = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.MainBag)
    self.foodBagData = BagData.new({
            { data = GameConfig.FoodPackPage[1] }, { data = GameConfig.FoodPackPage[2] }
        },
        nil, BagProxy.BagType.Food)
    if GameConfig.PetPackPage ~= nil then
        self.petBagData = BagData.new({ { data = GameConfig.PetPackPage[1] } }, nil,
            BagProxy.BagType.Pet)
    end
    self.tempBagData = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.Temp)
    self.questBagData = BagData.new({ { data = GameConfig.ItemPage[5] } }, nil,
        BagProxy.BagType.Quest)
    self.walletBagData = BagData.new({
            { data = GameConfig.Wallet.PackageWallet[2] },
            { data = GameConfig.Wallet.PackageWallet[3] }
        },
        nil, BagProxy.BagType.Wallet)
end

function ShopSaleProxy:SetParams(params)
    self.params = params
end

function ShopSaleProxy:InitBagData()
    self.bagData:Reset()
    local items = BagProxy.Instance.bagData:GetItems()
    for i = 1, #items do
        self.bagData:AddItem(items[i]:Clone())
    end
    local wholeTab = self.bagData:GetTab()
    wholeTab.dirty = false
    wholeTab.parsedItems = { unpack(wholeTab.items) }
    self.foodBagData:Reset()
    local foodItems = BagProxy.Instance.foodBagData:GetItems()
    for i = 1, #foodItems do
        self.foodBagData:AddItem(foodItems[i]:Clone())
    end
    local foodWholeTab = self.bagData:GetTab()
    foodWholeTab.dirty = false
    foodWholeTab.parsedItems = { unpack(foodWholeTab.items) }
    self.petBagData:Reset()
    local petItems = BagProxy.Instance.petBagData:GetItems()
    for i = 1, #petItems do
        self.petBagData:AddItem(petItems[i]:Clone())
    end
    local petWholeTab = self.bagData:GetTab()
    petWholeTab.dirty = false
    petWholeTab.parsedItems = { unpack(petWholeTab.items) }
    self.tempBagData:Reset()
    local tempItems = BagProxy.Instance.tempBagData:GetItems()
    for i = 1, #tempItems do
        self.tempBagData:AddItem(tempItems[i]:Clone())
    end
    local tempWholeTab = self.bagData:GetTab()
    tempWholeTab.dirty = false
    tempWholeTab.parsedItems = { unpack(tempWholeTab.items) }
    self.questBagData:Reset()
    local questItems = BagProxy.Instance.questBagData:GetItems()
    for i = 1, #questItems do
        self.questBagData:AddItem(questItems[i]:Clone())
    end
    local questWholeTab = self.bagData:GetTab()
    questWholeTab.dirty = false
    questWholeTab.parsedItems = { unpack(questWholeTab.items) }
    self.walletBagData:Reset()
    local walletItems = BagProxy.Instance.walletBagData:GetItems()
    for i = 1, #walletItems do
        self.walletBagData:AddItem(walletItems[i]:Clone())
    end
    local walletWholeTab = self.bagData:GetTab()
    walletWholeTab.dirty = false
    walletWholeTab.parsedItems = { unpack(walletWholeTab.items) }
end

function ShopSaleProxy:GetBagItemDatas(tabConfig)
    local bagData = self:GetBagData()
    if not bagData then
        return self.bagItemDatas
    end
    self.bagItemDatas = {}
    if not tabConfig or self.bagType ~= BagProxy.BagType.Wallet then
        local datas = bagData:GetItems(tabConfig)
        if datas then
            for k, v in pairs(datas) do
                if 0 < v.num then
                    table.insert(self.bagItemDatas, v)
                end
            end
        end
    else
        local datas = bagData.wholeTab:GetItems()
        local walletCfg = Game.Config_Wallet
        for i = 1, #datas do
            if 0 < datas[i].num and datas[i].staticData and datas[i].staticData.id then
                local itemId = datas[i].staticData.id
                local walletType = walletCfg[itemId] and walletCfg[itemId].Type
                if walletType == tabConfig.index then
                    table.insert(self.bagItemDatas, datas[i])
                end
            end
        end
    end
    if #self.bagItemDatas == 0 then
        return false
    else
        return self.bagItemDatas
    end
end

function ShopSaleProxy:FilterBagItemDatas(operation, bagData)
    local datas = bagData:GetItems()
    if not datas then
        return
    end
    for i = 1, #datas do
        if operation == ShopSaleProxy.Operation.AddToWaitSaleLst then
            if self.addToGuid == datas[i].id then
                datas[i].num = datas[i].num - self.addToNums
                if 0 < datas[i].num then
                    table.insert(self.bagItemDatas, datas[i])
                else
                    self:RemoveBagItemDatas(self.addToGuid)
                end
                self.addToGuid = 0
                self.addToNums = 0
                break
            end
        elseif self.removeGuid == datas[i].id then
            datas[i].num = datas[i].num + self.removeNums
            if 0 < datas[i].num then
                table.insert(self.bagItemDatas, datas[i])
            end
            self.removeGuid = 0
            self.removeNums = 0
            break
        end
    end
end

function ShopSaleProxy:RemoveBagItemDatas(itemGuid)
    local index = nil
    for i = 1, #self.bagItemDatas do
        if self.bagItemDatas[i].id == itemGuid then
            index = i
            break
        end
    end
    if index then
        table.remove(self.bagItemDatas, index)
    end
end

function ShopSaleProxy:IsCouponItem(data)
    return data ~= nil
        and data.staticData ~= nil
        and data.staticData.Type == CouponProxy.COUPON_TYPE
end

function ShopSaleProxy:IsThisItemCanSale(guid)
    local data = self:GetItemByGuid(guid)
    if not data then
        return true
    end
    if self:IsCouponItem(data) then
        return false
    end
    if data.staticData.NoSale == 1 then
        return false
    end
    if data.staticData.Type == 65 then
        return false
    end
    if not data:IsCodeCanSell() then
        return false
    end
    if BagProxy.Instance:CheckIsFavorite(data, self:GetBagType()) then
        return false
    end
    if not self.params then
        return true
    end
    local equipInfo = data.equipInfo
    if self.params == 2 then
        if not equipInfo then
            return false
        end
        return equipInfo.refinelv > GameConfig.Item.sell_equip_max_refine_lv
    else
        return not equipInfo or not (equipInfo.refinelv > GameConfig.Item.sell_equip_max_refine_lv)
    end
end

function ShopSaleProxy:IsCanSaleItemNums(guid, saleNums)
    local totalNums = self:CanSaleNums(guid) - saleNums
    return 0 <= totalNums
end

function ShopSaleProxy:CanSaleNums(guid)
    local data = self:GetItemByGuid(guid)
    if data then
        local nums = data.num
        return nums
    else
        return
    end
end

function ShopSaleProxy:GetTotalPrice()
    local price = 0
    local purePrice = 0
    local discountPurePrice = 0
    local data, item = nil
    for i = 1, #self.waitSaleItems do
        item = self.waitSaleItems[i]
        data = self:GetItemByGuid(item.guid)
        if data then
            purePrice = purePrice + self:GetPurePrice(data) * item.nums
            discountPurePrice = discountPurePrice + self:GetDiscountPurePrice(data) * item.nums
        end
        price = price + item.price
    end
    return price, purePrice, discountPurePrice
end

function ShopSaleProxy:IsHaveHighQualityItem()
    for i = 1, #self.waitSaleItems do
        local data = self:GetItemByGuid(self.waitSaleItems[i].guid)
        if data and 4 <= data.staticData.Quality then
            return true
        end
    end
    return false
end

function ShopSaleProxy:IsHaveSpecialEquip()
    for i = 1, #self.waitSaleItems do
        local data = self:GetItemByGuid(self.waitSaleItems[i].guid)
        if ShopMallProxy.Instance:JudgeSpecialEquip(data) then
            return true
        end
    end
    return false
end

function ShopSaleProxy:IsSaleConfirmMsg()
    for i = 1, #self.waitSaleItems do
        local data = self:GetItemByGuid(self.waitSaleItems[i].guid)
        if data then
            local feature = data.staticData.Feature
            if feature and 0 < feature & 1 then
                return true
            end
        end
    end
    return false
end

function ShopSaleProxy:AddToWaitSaleItems(guid, nums, price)
    local data = {}
    if guid and nums and price then
        data.guid = guid
        data.nums = nums
        data.price = price
        TableUtility.ArrayPushFront(self.waitSaleItems, data)
        self:AddToWaitSaleItemsDic(guid, nums)
    end
    self.addToGuid = guid
    self.addToNums = nums
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.bagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.foodBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.petBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.tempBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.questBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.AddToWaitSaleLst, self.walletBagData)
end

function ShopSaleProxy:RemoveOutWaitSaleItems(guid, nums)
    if not guid or not nums then
        self.removeGuid = guid
        self.removeNums = nums
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.bagData)
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.foodBagData)
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.petBagData)
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.tempBagData)
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.questBagData)
        self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.walletBagData)
        return
    end
    for i = 1, #self.waitSaleItems do
        if self.waitSaleItems[i].guid == guid and self.waitSaleItems[i].nums == nums then
            table.remove(self.waitSaleItems, i)
            self:RemoveOutWaitSaleItemsDic(guid, nums)
            break
        end
    end
    self.removeGuid = guid
    self.removeNums = nums
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.bagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.foodBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.petBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.tempBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.questBagData)
    self:FilterBagItemDatas(ShopSaleProxy.Operation.RemoveFromWaitSaleLst, self.walletBagData)
end

function ShopSaleProxy:AddToWaitSaleItemsDic(guid, nums)
    if not guid or not nums then
        return
    end
    do
        local temp = self.waitSaleItemsDic[guid]
        if temp then
            self.waitSaleItemsDic[guid] = temp + nums
        else
            self.waitSaleItemsDic[guid] = nums
        end
    end
end

function ShopSaleProxy:RemoveOutWaitSaleItemsDic(guid, nums)
    if not guid or not nums or not self.waitSaleItemsDic[guid] then
        return
    end
    do
        local num = self.waitSaleItemsDic[guid] - nums
        if num < 0 then
            num = 0
        end
        if num == 0 then
            self.waitSaleItemsDic[guid] = nil
        else
            self.waitSaleItemsDic[guid] = num
        end
    end
end

function ShopSaleProxy:GetPrice(data)
    local price = 0
    if not data then
        return price
    end
    price = self:GetPurePrice(data)
    do
        local equipInfo = data.equipInfo
        if not equipInfo or not (0 < equipInfo.refinelv) then
            return price
        end
        local staticType = data.staticData.Type
        local quality = data.staticData.Quality
        local refineData = BlackSmithProxy.Instance:GetRefineData(staticType, quality,
            equipInfo.refinelv)
        if not refineData then
            return price
        end
        local refineZenyReturn = refineData.RefineZenyReturn
        if not refineZenyReturn then
            return price
        end
        for i = 1, #refineZenyReturn do
            local returnData = refineZenyReturn[i]
            if returnData.color == quality then
                price = price + returnData.num * equipInfo.refinelv
            end
        end
    end
    return price
end

function ShopSaleProxy:GetPurePrice(data)
    if not data then
        return 0
    end
    return data.staticData.SellPrice or 0
end

function ShopSaleProxy:IsNoSellDiscountItem(data)
    local config = GameConfig and GameConfig.Item and GameConfig.Item.no_sell_discount_item_ids
    if not config then
        return false
    end
    local staticId = data and data.staticData and data.staticData.id
    if not staticId then
        return false
    end
    local configFlag = config[staticId] or config[tostring(staticId)]
    if configFlag == true or configFlag == 1 then
        return true
    end
    for i = 1, #config do
        if config[i] == staticId or tonumber(config[i]) == staticId then
            return true
        end
    end
    return false
end

function ShopSaleProxy:GetDiscountPurePrice(data)
    if self:IsNoSellDiscountItem(data) then
        return 0
    else
        return self:GetPurePrice(data)
    end
end

function ShopSaleProxy:SetBagType(bagType)
    self.bagType = bagType
end

function ShopSaleProxy:GetBagType()
    if self.bagType == nil then
        self.bagType = BagProxy.BagType.MainBag
    end
    return self.bagType
end

function ShopSaleProxy:GetBagData()
    local bagType = self:GetBagType()
    if not bagType then
        return nil
    end
    if bagType == BagProxy.BagType.MainBag then
        return self.bagData
    end
    if bagType == BagProxy.BagType.Food then
        return self.foodBagData
    end
    if bagType == BagProxy.BagType.Pet then
        return self.petBagData
    end
    if bagType == BagProxy.BagType.Temp then
        return self.tempBagData
    end
    if bagType == BagProxy.BagType.Quest then
        return self.questBagData
    end
    if bagType == BagProxy.BagType.Wallet then
        return self.walletBagData
    else
        return nil
    end
end

function ShopSaleProxy:GetItemByGuid(guid)
    local data = self.bagData:GetItemByGuid(guid)
    if data == nil then
        data = self.foodBagData:GetItemByGuid(guid)
    end
    if data == nil then
        data = self.petBagData:GetItemByGuid(guid)
    end
    if data == nil then
        data = self.tempBagData:GetItemByGuid(guid)
    end
    if data == nil then
        data = self.questBagData:GetItemByGuid(guid)
    end
    if data == nil then
        data = self.walletBagData:GetItemByGuid(guid)
    end
    return data
end

function ShopSaleProxy:GetTotalSellDiscount(totalCost)
    if not totalCost then
        totalCost = 0
    end
    if totalCost <= 0 then
        return 0, 0, totalCost
    end
    local sellDiscount = ((Game.Myself.data.props:GetPropByName("SellDiscount"))):GetValue() / 1000
    local discount = math.floor(totalCost * sellDiscount)
    return sellDiscount, discount, totalCost + discount
end
