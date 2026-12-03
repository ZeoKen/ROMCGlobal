-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Adventure/AdventureAppendRewardItemData.txt

AdventureAppendRewardItemData = class("AdventureAppendRewardItemData")

function AdventureAppendRewardItemData:ctor(id)
    self:initStaticData()
    self:updateData(serverData)
end

function AdventureAppendRewardItemData:updateData(serverData)
    self.process = serverData.process
    self.finish = serverData.finish
    self.rewardget = serverData.rewardget
end
