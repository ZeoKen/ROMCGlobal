-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/LoopActIntegrationProxy.txt

LoopActIntegrationProxy = class("LoopActIntegrationProxy", BaseProxy)
LoopActIntegrationProxy.Instance = nil
LoopActIntegrationProxy.NAME = "LoopActIntegrationProxy"
autoImport("FunctionActivity")

function LoopActIntegrationProxy:ctor(proxyName, data)
    self.proxyName = proxyName or LoopActIntegrationProxy.NAME
    if LoopActIntegrationProxy.Instance == nil then
        LoopActIntegrationProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function LoopActIntegrationProxy:Init()
    self.activityGroups = {}
    self:InitActivityGroups()
end

function LoopActIntegrationProxy:GetAreaAndServerName()
    local branchName = BranchMgr.Get_EAREA()
    if branchName ~= "CH" or not ISNoviceServerType then
        if branchName == "NOTW" then
            branchName = "NO"
        end
    else
        branchName = "NOCH"
    end
    return branchName
end

function LoopActIntegrationProxy:GetCurrentServerID()
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    return curServer and curServer.linegroup or 1
end

function LoopActIntegrationProxy:GetAreaSpecCfg(staticData, branchName)
    local areaSpecCfg = staticData and staticData.AreaSpecCfg
    if not areaSpecCfg then
        return nil
    end
    local targetBranchName = branchName or self:GetAreaAndServerName()
    local areaCfg = areaSpecCfg[targetBranchName]
    if areaCfg == true then
        return {}
    end
    if areaCfg then
        return areaCfg
    end
    return 0 < TableUtility.ArrayFindIndex(areaSpecCfg, targetBranchName) and {} or areaCfg
end

function LoopActIntegrationProxy:CheckAreaAndServerValid(staticData, branchName)
    if not staticData then
        return false
    end
    local areaSpecCfg = staticData.AreaSpecCfg
    if areaSpecCfg then
        return self:GetAreaSpecCfg(staticData, branchName) ~= nil
    end
    local areaAndServer = staticData.AreaAndServer
    local targetBranchName = branchName or self:GetAreaAndServerName()
    if not areaAndServer then
        return false
    end
    if 0 < TableUtility.ArrayFindIndex(areaAndServer, targetBranchName) then
        return true
    end
    return targetBranchName == "NOEN" and 0 < TableUtility.ArrayFindIndex(areaAndServer, "NONA")
end

function LoopActIntegrationProxy:GetEffectiveTimeConfig(config, branchName)
    if not config then
        return nil
    end
    local effectiveConfig = config
    local areaCfg = self:GetAreaSpecCfg(config, branchName)
    if not areaCfg then
        return effectiveConfig
    end
    local servers = areaCfg.servers
    local serverMatched = not servers
        or #servers == 0
        or 0 < TableUtility.ArrayFindIndex(servers, self:GetCurrentServerID())
    if not serverMatched then
        return effectiveConfig
    end
    if not areaCfg.start_time
        and not areaCfg.end_time
        and not areaCfg.abort_time
        and not areaCfg.tf_abort_time then
        return effectiveConfig
    end
    effectiveConfig = {}
    for key, value in pairs(config) do
        effectiveConfig[key] = value
    end
    effectiveConfig.StartTime = areaCfg.start_time or config.StartTime
    effectiveConfig.EndTime = areaCfg.end_time or config.EndTime
    effectiveConfig.AbortTime = areaCfg.abort_time or config.AbortTime
    effectiveConfig.TfAbortTime = areaCfg.tf_abort_time or config.TfAbortTime
    return effectiveConfig
end

function LoopActIntegrationProxy:IsCycleBeforeAbort(config, realStartTime)
    if not realStartTime then
        return false
    end
    local abortTimeStr = EnvChannel.IsTFBranch() and config.TfAbortTime or config.AbortTime
    if not abortTimeStr or abortTimeStr == "" then
        return true
    end
    local abortTime = self:ParseDateTime(abortTimeStr)
    if not abortTime then
        redlog("循环终止时间格式错误", config.id, abortTimeStr)
        return false
    end
    return realStartTime < abortTime
end

function LoopActIntegrationProxy:CheckRoleLevelValid(staticData)
    local roleLevel = staticData and staticData.RoleLevel
    if not roleLevel then
        return true
    end
    return roleLevel <= MyselfProxy.Instance:RoleLevel()
end

function LoopActIntegrationProxy:InitActivityGroups()
    if not Table_ActivityNew then
        return
    end
    self.activityGroups = {}
    for actID, config in pairs(Table_ActivityNew) do
        local groupID = config.Group
        if groupID then
            if not self.activityGroups[groupID] then
                self.activityGroups[groupID] = { activityIDs = {}, config = config }
            end
            table.insert(self.activityGroups[groupID].activityIDs, actID)
        end
    end
end

function LoopActIntegrationProxy:Get10thPreviewConfig(groupID)
    if not Table_ActivityNew or not groupID or not self.activityGroups then
        return nil
    end
    local groupInfo = self.activityGroups[groupID]
    if not groupInfo or not groupInfo.activityIDs then
        return nil
    end
    for i = 1, #groupInfo.activityIDs do
        local activityID = groupInfo.activityIDs[i]
        local staticData = Table_ActivityNew[activityID]
        if staticData and staticData.Type == "timetable" and self:CheckActivityValid(activityID) then
            return staticData
        end
    end
    return nil
end

function LoopActIntegrationProxy:GetIntegrationPanel(groupID)
    if not self:Get10thPreviewConfig(groupID) or not PanelConfig.LoopActIntegrationView_10th then
        return PanelConfig.LoopActIntegrationView
    else
        return PanelConfig.LoopActIntegrationView_10th
    end
end

