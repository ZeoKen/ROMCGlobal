-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Home/HouseData.txt

autoImport("BaseHouseData")
HouseData = class("HouseData", BaseHouseData)
local PropsMap = {}

local function SetEnumProp(dataType, enum, handlerKey, clientKey, serverKey)
    if not enum then
        Debug.LogError("enum is nil! propName is " .. tostring(clientKey))
        return
    end
    local typeDatas = PropsMap[dataType]
    if not typeDatas then
        typeDatas = {}
        PropsMap[dataType] = typeDatas
    end
    typeDatas[enum] = { handlerKey = handlerKey, clientKey = clientKey, serverKey = serverKey }
end

SetEnumProp(BaseHouseData.EnumDataType.PetHouse, HomeCmd_pb.EHOUSEDATA_PET, "TryUpdatePetHouseData")
SetEnumProp(BaseHouseData.EnumDataType.SoundList, HomeCmd_pb.EHOUSEDATA_RADIO, "TryUpdateSoundList")
SetEnumProp(BaseHouseData.EnumDataType.FireReward, HomeCmd_pb.EHOUSEDATA_FIREREWARDTIME,
    "TryUpdateFirereward", "firerewardtime", "value")
SetEnumProp(BaseHouseData.EnumDataType.DiningTable_Food, HomeCmd_pb.EHOUSEDATA_DININGTABLE_FOOD,
    "TryUpdateDiningTableFood", "value")
local OptsMap = {}

local function SetOptEnumProp(enum, handlerKey, clientKey, serverKey)
    if enum then
        OptsMap[enum] = { handlerKey = handlerKey, clientKey = clientKey, serverKey = serverKey }
        return
    end
    Debug.LogError("enum is nil! optName is " .. tostring(clientKey))
end

SetOptEnumProp(BaseHouseData.HouseOptType.OwnerMsg, "TryUpdateNormalData", "ownerMsg", "str")

function HouseData:Init(serverData)
    HouseData.super.Init(self, serverData)
end

function HouseData:OnParseServerData(serverData)
    if not serverData then
        LogUtility.Error("HouseData: Server Data Is Nil")
        return
    end
    self:ClearFeedingPet()
    self.firerewardtime = serverData.firerewardtime
    self:SetCanReward()
    local serverpets = serverData.pets
    self.furniturePets = {}
    if serverpets then
        for i = 1, #serverpets do
            local data = PetHouseData.new(serverpets[i], self.houseIndex)
            self.furniturePets[data.index] = data
        end
    end
    local serverSoundList = serverData.radios
    if serverSoundList then
        self:_UpdateSoundList(serverSoundList)
    end
    HouseData.super.OnParseServerData(self, serverData)
end

function HouseData:OnUpdateSingleData(serverData)
    local handlerData, handler = nil
    for dataType, typeData in pairs(PropsMap) do
        handlerData = typeData[serverData.eData]
        if handlerData then
            handler = self[handlerData.handlerKey]
            return dataType, handler
                and handler(self, serverData, handlerData.clientKey, handlerData.serverKey)
        end
    end
end

function HouseData:OnUpdateHomeOptData(serverData)
    local handlerData = OptsMap[serverData.data]
    if not handlerData then
        return
    end
    local handler = self[handlerData.handlerKey]
    return serverData.data, handler
        and handler(self, serverData, handlerData.clientKey, handlerData.serverKey)
end

