-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GuildMemberBifrostInfoData.txt

GuildMemberBifrostInfoData = class("GuildMemberBifrostInfoData")

function GuildMemberBifrostInfoData.ParseServerData(table, serverData, rank)
    table.charid = serverData.charid
    table.name = serverData.name
    table.rank = rank
    table.dayscore = serverData.dayscore
    table.totalscore = serverData.totalscore
    return table
end
