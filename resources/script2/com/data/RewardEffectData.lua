-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/RewardEffectData.txt

RewardEffectData = class("RewardEffectData")

function RewardEffectData:ctor(data)
    self.id = data.id
    self.endtime = data.endtime
    self.isused = data.isused
    local config = Table_UserEffectInfo[data.id]
    self.tabType = config and config.Type
    self.itemID = config.Item
    self.end_gvg_season = data.end_gvg_season
end
