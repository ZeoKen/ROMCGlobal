-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ActivityBattlePassProxy.txt

ActivityBattlePassProxy = class("ActivityBattlePassProxy", pm.Proxy)
ActivityBattlePassProxy.Instance = nil
ActivityBattlePassProxy.NAME = "ActivityBattlePassProxy"
local RewardState = { LOCKED = 0, AVAILABLE = 1, RECEIVED = 2 }

function ActivityBattlePassProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ActivityBattlePassProxy.NAME
    if ActivityBattlePassProxy.Instance == nil then
        ActivityBattlePassProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ActivityBattlePassProxy:Init()
    self.taskIds = {}
    self.taskMap = {}
    self.rewarded_normal_lvs = {}
    self.rewarded_pro_lvs = {}
    self.isPro = {}
    self.exp = {}
    self.maxBPLevel = {}
    self.startTime = {}
    self.endTime = {}
    self.levelData = {}
    self:InitLevelData()
end

function ActivityBattlePassProxy:InitLevelData()
    for activityId, config in pairs(Game.Config_ActBpReward) do
        local datas = self.levelData[activityId]
        if not datas then
            datas = {}
            self.levelData[activityId] = datas
            self.maxBPLevel[activityId] = 0
        end
        local templateData = config[0]
        if templateData then
            for level, v in pairs(templateData) do
                datas[level] = v
                self.maxBPLevel[activityId] = math.max(self.maxBPLevel[activityId], level)
            end
        end
    end
end

function ActivityBattlePassProxy:BatchLevelData(activityId, batchID)
    local datas = self.levelData[activityId]
    if not datas then
        datas = {}
        self.levelData[activityId] = datas
        self.maxBPLevel[activityId] = 0
    end
    local config = Game.Config_ActBpReward[activityId]
    if not config then
        redlog("ActBpReward表中无活动数据：", activityId)
        return
    end
    local batchData = config[batchID]
    if not batchData then
        return
    end
    for level, v in pairs(batchData) do
        datas[level] = v
        self.maxBPLevel[activityId] = math.max(self.maxBPLevel[activityId], level)
    end
end

function ActivityBattlePassProxy:UpdateActTime(act_id, starttime, endtime)
    self.startTime[act_id] = starttime
    self.endTime[act_id] = endtime
end

