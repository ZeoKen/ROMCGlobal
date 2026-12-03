-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Pvp/WarbandOpponentTeamData.txt

autoImport("WarbandTeamData")
WarbandOpponentTeamData = class("WarbandOpponentTeamData", WarbandTeamData)

function WarbandOpponentTeamData:ctor(data, proxy)
    self.index = data.index
    self.wintimes = data.wintimes
    self.starsone = data.starsone or 0
    self.starstwo = data.starstwo or 0
    WarbandOpponentTeamData.super.ctor(self, data.team, proxy)
end

function WarbandOpponentTeamData:IsChampionship()
    local chamption = self.proxy.champtionBand
    return not (nil == chamption or chamption.id ~= self.id)
end
