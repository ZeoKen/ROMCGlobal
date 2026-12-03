-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Shop/ShopItemData.txt

ShopItemData = class("ShopItemData")
ShopItemData.LockType = {
    Quest = SessionShop_pb.ESHOPLOCKTYPE_QUEST,
    GuildBuilding = SessionShop_pb.ESHOPLOCKTYPE_GUILDBUILDING,
    Manual = SessionShop_pb.ESHOPLOCKTYPE_MANUAL,
    RefineLevel = SessionShop_pb.ESHOPLOCKTYPE_REFINE_LV,
    AdventureAppend = SessionShop_pb.ESHOPLOCKTYPE_ADVENTUREAPPEND,
    GVGExcellentRank = SessionShop_pb.ESHOPLOCKTYPE_GVG_EXCELLENT_RANK
}
ShopItemData.PresentType = {
    Normal = SessionShop_pb.EPRESENTTYPE_NORMAL,
    Lock = SessionShop_pb.EPRESENTTYPE_LOCK
}
local CYCLE_DAY_SEC = 86400
local CYCLE_MAX_LOOP = 240

local function _GetServerDateByCycle(timestamp)
    local timezone = ServerTime.SERVER_TIMEZONE or 0
    return ServerTime.Ori_OsDate("!*t", timestamp + timezone * 3600)
end

local function _AddMonthsByCycle(timestamp, months)
    if not timestamp or months == 0 then
        return timestamp
    end
    local date = _GetServerDateByCycle(timestamp)
    local totalMonths = date.year * 12 + (date.month - 1) + months
    local year = math.floor(totalMonths / 12)
    local month = totalMonths % 12 + 1
    local monthStart = os.time({
        year = year,
        month = month,
        day = 1,
        hour = date.hour,
        min = date.min,
        sec = date.sec
    })
    return monthStart + (date.day - 1) * CYCLE_DAY_SEC
end

local function _AdvanceCycleTime(timestamp, cycleType, intervalTime, times)
    if not timestamp then
        return nil
    end
    if times <= 0 then
        return timestamp
    end
    if cycleType == "daily" then
        return timestamp + CYCLE_DAY_SEC * times
    end
    if cycleType == "weekly" then
        return timestamp + 7 * CYCLE_DAY_SEC * times
    end
    if cycleType == "monthly" then
        return _AddMonthsByCycle(timestamp, times)
    end
    if cycleType == "seasonly" then
        return _AddMonthsByCycle(timestamp, 3 * times)
    end
    if cycleType == "yearly" then
        return _AddMonthsByCycle(timestamp, 12 * times)
    end
    if cycleType == "periodly" then
        return timestamp + intervalTime * times
    end
    if cycleType == "multimonthly" then
        return _AddMonthsByCycle(timestamp, intervalTime * times)
    else
        return nil
    end
end

function ShopItemData:ctor(data)
    self:SetData(data)
end

