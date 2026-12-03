-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ChangeZoneProxy.txt

autoImport("ZoneData")
autoImport("ServerZoneData")
ChangeZoneProxy = class("ChangeZoneProxy", pm.Proxy)
ChangeZoneProxy.Instance = nil
ChangeZoneProxy.NAME = "ChangeZoneProxy"
ChangeZoneProxy.TypeEnum = {
    ChangeLine = "ChangeLine",
    BackGuildLine = "BackGuildLine",
    ChangeGuildLine = "ChangeGuildLine"
}

function ChangeZoneProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ChangeZoneProxy.NAME
    if ChangeZoneProxy.Instance == nil then
        ChangeZoneProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ChangeZoneProxy:Init()
    self.infos = {}
    self.recents = {}
    self.serverInfos = {}
    self.pvpZoneIds = {}
    self.serverNames = {}
end

function ChangeZoneProxy:RecvQueryZoneStatus(data)
    self:RecvInfos(data)
    self:RecvRecents(data)
end

function ChangeZoneProxy:RecvInfos(data)
    TableUtility.TableClear(self.infos)
    if not data.infos then
        return
    end
    for i = 1, #data.infos do
        local zoneData = ZoneData.new(data.infos[i])
        self.infos[zoneData.zoneid] = zoneData
    end
end

local tempRecentZoneInfo = {}

function ChangeZoneProxy:RecvRecents(data)
    TableUtility.ArrayClear(self.recents)
    if data.recents then
        for i = 1, #data.recents do
            local recentData = ZoneData.new(data.recents[i])
            TableUtility.ArrayPushBack(self.recents, recentData)
        end
    end
    if GuildProxy.Instance:IHaveGuild() then
        TableUtility.TableClear(tempRecentZoneInfo)
        tempRecentZoneInfo.type = ZoneData.JumpZone.Guild
        tempRecentZoneInfo.zoneid = GuildProxy.Instance.myGuildData.zoneid
        local recentData = ZoneData.new(tempRecentZoneInfo)
        TableUtility.ArrayPushBack(self.recents, recentData)
    end
    if not TeamProxy.Instance:IHaveTeam() then
        table.sort(self.recents,
            function(l, r)
                if l.type == r.type then
                    return false
                end
                return l.type < r.type
            end)
        return
    end
    do
        local leader = TeamProxy.Instance.myTeam:GetNowLeader()
        if leader then
            TableUtility.TableClear(tempRecentZoneInfo)
            tempRecentZoneInfo.type = ZoneData.JumpZone.Team
            tempRecentZoneInfo.zoneid = leader:GetZoneId()
            local recentData = ZoneData.new(tempRecentZoneInfo)
            TableUtility.ArrayPushBack(self.recents, recentData)
        end
        table.sort(self.recents,
            function(l, r)
                if l.type == r.type then
                    return false
                end
                return l.type < r.type
            end)
    end
end

