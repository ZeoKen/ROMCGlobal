-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/BattleFundData.txt

BattleFundData = class("BattleFundData")
local RewardState = { UnTaken = 1, CannotTake = 2, Taken = 3 }
BattleFundData.RewardState = RewardState

function BattleFundData:ctor(serverData)
    self:SetData(serverData)
end

function BattleFundData:SetData(serverData)
    if not serverData or not GameConfig.BattleFund then
        return
    end
    self.actId = serverData.activityid
    self.startTime = serverData.starttime or 0
    self.buyTime = serverData.buytime or 0
    self.loginDay = serverData.loginday or 0
    self.rewardDays = serverData.rewarddays
    self.freeRewardDays = serverData.freerewarddays
    self.resetDepositReward = serverData.resetdepositreward
    self.extraEndTime = serverData.extra_end_time
    local config = GameConfig.BattleFund[self.actId]
    if not config then
        return
    end
    if not self.rewardDatas then
        self.rewardDatas = {}
        for i, v in pairs(config.Reward) do
            table.insert(self.rewardDatas,
                { day = i, itemId = v[1][1], itemNum = v[1][2], free = false })
        end
        if config.FreeReward and next(config.FreeReward) then
            table.insert(self.rewardDatas, { free = true })
        end
    end
    if not self.rewardDatas then
        self:SortRewardDatas()
        return
    end
    for _, v in ipairs(self.rewardDatas) do
        if v.free == true then
            local nextState = RewardState.Taken
            local nextFreeDay = v.day
            for day, freeReward in pairs(config.FreeReward) do
                if table.ContainsValue(self.freeRewardDays, day) then
                    if not nextFreeDay or nextFreeDay < day then
                        nextFreeDay = day
                        nextState = RewardState.Taken
                    end
                elseif not nextFreeDay or nextState == RewardState.Taken or day < nextFreeDay then
                    nextFreeDay = day
                    if day <= self.loginDay then
                        nextState = RewardState.UnTaken
                    else
                        nextState = RewardState.CannotTake
                    end
                end
            end
            if nextFreeDay then
                v.day = nextFreeDay
                v.state = nextState
                local freeConfig = config.FreeReward[nextFreeDay]
                v.itemId = freeConfig[1][1]
                v.itemNum = freeConfig[1][2]
            end
        elseif table.ContainsValue(self.rewardDays, v.day) then
            v.state = RewardState.Taken
        elseif self.loginDay >= v.day then
            v.state = RewardState.UnTaken
        else
            v.state = RewardState.CannotTake
        end
    end
    self:SortRewardDatas()
end

function BattleFundData:GetTakableRewards()
    local config = GameConfig.BattleFund[self.actId]
    if not config then
        return 0
    end
    local total = 0
    for day, reward in pairs(config.Reward) do
        if day <= self.loginDay then
            if not self.rewardDays or not table.ContainsValue(self.rewardDays, day) then
                total = total + reward[1][2]
            end
        end
    end
    return total
end

function BattleFundData:SortRewardDatas()
    if self.rewardDatas then
        table.sort(self.rewardDatas,
            function(a, b)
                if a.free then
                    return a.state ~= RewardState.Taken
                elseif b.free then
                    return b.state == RewardState.Taken
                elseif a.state == b.state then
                    return a.day < b.day
                else
                    return a.state < b.state
                end
            end)
        return
    else
        return
    end
end

function BattleFundData:GetRewardDatas()
    return self.rewardDatas
end

function BattleFundData:HasUntakenReward()
    if not self.rewardDatas then
        return false
    end
    for _, v in ipairs(self.rewardDatas) do
        if v.state == RewardState.UnTaken then
            return true
        end
    end
    return false
end

function BattleFundData:GetActId()
    return self.actId
end

function BattleFundData:GetConfig()
    if not GameConfig.BattleFund or not self.actId then
        return nil
    else
        return GameConfig.BattleFund[self.actId]
    end
end

function BattleFundData:IsActive()
    local config = self:GetConfig()
    if not config then
        return false
    end
    if not self.startTime or self.startTime <= 0 then
        redlog("BattleFundData:IsActive() 没开始")
        return false
    end
    if not self.rewardDatas or self.rewardDays and #self.rewardDays >= #self.rewardDatas then
        if not self.extraEndTime or not (0 < self.extraEndTime) then
            redlog("BattleFundData:IsActive() 奖励已经领完了")
            return false
        end
        if self.extraEndTime < ServerTime.CurServerTime() / 1000 then
            redlog("BattleFundData:IsActive() 超过可领奖时间")
            return false
        end
    end
    if self.buyTime and self.buyTime ~= 0 then
        return true
    end
    if not config.BuyLimitTime or not (0 < config.BuyLimitTime) then
        if not config.BuyLimitTime or config.BuyLimitTime ~= 0 then
            return true
        end
        redlog("BattleFundData:IsActive() 配置为0的情况，以globalAct时间为准",
            BattleFundProxy.Instance:IsGlobalActActive())
        return BattleFundProxy.Instance:IsGlobalActActive()
    elseif ServerTime.CurServerTime() / 1000 > self.startTime + config.BuyLimitTime then
        redlog("BattleFundData:IsActive() 没购买，并且超过时间了")
        return false
    else
        return true
    end
end

function BattleFundData:CanPurchase()
    if self.canPurchase == false then
        return false
    end
    return not self.purchaseCnt or not (0 < self.purchaseCnt)
end

function BattleFundData:UpdatePurchaseCnt(serverData)
    if not serverData or not serverData.info then
        return
    end
    local config = self:GetConfig()
    if not config then
        return
    end
    local depositId = config.DepositID
    for _, v in ipairs(serverData.info) do
        if v.dataid == depositId then
            self.purchaseCnt = v.count
            self.purchaseLimit = v.limit
            break
        end
    end
end

function BattleFundData:RecvChargeQueryCmd(serverData)
    if not serverData then
        return
    end
    local config = self:GetConfig()
    if not config then
        return
    end
    local depositId = config.DepositID
    if depositId ~= serverData.data_id then
        return
    end
    self.purchaseCnt = serverData.charged_count or 0
    self.canPurchase = serverData.ret
end

function BattleFundData:HasPurchased()
    return self.buyTime and 0 < self.buyTime and true or false
end

function BattleFundData:GetLeftBuyTime()
    local config = self:GetConfig()
    if not config then
        return 0
    end
    if config.BuyLimitTime and 0 < config.BuyLimitTime then
        return self.startTime + config.BuyLimitTime - ServerTime.CurServerTime() / 1000
    end
    if not config.BuyLimitTime or config.BuyLimitTime ~= 0 then
        return
    else
        return BattleFundProxy.Instance:GetGlobalActEndLeftTime()
    end
end

function BattleFundData:GetResetDepositReward()
    return self.resetDepositReward
end

function BattleFundData:HasResetDepositReward()
    local config = self:GetConfig()
    if not config then
        return false
    end
    local resetDepositReward = config.ResetDepositReward
    return not (not resetDepositReward or not next(resetDepositReward))
end
