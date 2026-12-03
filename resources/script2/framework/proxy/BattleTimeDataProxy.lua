-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/BattleTimeDataProxy.txt

local function GetValue(value, use_second)
    if use_second then
        return value
    else
        return value // 60
    end
end

local function ProfessionIndex()
    local pro = Game.Myself.data:GetProfesstion()
    return pro / 10 < 1 and 0 or pro % 10
end

BattleTimeDataProxy = class("BattleTimeDataProxy", pm.Proxy)
BattleTimeDataProxy.ETime = {
    PLAY = SceneUser3_pb.EPRIORBATTLECOST_PLAY,
    BATTLE = SceneUser3_pb.EPRIORBATTLECOST_BATTLE
}
BattleTimeDataProxy.ESwitchType = { BATTLE = "battle", PLAY = "play" }
BattleTimeDataProxy.ReverseType = {
    [SceneUser3_pb.EPRIORBATTLECOST_PLAY] = SceneUser3_pb.EPRIORBATTLECOST_BATTLE,
    [SceneUser3_pb.EPRIORBATTLECOST_BATTLE] = SceneUser3_pb.EPRIORBATTLECOST_PLAY
}
BattleTimeDataProxy.EStatus = {
    EASY = SceneUser2_pb.EBATTLESTATUS_EASY,
    TIRED = SceneUser2_pb.EBATTLESTATUS_TIRED,
    HIGHTIRED = SceneUser2_pb.EBATTLESTATUS_HIGHTIRED
}

function BattleTimeDataProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "BattleTimeDataProxy"
    if not BattleTimeDataProxy.Instance then
        BattleTimeDataProxy.Instance = self
    end
    if data then
        self:setData(data)
    end
    self:Init()
end

function BattleTimeDataProxy:Init()
    self.timelen = 0
    self.totaltime = 0
    self.dailyKillNum = 0
    self.dailyKillMaxNum = 0
    self.musictime = 0
    self.tutortime = 0
    self.powertime = 0
    self.playtime = 0
    self.usedplaytime = 0
    self.status = BattleTimeDataProxy.EStatus.EASY
    self.dailyMaxPlayTime = 0
    self.weeklyMaxPlayTime = 0
    self.used_playtime_extra_daily = 0
    self.total_playtime_extra_daily = 0
    self.used_playtime_extra = 0
    self.total_playtime_extra = 0
    self.group_playtimes = {}
    self.switchStatus = {
        [BattleTimeDataProxy.ESwitchType.BATTLE] = true,
        [BattleTimeDataProxy.ESwitchType.PLAY] = true
    }
end

function BattleTimeDataProxy.QueryBattleTimelenUserCmd()
    ServiceNUserProxy.Instance:CallBattleTimelenUserCmd()
end

function BattleTimeDataProxy:QuerySwitch(switchType)
    if switchType == BattleTimeDataProxy.ESwitchType.BATTLE then
        local battle_time_interval = GameConfig.System.battle_time_cd or 1
        local curTime = ServerTime.CurServerTime() / 1000
        if self.battleTimeSwitch_cd and curTime < self.battleTimeSwitch_cd + battle_time_interval then
            MsgManager.ShowMsgByID(43596)
            return
        end
        ServiceSceneUser3Proxy.Instance:CallBattleTimeOffUserCmd(self.switchStatus[BattleTimeDataProxy.ESwitchType.BATTLE])
    elseif switchType == BattleTimeDataProxy.ESwitchType.PLAY then
        ServiceSceneUser3Proxy.Instance:CallPlayTimeOffUserCmd(self.switchStatus[BattleTimeDataProxy.ESwitchType.PLAY])
    end
end

function BattleTimeDataProxy.QueryBattleTimeCostSelectCmd(var)
    if ISNoviceServerType then
        return
    end
    if var then
        ServiceSceneUser3Proxy.Instance:CallBattleTimeCostSelectCmd(var)
        return
    else
        return
    end
end

function BattleTimeDataProxy:CheckSwitchOn(switchType)
    return self.switchStatus[switchType] == true
end

