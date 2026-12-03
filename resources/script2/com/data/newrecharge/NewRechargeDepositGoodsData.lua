-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewRecharge/NewRechargeDepositGoodsData.txt

NewRechargeDepositGoodsData = class("NewRechargeDepositGoodsData")
NewRechargeDepositGoodsData.ActivityTypeEnum = { discount = 1, gainMore = 2, moreTimes = 3 }

function NewRechargeDepositGoodsData:ctor()
    NewRechargeDepositGoodsData.GetLimitStr()
end

function NewRechargeDepositGoodsData.GetLimitStr()
    if not NewRechargeDepositGoodsData.LimitStr then
        NewRechargeDepositGoodsData.LimitStr = {
            [1] = ZhString.NewRecharge_BuyLimit_Char_Ever,
            [2] = ZhString.NewRecharge_BuyLimit_Acc_Monthly,
            [3] = ZhString.NewRecharge_BuyLimit_Acc_Ever,
            [4] = nil,
            [5] = nil,
            [6] = nil,
            [7] = ZhString.NewRecharge_BuyLimit_Acc_Ever,
            [8] = ZhString.NewRecharge_BuyLimit_Acc_Daily,
            [9] = ZhString.NewRecharge_BuyLimit_Acc_Weekly,
            [10] = ZhString.NewRecharge_BuyLimit_Acc_Role,
            [11] = ZhString.NewRecharge_BuyLimit_Acc_Monthly
        }
    end
    return NewRechargeDepositGoodsData.LimitStr
end

function NewRechargeDepositGoodsData:ResetData(id)
    TableUtility.TableClear(self)
    self.id = id
    self.isDeposit = true
    self.productConf = Table_Deposit[id]
    self.isOnSale = self.productConf.Switch == 1
    if self.isOnSale then
        self.itemID = self.productConf.ItemId
        self.itemConf = Table_Item[self.itemID]
        self.purchaseTimes = NewRechargeDepositItemCtrl.Ins():GetLuckyBagPurchaseTimes(id)
    end
    self.activity = NewRechargeDepositItemCtrl.Ins():GetProductActivity(self.id)
    if self.activity == nil then
        self:UpdatePurchaseLimit()
        self:UpdateBatchInfo()
        return
    end
    self.discountActivity = self.activity[1]
    local dActivityEndTime, serverTime, activityTimes, activityUsedTimes
    if self.discountActivity ~= nil
        and serverTime < dActivityEndTime
        and activityUsedTimes < activityTimes then
        self.activityProductID = self.discountActivity[2]
        self.ori_productConf = self.productConf
        self.productConf = Table_Deposit[self.activityProductID]
    end
    self.gainMoreActivity = self.activity[2]
    self.moreTimesActivity = self.activity[3]
    self:UpdatePurchaseLimit()
    self:UpdateBatchInfo()
end

function NewRechargeDepositGoodsData:UpdatePurchaseLimit()
    if not self.productConf then
        return
    end
    do
        local id = self.productConf.id
        local limit = NewRechargeDepositItemCtrl.Ins():GetLuckyBagPurchaseLimit(id)
        self.purchaseLimit_N = limit ~= 0 and limit or self.productConf.MonthLimit
        self.purchaseLimit_N = self.purchaseLimit_N or 0
        self.purchaseLimitStr = self.LimitStr[self.productConf.LimitType]
    end
end

function NewRechargeDepositGoodsData:GetFreeBonusCount()
    local zenyAdditionCount = nil
    if NewRechargeProxy.CDeposit:IsFPR(self.id) then
        if self.productConf then
            local VirginCount = self.productConf.VirginCount
            zenyAdditionCount = VirginCount or 0
        else
            zenyAdditionCount = 0
        end
    elseif self.productConf then
        local Count2 = self.productConf.Count2
        zenyAdditionCount = Count2 or 0
    else
        zenyAdditionCount = 0
    end
    return zenyAdditionCount
end

function NewRechargeDepositGoodsData:UpdateBatchInfo()
    local originToBatchProduct = NewRechargeDepositItemCtrl.Ins():GetBatchProductByOrigin(self.id)
    local batchToOriginProduct = NewRechargeDepositItemCtrl.Ins():GetOriginProductByBatch(self.id)
    local originConf, batchConf = nil
    if originToBatchProduct then
        self.batch_is_Origin = true
        originConf = Table_Deposit[self.id]
        batchConf = Table_Deposit[originToBatchProduct]
    elseif batchToOriginProduct then
        self.batch_is_Batch = true
        originConf = Table_Deposit[batchToOriginProduct]
        batchConf = Table_Deposit[self.id]
    end
    if not originConf or not batchConf then
        return
    end
    local origin_purchaseTimes = NewRechargeDepositItemCtrl.Ins():GetLuckyBagPurchaseTimes(originConf.id)
    local origin_purchaseLimit_N = NewRechargeDepositItemCtrl.Ins():GetLuckyBagPurchaseLimit(originConf.id)
    if origin_purchaseLimit_N == 0 or not origin_purchaseLimit_N then
        origin_purchaseLimit_N = originConf.MonthLimit
    end
    self.origin_alreadyBought = origin_purchaseTimes ~= nil
        and 0 < origin_purchaseLimit_N
        and origin_purchaseLimit_N <= origin_purchaseTimes
    local batchDailyCount = NewRechargeDepositItemCtrl.Ins():GetLuckyBagBatchDailyCount(batchConf.id)
    self.batch_alreadyBought = batchDailyCount and 0 < batchDailyCount
    self.batch_DailyCount = batchDailyCount or 0
    if self.batch_is_Batch then
        self.purchaseState = 1
    elseif self.batch_is_Origin then
        self.purchaseState = self.origin_alreadyBought and 0 or 1
    end
end

function NewRechargeDepositGoodsData:GetItemData()
    if self.itemID and self.itemData == nil then
        self.itemData = ItemData.new("shop", self.itemID)
    end
    return self.itemData
end

function NewRechargeDepositGoodsData:IsSoldOut()
    return not (not self.purchaseLimit_N
        or not (0 < self.purchaseLimit_N)
        or not self.purchaseTimes
        or not (self.purchaseTimes >= self.purchaseLimit_N))
end
