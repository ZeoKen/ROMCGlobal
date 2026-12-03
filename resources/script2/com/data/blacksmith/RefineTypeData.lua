-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/BlackSmith/RefineTypeData.txt

RefineTypeData = class("RefineTypeData")

function RefineTypeData:ctor(equipType)
    self.equipType = equipType
    self:Init()
end

function RefineTypeData:Init()
    self.qualityMap = {}
end

function RefineTypeData:AddData(data)
    for i = 1, #data.RefineCost do
        self:AddQualityData(data, data.RefineCost[i].color)
    end
end

function RefineTypeData:AddQualityData(data, Color)
    local map = self.qualityMap[Color]
    if map then
        map.maxLevel = math.max(map.maxLevel, data.RefineLv)
    else
        map = {}
        map.maxLevel = data.RefineLv
        self.qualityMap[Color] = map
    end
    map[data.RefineLv] = data
end

function RefineTypeData:GetRefineMaxLevel(quality)
    local map = self.qualityMap[quality]
    if map then
        return map.maxLevel
    else
        return 0
    end
end

function RefineTypeData:GetData(quality, level)
    local map = self.qualityMap[quality]
    if map then
        return map[level]
    else
        return nil
    end
end