function HouseData:GetFeedingPetRole()
    local data = {}
    if not self.furniturePets then
        return data
    end
    for _, v in pairs(self.furniturePets) do
        if v.petCreature then
            data[#data + 1] = v.petCreature
        end
    end
    return data
end

function HouseData:FindPriorityPetPos()
    if not self.furniturePets then
        return
    end
    do
        local finded = false
        for index, data in pairs(self.furniturePets) do
            if not data.petEgg and data.unlock then
                return index
            end
        end
        if finded then
            return
        end
        for _, data in pairs(self.furniturePets) do
            if data.unlock == false then
                return 0
            end
        end
    end
end

function HouseData:GetPetHouse()
    local pets = {}
    if not self.furniturePets then
        return pets
    end
    for k, v in pairs(self.furniturePets) do
        local index = #pets + 1
        pets[index] = v
    end
    return pets
end

function HouseData:GetFeedingPets()
    local data = {}
    local pets = self:GetPetHouse()
    for i = 1, #pets do
        if pets[i].petEgg then
            pets[i].petEgg.isEat = 1
            data[#data + 1] = pets[i].petEgg
        end
    end
    return data
end

function HouseData:GetAllPetEggs()
    local eggs = self:GetFeedingPets()
    local bagEggs = BagProxy.Instance:GetMyPetEggs()
    for i = 1, #bagEggs do
        if not bagEggs[i].petEggInfo:IsFighting() then
            bagEggs[i].petEggInfo.isEat = 0
            eggs[#eggs + 1] = bagEggs[i].petEggInfo
        end
    end
    return eggs
end

function HouseData:TryUpdatePetHouseData(serverData)
    if not self.furniturePets
        or not serverData
        or not serverData.pet
        or not self.furniturePets[serverData.pet.index + 1] then
        return false
    end
    self.furniturePets[serverData.pet.index + 1]:Server_SetData(serverData.pet)
    return true
end

function HouseData:TryUpdateSoundList(serverData)
    if not serverData or not serverData.radios then
        return false
    end
    self:_UpdateSoundList(serverData.radios)
    return true
end

function HouseData:TryUpdateFirereward(serverData)
    if serverData then
        local firerewardtime = serverData.firerewardtime or serverData.value
        if firerewardtime == nil then
            ((HomeManager.Me())):ClearFurnitureRewards()
        else
            self.firerewardtime = firerewardtime
            self:SetCanReward()
            if not self:GetCanReward() then
                ((HomeManager.Me())):ClearFurnitureRewards()
            end
        end
    else
        ((HomeManager.Me())):ClearFurnitureRewards()
    end
end

function HouseData:TryUpdateDiningTableFood(value)
    self.m_isHasDiningTableFood = 0 < value.value
end

function HouseData:isHasDiningTableFood()
    local m_isHasDiningTableFood = self.m_isHasDiningTableFood
    if not m_isHasDiningTableFood then
        return m_isHasDiningTableFood
    end
    return self.m_isHasDiningTableFood == true
end

local function _soundListSortFunc(l, r)
    return l.starttime < r.starttime
end

function HouseData:_UpdateSoundList(serverSoundList)
    self.furnitureSoundList = self.furnitureSoundList or {}
    local data = nil
    for i = 1, #serverSoundList do
        local furnitureSoundList = self.furnitureSoundList[i]
        data = furnitureSoundList or {}
        data.name = serverSoundList[i].name
        data.starttime = serverSoundList[i].starttime
        data.musicid = serverSoundList[i].musicid
        self.furnitureSoundList[i] = data
    end
    local len = #self.furnitureSoundList
    for i = #serverSoundList + 1, len do
        self.furnitureSoundList[i] = nil
    end
    table.sort(self.furnitureSoundList, _soundListSortFunc)
end

function HouseData:ClearFeedingPet()
    if not self.furniturePets then
        return
    end
    for _, v in pairs(self.furniturePets) do
        v:ClearPetRole()
    end
end

function HouseData:SetCanReward()
    self.haveReward = false
    if self.firerewardtime and GameConfig.Home.FireFurniture then
        local deltaTime = ServerTime.CurServerTime() / 1000 - self.firerewardtime
        local staticTime = GameConfig.Home.FireFurniture.Time
        if 0 < self.firerewardtime then
            self.haveReward = staticTime <= deltaTime
        end
    end
    if not self.haveReward then
        ((HomeManager.Me())):ClearFurnitureRewards()
    end
end

function HouseData:GetCanReward()
    return self.haveReward
end

function HouseData:GetFurnitureSoundList()
    return self.furnitureSoundList
end

function HouseData:IsMarriageHouse()
    return false
end