function LoopActIntegrationProxy:GetGroupInfo(groupID)
    local groupInfo = self.activityGroups[groupID]
    if not groupInfo then
        return nil
    end
    local filteredActivityIDs = {}
    local bannerActivityID = nil
    local currentTime = ServerTime.CurServerTime() / 1000
    local isTF = EnvChannel.IsTFBranch()
    local branchName = self:GetAreaAndServerName()
    for i = 1, #groupInfo.activityIDs do
        local activityID = groupInfo.activityIDs[i]
        local staticData = Table_ActivityNew[activityID]
        if staticData then
            local effectiveTimeConfig = self:GetEffectiveTimeConfig(staticData, branchName)
            local tfDayInAdvance = effectiveTimeConfig.TfDayInAdvance or 0
            local currentTimeForBaseCompare = currentTime
            if isTF and 0 < tfDayInAdvance then
                currentTimeForBaseCompare = currentTime + tfDayInAdvance * 86400
            end
            local serverValid = self:CheckAreaAndServerValid(staticData, branchName)
            local roleLevelValid = self:CheckRoleLevelValid(staticData)
            if staticData.Type ~= "banner" or not serverValid or not roleLevelValid then
                if (staticData.Type == "preview" or staticData.Type == "timetable")
                    and serverValid
                    and roleLevelValid then
                    local timeValid = self:CheckTimeValid(staticData)
                    if timeValid then
                        table.insert(filteredActivityIDs, activityID)
                    end
                elseif serverValid and roleLevelValid then
                    if not staticData.Cycle or staticData.Cycle == "" then
                        local startTime = effectiveTimeConfig.StartTime
                        startTime = KFCARCameraProxy.Instance:GetSelfCustomDate(startTime)
                        if not startTime or startTime <= currentTimeForBaseCompare then
                            table.insert(filteredActivityIDs, activityID)
                        end
                    else
                        local timeValid, realStartTime, realEndTime, cycleAborted = self:CheckTimeValid(staticData)
                        if timeValid or not cycleAborted and self:CheckActivityValid(activityID) then
                            table.insert(filteredActivityIDs, activityID)
                        end
                    end
                end
            else
                local timeValid, realStartTime, realEndTime = self:CheckTimeValid(staticData)
                if timeValid then
                    local baseStartTime = self:ParseDateTime(effectiveTimeConfig.StartTime)
                    local shouldUse = false
                    if bannerActivityID then
                        local existingBanner = Table_ActivityNew[bannerActivityID]
                        if existingBanner then
                            local existingValid, existingStartTime, existingEndTime = self:CheckTimeValid(existingBanner)
                            local existingBaseStartTime = self:ParseDateTime(self:GetEffectiveTimeConfig(existingBanner,
                                branchName).StartTime)
                            if not baseStartTime
                                or not existingBaseStartTime
                                or not realStartTime
                                or not realEndTime
                                or not existingStartTime
                                or not existingEndTime then
                                shouldUse = realStartTime
                                    and existingStartTime
                                    and realStartTime < existingStartTime
                            else
                                local currentInPeriod = realStartTime <= currentTime
                                    and currentTime <= realEndTime
                                local existingInPeriod = existingStartTime <= currentTime
                                    and currentTime <= existingEndTime
                                if not currentInPeriod or existingInPeriod then
                                    if currentInPeriod or not existingInPeriod then
                                        local currentIsFuture = currentTimeForBaseCompare
                                            <= baseStartTime
                                        local existingIsFuture = currentTimeForBaseCompare
                                            <= existingBaseStartTime
                                        if not currentIsFuture or existingIsFuture then
                                            if currentIsFuture or not existingIsFuture then
                                                if not currentIsFuture or not existingIsFuture then
                                                    shouldUse = realStartTime < existingStartTime
                                                else
                                                    shouldUse = realStartTime < existingStartTime
                                                end
                                            else
                                                shouldUse = false
                                            end
                                        else
                                            shouldUse = true
                                        end
                                    else
                                        shouldUse = false
                                    end
                                else
                                    shouldUse = true
                                end
                            end
                        end
                    else
                        shouldUse = true
                    end
                    if shouldUse then
                        bannerActivityID = activityID
                    end
                end
            end
        end
    end
    return {
        activityIDs = filteredActivityIDs,
        bannerActivityID = bannerActivityID,
        config = groupInfo.config
    }
end

function LoopActIntegrationProxy:CheckGroupValid(groupID)
    local groupInfo = self:GetGroupInfo(groupID)
    if not groupInfo or not groupInfo.activityIDs then
        redlog("分组信息不存在", groupID)
        return false
    end
    local activityIDs = groupInfo.activityIDs or {}
    local hasValidActivity = 0 < #activityIDs
    return hasValidActivity
end

