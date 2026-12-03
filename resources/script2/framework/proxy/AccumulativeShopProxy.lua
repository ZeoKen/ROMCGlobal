-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/AccumulativeShopProxy.txt

autoImport("SupplyDepotData")
AccumulativeShopProxy = class("AccumulativeShopProxy", pm.Proxy)
AccumulativeShopProxy.Instance = nil
AccumulativeShopProxy.NAME = "AccumulativeShopProxy"
local VersionConfig = {}
local tempTable = {}
AccumulativeShopProxy.GoodsTypeEnum = { Deposit = 1, Shop = 2 }
AccumulativeShopProxy.RewardState = { Lock = 0, Unlock = 1, Finished = 2 }
AccumulativeShopProxy.RedTipID = 10733
AccumulativeShopProxy.PageSize = 6

function AccumulativeShopProxy:ctor(proxyName, data)
    self.proxyName = proxyName or AccumulativeShopProxy.NAME
    if AccumulativeShopProxy.Instance == nil then
        AccumulativeShopProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    GameConfig.AccumulativeDeposit = GameConfig.FirstDeposit
    VersionConfig = Table_AccumDeposit
end

function AccumulativeShopProxy:RecvAccumDepositInfo(data)
    if not data then
        return
    end
    self.actEndTime = data.end_time
    self.accumlated_deposit = data.accumlated_deposit
    self.version = data.cur_act
    redlog("RecvAccumDepositInfo", self.version, self.actEndTime, self.accumlated_deposit)
    self:InitRewardConfig()
    if self.finishedReward then
        TableUtility.TableClear(self.finishedReward)
    else
        self.finishedReward = {}
    end
    if data.gotten_rewards then
        for i = 1, #data.gotten_rewards do
            self.finishedReward[ data.gotten_rewards[i] ] = 1
        end
    end
    for index, v in pairs(self.rewardConfig) do
        if self:IsDepositReach(v.price) then
            self.rewardConfig[index].state = self.RewardState.Unlock
        end
        if self.finishedReward[v.idx] == 1 then
            self.rewardConfig[index].state = self.RewardState.Finished
        end
    end
end

function AccumulativeShopProxy:RecvAccumDepositReward(data)
    if not self.rewardConfig or not self.finishedReward then
        redlog("AccumulativeShopProxy:RecvAccumDepositReward", "not ever RecvAccumDepositInfo")
        return
    end
    if not data or not data.get_reward then
        return
    end
    self.finishedReward[data.get_reward] = 1
    for index, v in pairs(self.rewardConfig) do
        if self.finishedReward[v.idx] == 1 then
            self.rewardConfig[index].state = self.RewardState.Finished
        end
    end
end

function AccumulativeShopProxy:GetShopConfig()
    if not self.version then
        return
    end
    local currentVersion = VersionConfig[self.version]
    if not currentVersion then
        redlog("AccumulativeShopProxy:GetShopConfig", "fail to get VersionConfig. version is:",
            self.version)
    end
    return 0, currentVersion and currentVersion.ShopID
end

function AccumulativeShopProxy:CallQueryShopConfig()
    local noviceshop_type, noviceshop_id = self:GetShopConfig()
    self.noviceshop_id = noviceshop_id
    self.noviceshop_type = noviceshop_type
    local shopData = ShopProxy.Instance:GetShopDataByTypeId(self.noviceshop_type, self.noviceshop_id)
    local goods = shopData and shopData:GetGoods() or {}
    HappyShopProxy.Instance.shopType, HappyShopProxy.Instance.params = self.noviceshop_type, self.noviceshop_id
    if not shopData or not next(goods) then
        HappyShopProxy.Instance.shopType, HappyShopProxy.Instance.params = self.noviceshop_type, self.noviceshop_id
        ShopProxy.Instance:CallQueryShopConfig(self.noviceshop_type, self.noviceshop_id)
        return
    end
    if UIManagerProxy.Instance:HasUINode(PanelConfig.NoviceShopView) then
        return
    end
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.NoviceShopView })
end

