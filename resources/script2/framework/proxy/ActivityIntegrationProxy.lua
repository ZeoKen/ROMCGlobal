-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ActivityIntegrationProxy.txt

ActivityIntegrationProxy = class("ActivityIntegrationProxy", pm.Proxy)
ActivityIntegrationProxy.Instance = nil
ActivityIntegrationProxy.NAME = "ActivityIntegrationProxy"

local function _SuperSignTimeStr(timestamp)
    if timestamp then
        return os.date("%Y-%m-%d %H:%M:%S", math.floor(timestamp))
    else
        return "nil"
    end
end

local function _GetActPersonalConfigEndTime(actPersonalData)
    if not actPersonalData then
        return nil
    end
    local stamp = EnvChannel.IsTFBranch() and actPersonalData.TfEndTimeStamp
        or actPersonalData.EndTimeStamp
    if stamp then
        return stamp
    end
    local endTime = EnvChannel.IsTFBranch() and actPersonalData.TfEndTime or actPersonalData.EndTime
    if not endTime or endTime == "" then
        return
    else
        return KFCARCameraProxy.Instance:GetSelfCustomDate(endTime)
    end
end

local function _CanAcceptActPersonalShortEndTime(actid, serverEndTime, existEndTime)
    if not serverEndTime or not existEndTime or existEndTime <= serverEndTime then
        return false
    end
    local actNewData = Table_ActivityNew and Table_ActivityNew[actid]
    if not actNewData or actNewData.Type ~= "return_invite" then
        local actPersonalData = Table_ActPersonalTimer and Table_ActPersonalTimer[actid]
        local misc = actPersonalData and actPersonalData.Misc
        if not actPersonalData
            or actPersonalData.Type ~= "new_server_challenge"
            or not actPersonalData.CloseDay
            or not misc
            or misc.end_when_finish ~= 1 then
            return false
        end
        local curTime = ServerTime.CurServerTime() / 1000
        if serverEndTime <= curTime then
            return false
        end
        local configEndTime = _GetActPersonalConfigEndTime(actPersonalData)
        return not configEndTime or not (configEndTime < serverEndTime)
    else
        return ServerTime.CurServerTime() / 1000 < serverEndTime
    end
end

local function _SuperSignServerTimeZone()
    if ServerTime.SERVER_TIMEZONE then
        return ServerTime.SERVER_TIMEZONE
    end
    if ServerTime.DATE_TIMEZONE then
        return ServerTime.DATE_TIMEZONE
    else
        return tonumber(ServerTime.Ori_OsDate("%z", 0)) / 100
    end
end

local function _SuperSignGameDayIndex(timestamp)
    if not timestamp then
        return nil
    end
    local timezone = _SuperSignServerTimeZone() or 0
    return math.floor((timestamp + timezone * 3600 - 18000) / 86400)
end

local function _SuperSignNextRefreshTime(timestamp)
    if not timestamp then
        return nil
    end
    local gameDayIndex = _SuperSignGameDayIndex(timestamp)
    if not gameDayIndex then
        return nil
    end
    local timezone = _SuperSignServerTimeZone() or 0
    return (gameDayIndex + 1) * 86400 - timezone * 3600 + 18000
end

function ActivityIntegrationProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ActivityIntegrationProxy.NAME
    if ActivityIntegrationProxy.Instance == nil then
        ActivityIntegrationProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ActivityIntegrationProxy:Init()
    self.activityIntegrationGroup = {}
    self.activitySignInInfo = {}
    self.activitySignInActMap = {}
    self.activityQuestInfo = {}
    self.activityBatchIdMap = {}
    self.inited = false
    self.createDay = 1
    self:InitGroupData()
end

