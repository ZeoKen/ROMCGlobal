-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AEResetData.txt

AEResetData = class("AEResetData")

function AEResetData:ctor(data)
    self.map = {}
end

function AEResetData:SetData(data)
    if data == nil then
        return
    end
    do
        local mode = data.mode
        if mode == AERewardType.Tower and self.rewardMap[mode] == nil then
            self.rewardMap[mode] = data.times
        end
    end
end

function AEResetData:GetDataByType(type)
    return self.map[type]
end