function AccumulativeShopProxy:RecvQueryShopConfig(servicedata)
    local type = servicedata.type
    local shopID = servicedata.shopid
    if type ~= self.noviceshop_type or shopID ~= self.noviceshop_id then
        return
    end
    if UIManagerProxy.Instance:HasUINode(PanelConfig.NoviceShopView) then
        return
    end
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.NoviceShopView })
end

function AccumulativeShopProxy:GetShopItems()
    TableUtility.ArrayClear(tempTable)
    if self.version then
        local shop_type, shop_id = self:GetShopConfig()
        local shopData = ShopProxy.Instance:GetShopDataByTypeId(shop_type, shop_id)
        if shopData then
            local config = shopData:GetGoods()
            for k, v in pairs(config) do
                local entry = {}
                entry.goodsID = k
                entry.GoodsType = AccumulativeShopProxy.GoodsTypeEnum.Shop
                TableUtility.ArrayPushBack(tempTable, entry)
            end
        end
        table.sort(tempTable,
            function(l, r)
                return l.goodsID < r.goodsID
            end)
        local currentVersion = VersionConfig[self.version]
        if currentVersion.DepositID then
            for i = 1, #currentVersion.DepositID do
                local entry = {}
                entry.depositID = currentVersion.DepositID[i]
                entry.GoodsType = AccumulativeShopProxy.GoodsTypeEnum.Deposit
                TableUtility.ArrayPushBack(tempTable, entry)
            end
        end
    else
        redlog("no version")
    end
    return tempTable
end

function AccumulativeShopProxy:UpdateRedTip()
    RedTipProxy.Instance:UpdateRedTip(AccumulativeShopProxy.RedTipID)
end

function AccumulativeShopProxy:GetEndDate()
    return self.actEndTime
end

function AccumulativeShopProxy:ClearEndDate()
    self.actEndTime = 0
end

function AccumulativeShopProxy:InitRewardConfig()
    if not self.version then
        return
    end
    if self.rewardConfig then
        TableUtility.ArrayClear(self.rewardConfig)
    else
        self.rewardConfig = {}
    end
    do
        local config = VersionConfig[self.version]
        if not config then
            return
        end
        for i = 1, #config.Reward do
            local single = {}
            single.price = 0
            if config.Reward[i].any_deposit then
                single.price = -1
            elseif config.Reward[i].need_deposit then
                single.price = config.Reward[i].need_deposit
            end
            single.itemid = config.Reward[i].reward[1]
            single.count = config.Reward[i].reward[2]
            single.state = self.RewardState.Lock
            single.idx = i
            single.extraTip = config.Reward[i].extraTip
            single.showNpc = config.Reward[i].ShowNpc
            single.showItem = config.Reward[i].ShowItem
            single.adText = config.Reward[i].AdText
            table.insert(self.rewardConfig, single)
        end
    end
end

function AccumulativeShopProxy:IsDepositReach(price)
    local acc = self.accumlated_deposit or 0
    if price == -1 then
        return 0 < acc
    end
    if not price then
        price = 0
    end
    if math.floor(price) ~= price or math.floor(acc) ~= acc then
        return math.RoundDecimalPlaces(price, 2) <= math.RoundDecimalPlaces(acc, 2)
    else
        return price <= acc
    end
end

function AccumulativeShopProxy:GetPageCount()
    local count = self.rewardConfig and #self.rewardConfig or 0
    if count <= 0 then
        return 1
    else
        return math.ceil(count / AccumulativeShopProxy.PageSize)
    end
end

function AccumulativeShopProxy:GetPageReward(page, slot)
    if self.rewardConfig then
        return self.rewardConfig[(page - 1) * AccumulativeShopProxy.PageSize + slot]
    else
        return nil
    end
end

