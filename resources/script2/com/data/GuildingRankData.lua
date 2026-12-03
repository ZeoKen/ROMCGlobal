-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GuildingRankData.txt

GuildingRankData = class("GuildingRankData")

function GuildingRankData:ctor()

end

function GuildingRankData:Server_SetData(serverdata)
    local myGuildData = GuildProxy.Instance.myGuildData
    if not myGuildData then
        self.submitCountTotal = serverdata.submitcounttotal
        self.submitTime = serverdata.submittime
        return
    end
    do
        local memberData = myGuildData:GetMemberByGuid(serverdata.charid)
        if memberData then
            self.name = memberData.name
            self.gender = memberData.gender
        end
        self.submitCountTotal = serverdata.submitcounttotal
        self.submitTime = serverdata.submittime
    end
end
