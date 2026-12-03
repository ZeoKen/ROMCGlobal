-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ActivitySelfChooseProxy.txt

ActivitySelfChooseProxy = class("ActivitySelfChooseProxy", pm.Proxy)
ActivitySelfChooseProxy.Instance = nil
ActivitySelfChooseProxy.NAME = "ActivitySelfChooseProxy"
ActivitySelfChooseProxy.RedTipId = 10764
local _ArrayClear = TableUtility.ArrayClear
local _TableClear = TableUtility.TableClear

function ActivitySelfChooseProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ActivitySelfChooseProxy.NAME
    if ActivitySelfChooseProxy.Instance == nil then
        ActivitySelfChooseProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ActivitySelfChooseProxy:Init()
    self.selfChooseItems = {}
    self.selfChooseTasks = {}
end

function ActivitySelfChooseProxy:InitSelfChooseItems(data)
    local act_id = data.act_id
    local config = Table_ActPersonalTimer[act_id]
    if not config then
        return
    end
    local info = self.selfChooseItems[act_id]
    if not info then
        info = {}
        self.selfChooseItems[act_id] = info
    end
    if not config.OpenOnAccDay then
        local isTFBranch = EnvChannel.IsTFBranch()
        local phaseTime = StringUtil.FormatTime2TimeStamp2
        if isTFBranch then
            info.startTime = config.TfStartTime and phaseTime(config.TfStartTime)
        else
            info.startTime = config.StartTime and phaseTime(config.StartTime)
        end
    end
    info.endTime = data.end_time or 0
    info.drawCount = data.draw_count or 0
    if not info.items then
        info.items = {}
    end
    _TableClear(info.items)
    local items = data.item_datas
    for i = 1, #items do
        local itemId = items[i].item_id
        local collector = items[i].collector == true
        info.items[itemId] = info.items[itemId] or {}
        local item = info.items[itemId]
        item[collector] = items[i].draw_count or 0
    end
end

local _LeftDrawCountTaskId = 99999

function ActivitySelfChooseProxy:UpdateSelfChooseTasks(act_id, tasks, remainDrawCount)
    local info = self.selfChooseTasks[act_id]
    if not info then
        info = {}
        self.selfChooseTasks[act_id] = info
        info.tasks = {}
    end
    local leftCountTask = info.tasks[_LeftDrawCountTaskId]
    if not leftCountTask then
        leftCountTask = {}
        info.tasks[_LeftDrawCountTaskId] = leftCountTask
        leftCountTask.id = _LeftDrawCountTaskId
        leftCountTask.act_id = act_id
        leftCountTask.isLeftCountTask = true
    end
    if not remainDrawCount then
        remainDrawCount = 0
    end
    leftCountTask.leftCount = remainDrawCount
    leftCountTask.state = 0 < remainDrawCount and EACTQUESTSTATE.EACT_QUEST_FINISH or nil
    for i = 1, #tasks do
        local id = tasks[i].id
        local task = info.tasks[id]
        if not task then
            task = {}
            info.tasks[id] = task
            task.id = id
            task.act_id = act_id
        end
        task.progress = tasks[i].process
        task.state = tasks[i].state
        task.leftCount = tasks[i].reward_count or 0
    end
    local isRed = false
    for _, task in pairs(info.tasks) do
        if not isRed then
            isRed = task.state == EACTQUESTSTATE.EACT_QUEST_FINISH and 0 < task.leftCount
        end
    end
    if isRed then
        RedTipProxy.Instance:AddRedTipParam(ActivitySelfChooseProxy.RedTipId, act_id)
    else
        RedTipProxy.Instance:RemoveRedTipParam(ActivitySelfChooseProxy.RedTipId, act_id)
    end
end

function ActivitySelfChooseProxy:RecvSelfChooseDraw(data)
    local info = self.selfChooseItems[data.act_id]
    if not info then
        return
    end
    info.drawCount = data.draw_count
    do
        local itemId = data.result
        local collector = data.result_collector == true
        info.items[itemId] = info.items[itemId] or {}
        local item = info.items[itemId]
        item[collector] = (info.items[itemId][collector] or 0) + 1
    end
