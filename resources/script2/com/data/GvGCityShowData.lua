-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GvGCityShowData.txt

GvGCityShowData = class("GvGCityShowData")
GvGCityShowData.CitySortType = {
    Recommend_Old = 1,
    Recommend_Temp = 2,
    Recommend_FriendState = 3,
    Other = 4
}
local TopCitySortType = {
    [GvGCityShowData.CitySortType.Recommend_Old] = 1,
    [GvGCityShowData.CitySortType.Recommend_Temp] = 1,
    [GvGCityShowData.CitySortType.Recommend_FriendState] = 1
}

function GvGCityShowData:ctor(cityid, groupid)
    self.cityid = cityid
    self.groupid = groupid
    self.occupy_guilds = {}
end

function GvGCityShowData:SetTop(var)
    self.show_in_top = var
end

function GvGCityShowData:ShowInTop()
    return self.show_in_top == true
end

function GvGCityShowData:SetSrvData(server_info)
    if not server_info then
        return
    end
    self.state = server_info.state
    self.guildid = server_info.guildid
    self.name = server_info.name
    self.portrait = server_info.portrait
    self.lv = server_info.lv
    self.membercount = server_info.membercount
    self.mvp_state = server_info.mvp_state
    self.mvp_summon_time = server_info.mvp_summon_time
    self.leadername = server_info.leadername
    self.oldguildid = server_info.oldguild
    if nil ~= server_info.roadblock then
        self.roadBlock = server_info.roadblock
    end
    self:UpdateOccupyGuilds(server_info.occupy_guilds)
    self.atk_count = server_info.attacker_count or 0
    self.friend_state = server_info.friend_state or 0
    self.my_guild_member_count = server_info.my_guild_member_count or 0
    self.calm_end_time = server_info.calm_end_time or 0
    self:SetCitySortType()
end

function GvGCityShowData:SetCitySortType()
    if self:IsMyOldCity() then
        self.sort_type = GvGCityShowData.CitySortType.Recommend_Old
    elseif self:IsMyTempCity() then
        self.sort_type = GvGCityShowData.CitySortType.Recommend_Temp
    elseif not self.friend_state or self.friend_state == 0 then
        self.sort_type = GvGCityShowData.CitySortType.Other
    else
        self.sort_type = GvGCityShowData.CitySortType.Recommend_FriendState
    end
end

function GvGCityShowData:IsMyCity()
    return self:IsMyOldCity() or self:IsMyTempCity()
end

function GvGCityShowData:IsRecommendCity()
    local sort_type = self.sort_type
    if not sort_type then
        return sort_type
    end
    return nil ~= TopCitySortType[self.sort_type]
end

function GvGCityShowData:UpdateOccupyGuilds(srv_occupy_guilds)
    if not srv_occupy_guilds then
        return
    end
    TableUtility.TableClear(self.occupy_guilds)
    local guildid = nil
    for i = 1, #srv_occupy_guilds do
        guildid = srv_occupy_guilds[i]
        if guildid and 0 < guildid then
            self.occupy_guilds[guildid] = 1
        end
    end
end

function GvGCityShowData:IsMyGuildOccupy()
    if not self.occupy_guilds then
        return false
    end
    return nil ~= self.occupy_guilds[GuildProxy.Instance.guildId]
        or nil ~= self.occupy_guilds[GuildProxy.Instance.myMercenaryGuildId]
end

function GvGCityShowData:IsMyOldCity()
    if not GvgProxy.Instance:IsGvgFlagShow() then
        return false
    end
    local myGuildId = GuildProxy.Instance.guildId
    local myMercenaryGuildId = GuildProxy.Instance.myMercenaryGuildId
    return self.oldguildid == myGuildId or self.oldguildid == myMercenaryGuildId
end

function GvGCityShowData:IsMyTempCity()
    if self:IsMyOldCity() then
        return false
    end
    if not GvgProxy.Instance:IsGvgFlagShow() then
        return false
    end
    local myGuildId = GuildProxy.Instance.guildId
    local myMercenaryGuildId = GuildProxy.Instance.myMercenaryGuildId
    return self.guildid == myGuildId or self.guildid == myMercenaryGuildId
end

function GvGCityShowData:IsMyPrepareCity()
    if not GvgProxy.Instance:IsGvgFlagShow() then
        return false
    end
    if GvgProxy.Instance:CheckInSettleTime() then
        return false
    end
    local result
    if self.guildid == GuildProxy.Instance.guildId then
        result = false
    else
        result = self:IsMyGuildOccupy()
    end
    return result
end

function GvGCityShowData:IsMyMercenaryGuildCity()
    if GvgProxy.Instance:IsGvgFlagShow() then
        return GuildProxy.Instance:IsMyMercenaryGuild(self.guildid)
    else
        return false
    end
end

function GvGCityShowData:HasRoadBlock()
    local roadBlock = self.roadBlock
    if not roadBlock then
        return roadBlock
    end
    return 0 < self.roadBlock
end