function ActivityIntegrationProxy:InitGroupData()
    if not Table_ActivityIntegration then
        return
    end
    for k, v in pairs(Table_ActivityIntegration) do
        local groupID = v.Group
        if not self.activityIntegrationGroup[groupID] then
            self.activityIntegrationGroup[groupID] = {}
        end
        if not self.activityIntegrationGroup[groupID].activityIDs then
            self.activityIntegrationGroup[groupID].activityIDs = {}
        end
        table.insert(self.activityIntegrationGroup[groupID].activityIDs, k)
        if v.Type == 1 then
            if v.Params and v.Params.ActivityId then
                self.activityIntegrationGroup[groupID].BPID = v.Params.ActivityId
            end
        elseif v.Type == 5 then
            if v.Params then
                self.activityIntegrationGroup[groupID].FlipCardId = v.Params.ActivityId
            end
        elseif v.Type == 2 then
            if v.Params and v.Params.ActivityId then
                if not self.activityIntegrationGroup[groupID].SignInID then
                    self.activityIntegrationGroup[groupID].SignInID = {}
                end
                table.insert(self.activityIntegrationGroup[groupID].SignInID, v.Params.ActivityId)
            end
        elseif v.Type == 6 then
            if v.Params and v.Params.ActivityId then
                if not self.activityIntegrationGroup[groupID].ChallengeActID then
                    self.activityIntegrationGroup[groupID].ChallengeActID = {}
                end
                table.insert(self.activityIntegrationGroup[groupID].ChallengeActID,
                    v.Params.ActivityId)
            end
        elseif v.Type == 8 then
            if v.Params and v.Params.ActivityId then
                self.activityIntegrationGroup[groupID].YearMemoryActID = v.Params.ActivityId
            end
        elseif v.Type == 10 then
            if v.Params and v.Params.ActivityId then
                if not self.activityIntegrationGroup[groupID].SelfChooseActIds then
                    self.activityIntegrationGroup[groupID].SelfChooseActIds = {}
                end
                table.insert(self.activityIntegrationGroup[groupID].SelfChooseActIds,
                    v.Params.ActivityId)
                self.activityIntegrationGroup[groupID].SelfChooseActId = v.Params.ActivityId
            end
        elseif v.Type == 11 then
            if v.Params and v.Params.ActivityId then
                if not self.activityIntegrationGroup[groupID].ExchangeActIds then
                    self.activityIntegrationGroup[groupID].ExchangeActIds = {}
                end
                table.insert(self.activityIntegrationGroup[groupID].ExchangeActIds,
                    v.Params.ActivityId)
            end
        elseif v.Type == 13 then
            if v.Params and v.Params.ActivityId then
                self.activityIntegrationGroup[groupID].PaySignActId = v.Params.ActivityId
            end
        elseif v.Type == 15 and v.Params and v.Params.ActivityId then
            self.activityIntegrationGroup[groupID].TieredBundleActId = v.Params.ActivityId
        end
    end
end

function ActivityIntegrationProxy:GetIntegrationPanel(groupid)
    local config = GameConfig.ActivityIntegration and GameConfig.ActivityIntegration[groupid]
    if not config or config.Style ~= "10th" or not PanelConfig.ActivityIntegrationView_10th then
        return PanelConfig.ActivityIntegrationView
    else
        return PanelConfig.ActivityIntegrationView_10th
    end
end

function ActivityIntegrationProxy:GetGroupInfo(groupid)
    if self.activityIntegrationGroup[groupid] then
        return self.activityIntegrationGroup[groupid]
    else
        return
    end
end

function ActivityIntegrationProxy:GetActivitySignInData(actID)
    if not Table_ActivitySuperSign then
        redlog("表格不存在Table_ActivitySuperSign")
        return
    end
    local result = {}
    local serverValid = false
    for id, info in pairs(Table_ActivitySuperSign) do
        if info.ActID == actID then
            if not serverValid then
                local curServer = ((FunctionLogin.Me())):getCurServerData()
                local curServerID = curServer.linegroup or 1
                if info.ServerID and 0 < TableUtility.ArrayFindIndex(info.ServerID, curServerID) then
                    serverValid = true
                end
            end
            table.insert(result, info)
        end
    end
    table.sort(result,
        function(l, r)
            local l_sort = l.id or 0
            local r_sort = r.id or 0
            if l_sort == r_sort then
                return
            end
            return l_sort < r_sort
        end)
    return result
end

function ActivityIntegrationProxy:GetBPActID(groupid)
    if not self.activityIntegrationGroup[groupid] or not self.activityIntegrationGroup[groupid].BPID then
        return
    else
        return self.activityIntegrationGroup[groupid].BPID
    end
end

function ActivityIntegrationProxy:GetFlipCardActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].FlipCardId
end