function LoopActIntegrationProxy:GetAllGroupShowInfo()
    if not Table_ActivityNew then
        return {}
    end
    local groupShowInfos = {}
    local currentTime = ServerTime.CurServerTime() / 1000
    local candidateBanners = {}
    for _id, _config in pairs(Table_ActivityNew) do
        if _config.Type == "banner" then
            local groupID = _config.Group
            if groupID then
                local serverValid = self:CheckAreaAndServerValid(_config)
                local roleLevelValid = self:CheckRoleLevelValid(_config)
                local timeValid, realStartTime, realEndTime = self:CheckTimeValid(_config)
                if serverValid and roleLevelValid and realStartTime then
                    local paramsInte = _config.Params_Inte or {}
                    if not candidateBanners[groupID] then
                        candidateBanners[groupID] = {}
                    end
                    local insert = table.insert
                    local item = candidateBanners[groupID]
                    local tbl = {
                        config = _config,
                        activityID = _id,
                        realStartTime = realStartTime,
                        realEndTime = realEndTime
                    }
                    tbl.activityName = paramsInte.ActivityName or "循环活动"
                    tbl.activityIcon = paramsInte.ActivityIcon or "tab_icon_temp"
                    tbl.baseStartTime = self:ParseDateTime(self:GetEffectiveTimeConfig(_config).StartTime)
                    insert(item, tbl)
                end
            end
        end
    end
    for groupID, candidates in pairs(candidateBanners) do
        if 0 < #candidates then
            table.sort(candidates,
                function(a, b)
                    if not a.baseStartTime
                        or not b.baseStartTime
                        or not a.realStartTime
                        or not b.realStartTime
                        or not a.realEndTime
                        or not b.realEndTime then
                        return false
                    end
                    local aInPeriod = currentTime >= a.realStartTime
                        and currentTime <= a.realEndTime
                    local bInPeriod = currentTime >= b.realStartTime
                        and currentTime <= b.realEndTime
                    if aInPeriod and not bInPeriod then
                        return true
                    end
                    if not aInPeriod and bInPeriod then
                        return false
                    end
                    local aIsFuture = a.baseStartTime >= currentTime
                    local bIsFuture = b.baseStartTime >= currentTime
                    if aIsFuture and not bIsFuture then
                        return true
                    end
                    if not aIsFuture and bIsFuture then
                        return false
                    end
                    return a.realStartTime < b.realStartTime
                end)
            local best = candidates[1]
            groupShowInfos[groupID] = {
                config = best.config,
                activityID = best.activityID,
                realStartTime = best.realStartTime,
                realEndTime = best.realEndTime,
                activityName = best.activityName,
                activityIcon = best.activityIcon
            }
        end
    end
    local timetableCandidates = {}
    for actID, config in pairs(Table_ActivityNew) do
        if config.Type == "timetable" and config.Group then
            local serverValid = self:CheckAreaAndServerValid(config)
            local roleLevelValid = self:CheckRoleLevelValid(config)
            local timeValid, realStartTime, realEndTime = self:CheckTimeValid(config)
            local inPeriod = timeValid
                and realStartTime
                and realEndTime
                and realStartTime <= currentTime
                and currentTime <= realEndTime
            if serverValid and roleLevelValid and inPeriod then
                local paramsInte = config.Params_Inte or {}
                timetableCandidates[config.Group] = timetableCandidates[config.Group] or {}
                local insert = table.insert
                local item = timetableCandidates[config.Group]
                local tbl = {
                    config = config,
                    activityID = actID,
                    realStartTime = realStartTime,
                    realEndTime = realEndTime
                }
                tbl.activityName = paramsInte.ActivityName or "循环活动"
                tbl.activityIcon = paramsInte.ActivityIcon or "tab_icon_temp"
                insert(item, tbl)
            end
        end
    end
    for groupID, candidates in pairs(timetableCandidates) do
        table.sort(candidates,
            function(a, b)
                return (a.realStartTime or 0) < (b.realStartTime or 0)
            end)
        local best = candidates[1]
        groupShowInfos[groupID] = {
            config = best.config,
            activityID = best.activityID,
            realStartTime = best.realStartTime,
            realEndTime = best.realEndTime,
            activityName = best.activityName,
            activityIcon = best.activityIcon
        }
    end
    return groupShowInfos
end

function LoopActIntegrationProxy:GetGroupShowInfo(groupID)
    if groupID then
        local allShowInfos = self:GetAllGroupShowInfo()
        return allShowInfos[groupID]
    else
        return nil
    end
end

function LoopActIntegrationProxy:ParseDateTime(dateTimeStr)
    if not dateTimeStr or dateTimeStr == "" then
        return nil
    end
    local year, month, day, hour, min, sec = string.match(dateTimeStr,
        "(%d+)%-(%d+)%-(%d+)%s+(%d+):(%d+):(%d+)")
    if year then
        return os.time({
            year = tonumber(year),
            month = tonumber(month),
            day = tonumber(day),
            hour = tonumber(hour),
            min = tonumber(min),
            sec = tonumber(sec)
        })
    else
        return nil
    end
end

function LoopActIntegrationProxy:GetMaxDayInMonth(year, month)
    local daysInMonth = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    if month == 2 then
        return (year % 4 ~= 0 or year % 100 == 0) and year % 400 ~= 0 and 28 or 29
    else
        return daysInMonth[month] or 31
    end
end

function LoopActIntegrationProxy:ConvertToGameDay(timestamp)
    local refreshTime = ClientTimeUtil.GetDailyRefreshTimeByTimeStamp(timestamp)
    if refreshTime <= timestamp then
        return refreshTime
    else
        return refreshTime - 86400
    end
end

function LoopActIntegrationProxy:CheckTimeValid(config)
    if config and not self:CheckAreaAndServerValid(config) then
        return false, nil, nil
    end
    config = self:GetEffectiveTimeConfig(config)
    if not config then
        return false, nil, nil
    end
    local isTF = EnvChannel.IsTFBranch()
    local startTimeStr = config.StartTime
    local endTimeStr = config.EndTime
    local cycle = config.Cycle
    local tfDayInAdvance = config.TfDayInAdvance or 0
    if not startTimeStr or startTimeStr == "" or not endTimeStr or endTimeStr == "" then
        return false, nil, nil
    end
    local baseStartTime = self:ParseDateTime(startTimeStr)
    local baseEndTime = self:ParseDateTime(endTimeStr)
    if not baseStartTime or not baseEndTime then
        redlog("时间格式错误", config.id, startTimeStr, endTimeStr)
        return false, nil, nil
    end
    local currentTime = ServerTime.CurServerTime() / 1000
    if isTF and 0 < tfDayInAdvance then
        baseStartTime = baseStartTime - tfDayInAdvance * 86400
        baseEndTime = baseEndTime - tfDayInAdvance * 86400
    end
    if not cycle or cycle == "" then
        if not (baseStartTime <= currentTime) or not (currentTime <= baseEndTime) then
            return false, nil, nil
        else
            return true, baseStartTime, baseEndTime
        end
    end
    local baseStartDate = ServerTime.Ori_OsDate("*t", baseStartTime)
    local baseEndDate = ServerTime.Ori_OsDate("*t", baseEndTime)
    if cycle == "monthly" then
        local realStartTime, realEndTime = self:CalculateMonthlyTime(baseStartDate, baseEndDate,
            true, config, nil)
        if realStartTime and realEndTime then
            if not self:IsCycleBeforeAbort(config, realStartTime) then
                return false, nil, nil, true
            end
            if currentTime < realStartTime then
                return false, realStartTime, realEndTime
            end
            if realStartTime <= currentTime and currentTime <= realEndTime then
                return true, realStartTime, realEndTime
            end
            if baseStartTime <= realStartTime then
                return false, realStartTime, realEndTime
            end
        end
    elseif cycle == "yearly" then
        local realStartTime, realEndTime = self:CalculateYearlyTime(baseStartDate, baseEndDate, true,
            config, nil)
        if realStartTime and realEndTime then
            if not self:IsCycleBeforeAbort(config, realStartTime) then
                return false, nil, nil, true
            end
            if currentTime < realStartTime then
                return false, realStartTime, realEndTime
            end
            if realStartTime <= currentTime and currentTime <= realEndTime then
                return true, realStartTime, realEndTime
            end
            if baseStartTime <= realStartTime then
                return false, realStartTime, realEndTime
            end
        end
    elseif cycle == "seasonly" then
        local realStartTime, realEndTime = self:CalculateSeasonlyTime(baseStartDate, baseEndDate,
            true, config, nil)
        if realStartTime and realEndTime then
            if not self:IsCycleBeforeAbort(config, realStartTime) then
                return false, nil, nil, true
            end
            if currentTime < realStartTime then
                return false, realStartTime, realEndTime
            end
            if realStartTime <= currentTime and currentTime <= realEndTime then
                return true, realStartTime, realEndTime
            end
            if baseStartTime <= realStartTime then
                return false, realStartTime, realEndTime
            end
        end
    elseif cycle == "multimonthly" then
        local realStartTime, realEndTime = self:CalculateMultiMonthlyTime(baseStartDate, baseEndDate,
            true, config, nil)
        if realStartTime and realEndTime then
            if not self:IsCycleBeforeAbort(config, realStartTime) then
                return false, nil, nil, true
            end
            if currentTime < realStartTime then
                return false, realStartTime, realEndTime
            end
            if realStartTime <= currentTime and currentTime <= realEndTime then
                return true, realStartTime, realEndTime
            end
            if baseStartTime <= realStartTime then
                return false, realStartTime, realEndTime
            end
        end
    end
    return false, nil, nil