end

function ActivitySelfChooseProxy:ClearSelfChooseItemsAndTasks(act_id)
    self.selfChooseItems[act_id] = nil
    self.selfChooseTasks[act_id] = nil
    RedTipProxy.Instance:RemoveRedTipParam(ActivitySelfChooseProxy.RedTipId, act_id)
end

function ActivitySelfChooseProxy:GetSelfChooseItemNum(act_id, itemId, collector)
    local info = self.selfChooseItems[act_id]
    if not info or not info.items or not info.items[itemId] then
        return 0
    end
    return info.items[itemId][collector == true] or 0
end

function ActivitySelfChooseProxy:IsHaveLeftDrawCount(act_id)
    local info = self.selfChooseTasks[act_id]
    if not info then
        return false
    end
    local leftDrawCount = 0
    for _, task in pairs(info.tasks) do
        leftDrawCount = leftDrawCount + task.leftCount
    end
    return 0 < leftDrawCount
end

function ActivitySelfChooseProxy:IsSelfChooseItemHasDrawed(act_id, itemId, collector)
    local count = self:GetSelfChooseItemNum(act_id, itemId, collector)
    return 0 < count
end

local function _TaskSortFunc(l, r)
    if l.state == r.state then
        return l.id < r.id
    elseif l.state == 1 or r.state == 1 then
        return l.state == 1
    else
        return l.state < r.state
    end
end

function ActivitySelfChooseProxy:GetSelfChooseTasks(act_id)
    local tasks = {}
    local info = self.selfChooseTasks[act_id]
    if not info or not info.tasks then
        return tasks
    end
    for id, task in pairs(info.tasks) do
        if id ~= _LeftDrawCountTaskId then
            tasks[#tasks + 1] = task
        end
    end
    table.sort(tasks, _TaskSortFunc)
    do
        local leftCountTask = info.tasks[_LeftDrawCountTaskId]
        if 0 < leftCountTask.leftCount then
            table.insert(tasks, 1, leftCountTask)
        end
    end
    return tasks
end

function ActivitySelfChooseProxy:GetSelfChooseDrawedNum(act_id)
    local info = self.selfChooseItems[act_id]
    return info and info.drawCount or 0
end

function ActivitySelfChooseProxy:GetSelfChooseTargetDrawNum(act_id)
    local config = Table_ActPersonalTimer[act_id]
    if not config or not config.Misc then
        return 0
    end
    return config.Misc.RewardCount or 0
end

function ActivitySelfChooseProxy:IsActivityAvailable(act_id)
    local startTime = self:GetStartTime(act_id)
    local endTime = self:GetEndTime(act_id)
    local curTime = ServerTime.CurServerTime() / 1000
    if startTime then
        return startTime <= curTime and curTime < endTime
    end
    local info = self.selfChooseItems[act_id]
    return info ~= nil and curTime < endTime
end

function ActivitySelfChooseProxy:IsSelfChooseItemCanGet(act_id)
    local drawedNum = self:GetSelfChooseDrawedNum(act_id)
    local targetNum = self:GetSelfChooseTargetDrawNum(act_id)
    return targetNum <= drawedNum
end

function ActivitySelfChooseProxy:GetStartTime(act_id)
    local info = self.selfChooseItems[act_id]
    return info and info.startTime
end

function ActivitySelfChooseProxy:GetEndTime(act_id)
    local info = self.selfChooseItems[act_id]
    return info and info.endTime or 0
end

function ActivitySelfChooseProxy:GetRemainDay(act_id)
    local endTime = self:GetEndTime(act_id)
    local curTime = ServerTime.CurServerTime() / 1000
    local remainTime = endTime - curTime
    remainTime = math.max(remainTime, 0)
    local day = math.floor(remainTime / 86400)
    if day == 0 then
        local hour = math.floor(remainTime / 3600)
        return day, hour
    else
        return day
    end
end