function ActivityIntegrationProxy:GetSuperSignInActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].SignInID
end

function ActivityIntegrationProxy:GetNewServerChallengeActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].ChallengeActID
end

function ActivityIntegrationProxy:GetYearMemoryActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].YearMemoryActID
end

function ActivityIntegrationProxy:GetSelfChooseActIDs(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].SelfChooseActIds
end

function ActivityIntegrationProxy:GetSelfChooseActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].SelfChooseActId
end

function ActivityIntegrationProxy:GetExchangeActIDs(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].ExchangeActIds
end

function ActivityIntegrationProxy:GetPaySignActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].PaySignActId
end

function ActivityIntegrationProxy:GetTieredBundleActID(groupid)
    return self.activityIntegrationGroup[groupid]
        and self.activityIntegrationGroup[groupid].TieredBundleActId
end

function ActivityIntegrationProxy:AddSuperSignIn(actid, starttime, endtime)
    if not self.activitySignInActMap[actid] then
        self.activitySignInActMap[actid] = {}
    end
    self.activitySignInActMap[actid] = { starttime = starttime, endtime = endtime }
    self:UpdateSignInRedtip()
end

function ActivityIntegrationProxy:GetSuperSignInActInfo(actid)
    if self.activitySignInActMap[actid] then
        return self.activitySignInActMap[actid]
    else
        return
    end
end