end

function LoopActIntegrationProxy:CalculateMonthlyTime(baseStartDate, baseEndDate, checkCurrentTime,
    config, targetDate)
    if checkCurrentTime == nil then
        checkCurrentTime = true
    end
    local currentDate = targetDate
    if currentDate == nil then
        local currentTime = ServerTime.CurServerTime() / 1000
        currentDate = ServerTime.Ori_OsDate("*t", currentTime)
    end
    local durationDays = baseEndDate.day - baseStartDate.day
    local durationMonths = (baseEndDate.year - baseStartDate.year) * 12 + (baseEndDate.month
        - baseStartDate.month)
    local targetYear = currentDate.year
    local targetMonth = currentDate.month
    if checkCurrentTime then
        local currentTimestamp = ServerTime.Ori_OsTime(currentDate)
        local bestStartTime, bestEndTime, bestStartTimeDiff = nil
        local baseStartTime = ServerTime.Ori_OsTime(baseStartDate)
        local baseEndTime = ServerTime.Ori_OsTime(baseEndDate)
        local currentGameDay = self:ConvertToGameDay(currentTimestamp)
        local baseStartGameDay = self:ConvertToGameDay(baseStartTime)
        if currentGameDay < baseStartGameDay then
            return baseStartTime, baseEndTime
        end
        local testYear = baseStartDate.year
        local testMonth = baseStartDate.month
        repeat
            if not (testYear < currentDate.year) then
                if testYear ~= currentDate.year or not (testMonth <= currentDate.month + 1) then
                    break
                end
            end
            local startDay = baseStartDate.day
            local endDay = baseEndDate.day
            local endMonth = testMonth + durationMonths
            local endYear = testYear
            while 12 < endMonth do
                endMonth = endMonth - 12
                endYear = endYear + 1
            end
            while endMonth < 1 do
                endMonth = endMonth + 12
                endYear = endYear - 1
            end
            local maxDayInStartMonth = self:GetMaxDayInMonth(testYear, testMonth)
            if maxDayInStartMonth < startDay then
                startDay = maxDayInStartMonth
            end
            local maxDayInEndMonth = self:GetMaxDayInMonth(endYear, endMonth)
            if maxDayInEndMonth < endDay then
                endDay = maxDayInEndMonth
            end
            local realStartTime = ServerTime.Ori_OsTime({
                year = testYear,
                month = testMonth,
                day = startDay,
                hour = baseStartDate.hour,
                min = baseStartDate.min,
                sec = baseStartDate.sec
            })
            local realEndTime = ServerTime.Ori_OsTime({
                year = endYear,
                month = endMonth,
                day = endDay,
                hour = baseEndDate.hour,
                min = baseEndDate.min,
                sec = baseEndDate.sec
            })
            local currentGameDay2 = self:ConvertToGameDay(currentTimestamp)
            local startGameDay = self:ConvertToGameDay(realStartTime)
            local endGameDay = self:ConvertToGameDay(realEndTime)
            if startGameDay <= currentGameDay2 and currentGameDay2 <= endGameDay then
                return realStartTime, realEndTime
            end
            if currentTimestamp < realStartTime then
                if bestStartTimeDiff == nil or realStartTime < bestStartTime then
                    bestStartTime = realStartTime
                    bestEndTime = realEndTime
                    bestStartTimeDiff = realStartTime - currentTimestamp
                end
            end
            testMonth = testMonth + 1
            if 12 < testMonth then
                testMonth = 1
                testYear = testYear + 1
            end
        until currentDate.year + 10 < testYear
        if not bestStartTime or not bestEndTime then
            return nil, nil
        else
            return bestStartTime, bestEndTime
        end
    end
    local startDay = baseStartDate.day
    local endDay = baseEndDate.day
    local testYear = baseStartDate.year
    local testMonth = baseStartDate.month
    repeat
        if not (testYear < targetYear) then
            if testYear ~= targetYear or not (testMonth <= targetMonth) then
                break
            end
        end
        local endMonth = testMonth + durationMonths
        local endYear = testYear
        if 12 < endMonth then
            endMonth = endMonth - 12
            endYear = endYear + 1
        end
        local inCycle = false
        if testYear ~= targetYear or testMonth ~= targetMonth then
            if endYear ~= targetYear or endMonth ~= targetMonth then
                if not (testYear < targetYear) or not (targetYear < endYear) then
                    if testYear ~= targetYear or endYear ~= targetYear then
                        if testYear ~= targetYear or not (targetYear < endYear) then
                            if testYear < targetYear
                                and endYear == targetYear
                                and targetMonth <= endMonth then
                                inCycle = true
                            end
                        elseif testMonth <= targetMonth then
                            inCycle = true
                        end
                    elseif testMonth <= targetMonth and targetMonth <= endMonth then
                        inCycle = true
                    end
                else
                    inCycle = true
                end
            else
                inCycle = true
            end
        else
            inCycle = true
        end
        if inCycle then
            local maxDayInStartMonth = self:GetMaxDayInMonth(testYear, testMonth)
            local actualStartDay = startDay
            if maxDayInStartMonth < actualStartDay then
                actualStartDay = maxDayInStartMonth
            end
            local maxDayInEndMonth = self:GetMaxDayInMonth(endYear, endMonth)
            local actualEndDay = endDay
            if maxDayInEndMonth < actualEndDay then
                actualEndDay = maxDayInEndMonth
            end
            local realStartTime = ServerTime.Ori_OsTime({
                year = testYear,
                month = testMonth,
                day = actualStartDay,
                hour = baseStartDate.hour,
                min = baseStartDate.min,
                sec = baseStartDate.sec
            })
            local realEndTime = ServerTime.Ori_OsTime({
                year = endYear,
                month = endMonth,
                day = actualEndDay,
                hour = baseEndDate.hour,
                min = baseEndDate.min,
                sec = baseEndDate.sec
            })
            return realStartTime, realEndTime
        end
        testMonth = testMonth + 1
        if 12 < testMonth then
            testMonth = 1
            testYear = testYear + 1
        end
    until targetYear + 1 < testYear
    return nil, nil