function BattleTimeDataProxy:HandleRecvBattleTimelenUserCmd(data)
    if not data or not data.timelen or not data.totaltime then
        return
    end
    self:SetServerGameMaxPlayTime(data.config)
    self.useDailyPlayTime = 0 < self.dailyMaxPlayTime
    self.timelen = data.timelen or 0
    self.totaltime = data.totaltime or 0
    self.musictime = data.musictime or 0
    self.tutortime = data.tutortime or 0
    self.powertime = data.powertime or 0
    self.playtime = data.playtime or 0
    self.usedplaytime = data.usedplaytime or 0
    self.status = data.estatus
    self.dailyKillNum = data.used_count
    self.dailyKillMaxNum = data.total_count
    self.used_playtime_extra_daily = data.used_playtime_extra_daily
    self.total_playtime_extra_daily = data.total_playtime_extra_daily
    self.used_playtime_extra = data.used_playtime_extra
    self.total_playtime_extra = data.total_playtime_extra
    self:SetGroupPlayTimes(data.group_playtimes)
    ServiceFuBenCmdProxy.Instance:CallTeamExpQueryInfoFubenCmd()
end

function BattleTimeDataProxy:SetGroupPlayTimes(group_playtimes)
    TableUtility.TableClear(self.group_playtimes)
    if not group_playtimes then
        return
    end
    for i = 1, #group_playtimes do
        local data = group_playtimes[i]
        if data and data.groupid then
            local group_playtimes2 = self.group_playtimes
            local groupid = data.groupid
            local tbl = {}
            tbl.lefttime = data.lefttime or 0
            tbl.totaltime = data.totaltime or 0
            group_playtimes2[groupid] = tbl
        end
    end
end

function BattleTimeDataProxy:HandleGroupPlayTimeUpdate(updates)
    if not updates then
        return
    end
    self.group_playtimes = self.group_playtimes or {}
    for i = 1, #updates do
        local data = updates[i]
        if data and data.groupid then
            local group_playtimes = self.group_playtimes
            local groupid = data.groupid
            local tbl = {}
            tbl.lefttime = data.lefttime or 0
            tbl.totaltime = data.totaltime or 0
            group_playtimes[groupid] = tbl
        end
    end
end

function BattleTimeDataProxy:HandleRecvSyncPvePassInfoFubenCmd(data)
    if data.totalbattletime and data.battletime then
        self.totaltime = data.totalbattletime
        self.timelen = data.totalbattletime - data.battletime
    end
    if data.totalplaytime and data.playtime then
        self.playtime = data.totalplaytime
        self.usedplaytime = self.playtime - data.playtime
    end
end

function BattleTimeDataProxy:HandleRecvBattleTimeCostSelectCmd(data)
    self.gameTimeSetting = data and data.ecost or BattleTimeDataProxy.ETime.PLAY
end

function BattleTimeDataProxy:RecvBattleTimeSwitch(server_off, start_timestamp)
    self:RecvSwitch(BattleTimeDataProxy.ESwitchType.BATTLE, server_off, start_timestamp)
end

function BattleTimeDataProxy:RecvPlayTimeSwitch(server_off)
    self:RecvSwitch(BattleTimeDataProxy.ESwitchType.PLAY, server_off)
end

function BattleTimeDataProxy:RecvSwitch(switchType, server_off, start_timestamp)
    self.switchStatus[switchType] = not server_off
    if switchType == BattleTimeDataProxy.ESwitchType.BATTLE then
        self.battleTimeSwitch_cd = start_timestamp
    end
end

function BattleTimeDataProxy:UseDailyPlayTime()
    return self.useDailyPlayTime == true
end

function BattleTimeDataProxy:SetServerGameMaxPlayTime(config)
    if not config then
        return
    end
    self.dailyMaxPlayTime = config.daily_max_time or 0
    self.weeklyMaxPlayTime = config.weekly_base_time or 0
    if self.dailyMaxPlayTime ~= 0 or self.weeklyMaxPlayTime ~= 0 then
        if not (0 < self.dailyMaxPlayTime) or not (0 < self.weeklyMaxPlayTime) then
            return
        end
    end
    redlog("策划配置错误，检查ServerGame.PlayTime.weekly_base_time、 ServerGame.PlayTime.daily_max_time")
end

function BattleTimeDataProxy:GetGameTimeSetting()
    return self.gameTimeSetting or BattleTimeDataProxy.ETime.PLAY
end

function BattleTimeDataProxy:GetLeftTime(timeType, consider_switch)
    if not timeType then
        timeType = self.gameTimeSetting
    end
    if timeType == BattleTimeDataProxy.ETime.PLAY then
        if not consider_switch or self:CheckSwitchOn(BattleTimeDataProxy.ESwitchType.PLAY) then
            return self.playtime - self.usedplaytime
        else
            return 0
        end
    end
    if ISNoviceServerType then
        return 0
    end
    if not consider_switch or self:CheckSwitchOn(BattleTimeDataProxy.ESwitchType.BATTLE) then
        return self.totaltime - self.timelen
    else
        return 0
    end