function ActivityIntegrationProxy:RecvSuperSignInNtfUserCmd(data)
    local data2 = data.data
    if not data2 or not (0 < #data2) then
        self:UpdateSignInRedtip()
        return
    end
    for i = 1, #data2 do
        local single = data2[i]
        local tempData = {}
        if not self.activitySignInInfo[single.actid] then
            self.activitySignInInfo[single.actid] = {}
        end
        self.activitySignInInfo[single.actid] = {
            day = single.day,
            last_sign_time = single.last_sign_time
        }
        xdlog(string.format("[SuperSign][RecvNtfItem] actid=%s day=%s last_sign_time=%s(%s)",
            tostring(single.actid), tostring(single.day), tostring(single.last_sign_time),
            _SuperSignTimeStr(single.last_sign_time)))
    end
    self:UpdateSignInRedtip()
end

function ActivityIntegrationProxy:RecvSuperSignInUserCmd(data)
    local signInfo = data.sign
    if not signInfo then
        self:UpdateSignInRedtip()
        return
    end
    if not self.activitySignInInfo[signInfo.actid] then
        self.activitySignInInfo[signInfo.actid] = {}
    end
    self.activitySignInInfo[signInfo.actid] = {
        day = signInfo.day,
        last_sign_time = signInfo.last_sign_time
    }
    xdlog(string.format("[SuperSign][RecvSignResp] actid=%s day=%s last_sign_time=%s(%s)",
        tostring(signInfo.actid), tostring(signInfo.day), tostring(signInfo.last_sign_time),
        _SuperSignTimeStr(signInfo.last_sign_time)))
    self:UpdateSignInRedtip()
end

local function _IsSuperSignDailyRecommendFresh()
    local proxy = ServantRecommendProxy.Instance
    if not proxy or not proxy.IsDailyRecommendDataFresh then
        return true
    else
        return proxy:IsDailyRecommendDataFresh()
    end
end

function ActivityIntegrationProxy:UpdateSignInRedtip()
    local redtipid = 10757
    local curTime = ServerTime.CurServerTime() / 1000
    local actList = {}
    for actid, actinfo in pairs(self.activitySignInActMap) do
        if not self.activitySignInInfo[actid]
            and actinfo.starttime <= curTime
            and curTime <= actinfo.endtime then
            local signInList = self:GetActivitySignInData(actid)
            if not signInList
                or not signInList[1]
                or not signInList[1].DailyServantNum
                or _IsSuperSignDailyRecommendFresh()
                    and ServantRecommendProxy.Instance:GetRecommendFinishCountByType(1)
                        >= signInList[1].DailyServantNum then
                table.insert(actList, actid)
            end
        end
    end
    for actid, info in pairs(self.activitySignInInfo) do
        local entranceValid = false
        for groupid, info2 in pairs(self.activityIntegrationGroup) do
            if info2.SignInID and 0 < TableUtility.ArrayFindIndex(info2.SignInID, actid) then
                local groupValid = self:CheckGroupValid(groupid)
                local canSign = self:CheckSuperSignInCanSign(actid)
                if groupValid and canSign then
                    table.insert(actList, actid)
                end
            end
        end
    end
    if 0 < #actList then
        RedTipProxy.Instance:UpdateRedTip(redtipid, actList)
    else
        RedTipProxy.Instance:RemoveWholeTip(redtipid)
    end
end

function ActivityIntegrationProxy:GetSuperSignInInfo(actid)
    if self.activitySignInInfo[actid] then
        return self.activitySignInInfo[actid]
    else
        return
    end
end

function ActivityIntegrationProxy:CheckSuperSignInFinish(actid)
    local signInInfo = self:GetSuperSignInInfo(actid)
    if not signInInfo then
        return false
    end
    local day = signInInfo.day or 0
    local signInList = self:GetActivitySignInData(actid) or {}
    return #signInList <= day
end

ActivityIntegrationProxy.SignInStatus = { CanSign = 1, Signed = 2, DailyServantNum = 3 }

function ActivityIntegrationProxy:CheckSuperSignInCanSign(actid)
    local signInInfo = self:GetSuperSignInInfo(actid)
    local signInList = self:GetActivitySignInData(actid) or {}
    local day = signInInfo and signInInfo.day or 0
    if signInInfo then
        if not (day < #signInList) then
            return false, ActivityIntegrationProxy.SignInStatus.Signed
        end
        local lastSignTime = signInInfo.last_sign_time
        if not lastSignTime then
            return
        end
        local curTimeStamp = ServerTime.CurServerTime() / 1000
        local lastGameDay = _SuperSignGameDayIndex(lastSignTime)
        local curGameDay = _SuperSignGameDayIndex(curTimeStamp)
        local nextRefreshTime = _SuperSignNextRefreshTime(lastSignTime)
        local timeGatePass = lastGameDay and curGameDay and lastGameDay < curGameDay
        xdlog(string.format("[SuperSign][CanSignTimeGate] actid=%s day=%s lastSign=%s(%s) cur=%s(%s) lastGameDay=%s curGameDay=%s nextRefresh=%s(%s) pass=%s serverTZ=%s dateTZ=%s",
            tostring(actid), tostring(day), tostring(lastSignTime), _SuperSignTimeStr(lastSignTime),
            tostring(curTimeStamp), _SuperSignTimeStr(curTimeStamp), tostring(lastGameDay),
            tostring(curGameDay), tostring(nextRefreshTime), _SuperSignTimeStr(nextRefreshTime),
            tostring(timeGatePass), tostring(ServerTime.SERVER_TIMEZONE),
            tostring(ServerTime.DATE_TIMEZONE)))
        if not timeGatePass then
            return
        end
        if not signInList[day + 1] or not signInList[day + 1].DailyServantNum then
            return true
        end
        local targetCount = signInList[day + 1].DailyServantNum
        if not _IsSuperSignDailyRecommendFresh() then
            xdlog(string.format("[SuperSign][CanSignResult] actid=%s result=false reason=daily_data_stale finish=%s target=%s",
                tostring(actid), tostring(0), tostring(targetCount)))
            return false, ActivityIntegrationProxy.SignInStatus.DailyServantNum, 0, targetCount
        end
        local finishCount = ServantRecommendProxy.Instance:GetRecommendFinishCountByType(1)
        if finishCount < signInList[day + 1].DailyServantNum then
            xdlog(string.format("[SuperSign][CanSignResult] actid=%s result=false reason=daily_not_enough finish=%s target=%s",
                tostring(actid), tostring(finishCount),
                tostring(signInList[day + 1].DailyServantNum)))
            return false, ActivityIntegrationProxy.SignInStatus.DailyServantNum, finishCount, signInList[day
                + 1].DailyServantNum
        else
            return true
        end
    end
    local actInfo = self:GetSuperSignInActInfo(actid)
    if not actInfo then
        return false
    end
    local startTime = actInfo.starttime
    local endTime = actInfo.endtime
    local curTimeStamp = ServerTime.CurServerTime() / 1000
    if not (startTime <= curTimeStamp) or not (curTimeStamp <= endTime) then
        redlog("false")
        return false
    end
    if not signInList[day + 1] or not signInList[day + 1].DailyServantNum then
        return true, ActivityIntegrationProxy.SignInStatus.CanSign
    end
    local targetCount = signInList[day + 1].DailyServantNum
    if not _IsSuperSignDailyRecommendFresh() then
        xdlog(string.format("[SuperSign][CanSignResult] actid=%s result=false reason=daily_data_stale finish=%s target=%s",
            tostring(actid), tostring(0), tostring(targetCount)))
        return false, ActivityIntegrationProxy.SignInStatus.DailyServantNum, 0, targetCount
    end
    local finishCount = ServantRecommendProxy.Instance:GetRecommendFinishCountByType(1)
    if finishCount < signInList[day + 1].DailyServantNum then
        redlog("不成", signInList[day + 1].DailyServantNum)
        xdlog(string.format("[SuperSign][CanSignResult] actid=%s result=false reason=daily_not_enough finish=%s target=%s",
            tostring(actid), tostring(finishCount), tostring(signInList[day + 1].DailyServantNum)))
        return false, ActivityIntegrationProxy.SignInStatus.DailyServantNum, finishCount, signInList[day
            + 1].DailyServantNum
    else
        return true, ActivityIntegrationProxy.SignInStatus.CanSign
    end
end

function ActivityIntegrationProxy:CallSignInUserCmd(actid)
    if not actid then
        return
    end
    local curInfo = self:GetSuperSignInInfo(actid)
    local nextDay = curInfo and curInfo.day and curInfo.day + 1 or 1
    local data = { actid = actid, day = nextDay }
    xdlog(string.format("[SuperSign][CallSign] actid=%s day=%s cur=%s(%s)", tostring(data.actid),
        tostring(data.day), tostring(ServerTime.CurServerTime() / 1000),
        _SuperSignTimeStr(ServerTime.CurServerTime() / 1000)))
    ServiceSceneUser3Proxy.Instance:CallSuperSignInUserCmd(data)
end

function ActivityIntegrationProxy:RecvActPersonalTimeSyncCmd(data)
    if not self.activityTaskActMap then
        self.activityTaskActMap = {}
    end
    local actTimes = data.act_times
    if actTimes and 0 < #actTimes then
        for i = 1, #actTimes do
            local single = actTimes[i]
            local existData = self.activityTaskActMap[single.act_id]
            local acceptShortEndTime = _CanAcceptActPersonalShortEndTime(single.act_id,
                single.end_time, existData and existData.endtime)
            if not existData
                or not existData.endtime
                or not (existData.endtime > single.end_time)
                or acceptShortEndTime then
                self.activityTaskActMap[single.act_id] = {
                    starttime = single.start_time,
                    endtime = single.end_time
                }
                xdlog("活动时间同步", single.act_id, single.start_time, single.end_time)
                self.activityBatchIdMap[single.act_id] = single.batch_id
                ActivityBattlePassProxy.Instance:BatchLevelData(single.act_id, single.batch_id)
                if ActivityChallengeProxy and ActivityChallengeProxy.Instance then
                    ActivityChallengeProxy.Instance:BatchChallengeData(single.act_id,
                        single.batch_id)
                end
            end
        end
    end
    local createDay = data.acc_create_char_day or 1
    self.createDay = createDay
    xdlog("玩家账号已建号时间", createDay)
end

function ActivityIntegrationProxy:GetActPersonalActInfo(actid)
    if not self.activityTaskActMap or not self.activityTaskActMap[actid] then
        return
    else
        return self.activityTaskActMap[actid]
    end
end

function ActivityIntegrationProxy:CheckActPersinalActValid(actid)
    local createDayValid = self:CheckActPersonalCreateDay(actid)
    if not createDayValid then
        return false
    end
    local actInfo = self:GetActPersonalActInfo(actid)
    if not actInfo then
        return false
    end
    local menuUnlock = self:CheckMenuUnlock(actid)
    if not menuUnlock then
        return false
    end
    local startTime = actInfo.starttime
    local endTime = actInfo.endtime
    if not startTime or not endTime then
        return false
    end
    local curTime = ServerTime.CurServerTime() / 1000
    return not (not (startTime < curTime) or not (curTime < endTime))
end

function ActivityIntegrationProxy:CheckActPersonalCreateDay(actid)
    local actStaticData = Table_ActPersonalTimer[actid]
    if not actStaticData or not actStaticData.OpenOnAccDay then
        return true
    end
    if not (actStaticData.OpenOnAccDay <= self.createDay) then
        return
    end
    return not actStaticData.CloseOnAccDay or not (actStaticData.CloseOnAccDay < self.createDay)
end

function ActivityIntegrationProxy:IsActBasedOnCreateDay(actid)
    local actStaticData = Table_ActPersonalTimer[actid]
    return not (not actStaticData or not actStaticData.OpenOnAccDay)
end

function ActivityIntegrationProxy:GetUnlockTime(openOnDay)
    local offsetDay = openOnDay - self.createDay
    local openTime = ClientTimeUtil.GetNextDailyRefreshTimeByTimeStamp(ServerTime.CurServerTime()
        / 1000 + 86400 * (offsetDay - 1))
    return openTime
end

function ActivityIntegrationProxy:CheckMenuUnlock(actid)
    local actStaticData = Table_ActPersonalTimer[actid]
    local menuID = actStaticData and actStaticData.OpenOnMenuUnlock
    return (not menuID or FunctionUnLockFunc.Me():CheckCanOpen(menuID)) and true or false
end

function ActivityIntegrationProxy:RecvNewServerChallengeSyncCmd(data)
    if not self.actChallengeInfo then
        self.actChallengeInfo = {}
    end
    local actId = data.act_id
    local list = self.actChallengeInfo[actId] or {}
    local targets = data.targets
    if not targets or not (0 < #targets) then
        self.actChallengeInfo[actId] = list
        return
    end
    for i = 1, #targets do
        local single = targets[i]
        list[single.id] = { id = single.id, process = single.process, state = single.state }
    end
    self.actChallengeInfo[actId] = list
end

function ActivityIntegrationProxy:GetChallengeProcessList(actid)
    if not self.actChallengeInfo or not self.actChallengeInfo[actid] then
        return
    else
        return self.actChallengeInfo[actid]
    end
end

function ActivityIntegrationProxy:IsChallengeAllFinish(actid)
    local actInfo = self:GetChallengeProcessList(actid)
    if not actInfo then
        return false
    end
    for k, v in pairs(actInfo) do
        local state = v.state
        if state == 0 or state == 1 then
            return false
        end
    end
    return true
end

function ActivityIntegrationProxy:RecvQueryQuestSignInfoUserCmd(data)
    local groupid = data.groupid
    if not self.activityQuestInfo[groupid] then
        self.activityQuestInfo[groupid] = {}
    end
    local datas = data.data
    if not datas or not (0 < #datas) then
        return
    end
    for i = 1, #datas do
        local single = datas[i]
        self.activityQuestInfo[groupid][single.questid] = single.status
    end
end

function ActivityIntegrationProxy:GetQuestSignInfo(groupid)
    if not self.activityQuestInfo or not self.activityQuestInfo[groupid] then
        return
    else
        return self.activityQuestInfo[groupid]
    end
end

function ActivityIntegrationProxy:CheckGroupValid(groupid)
    local groupInfo = self:GetGroupInfo(groupid)
    if not groupInfo then
        return false
    end
    local activityIDs = groupInfo and groupInfo.activityIDs
    local isTF = EnvChannel.IsTFBranch()
    local overallStartTime, overallEndTime, isValid = nil
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    local curServerID = curServer.linegroup or 1
    for i = 1, #activityIDs do
        local activityID = activityIDs[i]
        local staticData = Table_ActivityIntegration[activityID]
        local type = staticData and staticData.Type
        if type == 1 then
            local activityId = staticData.Params.ActivityId
            local startTime = ActivityBattlePassProxy.Instance:GetStartTime(activityId)
            local endTime = ActivityBattlePassProxy.Instance:GetEndTime(activityId)
            if not overallStartTime or startTime and startTime < overallStartTime then
                overallStartTime = startTime
            end
            if not overallEndTime or endTime and overallEndTime < endTime then
                overallEndTime = endTime
            end
        elseif type == 2 then
            local actID = staticData.Params.ActivityId
            local isSignFinish = self:CheckSuperSignInFinish(actID)
            if not isSignFinish then
                local serverValid = true
                local serverList = staticData.ServerID
                if serverList
                    and 0 < #serverList
                    and TableUtility.ArrayFindIndex(serverList, curServerID) == 0 then
                    serverValid = false
                end
                if serverValid then
                    local actData = self:GetSuperSignInActInfo(actID)
                    if actData then
                        local activityStart = actData.starttime
                        local activityEnd = actData.endtime
                        if activityStart and activityEnd then
                            if not overallStartTime or activityStart < overallStartTime then
                                overallStartTime = activityStart
                            end
                            if not overallEndTime or overallEndTime < activityEnd then
                                overallEndTime = activityEnd
                            end
                        end
                    else
                        local duration = isTF and staticData.TFDuration or staticData.Duration
                        if duration and duration ~= _EmptyTable then
                            local startTime, endTime = nil
                            startTime = duration[1]
                            endTime = duration[2]
                            if startTime then
                                if startTime == "" then
                                    startTime = false
                                else
                                    startTime = KFCARCameraProxy.Instance:GetSelfCustomDate(startTime)
                                end
                            end
                            if not endTime or endTime == "" then
                                local canSign = self:CheckSuperSignInCanSign(actid)
                                if canSign then
                                    endTime = ServerTime.CurServerTime() / 1000 + 86400
                                else
                                    endTime = startTime
                                end
                            else
                                endTime = KFCARCameraProxy.Instance:GetSelfCustomDate(endTime)
                            end
                            if not overallStartTime or startTime < overallStartTime then
                                overallStartTime = startTime
                            end
                            if not overallEndTime or overallEndTime < endTime then
                                overallEndTime = endTime
                            end
                        end
                    end
                end
            end
        elseif type == 6 then
            local activityId = staticData.Params.ActivityId
            local timeValid = ActivityIntegrationProxy.Instance:CheckActPersinalActValid(activityId)
            if timeValid then
                local actPersonalData = Table_ActPersonalTimer[activityId]
                local createDayBase = self:IsActBasedOnCreateDay(activityId)
                if not createDayBase or actPersonalData.CloseDay then
                    local actData = self:GetActPersonalActInfo(activityId)
                    if actData then
                        local activityStart = actData.starttime
                        local activityEnd = actData.endtime
                        if activityStart and activityEnd then
                            if not overallStartTime or activityStart < overallStartTime then
                                overallStartTime = activityStart
                            end
                            if not overallEndTime or overallEndTime < activityEnd then
                                overallEndTime = activityEnd
                            end
                        end
                    end
                else
                    local allFinish = self:IsChallengeAllFinish(activityId)
                    if not allFinish then
                        local closeOnDay = actPersonalData and actPersonalData.CloseOnAccDay
                        local openOnDay = actPersonalData and actPersonalData.OpenOnAccDay
                        if openOnDay then
                            local createDay = self.createDay or 1
                            local startTime = ClientTimeUtil.GetNextDailyRefreshTimeByTimeStamp(ServerTime.CurServerTime()
                                / 1000 - 86400 * (createDay - openOnDay + 1))
                            if not overallStartTime or startTime < overallStartTime then
                                overallStartTime = startTime
                            end
                            if closeOnDay then
                                local endTime = ClientTimeUtil.GetNextDailyRefreshTimeByTimeStamp(ServerTime.CurServerTime()
                                    / 1000 + 86400 * (closeOnDay - createDay))
                                if not overallEndTime or overallEndTime < endTime then
                                    overallEndTime = endTime
                                end
                            elseif not overallEndTime
                                or overallEndTime < ServerTime.CurServerTime() / 1000 + 86400 then
                                overallEndTime = ServerTime.CurServerTime() / 1000 + 86400
                            end
                        else
                            redlog("没有建号时间")
                        end
                    end
                end
            end
        elseif type == 10 then
            local activityId = staticData.Params.ActivityId
            local startTime = ActivitySelfChooseProxy.Instance:GetStartTime(activityId)
            local endTime = ActivitySelfChooseProxy.Instance:GetEndTime(activityId)
            local isAvailable = ActivitySelfChooseProxy.Instance:IsActivityAvailable(activityId)
            if not isValid then
                isValid = isAvailable
            end
            if not overallStartTime or startTime and startTime < overallStartTime then
                overallStartTime = startTime
            end
            if not overallEndTime or endTime and overallEndTime < endTime then
                overallEndTime = endTime
            end
        elseif type == 15 then
            local activityId = staticData.Params.ActivityId
            local startTime, endTime = ActivityTieredBundleProxy.Instance:GetGlobalActTime(activityId)
            local isAvailable = ActivityTieredBundleProxy.Instance:IsActivityAvailable(activityId)
            if not isValid then
                isValid = isAvailable
            end
            if not overallStartTime or startTime and startTime < overallStartTime then
                overallStartTime = startTime
            end
            if not overallEndTime or endTime and overallEndTime < endTime then
                overallEndTime = endTime
            end
        elseif type ~= 9 then
            local serverValid = true
            local serverList = staticData.ServerID
            if serverList
                and 0 < #serverList
                and TableUtility.ArrayFindIndex(serverList, curServerID) == 0 then
                serverValid = false
            end
            if serverValid then
                local duration = isTF and staticData.TFDuration or staticData.Duration
                if duration then
                    local startTime, endTime = nil
                    startTime = duration[1]
                    endTime = duration[2]
                    if startTime then
                        startTime = KFCARCameraProxy.Instance:GetSelfCustomDate(startTime)
                    end
                    if endTime then
                        endTime = KFCARCameraProxy.Instance:GetSelfCustomDate(endTime)
                    end
                    if not overallStartTime or startTime < overallStartTime then
                        overallStartTime = startTime
                    end
                    if not overallEndTime or overallEndTime < endTime then
                        overallEndTime = endTime
                    end
                end
            end
        end
    end
    if not overallStartTime or not overallEndTime then
        return isValid
    end
    local curTime = ServerTime.CurServerTime() / 1000
    return not (not (overallStartTime < curTime) or not (curTime < overallEndTime))
end

function ActivityIntegrationProxy:CheckSubTabValid(tabid)
    local staticData = Table_ActivityIntegration[tabid]
    if not staticData then
        return
    end
    local isTF = EnvChannel.IsTFBranch()
    local type = staticData.Type
    if type == 1 then
        local activityId = staticData.Params.ActivityId
        local timeValid = ActivityBattlePassProxy.Instance:IsBPAvailable(activityId)
        return timeValid
    end
    if type == 2 then
        local activityId = staticData.Params.ActivityId
        local signInFinish = self:CheckSuperSignInFinish(activityId)
        if signInFinish then
            return false
        end
        local actData = self:GetSuperSignInActInfo(activityId)
        if actData then
            return true
        end
        local canSign = self:CheckSuperSignInCanSign(activityId)
        return canSign and true or false
    end
    if type == 5 then
        local timeValid
        do
            local activityId = staticData.Params.ActivityId
            timeValid = ActivityFlipCardProxy.Instance:IsActivityAvailable(activityId)
        end
        return timeValid
    end
    if type == 6 then
        local activityId = staticData.Params.ActivityId
        local timeValid = self:CheckActPersinalActValid(activityId)
        local actPersonalData = Table_ActPersonalTimer[activityId]
        local createDayBase = self:IsActBasedOnCreateDay(activityId)
        if not createDayBase then
            return timeValid
        end
        local allFinish = self:IsChallengeAllFinish(activityId)
        if allFinish then
            local endTime, curTime
            if not actPersonalData.CloseDay or not (endTime < curTime) then
                return false
            else
                return false
            end
        end
        local closeOnDay = actPersonalData and actPersonalData.CloseOnAccDay
        if not closeOnDay then
            return timeValid
        end
        local startTime = self:GetUnlockTime(actPersonalData.OpenOnAccDay)
        local endTime = self:GetUnlockTime(closeOnDay)
        local curTime = ServerTime.CurServerTime() / 1000
        if endTime < curTime then
            return false
        else
            return timeValid
        end
    elseif type == 15 then
        local activityId = staticData.Params.ActivityId
        return ActivityTieredBundleProxy.Instance:IsActivityAvailable(activityId)
    else
        return true
    end
end

function ActivityIntegrationProxy:GetActivityBatchID(activityId)
    return self.activityBatchIdMap[activityId]
end
