-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AEGuildBuildingData.txt

AEGuildBuildingData = class("AEGuildBuildingData")

function AEGuildBuildingData:ctor(data)
    self.types = {}
    self:SetData(data)
end

function AEGuildBuildingData:SetData(data)
    if data == nil then
        return
    end
    TableUtility.TableClear(self.types)
    do
        local length = #data.types
        for i = 1, length do
            local typeID = data.types[i]
            self.types[typeID] = typeID
        end
        self.minlv = data.minlv
        self.maxlv = data.maxlv
        self.submitinc = data.submitinc
        self.rewardinc = data.rewardinc
    end
end

function AEGuildBuildingData:SetTime(data)
    self.beginTime = data.begintime
    self.endTime = data.endtime
end

function AEGuildBuildingData:IsInActivity()
    if self.beginTime == nil or self.endTime == nil then
        return false
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.beginTime <= server and server <= self.endTime
end

function AEGuildBuildingData:CheckEffectByGuildBuildingLevel(gLevel)
    return not (not (self.minlv <= gLevel) or not (gLevel <= self.maxlv))
end

function AEGuildBuildingData:CheckEffectByGuildBuildingType(gType)
    return not (not self.types or not self.types[gType])
end

function AEGuildBuildingData:GetSubmitInc()
    return self.submitinc
end

function AEGuildBuildingData:GetRewardInc()
    return self.rewardinc
end