function ChangeZoneProxy:RecvServerInfoNtf(data)
    TableUtility.TableClear(self.serverInfos)
    TableUtility.TableClear(self.serverNames)
    local nameList = {}
    local info = nil
    local infos = data.serverinfo.serverinfos
    for i = 1, #infos do
        info = infos[i]
        self.serverInfos[info.serverid] = ServerZoneData.new(info)
        if info.zoneinfos and 0 < #info.zoneinfos then
            for j = 1, #info.zoneinfos do
                local serverName = info.zoneinfos[j].name
                local lang = string.sub(serverName, 1, 2)
                if not nameList[lang] and lang ~= "" then
                    nameList[lang] = 1
                    xdlog("serverZone", lang)
                end
            end
        end
    end
    self.mergeServerMap = {}
    local groupid = nil
    for serverid, v in pairs(self.serverInfos) do
        groupid = v.groupid
        for k, v2 in pairs(self.serverInfos) do
            if serverid ~= k and groupid == v2.groupid then
                self.mergeServerMap[serverid] = 1
            end
        end
    end
    xdlog("#namelist", #nameList)
    local config = GameConfig.ChangeZone.zone_name
    if nameList then
        for k, v in pairs(nameList) do
            if config and config[k] then
                local fullName = config[k].fullname or ""
                local data2 = { name_prefix = k, fullname = fullName }
                table.insert(self.serverNames, data2)
            end
        end
    end
    local pvp = nil
    local pvps = data.serverinfo.pvpzoneids
    for i = 1, #pvps do
        pvp = self:GetSimpleZoneId(pvps[i])
        self.pvpZoneIds[pvp] = pvp
    end
end

function ChangeZoneProxy:GetInfos(zoneid)
    return self.infos[zoneid]
end

function ChangeZoneProxy:GetRecents()
    return self.recents
end

function ChangeZoneProxy:GetDisplayZoneName(zoneid)
    local name = nil
    for k, v in pairs(self.serverInfos) do
        name = v:GetDisplayZoneName(zoneid)
        if name ~= nil then
            return name
        end
    end
    return zoneid
end

function ChangeZoneProxy:GetServerId(zoneid)
    local name = nil
    for k, v in pairs(self.serverInfos) do
        name = v:GetDisplayZoneName(zoneid)
        if name ~= nil then
            return k
        end
    end
    return 1
end

function ChangeZoneProxy:GetMyselfServerId()
    local myZoneId = MyselfProxy.Instance:GetZoneId()
    myZoneId = self:GetSimpleZoneId(myZoneId)
    return self:GetServerId(myZoneId)
end

function ChangeZoneProxy:GetZoneId(zoneid, realZoneid)
    if zoneid == nil then
        return
    end
    local num = self:GetSimpleZoneId(zoneid)
    if not (9000 <= num) or self.pvpZoneIds[num] or Game.MapManager:MapTeamNoNeedInPvpZone() then
        return zoneid
    else
        return realZoneid
    end
end

function ChangeZoneProxy:GetSimpleZoneId(zoneid)
    if zoneid == nil then
        return
    end
    if 9999 <= zoneid then
        return math.fmod(zoneid, 10000)
    else
        return zoneid
    end
end

function ChangeZoneProxy:ZoneNumToString(num, formatStr, realNum)
    if not num then
        errorLog(string.format("error when ZoneNumToString(%s)", tostring(num)))
        return ""
    end
    if type(num) ~= "number" then
        num = tonumber(num)
    end
    if realNum ~= nil then
        num = self:GetZoneId(num, realNum)
    end
    if not num or not (0 < num) then
        errorLog(string.format("error when ZoneNumToString(%s)", tostring(num)))
        return ""
    end
    num = self:GetSimpleZoneId(num)
    if 9000 <= num then
        if self.pvpZoneIds[num] then
            return ZhString.ChangeZoneProxy_PvpLine
        end
        if Game.MapManager:MapTeamNoNeedInPvpZone() then
            return ZhString.ChangeZoneProxy_CommonRaidLine
        end
    end
    local name = self:GetDisplayZoneName(num)
    return formatStr and string.format(formatStr, name) or name
end

function ChangeZoneProxy:ZoneStringToNum(zoneStr)
    if not zoneStr then
        return 0
    end
    local myServerId = self:GetMyselfServerId()
    if myServerId == nil then
        return 0
    end
    local data = self.serverInfos[myServerId]
    if data == nil then
        return 0
    end
    return data:GetZoneId(zoneStr) or 0
end

function ChangeZoneProxy:IsPvpZone(zoneid)
    if zoneid == nil then
        return false
    end
    zoneid = self:GetSimpleZoneId(zoneid)
    return self.pvpZoneIds[zoneid] ~= nil
end

function ChangeZoneProxy:IsCommonLine(zoneid)
    return not (not zoneid or not (9000 < zoneid))
end

function ChangeZoneProxy:GetTradeGroupID(serverid)
    if self.serverInfos[serverid] then
        return self.serverInfos[serverid].tradegroupid
    end
    redlog("交易通服记录不存在")
end

function ChangeZoneProxy:Check2ServerCanMerge(serverid1, serverid2)
    local serverZoneData1 = self.serverInfos[serverid1]
    local serverZoneData2 = self.serverInfos[serverid2]
    if not serverZoneData1 or not serverZoneData2 then
        return false
    end
    return serverZoneData1.groupid == serverZoneData2.groupid
end

function ChangeZoneProxy:CheckIsMergeServer(serverid)
    return nil ~= serverid and nil ~= self.mergeServerMap[serverid]
end

function ChangeZoneProxy:CheckCurIsMergeServer()
    local curServer = ((FunctionLogin.Me())):getCurServerData()
    local linegroup = curServer and curServer.linegroup or 1
    return self:CheckIsMergeServer(linegroup)
end

function ChangeZoneProxy:GetServerGroupId(serverid)
    local info = self.serverInfos[serverid]
    return info and info.groupid
end

function ChangeZoneProxy:GetCurServerGroupId()
    local serverid = self:GetMyselfServerId()
    return self:GetServerGroupId(serverid)
end

function ChangeZoneProxy:CheckServerCanQueryPrice()
    if not self.serverInfos then
        return false
    end
    local my_pretradegroupid = 0
    local my_serverid = self:GetMyselfServerId()
    if not my_serverid or not self.serverInfos[my_serverid] then
        return false
    end
    for serverid, v in pairs(self.serverInfos) do
        if serverid == my_serverid then
            my_pretradegroupid = v.pretradegroupid
            break
        end
    end
    if my_pretradegroupid == 0 then
        return false
    end
    for i, v in pairs(self.serverInfos) do
        if v.pretradegroupid == my_pretradegroupid and v.tradegroupid ~= v.pretradegroupid then
            return true
        end
    end
    return false
end