end

function LoopActIntegrationProxy:CalculateYearlyTime(baseStartDate, baseEndDate, checkCurrentTime,
    config, targetDate)
    if checkCurrentTime == nil then
        checkCurrentTime = true
    end
    if not config or not config.id then
        local actID = nil
    end
    local currentDate = targetDate
    if currentDate == nil then
        local currentTime = ServerTime.CurServerTime() / 1000
        currentDate = ServerTime.Ori_OsDate("*t", currentTime)
    end
    local targetYear = currentDate.year
    local targetMonth = currentDate.month
    if checkCurrentTime then
        local currentTimestamp = ServerTime.Ori_OsTime(currentDate)
        local bestStartTime, bestEndTime, bestStartTimeDiff, baseYearPeriod = nil
        local baseStartTime = ServerTime.Ori_OsTime(baseStartDate)
        local startYear = baseStartDate.year - 2
        local endYear = math.max(baseStartDate.year, currentDate.year) + 2
        for testYear = startYear, endYear do
            local startDay = baseStartDate.day
            local endDay = baseEndDate.day
            local startMonth = baseStartDate.month
            local endMonth = baseEndDate.month
            local endYearForPeriod = testYear
            if endMonth < startMonth then
                endYearForPeriod = testYear + 1
            end
            local maxDayInStartMonth = self:GetMaxDayInMonth(testYear, startMonth)
            if maxDayInStartMonth < startDay then
                startDay = maxDayInStartMonth
            end
            local maxDayInEndMonth = self:GetMaxDayInMonth(endYearForPeriod, endMonth)
            if maxDayInEndMonth < endDay then
                endDay = maxDayInEndMonth
            end
            local realStartTime = ServerTime.Ori_OsTime({
                year = testYear,
                month = startMonth,
                day = startDay,
                hour = baseStartDate.hour,
                min = baseStartDate.min,
                sec = baseStartDate.sec
            })
            local realEndTime = ServerTime.Ori_OsTime({
                year = endYearForPeriod,
                month = endMonth,
                day = endDay,
                hour = baseEndDate.hour,
                min = baseEndDate.min,
                sec = baseEndDate.sec
            })
            if testYear == baseStartDate.year then
                baseYearPeriod = { realStartTime, realEndTime }
            end
            if baseStartTime <= realStartTime then
                local currentGameDay = self:ConvertToGameDay(currentTimestamp)
                local startGameDay = self:ConvertToGameDay(realStartTime)
                local endGameDay = self:ConvertToGameDay(realEndTime)
                if not (startGameDay <= currentGameDay) or not (currentGameDay <= endGameDay) then
                    if not (realEndTime < currentTimestamp) or endYearForPeriod ~= currentDate.year then
                        if currentTimestamp < realStartTime then
                            if not bestStartTime
                                or bestStartTime
                                    and ServerTime.Ori_OsDate("*t", bestStartTime).year
                                        < currentDate.year then
                                if bestStartTimeDiff == nil or realStartTime < bestStartTime then
                                    bestStartTime = realStartTime
                                    bestEndTime = realEndTime
                                    bestStartTimeDiff = realStartTime - currentTimestamp
                                end
                            end
                        end
                    elseif not bestStartTime
                        or bestStartTime
                            and endYearForPeriod < ServerTime.Ori_OsDate("*t", bestStartTime).year then
                        bestStartTime = realStartTime
                        bestEndTime = realEndTime
                        bestStartTimeDiff = currentTimestamp - realEndTime
                    end
                elseif not (baseStartDate.year >= currentDate.year) or not baseYearPeriod then
                    return realStartTime, realEndTime
                else
                    return baseYearPeriod[1], baseYearPeriod[2]
                end
            end
        end
        if baseStartDate.year >= currentDate.year
            and baseYearPeriod
            and baseStartTime <= baseYearPeriod[1] then
            return baseYearPeriod[1], baseYearPeriod[2]
        end
        if not bestStartTime or not bestEndTime or not (baseStartTime <= bestStartTime) then
            return nil, nil
        else
            return bestStartTime, bestEndTime
        end
    end
    local baseStartTime = ServerTime.Ori_OsTime(baseStartDate)
    local startDay = baseStartDate.day
    local endDay = baseEndDate.day
    local startMonth = baseStartDate.month
    local endMonth = baseEndDate.month
    local inRange = false
    if startMonth <= endMonth then
        if startMonth <= targetMonth and targetMonth <= endMonth then
            inRange = true
        end
    elseif startMonth <= targetMonth or targetMonth <= endMonth then
        inRange = true
    end
    if not inRange then
        return nil, nil
    end
    local startYear = targetYear
    local endYear = targetYear
    if targetMonth < startMonth then
        startYear = targetYear - 1
    end
    if endMonth < startMonth then
        endYear = startYear + 1
    end
    local maxDayInStartMonth = self:GetMaxDayInMonth(startYear, startMonth)
    if maxDayInStartMonth < startDay then
        startDay = maxDayInStartMonth
    end
    local maxDayInEndMonth = self:GetMaxDayInMonth(endYear, endMonth)
    if maxDayInEndMonth < endDay then
        endDay = maxDayInEndMonth
    end
    local realStartTime = ServerTime.Ori_OsTime({
        year = startYear,
        month = startMonth,
        day = startDay,
        hour = baseStartDate.hour,
        min = baseStartDate.min,
        sec = baseStartDate.sec
    })
    local realEndTime = ServerTime.Ori_OsTime({
        year = endYear,
        month = endMonth,
        day = endDay,
        hour = baseEndDate.hour,
        min = baseEndDate.min,
        sec = baseEndDate.sec
    })
    if realStartTime < baseStartTime then
        return nil, nil
    else
        return realStartTime, realEndTime
    end
