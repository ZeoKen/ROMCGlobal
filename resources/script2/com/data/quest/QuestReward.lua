-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Quest/QuestReward.txt

QuestReward = class("QuestReward")

function QuestReward:ctor(serverData)
    self.id = serverData.id
    self.count = serverData.count
end
