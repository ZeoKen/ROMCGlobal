-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GuildScoreRankData.txt

GuildScoreRankData = class("GuildScoreRankData")

function GuildScoreRankData.ParseServerData(table, serverData, rank)
    table.guildid = serverData.guildid
    local myGuildScore = GuildProxy.Instance.myGuildScore
    local myguildId = GuildProxy.Instance.guildId
    if nil == myguildId or nil == myGuildScore or serverData.guildid ~= myguildId then
        table.score = serverData.score
    else
        table.score = math.max(serverData.score, myGuildScore)
    end
    table.time = serverData.time
    table.guildname = serverData.guildname
    table.chairmanname = serverData.chairmanname
    table.rank = rank
    return table
end
