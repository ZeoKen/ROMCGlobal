-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/FairyTaleRaidRankData.txt

FairyTaleRaidRankData = class("FairyTaleRaidRankData")

function FairyTaleRaidRankData:ctor(serverData)
    self:SetData(serverData)
end

function FairyTaleRaidRankData:SetData(serverData)
    self.charId = serverData.charid
    self.rank = serverData.rank
    self.name = serverData.name
    self.score = serverData.traincount
    self.profession = serverData.profession
    self.headData = HeadImageData.new()
    self.headData:TransByPortraitData(serverData.portraitdata)
    self.guildName = serverData.guildname
end