end

function BattleTimeDataProxy:CheckBattleTimelen(include_PlayTime)
    local threshold = GameConfig.TeamExpRaid.sysmsg_remind_battletime
    if ISNoviceServerType then
        return threshold <= self:GetLeftTime(BattleTimeDataProxy.ETime.PLAY)
    end
    if not (self:GetLeftTime(BattleTimeDataProxy.ETime.BATTLE) < threshold) then
        return true
    end
    if not include_PlayTime then
        return false
    end
    return threshold <= self:GetLeftTime(BattleTimeDataProxy.ETime.PLAY)
end

function BattleTimeDataProxy:GetStatus()
    return self.status
end

function BattleTimeDataProxy:TotalTimeLen(sec)
    if ISNoviceServerType then
        return self:GetDailyMaxKillNum()
    else
        return GetValue(self.totaltime, sec)
    end
end

function BattleTimeDataProxy:Timelen(sec)
    if ISNoviceServerType then
        return self.dailyKillNum
    else
        return GetValue(self.timelen, sec)
    end
end

function BattleTimeDataProxy:TotalPlayTime(sec)
    return GetValue(self.playtime, sec)
end

function BattleTimeDataProxy:TotalPlaytime_extra(sec)
    return GetValue(self.total_playtime_extra, sec)
end

function BattleTimeDataProxy:TotalPlaytime_extra_daily(sec)
    return GetValue(self.total_playtime_extra_daily, sec)
end

function BattleTimeDataProxy:UsedPlayTime(sec)
    return GetValue(self.usedplaytime, sec)
end

function BattleTimeDataProxy:GetGroupPlayTime(groupid, sec)
    if not groupid then
        return 0
    end
    local data = self.group_playtimes and self.group_playtimes[groupid]
    local lefttime = data and data.lefttime or 0
    return GetValue(lefttime or 0, sec)
end

function BattleTimeDataProxy:TotalGroupPlayTime(sec)
    local total = 0
    if not self.group_playtimes then
        return GetValue(total, sec)
    end
    for _, data in pairs(self.group_playtimes) do
        total = total + (data.lefttime or 0)
    end
    return GetValue(total, sec)
end

function BattleTimeDataProxy:TotalGroupPlayTotalTime(sec)
    local total = 0
    if not self.group_playtimes then
        return GetValue(total, sec)
    end
    for _, data in pairs(self.group_playtimes) do
        total = total + (data.totaltime or 0)
    end
    return GetValue(total, sec)
end

function BattleTimeDataProxy:TutorTime(sec)
    return GetValue(self.tutortime, sec)
end

function BattleTimeDataProxy:MusicTime(sec)
    return GetValue(self.musictime, sec)
end

function BattleTimeDataProxy:PowerTime(sec)
    return GetValue(self.powertime, sec)
end

function BattleTimeDataProxy:GetDailyMaxKillNum()
    return self.dailyKillMaxNum
end

function BattleTimeDataProxy.KillCountEachRound()
    if BattleTimeDataProxy.killCountEachRound then
        return BattleTimeDataProxy.killCountEachRound
    end
    local BattleTimeDataProxy2 = BattleTimeDataProxy
    BattleTimeDataProxy2.killCountEachRound = GameConfig.BattleTime
        and GameConfig.BattleTime.killCountEachRound
        or 500
    return BattleTimeDataProxy.killCountEachRound
end

function BattleTimeDataProxy:GetMaxRewardRound()
    return self:GetDailyMaxKillNum() / BattleTimeDataProxy.KillCountEachRound()
end

function BattleTimeDataProxy:GetCurRewardRound()
    local max = self:GetMaxRewardRound()
    local result = self:Timelen() // BattleTimeDataProxy.KillCountEachRound() + 1
    return math.min(result, max)
end

function BattleTimeDataProxy:GetSpareBattleTime()
    local spare_play_time = self:GetLeftTime(BattleTimeDataProxy.ETime.PLAY)
    local spare_battle_time = self:GetLeftTime(BattleTimeDataProxy.ETime.BATTLE)
    return spare_battle_time + spare_play_time
end

function BattleTimeDataProxy:GetDifferenceCostTime(costTime)
    if not costTime then
        return
    end
    local time = self:GetLeftTime()
    local reverseTime
    if not (0 < time) or not (time < costTime) or not (costTime <= reverseTime + time) then
        return
    end
    local differenceCostTime = (costTime - time) // 60
    return differenceCostTime
end
