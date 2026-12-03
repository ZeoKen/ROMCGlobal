-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/DonateMatData.txt

DonateMatData = class("DonateMatData")

function DonateMatData:ctor(cfgData)
    self.materials = {}
    self.id = cfgData.id
    self.day = cfgData.Days
    if 1 < #cfgData.RewardItem and 1 < #cfgData.Require then
        self.materials.id = cfgData.Require[1]
        self.materials.count = cfgData.Require[2]
        self.rewardData = cfgData.RewardItem
    end
end
