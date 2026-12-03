-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/AfricanPoring/AfricanPoringData.txt

autoImport("ItemData")
autoImport("AfricanPoringRewardData")
autoImport("AfricanPoringRewardPoolData")
AfricanPoringData = class("AfricanPoringData")

function AfricanPoringData:ctor(activityData)
    self:SetData(activityData)
end

function AfricanPoringData:SetData(activityData)
    if not GameConfig.AfricanPoring or not activityData then
        return
    end
    if GameConfig.AfricanPoring.ActivityType ~= activityData.type then
        return
    end
    self.id = activityData.id
    self.type = activityData.type
    self.startTime = activityData.starttime
    self.startDate = self.startTime and os.date("*t", self.startTime)
    self.endTime = activityData.endtime
    self.endDate = self.endTime and os.date("*t", self.endTime)
end

function AfricanPoringData:GetTimePeriodStr()
    if not self.startDate or not self.endDate then
        return ""
    else
        return string.format(ZhString.TimePeriodFormat3, self.startDate.month, self.startDate.day,
            self.startDate.hour, self.startDate.min, self.endDate.month, self.endDate.day,
            self.endDate.hour, self.endDate.min)
    end
end

function AfricanPoringData:IsActive()
    if not self:GetConfig() then
        return false
    end
    local serverTime = ServerTime.CurServerTime()
    if serverTime then
        local num = serverTime / 1000
        serverTime = num or 0
    else
        serverTime = 0
    end
    return not (not self.startTime
        or not self.endTime
        or serverTime < self.startTime
        or self.endTime < serverTime)
end

function AfricanPoringData:GetGroupId()
    return self.id
end

function AfricanPoringData:GetConfig()
    local value = self.id
    if not value then
        return value
    end
    value = GameConfig.AfricanPoring
    if not value then
        return value
    end
    return GameConfig.AfricanPoring.GroupInfo and GameConfig.AfricanPoring.GroupInfo[self.id]
end

function AfricanPoringData:GetGlobalConfig()
    return GameConfig.AfricanPoring
end

function AfricanPoringData:SetShopItems(serverData)
    if not serverData then
        return
    end
    if not self.shopItems then
        self.shopItems = {}
    end
    TableUtility.ArrayClear(self.shopItems)
    local config = self:GetConfig()
    if not config then
        return
    end
    local shopType = config.ShopType
    local shopId = config.ShopId
    if serverData.type ~= config.ShopType or serverData.shopid ~= config.ShopId then
        return
    end
    local shopItems = ShopProxy.Instance:GetConfigByTypeId(shopType, shopId)
    if not shopItems then
        return
    end
    for _, item in pairs(shopItems) do
        table.insert(self.shopItems, item)
    end
    self:SortShopItems()
end

function AfricanPoringData:SortShopItems()
    if self.shopItems then
        table.sort(self.shopItems,
            function(a, b)
                local canBuyNumA, _ = HappyShopProxy.Instance:GetCanBuyCount(a)
                local canBuyNumB, _ = HappyShopProxy.Instance:GetCanBuyCount(b)
                local canBuyA = canBuyNumA == nil or 0 < canBuyNumA
                local canBuyB = canBuyNumB == nil or 0 < canBuyNumB
                if not canBuyA or not canBuyB then
                    if canBuyA and not canBuyB then
                        return true
                    end
                    if canBuyB and not canBuyA then
                        return false
                    end
                    return a.id < b.id
                else
                    return a.id < b.id
                end
            end)
        return
    else
        return
    end
end

function AfricanPoringData:GetShopItems()
    return self.shopItems
end

function AfricanPoringData:GetRewardItems()
    return self.rewardItemArray
end

function AfricanPoringData:GetRewardItemById(id)
    if not self.rewardItemArray then
        return
    end
    for _, reward in ipairs(self.rewardItemArray) do
        if reward.id == id then
            return reward
        end
    end
end

function AfricanPoringData:GetPoolDatas()
    return self.rewardPoolArray
end

function AfricanPoringData:GetPoolDataByPos(pos)
    return self.rewardPools and self.rewardPools[pos]
end

function AfricanPoringData:CalculateRewardProbability()
    if not self.rewardPoolArray then
        return
    end
    local sum = 0
    for _, pool in ipairs(self.rewardPoolArray) do
        sum = sum + pool:GetWeight()
    end
    for _, pool in ipairs(self.rewardPoolArray) do
        if sum == 0 then
            pool:SetProbability(0)
        else
            pool:SetProbability(pool:GetWeight() / sum)
        end
    end
end

function AfricanPoringData:SetRewardItems(serverData)
    self.rewardItemArray = {}
    self.rewardPools = {}
    self.rewardPoolArray = {}
    self.status = serverData.status
    self.lastStatus = self.status
    self.freeNormalBids = serverData.freenormalcount or 0
    self.nextFreeNormalBidTime = serverData.nextfreenormaltime
    self.nextHit = serverData.lotterycount
    local groupId = self:GetGroupId()
    for _, sData in ipairs(serverData.items) do
        if sData.groupid == groupId then
            local pool = self.rewardPools[sData.pos]
            if not pool then
                pool = AfricanPoringRewardPoolData.new(sData)
                self.rewardPools[pool.pos] = pool
                table.insert(self.rewardPoolArray, pool)
            end
            for _, sItemData in ipairs(sData.items) do
                local rewardItem = self:GetRewardItemById(sItemData.id)
                if not rewardItem then
                    local staticData = Table_AfricanPoringReward[sItemData.id]
                    rewardItem = AfricanPoringRewardData.new(staticData, sItemData)
                    table.insert(self.rewardItemArray, rewardItem)
                end
                pool:AddRewardItem(rewardItem)
            end
            pool:RevealSelectedReward(self.status ~= SceneItem_pb.EAFRICANPORINGSTATUS_UNINIT)
        end
    end
    self:CalculateRewardProbability()
    table.sort(self.rewardPoolArray,
        function(a, b)
            local pos = a.pos
            if not pos then
                return pos
            end
            pos = b.pos
            if not pos then
                return pos
            end
            return a.pos < b.pos
        end)
    self:SortRewardItems()