function ActivityBattlePassProxy:UpdateActBPTarget(targets)
    for i = 1, #targets do
        local actBp = targets[i]
        local taskData = self.taskMap[actBp.act_id]
        local taskList = self.taskIds[actBp.act_id]
        if not taskData then
            taskData = {}
            taskList = {}
            self.taskMap[actBp.act_id] = taskData
            self.taskIds[actBp.act_id] = taskList
        end
        for j = 1, #actBp.targets do
            local atd = actBp.targets[j]
            if not taskData[atd.id] then
                taskData[atd.id] = {}
                taskList[#taskList + 1] = atd.id
            end
            local item = taskData[atd.id]
            item.progress = atd.process or 0
            local item2 = taskData[atd.id]
            item2.state = atd.state or EACTQUESTSTATE.EACT_QUEST_DOING
        end
        for k = 1, #actBp.del_quests do
            local id = actBp.del_quests[k]
            taskData[id] = nil
            TableUtility.ArrayRemove(taskList, id)
        end
    end
end

function ActivityBattlePassProxy:UpdateLevelRewardData(rewardInfos)
    for i = 1, #rewardInfos do
        local info = rewardInfos[i]
        self.rewarded_normal_lvs[info.act_id] = info.rewarded_normal_lv
        self.rewarded_pro_lvs[info.act_id] = info.rewarded_pro_lv
        self.isPro[info.act_id] = info.is_pro
        self.exp[info.act_id] = info.exp
    end
end

function ActivityBattlePassProxy:GetTaskList(activityId)
    local datas = {}
    if not self.taskIds[activityId] then
        return datas
    end
    for i = 1, #self.taskIds[activityId] do
        local id = self.taskIds[activityId][i]
        if self:IsTaskAvailable(activityId, id) then
            datas[#datas + 1] = id
        end
    end
    return datas
end

function ActivityBattlePassProxy:IsTaskAvailable(activityId, taskId)
    local config = Table_ActBpTarget[taskId]
    if not config then
        return false
    end
    local taskData = self.taskMap[activityId]
    if not taskData then
        return false
    end
    local starttime, endtime = nil
    if EnvChannel.IsTFBranch() then
        if not StringUtil.IsEmpty(config.TFGoStartTime) then
            local y, m, d, h, min, s = StringUtil.GetDateData(config.TFGoStartTime)
            starttime = os.time({ day = d, month = m, year = y, hour = h, min = min, sec = s })
        end
        if not StringUtil.IsEmpty(config.TFGoEndTime) then
            local y, m, d, h, min, s = StringUtil.GetDateData(config.TFGoEndTime)
            endtime = os.time({ day = d, month = m, year = y, hour = h, min = min, sec = s })
        end
    else
        if not StringUtil.IsEmpty(config.GoStartTime) then
            local y, m, d, h, min, s = StringUtil.GetDateData(config.GoStartTime)
            starttime = os.time({ day = d, month = m, year = y, hour = h, min = min, sec = s })
        end
        if not StringUtil.IsEmpty(config.GoEndTime) then
            local y, m, d, h, min, s = StringUtil.GetDateData(config.GoEndTime)
            endtime = os.time({ day = d, month = m, year = y, hour = h, min = min, sec = s })
        end
    end
    local curtime = ServerTime.CurServerTime() / 1000
    local preTask = taskData[config.PreID]
    if preTask and preTask.state == EACTQUESTSTATE.EACT_QUEST_DOING then
        return false
    end
    if not starttime or not endtime then
        return true
    end
    return not (not (starttime <= curtime) or not (curtime <= endtime))
end

function ActivityBattlePassProxy:GetTaskData(activityId, id)
    if self.taskMap[activityId] then
        return self.taskMap[activityId][id]
    else
        return
    end
end

function ActivityBattlePassProxy:LevelConfig(activityId, level)
    if self.levelData[activityId] then
        return self.levelData[activityId][level]
    else
        return
    end
end

function ActivityBattlePassProxy:GetNextImportantLv(activityId, level)
    local datas = self.levelData[activityId]
    if not datas then
        return
    end
    for i = level, #datas do
        local data = datas[i]
        if data.Important == 1 then
            return i
        end
    end
end

function ActivityBattlePassProxy:GetCurBPLevel(activityId)
    if not self.levelData[activityId] then
        return
    end
    local exp = self.exp[activityId] or 0
    local maxLv = math.min(self.maxBPLevel[activityId], #self.levelData[activityId])
    for i = 1, maxLv do
        local data = self.levelData[activityId][i]
        if exp < data.NeedExp then
            return i - 1
        end
    end
    return maxLv
end

function ActivityBattlePassProxy:GetCurExp(activityId)
    return self.exp[activityId]
end

function ActivityBattlePassProxy:GetStartTime(activityId)
    local startTime = self.startTime[activityId]
    if startTime then
        return startTime
    end
    do
        local actInfo = ActivityIntegrationProxy.Instance:GetActPersonalActInfo(activityId)
        startTime = actInfo and actInfo.starttime
    end
    return startTime
end

function ActivityBattlePassProxy:GetEndTime(activityId)
    local endTime = self.endTime[activityId]
    if endTime then
        return endTime
    end
    do
        local actInfo = ActivityIntegrationProxy.Instance:GetActPersonalActInfo(activityId)
        endTime = actInfo and actInfo.endtime
    end
    return endTime
end

function ActivityBattlePassProxy:IsNormalRewardReceived(activityId, level)
    return not not (self.rewarded_normal_lvs[activityId]
        and level <= self.rewarded_normal_lvs[activityId])
end

function ActivityBattlePassProxy:IsProRewardReceived(activityId, level)
    return not not (self.rewarded_pro_lvs[activityId] and level <= self.rewarded_pro_lvs[activityId])
end

function ActivityBattlePassProxy:IsNormalRewardLocked(activityId, level)
    local curLevel = self:GetCurBPLevel(activityId)
    return curLevel < level
end

function ActivityBattlePassProxy:IsProRewardLocked(activityId, level)
    local curLevel = self:GetCurBPLevel(activityId)
    return not self.isPro[activityId] or curLevel < level
end

function ActivityBattlePassProxy:IsHaveAvailableReward(activityId)
    local curLevel = self:GetCurBPLevel(activityId)
    local isProAvailable
    for i = 1, curLevel do
        local isNormalAvailable = not self:IsNormalRewardReceived(activityId, i)
        if isNormalAvailable then
            return true
        end
        if self.isPro[activityId] and isProAvailable then
            return true
        end
    end
    return false
end

function ActivityBattlePassProxy:GetProReward(activityId, list)
    if not self.levelData[activityId] then
        return list
    end
    do
        local temp = ReusableTable.CreateTable()
        for i = 1, #self.levelData[activityId] do
            local data = self.levelData[activityId][i]
            for j = 1, #data.ProRewardItems do
                local item = data.ProRewardItems[j]
                local itemData = temp[item.itemid]
                local num = item.num
                if itemData then
                    num = num + itemData.num
                else
                    itemData = ItemData.new(item.itemid, item.itemid)
                    temp[item.itemid] = itemData
                end
                itemData:SetItemNum(num)
            end
        end
        for _, itemData in pairs(temp) do
            list[#list + 1] = itemData
        end
        ReusableTable.DestroyAndClearTable(temp)
    end
    return list
end

function ActivityBattlePassProxy:IsBPAvailable(activityId)
    local starttime = self:GetStartTime(activityId)
    local endtime = self:GetEndTime(activityId)
    if not starttime or not endtime then
        return false
    end
    local curTime = ServerTime.CurServerTime() / 1000
    return curTime <= endtime and starttime <= curTime
end

function ActivityBattlePassProxy:IsUpgradeCanShow(activityId)
    return self:IsBPAvailable() and not self.isPro[activityId]
end

function ActivityBattlePassProxy:GetRewardItemByLevelRange(activityId, startLevel, endLevel,
    rewardList)
    if not (startLevel <= endLevel) then
        return rewardList
    end
    do
        local rewardTable = ReusableTable.CreateTable()

        local function setRewardNum(data, rewardTable)
            local itemId = data.itemid
            local num = data.num
            rewardTable[itemId] = rewardTable[itemId] or 0
            rewardTable[itemId] = rewardTable[itemId] + num
        end

        for i = startLevel, endLevel do
            local levelConfig = self:LevelConfig(activityId, i)
            if levelConfig then
                for j = 1, #levelConfig.RewardItems do
                    setRewardNum(levelConfig.RewardItems[j], rewardTable)
                end
                if self.isPro[activityId] then
                    for j = 1, #levelConfig.ProRewardItems do
                        setRewardNum(levelConfig.ProRewardItems[j], rewardTable)
                    end
                end
            end
        end
        for itemId, num in pairs(rewardTable) do
            local data = ItemData.new(itemId, itemId)
            data:SetItemNum(num)
            TableUtility.InsertSort(rewardList, data,
                function(a, b)
                    return a.staticData.id < b.staticData.id
                end)
        end
        ReusableTable.DestroyAndClearTable(rewardTable)
    end
    return rewardList
end

function ActivityBattlePassProxy:GetBuyPriceByLevelRange(activityId, startLevel, endLevel)
    local price = 0
    if not (startLevel <= endLevel) then
        return price
    end
    for i = startLevel, endLevel do
        local levelConfig = self:LevelConfig(activityId, i)
        local needCoin = levelConfig and levelConfig.NeedCoin or 0
        price = price + needCoin
    end
    return price
end
