-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GuildBuildingData.txt

local SingleBuildingMatData = class("SingleBuildingMatData")

function SingleBuildingMatData:ctor()
    self.materials = {}
    self.rewardData = {}
end

function SingleBuildingMatData:SetMaterialData(data)
    self.csvID = data.id
    self.partsCount = data.count
    self.unitCount = data.itemcount
    self.materials.id = data.itemid
    self.materials.count = self.unitCount * self.partsCount
    self.rewardData = data.rewardid
end

function SingleBuildingMatData:SetBuildingTypeLevel(type, level)
    self.building_type = type
    self.building_level = level
end

GuildBuildingData = class("GuildBuildingData")

function GuildBuildingData:SetData(serviceData)
    self.id = GuildBuildingProxy.GetGuildBuildingID(serviceData.type, serviceData.level)
    self.type = serviceData.type
    self.level = serviceData.level
    self.PartsRate = ServiceProxy.ServerToNumber(serviceData.progress)
    self.isbuilding = serviceData.isbuilding
    self.restMaterials = serviceData.restmaterials
    self.nextBuildTime = serviceData.nextbuildtime
    self.staticData = Table_GuildBuilding and Table_GuildBuilding[self.id]
    self.uiMatData = {}
    if not self.restMaterials then
        return
    end
    for i = 1, #self.restMaterials do
        local mData = SingleBuildingMatData.new()
        mData:SetMaterialData(self.restMaterials[i])
        mData:SetBuildingTypeLevel(self.type, self.level)
        self.uiMatData[#self.uiMatData + 1] = mData
    end
end

function GuildBuildingData:LvlLimited()
    if not self.staticData then
        return true
    end
    local type = math.floor(self.staticData.id / 1000)
    local nextLvl = self.staticData.id % 1000 + 1
    return nil == Table_GuildBuilding[GuildBuildingProxy.GetGuildBuildingID(type, nextLvl)]
end

function GuildBuildingData:CanBuildByTime()
    local curTime = ServerTime.CurServerTime() / 1000
    if nil == self.nextBuildTime or "" == self.nextBuildTime then
        return false
    end
    return self.nextBuildTime <= curTime
end

function GuildBuildingData:GetCondMenu()
    local lvUpCond = self.staticData.LevelUpCond
    if not lvUpCond then
        return nil
    end
    local type = lvUpCond.buildingtype
    local lv = lvUpCond.buildinglv
    if type and lv then
        local typeLv = GuildBuildingProxy.Instance:GetBuildingLevelByType(type)
        if not typeLv or typeLv < lv then
            return lvUpCond.menuDesc
        end
    end
    local guildlv = lvUpCond.guildlv
    if not guildlv then
        return nil
    end
    local all_open_guild_create_time = GameConfig.Guild.all_open_guild_create_time
    if not all_open_guild_create_time then
        return nil
    end
    local myGuildCreattime = GuildProxy.Instance:GetMyGuildCreateTime()
    if not myGuildCreattime
        or not (ClientTimeUtil.GetOSDateTime(all_open_guild_create_time) < myGuildCreattime)
        or not (GuildProxy.Instance.myGuildData.level < guildlv) then
        return nil
    else
        return lvUpCond.menuDesc
    end
end