end

function AfricanPoringData:UpdateRewardItems(serverData)
    if not self.rewardItemArray or not self.rewardPools then
        return
    end
    local groupId = self:GetGroupId()
    self.lastStatus = self.status
    self.status = serverData.status
    self.freeNormalBids = serverData.freenormalcount or 0
    self.nextHit = serverData.lotterycount
    for _, sData in ipairs(serverData.items) do
        if sData.groupid == groupId then
            local pool = self.rewardPools[sData.pos]
            if pool then
                pool:UpdateServerData(sData)
            end
            for _, sItemData in ipairs(sData.items) do
                local rewardItem = self:GetRewardItemById(sItemData.id)
                if rewardItem then
                    rewardItem:SetServerData(sItemData)
                end
            end
            if pool then
                pool:RevealSelectedReward(self.status ~= SceneItem_pb.EAFRICANPORINGSTATUS_UNINIT)
            end
        end
    end
    self:SortRewardItems()
end

function AfricanPoringData:OnReset()
    self.hitPos = nil
    self.lastHitPos = nil
end

function AfricanPoringData:GetOwnedPoolCount()
    local num = 0
    if not self.rewardPools then
        return num
    end
    for _, pool in pairs(self.rewardPools) do
        if pool:IsPoolHit() then
            num = num + 1
        end
    end
    return num
end

function AfricanPoringData:SortRewardItems()
    if self.rewardItemArray then
        table.sort(self.rewardItemArray,
            function(a, b)
                if not a.owned and b.owned then
                    return true
                end
                if a.owned and not b.owned then
                    return false
                end
                if a.probability == b.probability then
                    return a.id < b.id
                else
                    return a.probability < b.probability
                end
            end)
        return
    else
        return
    end
end

function AfricanPoringData:GetNextFreeBidCountdown()
    local h = 0
    local m = 0
    local s = 0
    if self.nextFreeNormalBidTime and 0 < self.nextFreeNormalBidTime then
        local timeLeft = self.nextFreeNormalBidTime - ServerTime.CurServerTime() / 1000
        h, m, s = ClientTimeUtil.GetHourMinSec(timeLeft)
    end
    return h, m, s
end

function AfricanPoringData:GetFreeNormalBidNum()
    return self.freeNormalBids or 0
end

function AfricanPoringData:HasFreeBids()
    return not (not self.freeNormalBids or not (0 < self.freeNormalBids))
end

function AfricanPoringData:GetResetCost()
    local config = self:GetConfig()
    if not config or not config.ResetCost then
        return
    else
        return config.ResetCost.ItemID, config.ResetCost.ItemNum
    end
end

function AfricanPoringData:GetNormalBidCost()
    local config = self:GetConfig()
    if not config or not config.NormalCost then
        return
    else
        return config.NormalCost[1], config.NormalCost[2]
    end
end

function AfricanPoringData:GetSafeBidCost()
    local config = self:GetConfig()
    if not config or not config.LotteryCost then
        return
    end
    local owndCount = self:GetOwnedPoolCount()
    if owndCount and #config.LotteryCost < owndCount then
        owndCount = 0
    end
    local cost = config.LotteryCost[owndCount]
    if cost then
        return cost[1], cost[2]
    else
        return
    end
end

function AfricanPoringData:GetBestRewardItemId()
    local config = self:GetConfig()
    if config then
        return config.BestRewardID
    else
        return
    end
end

function AfricanPoringData:GetBestRewardItemData()
    local bestRewardId = self:GetBestRewardItemId()
    if not bestRewardId then
        return self.bestRewardItemData
    end
    if self.bestRewardItemData then
        if self.bestRewardItemData.staticData.id ~= bestRewardId then
            self.bestRewardItemData:ResetData("AfricanPoringRewardData", bestRewardId)
        end
    else
        self.bestRewardItemData = ItemData.new("AfricanPoringRewardData", bestRewardId)
    end
    return self.bestRewardItemData
end

function AfricanPoringData:RecvBidResult(serverData)
    if not serverData or not serverData.reward_items then
        return
    end
    local groupId = self:GetGroupId()
    if serverData.groupid ~= groupId then
        return
    end
    self.showRewardItemData = {}
    local rewardItems = {}
    for _, sData in ipairs(serverData.reward_items) do
        local itemData = ItemData.new(sData.guid, sData.id)
        itemData:SetItemNum(sData.count or 1)
        table.insert(rewardItems, itemData)
    end
    self.showRewardItemData.items = rewardItems
    self.showRewardItemData.rewardData = self:GetRewardItemById(serverData.rewardid)
    if serverData.action ~= SceneItem_pb.EAFRICANPORING_SECURITY or #rewardItems ~= 0 then
        self.duplicatedSafeBid = nil
    else
        self.duplicatedSafeBid = true
    end
    self.lastHitPos = self.hitPos
    self.hitPos = serverData.hitpos
end

function AfricanPoringData:ClearShowRewardItemQueue()
    self.showRewardItemData = nil
end
