-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ServantRecommendProxy.txt

autoImport("ServantRecommendItemData")
autoImport("DailyMonsterData")
ServantRecommendProxy = class("ServantRecommendProxy", pm.Proxy)
ServantRecommendProxy.Instance = nil
ServantRecommendProxy.NAME = "ServantRecommendProxy"
ServantRecommendProxy.TSHORTCUT = 5
ServantRecommendProxy.STATUS = {
    GO = SceneUser2_pb.ERECOMMEND_STATUS_GO,
    RECEIVE = SceneUser2_pb.ERECOMMEND_STATUS_RECEIVE,
    FINISHED = SceneUser2_pb.ERECOMMEND_STATUS_FINISH,
    EVERPASS = SceneUser2_pb.ERECOMMEND_STATUS_EVER_PASS
}
ServantRecommendProxy.GroupTaskID = { DailyKillCount = 1 }
local MATCH_FORMAT = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
local HashToArray = TableUtil.HashToArray

local function _SortDailyKillTask(l, r)
    if l.simpleSortID == r.simpleSortID then
        return l.staticData.Sort < r.staticData.Sort
    else
        return l.simpleSortID < r.simpleSortID
    end
end

local _ArrayClear = TableUtility.ArrayClear
ServantRecommendProxy.E_Monster_Difficulty = { Recommend = 1, Easy = 2, Hard = 3 }
local _DiffMode = ServantRecommendProxy.E_Monster_Difficulty

function ServantRecommendProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ServantRecommendProxy.NAME
    if ServantRecommendProxy.Instance == nil then
        ServantRecommendProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ServantRecommendProxy:Init()
    self.rewardStatusMap = {}
    self.classifiedData = {}
    self.staticRecommendInited = false
    self.recommendMap = {}
    self.servantImproveDataMap = {}
    self.servantImproveUnlockFunctionList = {}
    self.servantImproveUnlockMap = {}
    self.modelShow = {}
    self.groupTaskListMap = {}
    self.groupTaskList = {}
    self.roundRewardDatas = {}
    self.dailyRecommendRefreshTime = nil
end

function ServantRecommendProxy:InitDailyMonster()
    self.dailyMonsterMap = {
        [_DiffMode.Recommend] = {},
        [_DiffMode.Easy] = {},
        [_DiffMode.Hard] = {}
    }
    self.dailyMonsterList = {}
    autoImport("Table_WildMonster")
end

function ServantRecommendProxy:DeInitDailyMonster()
    for _, list in pairs(self.dailyMonsterMap) do
        _ArrayClear(list)
    end
    _ArrayClear(self.dailyMonsterList)
end

function ServantRecommendProxy:GetDailyMonsterBaseOnLv()
    local curLevel = MyselfProxy.Instance:RoleLevel()
    local isDirty = nil == self.curLevel or self.curLevel ~= curLevel
    if isDirty then
        self.curLevel = curLevel
        self:ResetDailyMonster()
    end
    return self.dailyMonsterList
end