end

function LoopActIntegrationProxy:CalculateIntervalMonthlyTime(baseStartDate, baseEndDate,
    checkCurrentTime, config, targetDate, intervalMonths)
    if checkCurrentTime == nil then
        checkCurrentTime = true
    end
    intervalMonths = math.max(1, tonumber(intervalMonths) or 1)
    local currentDate = targetDate
    if currentDate == nil then
        local currentTime = ServerTime.CurServerTime() / 1000
        currentDate = ServerTime.Ori_OsDate("*t", currentTime)
    end
    local durationDays = baseEndDate.day - baseStartDate.day
    local durationMonths = (baseEndDate.year - baseStartDate.year) * 12 + (baseEndDate.month
        - baseStartDate.month)
    local targetYear = currentDate.year
    local targetMonth = currentDate.month
    local testYear = baseStartDate.year
    local testMonth = baseStartDate.month
    if checkCurrentTime then
        local currentTimestamp = ServerTime.Ori_OsTime(currentDate)
        local bestStartTime, bestEndTime, bestEndYear = nil
        repeat
            if not (testYear < currentDate.year) then
                if testYear ~= currentDate.year
                    or not (testMonth <= currentDate.month + intervalMonths) then
                    break
                end
            end
            local startDay = baseStartDate.day
            local endDay = baseEndDate.day
            local endMonth = testMonth + durationMonths
            local endYear = testYear
            while 12 < endMonth do
                endMonth = endMonth - 12
                endYear = endYear + 1
            end
            while endMonth < 1 do
                endMonth = endMonth + 12
                endYear = endYear - 1
            end
            local maxDayInStartMonth = self:GetMaxDayInMonth(testYear, testMonth)
            if maxDayInStartMonth < startDay then
                startDay = maxDayInStartMonth
            end
            local maxDayInEndMonth = self:GetMaxDayInMonth(endYear, endMonth)
            if maxDayInEndMonth < endDay then
                endDay = maxDayInEndMonth
            end
            local realStartTime = ServerTime.Ori_OsTime({
                year = testYear,
                month = testMonth,
                day = startDay,
                hour = baseStartDate.hour,
                min = baseStartDate.min,
                sec = baseStartDate.sec
            })
            local realEndTime = ServerTime.Ori_OsTime({
                year = endYear,
                month = endMonth,
                day = endDay,
                hour = baseEndDate.hour,
                min = baseEndDate.min,
                sec = baseEndDate.sec
            })
            local currentGameDay = self:ConvertToGameDay(currentTimestamp)
            local startGameDay = self:ConvertToGameDay(realStartTime)
            local endGameDay = self:ConvertToGameDay(realEndTime)
            if startGameDay <= currentGameDay and currentGameDay <= endGameDay then
                return realStartTime, realEndTime
            end
            if not (realEndTime < currentTimestamp) or endYear ~= currentDate.year then
                if currentTimestamp < realStartTime then
                    if not bestStartTime or bestStartTime and bestEndYear < currentDate.year then
                        if not bestStartTime or realStartTime < bestStartTime then
                            bestStartTime = realStartTime
                            bestEndTime = realEndTime
                            bestEndYear = endYear
                        end
                    end
                end
            elseif not bestStartTime or bestStartTime and endYear < bestEndYear then
                bestStartTime = realStartTime
                bestEndTime = realEndTime
                bestEndYear = endYear
            end
            testMonth = testMonth + intervalMonths
            if 12 < testMonth then
                testMonth = testMonth - 12
                testYear = testYear + 1
            end
        until currentDate.year + 20 < testYear
        if bestStartTime and bestEndTime and bestEndYear == currentDate.year then
            return bestStartTime, bestEndTime
        end
        if not bestStartTime or not bestEndTime then
            return nil, nil
        else
            return bestStartTime, bestEndTime
        end
    end
    repeat
        if not (testYear <= targetYear + 1) then
            break
        end
        local startDay = baseStartDate.day
        local endDay = baseEndDate.day
        local endMonth = testMonth + durationMonths
        local endYear = testYear
        while 12 < endMonth do
            endMonth = endMonth - 12
            endYear = endYear + 1
        end
        while endMonth < 1 do
            endMonth = endMonth + 12
            endYear = endYear - 1
        end
        local maxDayInStartMonth = self:GetMaxDayInMonth(testYear, testMonth)
        if maxDayInStartMonth < startDay then
            startDay = maxDayInStartMonth
        end
        local maxDayInEndMonth = self:GetMaxDayInMonth(endYear, endMonth)
        if maxDayInEndMonth < endDay then
            endDay = maxDayInEndMonth
        end
        if testYear == targetYear and testMonth == targetMonth then
            local realStartTime = ServerTime.Ori_OsTime({
                year = testYear,
                month = testMonth,
                day = startDay,
                hour = baseStartDate.hour,
                min = baseStartDate.min,
                sec = baseStartDate.sec
            })
            local realEndTime = ServerTime.Ori_OsTime({
                year = endYear,
                month = endMonth,
                day = endDay,
                hour = baseEndDate.hour,
                min = baseEndDate.min,
                sec = baseEndDate.sec
            })
            return realStartTime, realEndTime
        end
        testMonth = testMonth + intervalMonths
        if 12 < testMonth then
            testMonth = testMonth - 12
            testYear = testYear + 1
        end
    until targetYear + 20 < testYear
    return nil, nil
