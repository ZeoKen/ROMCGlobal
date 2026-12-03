-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/NewGvgRank_GuildShowInfo.txt

NewGvgRank_GuildShowInfo = class("NewGvgRank_GuildShowInfo")

function NewGvgRank_GuildShowInfo:ctor(gid, data)
    self.id = gid
    if self.id == GuildProxy.Instance.guildId then
        local myGuildData = GuildProxy.Instance.myGuildData
        self.guildName = myGuildData.name
        self.portrait = myGuildData.portrait or 1
        local leaderMD = myGuildData:GetChairMan()
        self.leaderid = leaderMD.id
        self.leaderName = AppendSpace2Str(leaderMD.name)
        self.zoneid = myGuildData.zoneid
        self.gvgGroup = myGuildData.battle_group or 0
        self.serverId = myGuildData.serverid
    else
        self.guildName = data.name
        self.portrait = data.portrait
        self.leaderid = data.leaderid
        self.leaderName = data.leadername
        self.zoneid = data.zoneid
        self.gvgGroup = data.gvg_group or 0
        self.serverId = data.serverid
    end
    local battlelineStr, serverGroupID, serverGroupID2, battleLineId = GuildProxy.ParseServerGroupID(self.gvgGroup,
        true)
    self.battleLineId = battleLineId
    _ = serverGroupID2
    _ = serverGroupID
    self.battlelineStr = battlelineStr
    GvgProxy.Instance:SetDiffServer(self.serverId)
end