function ServantRecommendProxy:InsertDailyMonster(diff, id)
    self.singleMaxCnt = self.singleMaxCnt or GameConfig.MonsterAgent.SingleMaxCnt
    local list = self.dailyMonsterMap[diff] or {}
    if #list >= self.singleMaxCnt then
        return
    end
    local data = DailyMonsterData.new(id, diff)
    list[#list + 1] = data
    self.dailyMonsterList[#self.dailyMonsterList + 1] = data
end

function ServantRecommendProxy:ResetDailyMonster()
    if self.dailyMonsterMap then
        self:DeInitDailyMonster()
    else
        self:InitDailyMonster()
    end
    local levelRange = GameConfig.MonsterAgent and GameConfig.MonsterAgent.LevelRange
    if not levelRange then
        return
    end
    local id = Table_WildMonster
    if not id then
        return
    end
    local _Table = Table_Monster
    local abs = math.abs
    local static_lv, delta = nil
    for i = 1, #id do
        local item = _Table[ id[i] ]
        static_lv = item and _Table[ id[i] ].Level
        if static_lv then
            delta = static_lv - self.curLevel
            if abs(delta) <= 10 then
                for j = 1, #levelRange do
                    if levelRange[j][1] <= delta and delta < levelRange[j][2] then
                        self:InsertDailyMonster(j, id[i])
                    end
                end
            end
        end
    end
    table.sort(self.dailyMonsterList,
        function(l, r)
            if l.diffMode == r.diffMode then
                return l.id < r.id
            else
                return l.diffMode < r.diffMode
            end
        end)
end

function ServantRecommendProxy:SetServantModelShow(id)
    if not self.modelShow[id] then
        self.modelShow[id] = true
    end
end

function ServantRecommendProxy:SetFatherTable(fatherTableId, fatherTable)
    if not self.grandfather then
        self.grandfather = {}
    end
    if self.grandfather and fatherTableId and fatherTable then
        self.grandfather[fatherTableId] = fatherTable
    end
end

function ServantRecommendProxy:GetFatherTable(fatherTableId)
    if not self.grandfather then
        self.grandfather = {}
    end
    if not fatherTableId or not self.grandfather[fatherTableId] then
        return nil
    else
        return self.grandfather[fatherTableId]
    end
end

function ServantRecommendProxy:GetModelShow(id)
    return self.modelShow[id]
end

function ServantRecommendProxy:SetCurrentChengZhangId(id)
    self.chengzhangid = id
end

function ServantRecommendProxy:GetCurrentChengZhangId()
    return self.chengzhangid or 1
end

function ServantRecommendProxy:SetCurrentEPId(id)
    self.epid = id
end

function ServantRecommendProxy:CheckForbiddenByNoviceServer()
    return FunctionUnLockFunc.CheckForbiddenByFuncState("servant_improve_forbidden")
end

function ServantRecommendProxy:GetCurrentEPId()
    return self.epid or 1
end

function ServantRecommendProxy:SetCurrentShowJieMianId(id)
    self.jiemianid = id
end

function ServantRecommendProxy:GetCurrentShowJieMianId()
    return self.jiemianid or 1
end

function ServantRecommendProxy:GetCurrentJinDuId()
    if self.jiemianid == 1 then
        return self:GetCurrentChengZhangId()
    end
    if self.jiemianid == 2 then
        return self:GetCurrentEPId()
    else
        return 0
    end
end

function ServantRecommendProxy:GetCurrentBigCardTable()
    local currentType = self:GetCurrentShowJieMianId()
    if self.bigCardTable and self.bigCardTable[currentType] then
        return self.bigCardTable[currentType]
    end
    self.bigCardTable = self.bigCardTable or {}
    self.bigCardTable[currentType] = {}
    for k, v in pairs(Table_ServantImproveGroup) do
        if v.type == currentType then
            table.insert(self.bigCardTable[currentType], v)
        end
    end
    table.sort(self.bigCardTable[currentType],
        function(a, b)
            return a.id < b.id
        end)
    return self.bigCardTable[currentType]
end

local tempTable = {}

function ServantRecommendProxy:_InitStaticData()
    if self.staticRecommendInited then
        return
    end
    if not self.classifiedData[ServantRecommendProxy.TSHORTCUT] then
        self.classifiedData[ServantRecommendProxy.TSHORTCUT] = {}
    end
    for k, v in pairs(Table_Recommend) do
        if (nil == v.FuncState or FunctionUnLockFunc.checkFuncStateValid(v.FuncState))
            and v.Recycle == ServantRecommendProxy.TSHORTCUT then
            TableUtility.TableClear(tempTable)
            tempTable.dwid = v.id
            tempTable.status = SceneUser2_pb.ERECOMMEND_STATUS_GO
            local data = ServantRecommendItemData.new(tempTable)
            TableUtility.ArrayPushBack(self.classifiedData[ServantRecommendProxy.TSHORTCUT], data)
        end
    end
    table.sort(self.classifiedData[ServantRecommendProxy.TSHORTCUT],
        function(l, r)
            return self:_sortData(l, r)
        end)
    self.staticRecommendInited = true
end

function ServantRecommendProxy:HandleRecommendData(data)
    local items = data.items
    if 1 < #items then
        TableUtility.TableClear(self.recommendMap)
        TableUtility.TableClear(self.groupTaskListMap)
        TableUtility.TableClear(self.groupTaskList)
        TableUtility.ArrayClear(self.roundRewardDatas)
    end
    for k, v in pairs(self.classifiedData) do
        if k ~= ServantRecommendProxy.TSHORTCUT then
            self.classifiedData[k] = nil
        end
    end
    local dailyDoubleID = data.day_double_item
    local weeklyDoubleID = data.week_double_item
    local finished = SceneUser2_pb.ERECOMMEND_STATUS_FINISH
    for i = 1, #items do
        local cell_data = ServantRecommendItemData.new(items[i])
        if nil == cell_data.staticData then
            redlog("女仆---> 服务器发的ID未在recommend表中找到，错误id： ", cell_data.id)
        elseif nil == cell_data.staticData.FuncState
            or FunctionUnLockFunc.checkFuncStateValid(cell_data.staticData.FuncState) then
            local needDel = cell_data.staticData.NeedDel
            if cell_data.status ~= finished or not needDel or needDel ~= 1 then
                if cell_data:IsGroup() then
                    self.groupTaskDataDirty = true
                    local groupList = self.groupTaskListMap[cell_data.groupID]
                    if not groupList then
                        groupList = {}
                        self.groupTaskListMap[cell_data.groupID] = groupList
                    end
                    groupList[cell_data.id] = cell_data
                else
                    if cell_data.id == dailyDoubleID or cell_data.id == weeklyDoubleID then
                        cell_data:SetDouble(true)
                    end
                    self.recommendMap[cell_data.id] = cell_data
                end
            else
                self.recommendMap[cell_data.id] = nil
            end
        end
    end
    self:SortGroupTask()
    self.classifiedData[0] = {}
    for _, data2 in pairs(self.recommendMap) do
        TableUtility.ArrayPushBack(self.classifiedData[0], data2)
    end
    local cur_dailyKill_Task = self:GetCurRoundDailyKillTask()
    if cur_dailyKill_Task then
        TableUtility.ArrayPushBack(self.classifiedData[0], cur_dailyKill_Task)
        self.classifiedData[1] = self.classifiedData[1] or {}
        TableUtility.ArrayPushBack(self.classifiedData[1], cur_dailyKill_Task)
    end
    table.sort(self.classifiedData[0],
        function(l, r)
            return self:_sortData(l, r)
        end)
    self:_InitStaticData()
    for id, data2 in pairs(self.recommendMap) do
        local Recycle = data2.staticData and data2.staticData.Recycle
        if Recycle and Recycle ~= ServantRecommendProxy.TSHORTCUT then
            if nil == self.classifiedData[Recycle] then
                self.classifiedData[Recycle] = {}
            end
            TableUtility.ArrayPushBack(self.classifiedData[Recycle], data2)
        end
        table.sort(self.classifiedData[Recycle],
            function(l, r)
                return self:_sortData(l, r)
            end)
    end
    self.dailyRecommendRefreshTime = ClientTimeUtil.GetCurrentDaily5ClockTime()
    self:UpdateWholeRedTip()
end

function ServantRecommendProxy:IsDailyRecommendDataFresh()
    return self.dailyRecommendRefreshTime == ClientTimeUtil.GetCurrentDaily5ClockTime()
end

function ServantRecommendProxy:RecommendIsFull()
    for _, v in pairs(self.recommendMap) do
        if v.status == ServantRecommendProxy.STATUS.GO then
            return false
        end
    end
    return true
end

function ServantRecommendProxy:HandleRewardStatus(data)
    for i = 1, #data do
        local serviceItem = data[i]
        self.rewardStatusMap[serviceItem.favorability] = serviceItem.status
    end
end

function ServantRecommendProxy:GetRecommendData()
    return self.classifiedData[0]
end

function ServantRecommendProxy:GetRecommendMap()
    return self.recommendMap
end

function ServantRecommendProxy:GetRecommendById(id)
    return self.recommendMap[id]
end

function ServantRecommendProxy:GetRewardStatusMap()
    return self.rewardStatusMap
end

function ServantRecommendProxy:GetRecommendFinishCount()
    local count = 0
    for _, v in pairs(self.recommendMap) do
        if v.status == ServantRecommendProxy.STATUS.RECEIVE
            or v.status == ServantRecommendProxy.STATUS.FINISHED then
            count = count + 1
        end
    end
    return count
end

function ServantRecommendProxy:GetRecommendFinishCountByType(type)
    local count = 0
    local list = ServantRecommendProxy.Instance:GetRecommendDataByType(type)
    if list and 0 < #list then
        for i = 1, #list do
            if list[i].staticData and list[i].staticData.Recycle == type then
                if list[i].status == ServantRecommendProxy.STATUS.RECEIVE
                    or list[i].status == ServantRecommendProxy.STATUS.FINISHED then
                    count = count + 1
                end
            end
        end
    end
    local doubleList = nil
    if type == 1 then
        doubleList = ServantRecommendProxy.Instance:GetRecommendDataByType(6)
    elseif type == 2 then
        doubleList = ServantRecommendProxy.Instance:GetRecommendDataByType(9)
    end
    if not doubleList or not (0 < #doubleList) then
        return count
    end
    for i = 1, #doubleList do
        if doubleList[i].staticData and doubleList[i].staticData.Recycle == type then
            if doubleList[i].status == ServantRecommendProxy.STATUS.RECEIVE
                or doubleList[i].status == ServantRecommendProxy.STATUS.FINISHED then
                count = count + 1
            end
        end
    end
    return count
end

local rewardCfg = GameConfig.Servant.reward

function ServantRecommendProxy:GetFavorRewardID()
    for i = 1, #rewardCfg do
        local cell = rewardCfg[i]
        if cell and cell.value and self.rewardStatusMap[cell.value] == 1 then
            return cell.rewardid
        end
    end
    return nil
end

function ServantRecommendProxy:GetRecommendDataByType(t, sort)
    local typeData = self.classifiedData[t]
    if typeData and sort then
        table.sort(typeData,
            function(l, r)
                return self:_sortData(l, r)
            end)
    end
    return typeData
end

function ServantRecommendProxy:_sortData(left, right)
    if left == nil or right == nil then
        return false
    end
    local lReceive = left.status == ServantRecommendProxy.STATUS.RECEIVE
    local rReceive = right.status == ServantRecommendProxy.STATUS.RECEIVE
    local lFinished = left.status == ServantRecommendProxy.STATUS.FINISHED
    local rFinished = right.status == ServantRecommendProxy.STATUS.FINISHED
    local lGo = left.status == ServantRecommendProxy.STATUS.GO
    local rGo = right.status == ServantRecommendProxy.STATUS.GO
    local lData = left.staticData
    local rData = right.staticData
    local sameRecycle = lData.Recycle == rData.Recycle
    if not lReceive or not rReceive then
        if lReceive or rReceive then
            return lReceive == true
        elseif not lGo or not rGo then
            if lGo or rGo then
                return lGo == true
            else
                return lData.id < rData.id
            end
        elseif sameRecycle then
            return lData.id < rData.id
        else
            return lData.Recycle < rData.Recycle
        end
    elseif sameRecycle then
        return lData.id < rData.id
    else
        return lData.Recycle < rData.Recycle
    end
end

function ServantRecommendProxy:GetImproveGroupList()
    local groupList = {}
    for k, v in pairs(self.servantImproveDataMap) do
        local staticData = v.groupid and Table_ServantImproveGroup[v.groupid]
        local valid = ServantRecommendProxy.CheckDateValid(staticData)
        if valid then
            groupList[#groupList + 1] = v
        end
    end
    return groupList
end

function ServantRecommendProxy:GetImproveGroup(groupId)
    return self.servantImproveDataMap[groupId]
end

function ServantRecommendProxy:GetImproveFunctionList()
    return self.servantImproveUnlockFunctionList
end

function ServantRecommendProxy.CheckDateValid(staticData)
    if not staticData or staticData.type ~= SceneUser2_pb.EGROWTH_TYPE_TIME_LIMIT then
        return true
    end
    local validDateArray = {}
    if EnvChannel.IsReleaseBranch() or not BranchMgr.IsChina() then
        validDateArray = { staticData.BeginTime, staticData.EndTime }
    elseif EnvChannel.IsTFBranch() then
        validDateArray = { staticData.TFBeginTime, staticData.TFEndTime }
    end
    if #validDateArray ~= 2 or not validDateArray[1] or not validDateArray[2] then
        return true
    end
    if StringUtil.IsEmpty(validDateArray[1]) or StringUtil.IsEmpty(validDateArray[2]) then
        return true
    end
    local year1, month1, day1, hour1, min1, sec1 = validDateArray[1]:match(MATCH_FORMAT)
    local year2, month2, day2, hour2, min2, sec2 = validDateArray[2]:match(MATCH_FORMAT)
    local startDate = os.time({
        day = day1,
        month = month1,
        year = year1,
        hour = hour1,
        min = min1,
        sec = sec1
    })
    local endDate = os.time({
        day = day2,
        month = month2,
        year = year2,
        hour = hour2,
        min = min2,
        sec = sec2
    })
    local curServerTime = ServerTime.CurServerTime() / 1000
    if not curServerTime then
        return true
    end
    return not (curServerTime < startDate or endDate < curServerTime)
end

function ServantRecommendProxy:CheckDailyDoubleReward(id)
    local config = GameConfig.Servant.day_pool and GameConfig.Servant.day_pool.pool
    if not config then
        return false
    end
    for version, info in pairs(config) do
        local poolList = info.pool_items
        if 0 < TableUtility.ArrayFindIndex(poolList, id) then
            return true
        end
    end
    return false
end

function ServantRecommendProxy:CheckWeeklyDoubleReward(id)
    local config = GameConfig.Servant.week_pool and GameConfig.Servant.week_pool.pool
    if not config then
        return false
    end
    for version, info in pairs(config) do
        local poolList = info.pool_items
        if 0 < TableUtility.ArrayFindIndex(poolList, id) then
            return true
        end
    end
    return false
end

function ServantRecommendProxy:SortGroupTask()
    self.hasGroupRewardToReceive = false
    if not next(self.groupTaskListMap) then
        return
    end
    for groupid, map in pairs(self.groupTaskListMap) do
        if self.groupTaskList[groupid] then
            TableUtility.ArrayClear(self.groupTaskList[groupid])
        else
            self.groupTaskList[groupid] = {}
        end
        HashToArray(map, self.groupTaskList[groupid])
    end
    for groupid, list in pairs(self.groupTaskList) do
        table.sort(list, _SortDailyKillTask)
    end
    self:SetDailyKillTaskCombineReward()
end

function ServantRecommendProxy:GetDailyKillTasks()
    return self.groupTaskList[ServantRecommendProxy.GroupTaskID.DailyKillCount]
end

function ServantRecommendProxy:GetCurRoundDailyKillTask()
    if not self.groupTaskDataDirty then
        return self.curDailyKillTaskData
    end
    self.groupTaskDataDirty = false
    self.curDailyKillTaskData = nil
    do
        local dailyKillTasks = self:GetDailyKillTasks()
        if dailyKillTasks then
            self.curDailyKillTaskData = dailyKillTasks[1]
        end
    end
    return self.curDailyKillTaskData
end

function ServantRecommendProxy:SetDailyKillTaskCombineReward()
    local dailyKillTasks = self:GetDailyKillTasks()
    if not dailyKillTasks then
        return
    end
    self.curDailyKillTaskData = dailyKillTasks[1]
    do
        local configs = {}
        configs[#configs + 1] = self.curDailyKillTaskData.staticData
        for i = 1, #dailyKillTasks do
            if dailyKillTasks[i].status == SceneUser2_pb.ERECOMMEND_STATUS_RECEIVE
                and dailyKillTasks[i].id ~= self.curDailyKillTaskData.id then
                configs[#configs + 1] = dailyKillTasks[i].staticData
            end
        end
        self.curDailyKillTaskData:SetMultiTaskRewardData(configs)
        self.hasGroupRewardToReceive = 1 < #configs
    end
end

function ServantRecommendProxy:HasGroupRewardToReceive()
    return self.hasGroupRewardToReceive == true
end

function ServantRecommendProxy:GetRoundReward()
    return self.roundRewardDatas
end

function ServantRecommendProxy:HandleServantImproveData(severdata)
    local isGroupChanged = false
    local isProgressChanged = false
    if severdata.datas and 0 < #severdata.datas then
        for i = 1, #severdata.datas do
            local groupdata2 = severdata.datas[i]
            local newGroupId = nil
            local groupItems = groupdata2.items
            if groupItems and 0 < #groupItems then
                newGroupId = math.floor(groupItems[1].dwid / 1000)
                helplog("groupId对应item长度", newGroupId, #groupItems)
                isGroupChanged = true
            end
            local valueitems = groupdata2.valueitems
            if valueitems then
                if valueitems.groupid and valueitems.groupid ~= 0 then
                    newGroupId = valueitems.groupid
                end
                if valueitems.growth and valueitems.growth ~= 0 then
                    isProgressChanged = true
                end
            end
            if newGroupId and Table_ServantImproveGroup[newGroupId] then
                local sameTypeGroup = nil
                for k, v in pairs(self.servantImproveDataMap) do
                    if v.groupid == newGroupId then
                        sameTypeGroup = v
                        break
                    end
                end
                if sameTypeGroup then
                    self.servantImproveDataMap[newGroupId]:updata(newGroupId, groupItems, valueitems)
                else
                    local newGroup = ServantImproveData.new(newGroupId, groupItems, valueitems)
                    self.servantImproveDataMap[newGroupId] = newGroup
                end
            end
        end
    end
    if isGroupChanged then
        GameFacade.Instance:sendNotification(ServantImproveEvent.ItemListUpdate, groupdata)
    end
    if isProgressChanged then
        GameFacade.Instance:sendNotification(ServantImproveEvent.GiftProgressUpdate, groupdata)
    end
    local unlockitems = severdata.unlockitems
    if not unlockitems or not (0 < #unlockitems) then
        return
    end
    for i = 1, #unlockitems do
        local oldItem = self.servantImproveUnlockMap[ unlockitems[i] ]
        if oldItem == nil then
            self.servantImproveUnlockMap[ unlockitems[i] ] = unlockitems[i]
            self.servantImproveUnlockFunctionList[#self.servantImproveUnlockFunctionList + 1] = unlockitems[i]
        end
    end
    GameFacade.Instance:sendNotification(ServantImproveEvent.FunctionListUpdate, severdata)
end

ServantRecommendProxy.WholeRedTipID = 10406

function ServantRecommendProxy:UpdateWholeRedTip()
    for _, v in pairs(self.recommendMap) do
        if v.status == 2 then
            RedTipProxy.Instance:UpdateRedTip(self.WholeRedTipID)
            return
        end
    end
    local questData = QuestProxy.Instance:GetQuestDataBySameQuestID(305000001)
    if not questData or not questData.params.canSubmit then
        RedTipProxy.Instance:RemoveWholeTip(self.WholeRedTipID)
        return
    end
    RedTipProxy.Instance:UpdateRedTip(self.WholeRedTipID)
end

ServantImproveData = class("ServantImproveData")

function ServantImproveData:ctor(newGroupId, itemsData, valueData)
    self:updata(newGroupId, itemsData, valueData)
end

function ServantImproveData:updata(newGroupId, itemsData, valueData)
    self.groupid = newGroupId
    if itemsData then
        if not self.itemList then
            self.itemList = {}
            self.finishList = {}
            self.itemMap = {}
            self.finishMap = {}
        end
        for i = 1, #itemsData do
            local newItemInfo = itemsData[i]
            local oldItem = self.itemMap[newItemInfo.dwid]
            if oldItem then
                local isDelete = Table_Growth[oldItem.dwid].NeedDel or 0
                if isDelete ~= 1 or newItemInfo.status ~= SceneUser2_pb.EGROWTH_STATUS_FINISH then
                    oldItem:updata(newItemInfo)
                else
                    local removeIndex = nil
                    local itemListRef = self.itemList
                    for j = 1, #itemListRef do
                        if itemListRef[j] == oldItem then
                            removeIndex = j
                        end
                    end
                    if removeIndex then
                        local removeItem = self.itemList[removeIndex]
                        if self.finishMap[removeItem.dwid] == nil then
                            self.finishMap[removeItem.dwid] = removeItem
                            self.finishList[#self.finishList + 1] = removeItem
                        end
                        table.remove(self.itemList, removeIndex)
                        self.itemMap[oldItem.dwid] = nil
                    end
                end
            else
                local isDelete = Table_Growth[newItemInfo.dwid].NeedDel or 0
                local newItem = GrowthItemData.new(newItemInfo)
                if isDelete ~= 1 or newItemInfo.status ~= SceneUser2_pb.EGROWTH_STATUS_FINISH then
                    self.itemList[#self.itemList + 1] = newItem
                    self.itemMap[newItemInfo.dwid] = newItem
                elseif self.finishMap[newItem.dwid] == nil then
                    self.finishMap[newItem.dwid] = newItem
                    self.finishList[#self.finishList + 1] = newItem
                end
            end
        end
    end
    if not valueData then
        return
    end
    if valueData.growth and valueData.growth ~= 0 then
        self.growth = valueData.growth
    end
    do
        local everRewardList = valueData.everreward
        if not everRewardList or not (0 < #everRewardList) then
            return
        end
        self.everReward = {}
        for i = 1, #everRewardList do
            self.everReward[#self.everReward + 1] = everRewardList[i]
        end
    end
end

GrowthItemData = class("GrowthItemData")

function GrowthItemData:ctor(data)
    self:updata(data)
end

function GrowthItemData:updata(data)
    self.dwid = data.dwid
    self.finishtimes = data.finishtimes
    self.status = data.status
    self.staticData = Table_Growth[self.dwid]
end