end

function LoopActIntegrationProxy:CalculateSeasonlyTime(baseStartDate, baseEndDate, checkCurrentTime,
    config, targetDate)
    return self:CalculateIntervalMonthlyTime(baseStartDate, baseEndDate, checkCurrentTime, config,
        targetDate, 3)
end

function LoopActIntegrationProxy:CalculateMultiMonthlyTime(baseStartDate, baseEndDate,
    checkCurrentTime, config, targetDate)
    local intervalMonths = config and config.CycleIntervalTime or 1
    return self:CalculateIntervalMonthlyTime(baseStartDate, baseEndDate, checkCurrentTime, config,
        targetDate, intervalMonths)
end

function LoopActIntegrationProxy:GetMonthlyShowInfo(groupID)
    if not groupID then
        groupID = 1
    end
    if not Table_ActivityNew then
        return {}
    end
    local currentMonthRewards = {}
    local originalTime = ServerTime.CurServerTime() / 1000
    local isTF = EnvChannel.IsTFBranch()
    local timeForMonth = originalTime
    if isTF then
        timeForMonth = originalTime + 604800
    end
    local gameDayTimestamp = self:ConvertToGameDay(timeForMonth)
    local targetDate = ServerTime.Ori_OsDate("*t", gameDayTimestamp)
    local targetMonth = targetDate.month
    local targetYear = targetDate.year
    local branchName = self:GetAreaAndServerName()
    local serverValid
    for actID, config in pairs(Table_ActivityNew) do
        if config.Group == groupID and config.Params_Inte and serverValid then
            local effectiveTimeConfig = self:GetEffectiveTimeConfig(config, branchName)
            local cycle = effectiveTimeConfig.Cycle
            if cycle and cycle ~= "" then
                local startTimeStr = effectiveTimeConfig.StartTime
                local endTimeStr = effectiveTimeConfig.EndTime
                if startTimeStr and startTimeStr ~= "" and endTimeStr and endTimeStr ~= "" then
                    local baseStartTime = self:ParseDateTime(startTimeStr)
                    local baseEndTime = self:ParseDateTime(endTimeStr)
                    if baseStartTime and baseEndTime then
                        local configTfDayInAdvance = effectiveTimeConfig.TfDayInAdvance or 0
                        if isTF and 0 < configTfDayInAdvance then
                            baseStartTime = baseStartTime - configTfDayInAdvance * 86400
                            baseEndTime = baseEndTime - configTfDayInAdvance * 86400
                        end
                        local baseStartDate = ServerTime.Ori_OsDate("*t", baseStartTime)
                        local baseEndDate = ServerTime.Ori_OsDate("*t", baseEndTime)
                        local targetMonthFirstDay = {
                            year = targetYear,
                            month = targetMonth,
                            day = 1,
                            hour = 5,
                            min = 0,
                            sec = 0
                        }
                        local realStartTime, realEndTime = nil
                        if cycle == "monthly" then
                            realStartTime, realEndTime = self:CalculateMonthlyTime(baseStartDate,
                                baseEndDate, false, effectiveTimeConfig, targetMonthFirstDay)
                        elseif cycle == "yearly" then
                            realStartTime, realEndTime = self:CalculateYearlyTime(baseStartDate,
                                baseEndDate, false, effectiveTimeConfig, targetMonthFirstDay)
                        elseif cycle == "seasonly" then
                            realStartTime, realEndTime = self:CalculateSeasonlyTime(baseStartDate,
                                baseEndDate, false, effectiveTimeConfig, targetMonthFirstDay)
                        elseif cycle == "multimonthly" then
                            realStartTime, realEndTime = self:CalculateMultiMonthlyTime(baseStartDate,
                                baseEndDate, false, effectiveTimeConfig, targetMonthFirstDay)
                        end
                        if realStartTime
                            and realEndTime
                            and self:IsCycleBeforeAbort(effectiveTimeConfig, realStartTime) then
                            local startDate = ServerTime.Ori_OsDate("*t", realStartTime)
                            local endDate = ServerTime.Ori_OsDate("*t", realEndTime)
                            local containsTargetMonth = false
                            if startDate.year ~= targetYear or startDate.month ~= targetMonth then
                                if endDate.year ~= targetYear or endDate.month ~= targetMonth then
                                    if not (startDate.year < targetYear)
                                        or not (targetYear < endDate.year) then
                                        if startDate.year ~= targetYear
                                            or endDate.year ~= targetYear then
                                            if startDate.year ~= targetYear
                                                or not (targetYear < endDate.year) then
                                                if startDate.year < targetYear
                                                    and endDate.year == targetYear
                                                    and targetMonth <= endDate.month then
                                                    containsTargetMonth = true
                                                end
                                            elseif startDate.month <= targetMonth then
                                                containsTargetMonth = true
                                            end
                                        elseif startDate.month <= targetMonth
                                            and targetMonth <= endDate.month then
                                            containsTargetMonth = true
                                        end
                                    else
                                        containsTargetMonth = true
                                    end
                                else
                                    containsTargetMonth = true
                                end
                            else
                                containsTargetMonth = true
                            end
                            if containsTargetMonth and config.Params_Inte[targetMonth] then
                                local rewards = config.Params_Inte[targetMonth]
                                for _, reward in ipairs(rewards) do
                                    table.insert(currentMonthRewards,
                                        {
                                            item = reward.item,
                                            name = reward.name,
                                            actID = actID,
                                            realStartTime = realStartTime,
                                            realEndTime = realEndTime
                                        })
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return currentMonthRewards
end

