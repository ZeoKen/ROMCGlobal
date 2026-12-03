-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/MoroccTimeProxy.txt

MoroccTimeProxy = class("MoroccTimeProxy", pm.Proxy)
MoroccTimeProxy.Instance = nil
MoroccTimeProxy.NAME = "MoroccTimeProxy"
autoImport("SealData")

function MoroccTimeProxy:ctor(proxyName, data)
    self.proxyName = proxyName or MoroccTimeProxy.NAME
    if MoroccTimeProxy.Instance == nil then
        MoroccTimeProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:InitMorrocTimeData()
end

function MoroccTimeProxy:InitMorrocTimeData()
    self.moroccActDataMap = {}
    self.moroccActStartTimeArray = {}
    local branch = nil
    if EnvChannel.IsTFBranch() then
        branch = 1
    elseif EnvChannel.IsReleaseBranch() then
        branch = 2
    end
    local data = nil
    for i = 1, #Table_MoroccTime do
        data = Table_MoroccTime[i]
        if data.ServerManager == branch then
            self.moroccActDataMap[data.StrarTime] = data
            TableUtility.ArrayPushBack(self.moroccActStartTimeArray, data.StrarTime)
        end
    end
    if next(self.moroccActStartTimeArray) then
        table.sort(self.moroccActStartTimeArray)
    else
        self.moroccActDataMap = nil
        self.moroccActStartTimeArray = nil
    end
end

local p = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"
local timeTable = {}

local function timeStrToTime(timeStr)
    local year, month, day, hour, min, sec = timeStr:match(p)
    timeTable.sec = sec
    timeTable.min = min
    timeTable.hour = hour
    timeTable.day = day
    timeTable.month = month
    timeTable.year = year
    return os.time(timeTable)
end

local function isNowTimeEarlierThan(timeStr)
    local curServerTime = ServerTime.CurServerTime()
    if not curServerTime then
        return nil
    end
    curServerTime = curServerTime / 1000
    return curServerTime < timeStrToTime(timeStr)
end

local function checkNowTimeBetween(startTimeStr, endTimeStr)
    if not startTimeStr or not endTimeStr then
        return nil
    end
    local ok
    if isNowTimeEarlierThan(startTimeStr) then
        ok = false
    else
        ok = isNowTimeEarlierThan(endTimeStr)
    end
    return ok
end

function MoroccTimeProxy:GetCurrentMoroccTimeData()
    if not self.moroccActDataMap then
        return nil
    end
    local startTimeStr = nil
    for i = 1, #self.moroccActStartTimeArray - 1 do
        if checkNowTimeBetween(self.moroccActStartTimeArray[i], self.moroccActStartTimeArray[i + 1]) then
            startTimeStr = self.moroccActStartTimeArray[i]
            break
        end
    end
    if startTimeStr then
        local data = self.moroccActDataMap[startTimeStr]
        if checkNowTimeBetween(data.StrarTime, data.EndTime) then
            return data
        end
    else
        local lastStr = self.moroccActStartTimeArray[#self.moroccActStartTimeArray]
        local lastData = self.moroccActDataMap[lastStr]
        if checkNowTimeBetween(lastData.StrarTime, lastData.EndTime) then
            return lastData
        end
    end
    return nil
end

function MoroccTimeProxy:GetNextMoroccTimeData()
    if not self.moroccActDataMap then
        return nil
    end
    local startTimeStr = nil
    for i = 1, #self.moroccActStartTimeArray - 1 do
        if checkNowTimeBetween(self.moroccActStartTimeArray[i], self.moroccActStartTimeArray[i + 1]) then
            startTimeStr = self.moroccActStartTimeArray[i + 1]
            break
        end
    end
    if startTimeStr then
        return self.moroccActDataMap[startTimeStr]
    end
    local firstData = self.moroccActDataMap[ self.moroccActStartTimeArray[1] ]
    if isNowTimeEarlierThan(firstData.StrarTime) then
        return firstData
    else
        return nil
    end
end

function MoroccTimeProxy:GetNextMoroccActStartTime()
    local nextMoroccData = self:GetNextMoroccTimeData()
    if nextMoroccData then
        return timeStrToTime(nextMoroccData.StrarTime)
    else
        return nil
    end
end

function MoroccTimeProxy:GetPeriodFromNowToNextMoroccActStart()
    local nextMoroccActStartTime = self:GetNextMoroccActStartTime()
    local curServerTime = ServerTime.CurServerTime()
    if not nextMoroccActStartTime or not curServerTime then
        return nil
    end
    curServerTime = curServerTime / 1000
    return nextMoroccActStartTime - curServerTime
end

function MoroccTimeProxy:CheckActivityValid(activityId)
    if not self.moroccActDataMap or not activityId then
        return false
    end
    for _, data in pairs(self.moroccActDataMap) do
        if data.ActivityID == activityId then
            return self:IsInMorrocTime()
        end
    end
    return false
end

function MoroccTimeProxy:IsInMorrocTime()
    local startTimeStr, endTimeStr = nil
    if EnvChannel.IsTFBranch() then
        startTimeStr = GameConfig.MoroccTime.start_time_TF
        endTimeStr = GameConfig.MoroccTime.end_time_TF
    elseif EnvChannel.IsReleaseBranch() then
        startTimeStr = GameConfig.MoroccTime.start_time_release
        endTimeStr = GameConfig.MoroccTime.end_time_release
    end
    if not startTimeStr or not endTimeStr then
        return false
    end
    local ok
    if isNowTimeEarlierThan(startTimeStr) then
        ok = false
    else
        ok = isNowTimeEarlierThan(endTimeStr)
    end
    return ok
end

function MoroccTimeProxy:AddMoroccSealData(activityId, mapId, raidId, npcId)
    self.moroccSealData = self.moroccSealData or {}
    self.moroccSealData[activityId] = { mapId = mapId, raidId = raidId, npcId = npcId }
end

function MoroccTimeProxy:RemoveMoroccSealData(activityId)
    if not self.moroccSealData then
        LogUtility.Warning("There's no MorrocSealData to remove!!")
        return
    end
    if self.moroccSealData[activityId] then
        self.moroccSealData[activityId] = nil
        return
    end
    LogUtility.WarningFormat("There's no MorrocSealData with activityId={0} to remove!!", activityId)
end

function MoroccTimeProxy:ClearMoroccSealData()
    if not self.moroccSealData then
        return
    end
    for activityId, _ in pairs(self.moroccSealData) do
        self:RemoveMoroccSealData(activityId)
    end
end

function MoroccTimeProxy:GetMoroccSealData()
    return self.moroccSealData
end