function AccumulativeShopProxy:GetShopViewConfig()
    local row = self.version and VersionConfig[self.version]
    if not row or not row.ShowNpc or row.ShowNpc == 0 then
        return PanelConfig.AccumulativeShopViewType2
    else
        return PanelConfig.AccumulativeShopView
    end
end

function AccumulativeShopProxy:GetPageShow(page)
    if not page then
        page = 1
    end
    local npc, ad, itemId = nil
    local hasPageShow = false
    local from = (page - 1) * AccumulativeShopProxy.PageSize + 1
    local to = math.min(self.rewardConfig and #self.rewardConfig or 0,
        page * AccumulativeShopProxy.PageSize)
    for i = from, to do
        local v = self.rewardConfig[i]
        if v.showNpc and v.showNpc ~= 0 then
            npc = v.showNpc
            hasPageShow = true
        end
        if v.showItem and v.showItem ~= 0 then
            itemId = v.showItem
            hasPageShow = true
        end
        if v.adText and v.adText ~= "" then
            ad = v.adText
            hasPageShow = true
        end
    end
    local row = self.version and VersionConfig[self.version]
    if not hasPageShow and row then
        npc = row.ShowNpc
        itemId = row.ShowItem
        ad = row.AdText
    end
    return npc, ad, itemId
end

function AccumulativeShopProxy:GetActivityName()
    local row = self.version and VersionConfig[self.version]
    if row and row.ActivityName and row.ActivityName ~= "" then
        return row.ActivityName
    end
    return GameConfig.AccumDeposit and GameConfig.AccumDeposit.ActivityName
end

function AccumulativeShopProxy:GetRewardDataByID(id)
    return self.rewardConfig and self.rewardConfig[id]
end

function AccumulativeShopProxy:CheckAchieved(price)
    return self.finishedReward and self.finishedReward[price]
end

function AccumulativeShopProxy:GetNPCID(page)
    local npc = self:GetPageShow(page)
    return npc
end

function AccumulativeShopProxy:GetADText(page)
    local _, ad = self:GetPageShow(page)
    return ad
end

function AccumulativeShopProxy:CheckValidTime()
    local endDate = self:GetEndDate()
    if not endDate or endDate <= 0 then
        return false
    end
    local lefttime = endDate - ServerTime.CurServerTime() / 1000
    return 0 < lefttime
end

function AccumulativeShopProxy:GetAccumulatedDeposit()
    return self.accumlated_deposit or 0
end

function AccumulativeShopProxy:InitCurrencyType()
    if self.version then
        local deposit = VersionConfig[self.version] and VersionConfig[self.version].DepositID
        if deposit then
            self.currencyType = Table_Deposit[ deposit[1] ].CurrencyType
        else
            redlog("not deposit")
            self.currencyType = VersionConfig[self.version]
                and VersionConfig[self.version].CurrencyType
        end
        if not self.currencyType then
            for _, v in pairs(Table_Deposit) do
                if v.CurrencyType then
                    self.currencyType = v.CurrencyType
                    break
                end
            end
        end
    else
        redlog("not version")
    end
end

function AccumulativeShopProxy:GetCurrencyType()
    if not self.currencyType then
        self:InitCurrencyType()
    end
    return self.currencyType or "￥"
end

function AccumulativeShopProxy:CanShow()
    local lastopen = LocalSaveProxy.Instance:GetNoviceShopOpened()
    local intime = self.actEndTime and self.actEndTime > ServerTime.CurServerTime() / 1000
    redlog("CanShow", lastopen, self.actEndTime, ServerTime.CurServerTime() / 1000)
    local ok
    if not lastopen or lastopen == 0 then
        ok = intime
    else
        ok = false
    end
    return ok
end

function AccumulativeShopProxy:UpdateaRedTip()
    local isInRed = RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_PET_ADVENTURE)
    return isInRed
end

function AccumulativeShopProxy:UpdateaRewardTip()
    if not self.rewardConfig then
        return false
    end
    for index, value in pairs(self.rewardConfig) do
        if value.state == self.RewardState.Unlock then
            return true
        end
    end
    return false
end