local SubTypeMap = {
    act_bp = 1,
    new_server_challenge = 2,
    flip_card = 3,
    act_bp_shop = 4,
    lottery_raid = 14,
    boss_scene_season = 12,
    return_invite = 15,
    preview = "preview",
    timetable = "timetable"
}

function LoopActIntegrationProxy:GetSubTypeFromActType(actType)
    return SubTypeMap[actType]
end

function LoopActIntegrationProxy:GetSubType(staticData)
    if not staticData then
        redlog("GetSubType", "staticData is nil")
        return nil
    end
    if staticData.IsGlobalActivity == 1 then
        return tonumber(staticData.Type)
    else
        return self:GetSubTypeFromActType(staticData.Type)
    end
end

function LoopActIntegrationProxy:GetActivityTime(staticData)
    if not staticData then
        return nil, nil
    end
    if staticData.Type == "preview" or staticData.Type == "timetable" then
        local _, realStartTime, realEndTime = self:CheckTimeValid(staticData)
        return realStartTime, realEndTime
    end
    local isGlobalActivity = staticData.IsGlobalActivity
    local actType = tonumber(staticData.Type)
    local actID = staticData.id
    if isGlobalActivity ~= 1 then
        return self:GetPersonalActivityTime(actID)
    end
    if actType == ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN then
        return ActivityPaySignProxy.Instance:GetGlobalActTime(actID)
    end
    if actType == ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE then
        return ActivityTieredBundleProxy.Instance:GetGlobalActTime(actID)
    else
        return self:GetGlobalActivityTime(actType, actID)
    end
end

function LoopActIntegrationProxy:GetGlobalActivityTime(actType, actID)
    local activityData = FunctionActivity.Me():GetActivityData(actType)
    if not activityData then
        return nil, nil
    end
    local params = FunctionActivity.Me():GetParams(actType)
    if not params or not params.id or params.id == actID then
        local startTime = activityData.whole_starttime
        local endTime = activityData.whole_endtime
        return startTime, endTime
    else
        return nil, nil
    end
end

function LoopActIntegrationProxy:GetPersonalActivityTime(actID)
    if not ActivityIntegrationProxy or not ActivityIntegrationProxy.Instance then
        return nil, nil
    end
    local actInfo = ActivityIntegrationProxy.Instance:GetActPersonalActInfo(actID)
    if actInfo then
        return actInfo.starttime, actInfo.endtime
    else
        return nil, nil
    end
end

function LoopActIntegrationProxy:CheckActivityValid(activityID)
    local staticData = Table_ActivityNew[activityID]
    if not staticData then
        return false
    end
    if not self:CheckAreaAndServerValid(staticData) then
        return false
    end
    if not self:CheckRoleLevelValid(staticData) then
        return false
    end
    if staticData.Cycle and staticData.Cycle ~= "" then
        local _, _, _, cycleAborted = self:CheckTimeValid(staticData)
        if cycleAborted then
            return false
        end
    end
    if staticData.Type == "preview" or staticData.Type == "timetable" then
        return self:CheckTimeValid(staticData)
    end
    if staticData.IsGlobalActivity ~= 1 then
        return ActivityIntegrationProxy.Instance:CheckActPersinalActValid(activityID)
    end
    local type = staticData.Type
    if type == "act_bp" then
        return ActivityBattlePassProxy.Instance:IsBPAvailable(activityID)
    end
    if type == tostring(ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN) then
        return ActivityPaySignProxy.Instance:IsPaySignAvailable(activityID)
    end
    if type == tostring(ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE) then
        return ActivityTieredBundleProxy.Instance:IsActivityAvailable(activityID)
    else
        return FunctionActivity.Me():IsActivityRunning(tonumber(type))
    end
end

function LoopActIntegrationProxy:GetValidActivityIDs(groupID)
    local groupInfo = self:GetGroupInfo(groupID)
    if not groupInfo or not groupInfo.activityIDs then
        return {}
    end
    local validIDs = {}
    for i = 1, #groupInfo.activityIDs do
        local activityID = groupInfo.activityIDs[i]
        if self:CheckActivityValid(activityID) then
            table.insert(validIDs, activityID)
        end
    end
    return validIDs
end

function LoopActIntegrationProxy:GetAllActivityIDsInGroup(groupID)
    local groupInfo = self.activityGroups[groupID]
    if not groupInfo or not groupInfo.activityIDs then
        return {}
    end
    local allIDs = {}
    for i = 1, #groupInfo.activityIDs do
        local activityID = groupInfo.activityIDs[i]
        if self:CheckAreaAndServerValid(Table_ActivityNew[activityID]) then
            table.insert(allIDs, activityID)
        end
    end
    return allIDs
end

function LoopActIntegrationProxy:GetBossSceneSeasonCardId(actID)
    if not ActivityIntegrationProxy or not ActivityIntegrationProxy.Instance then
        return nil
    end
    local actPersonalTime = ActivityIntegrationProxy.Instance:GetActPersonalActInfo(actID)
    if not actPersonalTime or not actPersonalTime.starttime then
        return nil
    end
    local dateInfo = ServerTime.Ori_OsDate("*t", actPersonalTime.starttime)
    if not dateInfo then
        return nil
    end
    local yearMonth = dateInfo.year * 100 + dateInfo.month
    if not Table_BossSceneSeason then
        autoImport("Table_BossSceneSeason")
    end
    if not Table_BossSceneSeason then
        return nil
    end
    for _, config in pairs(Table_BossSceneSeason) do
        if config.YearMonth == yearMonth then
            return config.UpCard
        end
    end
    return nil
end

function LoopActIntegrationProxy:GetValidGroupIDs()
    local validGroups = {}
    for groupID, _ in pairs(self.activityGroups) do
        if self:CheckGroupValid(groupID) then
            table.insert(validGroups, groupID)
        end
    end
    return validGroups
end

return LoopActIntegrationProxy