function ShopItemData:SetData(data)
    self.id = data.id
    self.ShopOrder = data.shoporder
    if data.itemid ~= 0 then
        self.goodsID = data.itemid
    end
    if data.num ~= 0 then
        self.goodsCount = data.num
    end
    if data.skillid ~= 0 then
        self.SkillID = data.skillid
    end
    if data.haircolorid ~= 0 then
        self.hairColorID = data.haircolorid
    end
    if data.clothcolorid ~= 0 then
        self.clothColorID = data.clothcolorid
    end
    self.PreCost = data.precost
    self.ItemID = data.moneyid
    self.ItemCount = data.moneycount
    if data.moneyid2 ~= 0 then
        self.ItemID2 = data.moneyid2
        self.ItemCount2 = data.moneycount2
    end
    self.business = data.business
    self.des = data.des
    if string.find(self.des, "%s") then
        self.des = string.format(self.des, data.des_option[1])
    end
    self.LevelDes = data.levdes
    self.BaseLv = data.lv
    self.Discount = data.discount
    self.discountMax = data.discountmax
    self.actDiscount = data.actdiscount
    self.LimitType = data.limittype
    self.LimitNum = data.maxcount
    if data.ifmsg ~= 0 then
        self.IfMsg = data.ifmsg
    end
    if data.removedate ~= 0 then
        self.RemoveDate = data.removedate
    end
    if data.adddate ~= 0 then
        self.AddDate = data.adddate
    end
    if not data.original_remove_date or not (0 < data.original_remove_date) then
        self.originalRemoveDate = nil
    else
        self.originalRemoveDate = data.original_remove_date
    end
    self.extraDes = data.extrades
    self.lockType = data.locktype
    self.lockArg = data.lockarg
    self.produceNum = data.producenum
    self.MenuID = data.menuid
    self.source = data.source
    self.itemtype = data.itemtype
    self.secDiscount = data.secondiscount or 0
    self.noticedate = data.noticedate
    local presentation = data.presentation
    if presentation.presenttype == ShopItemData.PresentType.Normal then
        self.presentType = nil
        self.presentMsgid = nil
        self.presentMenuids = nil
    else
        self.presentType = presentation.presenttype
        if presentation.msgid ~= 0 then
            self.presentMsgid = presentation.msgid
        end
        if 0 < #presentation.menuid then
            local presentMenuids = self.presentMenuids
            if presentMenuids == nil then
                presentMenuids = {}
                self.presentMenuids = presentMenuids
            else
                TableUtility.ArrayClear(presentMenuids)
            end
            for i = 1, #presentation.menuid do
                presentMenuids[#presentMenuids + 1] = presentation.menuid[i]
            end
        end
    end
    if self.lockType and self.lockType ~= 0 and data.lock_params then
        local params = data.lock_params.params
        self.lockParams = QuestDataUtil.parseActionParams(params)
    end
    self.shopType = data.shoptype
    self:_SetMenu(self.shopType)
    self.menuHide = self.lock and nil ~= data.menushow and data.menushow ~= 0
    self.tabid = data.tabid
    self.maxlimitnum = data.maxlimitnum
    self.isGoodData = true
    local itemType = nil
    if not self.goodsID or not Table_Item[self.goodsID] then
        self.nameZh = ""
    else
        self.nameZh = Table_Item[self.goodsID].NameZh or ""
        local item_type = Table_Item[self.goodsID].Type
        if Table_ItemType[item_type] then
            local Name = Table_ItemType[item_type].Name
            itemType = Name or ""
        else
            itemType = ""
        end
    end
    self.itemTypeName = itemType
    self.unlocknextid = data.unlocknextid
    self.unlocknextcount = data.unlocknextcount
    self.unlockpreid = data.unlockpreid
    self.next_buy_time = data.next_buy_time
    self.timeLimitNums = nil
    if data.timelimitnum and 0 < #data.timelimitnum then
        local tierList = {}
        for i = 1, #data.timelimitnum do
            local entry = data.timelimitnum[i]
            local day = entry.day or 0
            if 0 < day then
                local num = #tierList + 1
                local tbl = { day = day }
                tbl.limitNum = entry.limit_num or 0
                tierList[num] = tbl
            end
        end
        if 0 < #tierList then
            table.sort(tierList,
                function(a, b)
                    return a.day < b.day
                end)
            self.timeLimitNums = tierList
        end
    end
    self.cycleType = data.cycle_type
    self.cycleInterval = data.cycle_interval or 0
    self.cycleIntervalTime = data.cycle_interval_time or 0
    if not self.cycleType or self.cycleType == "" then
        self.cycleStartTime = nil
        self.cycleEndTime = nil
    else
        self.cycleStartTime = ClientTimeUtil.GetOSDateTime(data.cycle_start_time)
        self.cycleEndTime = ClientTimeUtil.GetOSDateTime(data.cycle_end_time)
    end
    self.quality = data.quality
    if data.showinfo and 0 < #data.showinfo then
        self.showInfo = NewRechargeProxy.ParseItemShowInfo_Shop(data.showinfo, self.goodsID)
    end
    if data.acclimitshow == nil or not (1 < #data.acclimitshow) then
        self.accAreadyBuyCount = 0
        self.accMaxBuyLimitNum = 0
    else
        self.accAreadyBuyCount = data.acclimitshow[1]
        self.accMaxBuyLimitNum = data.acclimitshow[2]
    end
    local changeCost = data.change_cost
    if changeCost and 0 < #changeCost then
        self.changeCost = {}
        for i = 1, #changeCost do
            local stepCost = {}
            TableUtility.TableShallowCopy(stepCost, changeCost[i])
            table.insert(self.changeCost, stepCost)
        end
    end
    self.sum_count = data.sum_count or 0
    self.cycleGiftGroup = data.cyclegiftgroup
    self.cycleGiftType = data.cyclegifttype
    self.cycleGiftCycle = data.cyclegiftcycle
    self.refinelv = data.refinelv
    if data.gift and 0 < data.gift.itemid then
        self.giftItem = ItemData.new("gift", data.gift.itemid)
        self.giftItem.num = data.gift.count
        self.giftItem.isReceived = data.gift.isbuy
    end
end

function ShopItemData:RefreshMenuUnlock()
    self:_SetMenu(self.shopType)
end

function ShopItemData:_SetMenu(shoptype)
    self.menuLockDesc = nil
    self.lockReasonDesc = nil
    if self.lockType == ShopItemData.LockType.GuildBuilding then
        self.lock = GuildBuildingProxy.Instance:ShopGoodsLocked(shoptype, self.id)
        if self.lock then
            self.lockReasonDesc = self.lockArg
        end
    elseif self.MenuID == 0 or FunctionUnLockFunc.Me():CheckCanOpen(self.MenuID) then
        if self.lockType == ShopItemData.LockType.AdventureAppend then
            local appendId = self.lockArg and self.lockArg ~= nil and tonumber(self.lockArg) or 0
            local appendData = AdventureDataProxy.Instance:GetAdventureAppendDataByAppendId(appendId)
            if appendData and appendData:isCompleted() then
                ServiceSceneManualProxy.Instance:CallGetQuestReward(appendData.staticId)
            end
            if not appendData or not appendData.finish then
                self.lock = true
            else
                self.lock = false
            end
        elseif self.lockType == ShopItemData.LockType.Manual then
            self.lock = not AdventureDataProxy.Instance:IsFurnitureUnlock(self.goodsID)
            if self.lock then
                self.menuLockDesc = ZhString.HappyShop_ManulLock
            end
        elseif self.lockType == ShopItemData.LockType.RefineLevel then
            if self.lockParams then
                local pack = self.lockParams.pack
                local packCheckList = {}
                for _, index in pairs(pack) do
                    table.insert(packCheckList, tonumber(index))
                end
                local pos = self.lockParams.pos
                local sites = {}
                for _, site in pairs(pos) do
                    table.insert(sites, tonumber(site))
                end
                local level = self.lockParams.level or 0
                local totalRefineLv = 0
                for i = 1, #packCheckList do
                    totalRefineLv = totalRefineLv
                        + BagProxy.Instance:GetTotalEquipRefineLvBySites(packCheckList[i], sites)
                end
                if totalRefineLv < tonumber(level) then
                    self.lock = true
                else
                    self.lock = false
                end
                local formatStr = self.lockArg
                self.menuLockDesc = string.format(formatStr, totalRefineLv)
            end
        elseif self.noticedate == 0 then
            if self.lockType ~= ShopItemData.LockType.GVGExcellentRank or not self.lockParams.rank then
                self.lock = false
            else
                local myRank = GvgProxy.Instance:GetExcellentRank() or 0
                local needRank = tonumber(self.lockParams.rank)
                self.lock = myRank == nil or myRank < needRank
                if self.lock then
                    local rankConfig = GameConfig.ExcellentRankName
                        and GameConfig.ExcellentRankName[needRank]
                    self.lockReasonDesc = string.format(ZhString.HappyShop_GVGExcellentRank,
                        rankConfig.name)
                end
            end
        else
            self.lock = self.AddDate > ServerTime.CurServerTime() / 1000
            if self.lock then
                local validTime = os.date("*t", self.AddDate)
                self.menuLockDesc = string.format(ZhString.HappyShop_NoticeTime, validTime.month,
                    validTime.day, validTime.hour)
            end
        end
    else
        self.lock = true
        local data = Table_MenuUnclock[self.goodsID]
        if data ~= nil and 0 < #data.MenuDes then
            self.menuLockDesc = data.MenuDes
        end
        if self.lockType == ShopItemData.LockType.Quest then
            local infos = string.split(self.lockArg, "|")
            if not infos or not (1 < #infos) then
                self.lockReasonDesc = string.format(ZhString.HappyShop_Lock, infos[1])
            else
                self.lockReasonDesc = string.format(ZhString.HappyShop_ProfessionQuestLock, infos[1],
                    infos[2])
            end
        elseif self.lockArg ~= "" then
            local menuConfig = Table_Menu[self.MenuID]
            local condition = menuConfig and menuConfig.Condition
            local manualUnlock = condition and condition.manualunlock
            local achieve = condition and condition.achieve
            if manualUnlock then
                local type = manualUnlock and manualUnlock[1] and manualUnlock[1][1]
                if type == 1 then
                    local totalUnlock = AdventureDataProxy.Instance:GetUnlockBrief_Fashion()
                    self.menuLockDesc = string.format(self.lockArg, totalUnlock)
                elseif type == 10 then
                    local unlock, total = AdventureAchieveProxy.Instance:getTotalAchieveProgress()
                    self.menuLockDesc = string.format(self.lockArg, unlock)
                else
                    self.menuLockDesc = self.lockArg
                end
            elseif achieve then
                local achieveID = achieve[1]
                local type = AdventureAchieveProxy.Instance:getTopCategoryIdByAchiveId(achieveID)
                local bagData = AdventureAchieveProxy.Instance.bagMap[type]
                if bagData then
                    local achieveData = bagData:GetItemByStaticID(achieveID)
                    if achieveData then
                        if not achieveData:getCompleteString() then
                            self.lock = true
                        end
                        local process = achieveData.process or 0
                        self.menuLockDesc = string.format(self.lockArg, process)
                    end
                end
            else
                self.menuLockDesc = self.lockArg
            end
        end
    end
end

function ShopItemData:SetCurProduceNum(num)
    if not num or not self.produceNum or not (0 < self.produceNum) then
        return
    end
    do
        local curNum = self.produceNum - num
        if curNum < 0 then
            curNum = 0
        end
        self.curProduceNum = curNum
    end
end

function ShopItemData:CheckCanRemove()
    return not (not self.RemoveDate or not (ServerTime.CurServerTime() / 1000 >= self.RemoveDate))
end

function ShopItemData:CheckIsNewAdd()
    if not self.AddDate then
        return false
    end
    local newItemRange = GameConfig.ZenyShop and GameConfig.ZenyShop.NewItemTimeRange
    return not (not newItemRange
        or not (ServerTime.CurServerTime() / 1000 < self.AddDate + newItemRange * 3600))
end

function ShopItemData:CheckLimitType(index)
    if not self.LimitType then
        return false
    end
    return 0 < self.LimitType & index
end

function ShopItemData:GetGoodsCount()
    return self.goodsCount or 1
end

function ShopItemData:GetItemData()
    if self.goodsID and self.itemData == nil then
        self.itemData = ItemData.new("shop", self.goodsID)
        if self.itemData:IsEquip() and self.refinelv and self.refinelv ~= 0 then
            self.itemData.equipInfo:SetRefine(self.refinelv)
        end
    end
    if not self.itemData
        or not self.itemData.IsSnowGem
        or not self.itemData:IsSnowGem()
        or not self.itemData.SetSnowGemData then
        return self.itemData
    end
    do
        local stoneData = SnowCrownProxy
            and SnowCrownProxy.Instance
            and SnowCrownProxy.Instance:GetStoneBookData(self.goodsID)
        local itemData = self.itemData
        local SetSnowGemData = itemData.SetSnowGemData
        local tbl = { id = self.goodsID }
        tbl.level = stoneData and stoneData.lv or 0
        tbl.advlv = stoneData and stoneData.advlv or 1
        tbl.advexp = stoneData and stoneData.advexp or 0
        SetSnowGemData(itemData, tbl)
    end
    return self.itemData
end

function ShopItemData:GetLock()
    return self.lock
end

function ShopItemData:GetComplexLockDesc()
    local desc = nil
    if self.lockType == ShopItemData.LockType.AdventureAppend then
        local appendId = tonumber(self.lockArg)
        desc = AdventureAppendData.GetUnlockDesc(appendId)
        if desc then
            desc = string.format(ZhString.HappyShop_UnlockKillMonster, desc)
        end
    end
    if desc == nil then
        desc = self:GetMenuDes()
    end
    return desc
end

function ShopItemData:GetMenuDes()
    local desc = self:GetLockDesc()
    if desc == nil then
        return self.lockReasonDesc
    else
        return desc
    end
end

function ShopItemData:GetQuestLockDes()
    if self.lockType == ShopItemData.LockType.Quest then
        return self.lockReasonDesc
    else
        return nil
    end
end

function ShopItemData:GetLockDesc()
    return self.menuLockDesc
end

function ShopItemData:GetLockType()
    return self.lockType
end

function ShopItemData:GetActDiscountCanBuyCount()
    if self.actDiscount == 0 or not self.discountMax then
        return
    end
    local canBuyCount = self.discountMax - HappyShopProxy.Instance:GetDiscountItemCount(self.id)
    if canBuyCount < 0 then
        canBuyCount = 0
    end
    return canBuyCount
end

function ShopItemData:GetBuyDiscountPrice(price, count)
    local discount = self.Discount
    local actDiscount = self.actDiscount
    local leftCount = 0
    local discountPrice = 0
    if 0 < self.secDiscount then
        price = price * self.secDiscount / 100
    end
    if not self.changeCost or not (0 < #self.changeCost) then
        if actDiscount ~= 0 then
            local canBuyCount = self.discountMax
                - HappyShopProxy.Instance:GetDiscountItemCount(self.id)
            if canBuyCount < 0 then
                canBuyCount = 0
            end
            leftCount = count - canBuyCount
            if not (0 < leftCount) then
                return self:_GetPrice(price, actDiscount, count), actDiscount
            end
            discountPrice = self:_GetPrice(price, actDiscount, canBuyCount)
        end
        if 0 < leftCount then
            return discountPrice + self:_GetPrice(price, discount, leftCount), discount
        else
            return self:_GetPrice(price, discount, count), discount
        end
    end
    local canBuyCount = self.discountMax
    if actDiscount ~= 0 then
        canBuyCount = self.discountMax - HappyShopProxy.Instance:GetDiscountItemCount(self.id)
    end
    if canBuyCount < 0 then
        canBuyCount = 0
    end
    local curCount = self.sum_count or 0
    local targetCount = curCount + count
    local curStep = 1
    for i = curCount + 1, targetCount do
        for j = curStep, #self.changeCost do
            local costStep = self.changeCost[j]
            if costStep.mincount <= i and i <= costStep.maxcount or costStep.maxcount == 0 then
                curStep = j
                if 0 < canBuyCount then
                    discountPrice = discountPrice
                        + self:_GetPrice(costStep.moneycount, actDiscount, 1)
                    canBuyCount = canBuyCount - 1
                else
                    discountPrice = discountPrice + self:_GetPrice(costStep.moneycount, discount, 1)
                end
            end
        end
    end
    return discountPrice, 0 < canBuyCount and actDiscount or discount
end

function ShopItemData:_GetPrice(price, discount, count)
    return math.floor(price * discount / 100) * count
end

function ShopItemData:GetTotalBuyDiscount(totalCost)
    if self.business == 1 then
        local buyDiscount = ((Game.Myself.data.props:GetPropByName("BuyDiscount"))):GetValue()
            / 1000
        local discount = math.floor(totalCost * buyDiscount)
        return buyDiscount, discount, totalCost - discount
    else
        return 0, 0, totalCost
    end
end

function ShopItemData:GetBuyFinalPrice(price, count)
    local totalPrice = self:GetBuyDiscountPrice(price, count)
    local discount, discountCount = nil
    local totalBuyDiscount, totalBuyDiscount2, totalBuyDiscount3 = self:GetTotalBuyDiscount(totalPrice)
    totalPrice = totalBuyDiscount3
    discountCount = totalBuyDiscount2
    return totalPrice, discountCount
end

function ShopItemData:SetSoldCount(server_soldCount)
    self.soldCount = server_soldCount
end

function ShopItemData:CheckPresentMenu()
    if self.presentMenuids == nil then
        return false
    end
    do
        local _FunctionUnLockFunc = FunctionUnLockFunc.Me()
        for i = 1, #self.presentMenuids do
            if _FunctionUnLockFunc:CheckCanOpen(self.presentMenuids[i]) then
                return true
            end
        end
    end
    return false
end

function ShopItemData:GetNextBuyTime()
    return self.next_buy_time
end

function ShopItemData:GetCycleWindow(nowSec)
    local cycleType = self.cycleType
    if not cycleType or cycleType == "" then
        return nil
    end
    local intervalTime = self.cycleIntervalTime or 0
    if (cycleType == "periodly" or cycleType == "multimonthly") and intervalTime <= 0 then
        return nil
    end
    local cycleStartTime = self.cycleStartTime
    local baseEnd = self.cycleEndTime
    if not cycleStartTime or not baseEnd then
        return nil
    end
    if not nowSec then
        nowSec = ServerTime.CurServerTime() / 1000
    end
    local dayInAdvance = self.cycleInterval or 0
    dayInAdvance = dayInAdvance * CYCLE_DAY_SEC
    local k = 0
    while k < CYCLE_MAX_LOOP do
        local endTime = _AdvanceCycleTime(baseEnd, cycleType, intervalTime, k)
        if not endTime then
            return nil
        end
        if nowSec < endTime - dayInAdvance then
            break
        end
        k = k + 1
    end
    if CYCLE_MAX_LOOP <= k then
        return nil
    end
    local startTime = _AdvanceCycleTime(cycleStartTime, cycleType, intervalTime, k)
    local endTime = _AdvanceCycleTime(baseEnd, cycleType, intervalTime, k)
    local nextStartTime = _AdvanceCycleTime(cycleStartTime, cycleType, intervalTime, k + 1)
    if not startTime or not endTime or not nextStartTime then
        return nil
    end
    local finalStart = startTime - dayInAdvance
    local finalEnd = endTime - dayInAdvance
    if finalEnd <= finalStart then
        return nil
    else
        return {
            startTime = finalStart,
            endTime = finalEnd,
            nextStartTime = nextStartTime - dayInAdvance
        }
    end
end

function ShopItemData:GetTimeLimitDay(nowSec)
    if not self.timeLimitNums or not self.AddDate or self.AddDate <= 0 then
        return nil
    end
    if not nowSec then
        nowSec = ServerTime.CurServerTime() / 1000
    end
    return math.floor((nowSec - self.AddDate) / CYCLE_DAY_SEC) + 1
end

function ShopItemData:GetCurTimeLimitEntry(nowSec)
    if not self.timeLimitNums then
        return nil
    end
    local day = self:GetTimeLimitDay(nowSec)
    if not day then
        return nil
    end
    local curEntry = nil
    for i = 1, #self.timeLimitNums do
        if not (self.timeLimitNums[i].day <= day) then
            break
        end
        curEntry = self.timeLimitNums[i]
    end
    return curEntry or self.timeLimitNums[1]
end

function ShopItemData:GetNextTimeLimitEntry(nowSec)
    if not self.timeLimitNums then
        return nil
    end
    local day = self:GetTimeLimitDay(nowSec)
    if not day then
        return nil
    end
    for i = 1, #self.timeLimitNums do
        if day < self.timeLimitNums[i].day then
            return self.timeLimitNums[i]
        end
    end
    return nil
end

function ShopItemData:GetNextTimeLimitTime(nowSec)
    local entry = self:GetNextTimeLimitEntry(nowSec)
    if not entry or not self.AddDate or self.AddDate <= 0 then
        return nil
    else
        return self.AddDate + (entry.day - 1) * CYCLE_DAY_SEC
    end
end

function ShopItemData:GetChangeCost(index)
    local curIndex = index or self.sum_count + 1
    if not self.changeCost or not (0 < #self.changeCost) then
        return
    end
    for i = 1, #self.changeCost do
        local stepCost = self.changeCost[i]
        if stepCost.mincount <= curIndex and curIndex <= stepCost.maxcount then
            return stepCost.moneycount
        end
    end
    return self.changeCost[#self.changeCost].moneycount
end

function ShopItemData:IsCycleGift()
    local cycleGiftGroup = self.cycleGiftGroup
    if not cycleGiftGroup then
        return cycleGiftGroup
    end
    return 0 < self.cycleGiftGroup
end

function ShopItemData:HasPreUnlockId()
    local unlockpreid = self.unlockpreid
    if not unlockpreid then
        return unlockpreid
    end
    return 0 < self.unlockpreid
end

function ShopItemData:HasNextUnlockId()
    local unlocknextid = self.unlocknextid
    if not unlocknextid then
        return unlocknextid
    end
    return 0 < self.unlocknextid
end

function ShopItemData:GetRemoveDate()
    if not self:IsCycleGift() or self.cycleGiftCycle ~= 1 then
        return self.RemoveDate
    else
        return ClientTimeUtil.GetWeeklyRefreshTime()
    end
end

function ShopItemData:GetRealItemID()
    return self.goodsID
end

function ShopItemData:SetGiftState(isReceived)
    if self.giftItem then
        self.giftItem.isReceived = isReceived
    end
end
