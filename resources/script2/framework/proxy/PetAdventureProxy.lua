-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/PetAdventureProxy.txt

autoImport("PetAdventureItemData")
PetAdventureProxy = class("PetAdventureProxy", pm.Proxy)
PetAdventureProxy.Instance = nil
PetAdventureProxy.NAME = "PetAdventureProxy"
PetAdventureProxy.QuestPhase = {
    NONE = ScenePet_pb.EPETADVENTURESTATUS_MIN,
    MATCH = ScenePet_pb.EPETADVENTURESTATUS_CANACCEPT,
    UNDERWAY = ScenePet_pb.EPETADVENTURESTATUS_ACCEPT,
    FINISHED = ScenePet_pb.EPETADVENTURESTATUS_COMPLETE,
    SUBMIT = ScenePet_pb.EPETADVENTURESTATUS_SUBMIT,
    Activity = 5
}
PetAdventureProxy.PETPHASE = { NONE = 0, MATCH = 1, UNDERWAY = 2, FIGHTING = 3 }

function PetAdventureProxy:ctor(proxyName, data)
    self.proxyName = proxyName or PetAdventureProxy.NAME
    if PetAdventureProxy.Instance == nil then
        PetAdventureProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:ResetData()
end

function PetAdventureProxy:ResetData()
    self.questData = {}
    self.recvQuestComplete = true
    self.chooseQuestData = {}
    self:ResetPetClickIndex()
    self.questTimes = {}
end

function PetAdventureProxy:GetBattlePet(petData)
    self.battlePet = {}
    for i = 1, #petData do
        local itemInfo = petData[i].base
        local item = ItemData.new(itemInfo.guid, itemInfo.id)
        local PetInfo = PetEggInfo.new(item.staticData)
        PetInfo:Server_SetData(petData[i].egg)
        PetInfo.guid = itemInfo.guid
        table.insert(self.battlePet, PetInfo)
    end
end

local function CheckInvalid(questId)
    return not (not Table_FuncState[131]
        or FunctionUnLockFunc.checkFuncStateValid(131)
        or 0 == TableUtility.ArrayFindIndex(Table_FuncState[131].Param, questId))
end

function PetAdventureProxy:SetQuestData(serviceQuestData, times, finished)
    if self.recvQuestComplete then
        self.questData = {}
    end
    self.recvQuestComplete = finished
    for i = 1, #serviceQuestData do
        if not CheckInvalid(serviceQuestData[i].id) then
            local data = PetAdventureItemData.new()
            data:SetData(serviceQuestData[i])
            table.insert(self.questData, data)
        end
    end
    if times then
        if #times <= 0 then
            TableUtility.TableClear(self.questTimes)
        else
            for i = 1, #times do
                self.questTimes[times[i].id] = times[i].times
            end
        end
    else
        TableUtility.TableClear(self.questTimes)
    end
    table.sort(self.questData,
        function(l, r)
            return self:_sortPetQuest(l, r)
        end)
    self:UpdateAdventureActRedTip()
end

function PetAdventureProxy:_sortPet(l, r)
    if l == nil or r == nil then
        return false
    end
    local leftLocked = self:bPetlocked(l)
    local rightLocked = self:bPetlocked(r)
    local leftLevelLocked = self:bLevelLocked(l)
    local rightLevelLocked = self:bLevelLocked(r)
    local leftFriLocked = self:bFriendlyLocked(l)
    local rightFriLocked = self:bFriendlyLocked(r)
    local leftUnderway = l.phase == PetAdventureProxy.PETPHASE.UNDERWAY
    local rightUnderway = r.phase == PetAdventureProxy.PETPHASE.UNDERWAY
    local leftFighting = l.phase == PetAdventureProxy.PETPHASE.FIGHTING
    local rightFighting = r.phase == PetAdventureProxy.PETPHASE.FIGHTING
    if leftLocked or rightLocked then
        if not leftLocked or not rightLocked then
            return not leftLocked
        end
        if leftUnderway or rightUnderway then
            return leftUnderway and not rightUnderway
        elseif leftFighting or rightFighting then
            return leftFighting and not rightFighting
        elseif leftFriLocked or rightFriLocked then
            return leftFriLocked and not rightFriLocked
        elseif leftLevelLocked or rightLevelLocked then
            return leftLevelLocked and not rightLevelLocked
        else
            return l.petid > r.petid
        end
    else
        return l.petid > r.petid
    end
end

function PetAdventureProxy:_sortPetQuest(l, r)
    if l == nil or r == nil then
        return false
    end
    if l.staticData == nil or r.staticData == nil then
        local value = l.id or 0
        return (r.id or 0) < value
    end
    local lState = l.statusSortID
    local rState = r.statusSortID
    local lType = l.staticData.QuestType
    local rType = r.staticData.QuestType
    local lLv = l.staticData.Level
    local rLv = r.staticData.Level
    local lId = l.id
    local rId = r.id
    if lState == rState then
        if lType == rType then
            if lLv == rLv then
                return rId < lId
            else
                return rLv < lLv
            end
        else
            return lType < rType
        end
    else
        return rState < lState
    end
end

function PetAdventureProxy:GetQuestData()
    return self.questData
end

function PetAdventureProxy:HandleQuestResultData(item, time)
    UIMultiModelUtil.Instance:RemoveModels()
    if time then
        self.questTimes[time.id] = time.times
    end
    local data = PetAdventureItemData.new()
    data:SetData(item)
    for i = 1, #self.questData do
        if self.questData[i].id == data.id then
            if self.questData[i].statusSortID == PetAdventureProxy.QuestPhase.Activity
                and data.statusSortID ~= PetAdventureProxy.QuestPhase.Activity then
                data.activityStartTime = self.questData[i].activityStartTime
                data.activityEndTime = self.questData[i].activityEndTime
                data.statusSortID = PetAdventureProxy.QuestPhase.Activity
            end
            if data.status == PetAdventureProxy.QuestPhase.SUBMIT then
                table.remove(self.questData, i)
                break
            end
            self.questData[i] = data
            break
        end
    end
    table.sort(self.questData,
        function(l, r)
            return self:_sortPetQuest(l, r)
        end)
    self:UpdateAdventureActRedTip()
end

function PetAdventureProxy:UpdateAdventureActRedTip()
    local redTipId = SceneTip_pb.EREDSYS_PET_ADVENTURE_ACT
    if self:HasAvailableLimitedAdventure() then
        RedTipProxy.Instance:UpdateRedTip(redTipId)
    else
        RedTipProxy.Instance:RemoveWholeTip(redTipId)
    end
end

function PetAdventureProxy:HasAvailableLimitedAdventure()
    for i = 1, #self.questData do
        local questData = self.questData[i]
        local staticData = questData and questData.staticData
        local dailyCount = staticData and staticData.DailyAdventureCount
        if not (not dailyCount or not (0 < dailyCount)) then
            local usedCount = self.questTimes[questData.id] or 0
            if usedCount < dailyCount then
                return true
            end
        end
    end
    return false
end

function PetAdventureProxy:GetLeftAdventureTime(id)
    local total = Table_Pet_Adventure[id] and Table_Pet_Adventure[id].DailyAdventureCount
    if not total or total == 0 then
        return nil
    end
    local times = self.questTimes[id] or 0
    return total - times
end

function PetAdventureProxy:SetIllustratedRewardNameData(data)
    self.IllustratedRewardNameData = data
end

function PetAdventureProxy:GetTimes(id)
    return self.questTimes[id]
end

function PetAdventureProxy:GetIllustratedRewardNameData()
    if self.IllustratedRewardNameData then
        return self.IllustratedRewardNameData
    else
        return nil
    end
end

function PetAdventureProxy:HandleFinished()
    UIMultiModelUtil.Instance:RemoveModels()
    local result = nil
    for i = 1, #self.questData do
        if self.questData[i].id == self.chooseQuestData.id then
            self.questData[i].status = PetAdventureProxy.QuestPhase.FINISHED
            result = self.questData[i]
            break
        end
    end
    self:UpdateAdventureActRedTip()
    return result
end

function PetAdventureProxy:SetChooseQuestData(data)
    self.chooseQuestData = data
end

function PetAdventureProxy:GetChooseQuestData()
    return self.chooseQuestData
end

function PetAdventureProxy:ResetPetClickIndex()
    self.clickPetIndex = nil
end

function PetAdventureProxy:bPetlocked(petData)
    local bConditionLocked = self:bPetAdventureLocked(petData)
    local petState = petData.phase
    local bFighting = petState == PetAdventureProxy.PETPHASE.FIGHTING
        or petData.IsFighting and petData:IsFighting()
    local lock = bConditionLocked or petState == PetAdventureProxy.PETPHASE.UNDERWAY or bFighting
    return lock
end

function PetAdventureProxy:bPetAdventureLocked(petData)
    local result = self:bLevelLocked(petData)
    if result then
        return result
    end
    result = self:bFriendlyLocked(petData)
    if result then
        return result
    end
    return self:bContractPetLocked(petData) or self:bForbidPetLocked(petData)
end

function PetAdventureProxy:bLevelLocked(petData)
    local staticLv = self.chooseQuestData.staticData.Level
    local petLv = petData.lv
    return petLv < staticLv
end

function PetAdventureProxy:bFriendlyLocked(petData)
    return petData.friendlv < GameConfig.PetAdventureMinLimit.limit_friendly_lv
end

function PetAdventureProxy:bContractPetLocked(petData)
    local limit = self.chooseQuestData.staticData.Limit
    if not limit or limit.IsContractPet ~= 1 then
        return false
    end
    local petStaticData = Table_Pet[petData.petid]
    local contractSkill = petStaticData and petStaticData.ContractSkill
    return not contractSkill or next(contractSkill) == nil
end

function PetAdventureProxy:bForbidPetLocked(petData)
    local limit = self.chooseQuestData.staticData.Limit
    local forbidPetIDs = limit and limit.ForbidPetID
    return forbidPetIDs and 0 < TableUtility.ArrayFindIndex(forbidPetIDs, petData.petid)
end

function PetAdventureProxy:GetOwnPetsData()
    local allPets = {}
    local bagPet = BagProxy.Instance:GetMyPetEggs()
    if not bagPet then
        table.sort(allPets,
            function(l, r)
                return self:_sortPet(l, r)
            end)
        return allPets
    end
    for i = 1, #bagPet do
        local pet = bagPet[i].petEggInfo
        if pet then
            pet.phase = pet:IsFighting() and PetAdventureProxy.PETPHASE.FIGHTING
                or PetAdventureProxy.PETPHASE.MATCH
            pet.guid = bagPet[i].id
            table.insert(allPets, pet)
        end
    end
    table.sort(allPets,
        function(l, r)
            return self:_sortPet(l, r)
        end)
    return allPets
end

function PetAdventureProxy:SetMatchPetData(petInfo)
    local clickIndex = self.clickPetIndex
    for i = 1, #self.matchPetData do
        if 0 ~= self.matchPetData[i] and self.matchPetData[i].guid == petInfo.guid then
            self.matchPetData[i] = 0
            self:ResetPetClickIndex()
            return i
        end
    end
    if 0 == self.matchPetData[clickIndex] then
        self.matchPetData[clickIndex] = petInfo
        self:ResetPetClickIndex()
        return clickIndex
    end
    for i = 1, #self.matchPetData do
        if 0 == self.matchPetData[i] then
            self.matchPetData[i] = petInfo
            self:ResetPetClickIndex()
            return i
        end
    end
end

function PetAdventureProxy:bConditionLimit()
    local condit = self.chooseQuestData.staticData.Condition
end

function PetAdventureProxy:SetPetsData(petNum, petsData)
    UIMultiModelUtil.Instance:RemoveModels()
    self.matchPetData = {}
    if not petsData or not (0 < #petsData) then
        for i = 1, petNum do
            self.matchPetData[i] = 0
        end
    else
        for i = 1, #petsData do
            if "table" == type(petsData[i]) and 0 ~= petsData[i] then
                self.matchPetData[#self.matchPetData + 1] = petsData[i]
            end
        end
    end
end

function PetAdventureProxy:bOverFlowPet(data)
    for i = 1, #self.matchPetData do
        local pet = self.matchPetData[i]
        if pet == 0 or pet.guid == data then
            return false
        end
    end
    return true
end

function PetAdventureProxy:GetMatchPetData()
    return self.matchPetData
end

function PetAdventureProxy:GetMatchNum()
    local num = 0
    for i = 1, #self.matchPetData do
        if self.matchPetData[i] and self.matchPetData[i] ~= 0 then
            num = num + 1
        end
    end
    return num
end

local maxFlagArray = {}

function PetAdventureProxy:GetFightEfficiency()
    if 0 == self:GetMatchNum() then
        return 0
    end
    local result = 0
    self.tipData = {}
    local matchPetData = self.matchPetData
    local chooseQuestData = self.chooseQuestData
    local lvLimit = chooseQuestData.staticData.Level
    local area = chooseQuestData.staticData.BigArea
    for i = 1, #matchPetData do
        if matchPetData[i] and 0 ~= matchPetData[i] and matchPetData[i].petid then
            local petLv = matchPetData[i].lv
            local blvdelta = petLv - lvLimit
            local flvdelta = matchPetData[i].friendlv
            local petId = matchPetData[i].petid
            local petStaticData = Table_Pet[petId]
            local param = petStaticData and petStaticData.Area and petStaticData.Area[area]
            if nil == param then
                param = 1
            end
            local petNum = chooseQuestData.staticData.PetNum
            local petEffData = {}
            local PetFunLv, PetFLv, areaEff = nil
            local calcPetAdventureLvEff, calcPetAdventureLvEff2 = PetFun.calcPetAdventureLvEff(blvdelta,
                petNum, petLv)
            maxFlagArray[7] = calcPetAdventureLvEff2
            PetFunLv = calcPetAdventureLvEff
            local calcPetAdventureFlyEff, calcPetAdventureFlyEff2 = PetFun.calcPetAdventureFlyEff(flvdelta,
                petNum)
            maxFlagArray[8] = calcPetAdventureFlyEff2
            PetFLv = calcPetAdventureFlyEff
            local calcPetAdventureAreaEff, calcPetAdventureAreaEff2 = PetFun.calcPetAdventureAreaEff(blvdelta,
                petNum, flvdelta, param, petLv)
            maxFlagArray[9] = calcPetAdventureAreaEff2
            areaEff = calcPetAdventureAreaEff
            petEffData.name = Table_Monster[petId] and Table_Monster[petId].NameZh
            petEffData.lv = PetFunLv
            petEffData.flv = PetFLv
            petEffData.area = param
            self.tipData[#self.tipData + 1] = petEffData
            result = result + PetFunLv + PetFLv + areaEff
        end
    end
    local roleEff = {}
    local myselfData = Game.Myself.data
    local refineEff, calcPetAdventure_RefineEfficiency = CommonFun.calcPetAdventure_RefineEfficiency(myselfData)
    maxFlagArray[1] = calcPetAdventure_RefineEfficiency
    roleEff.refineEff = refineEff
    local enchantEff, calcPetAdventure_EnchantEfficiency = CommonFun.calcPetAdventure_EnchantEfficiency(myselfData)
    maxFlagArray[2] = calcPetAdventure_EnchantEfficiency
    roleEff.enchantEff = enchantEff
    local AstrolabeEff, calcPetAdventure_XingpanEfficiency = CommonFun.calcPetAdventure_XingpanEfficiency(myselfData)
    maxFlagArray[3] = calcPetAdventure_XingpanEfficiency
    roleEff.AstrolabeEff = AstrolabeEff
    local adventureTitleEff, calcPetAdventure_AdventureTitleEfficiency = CommonFun.calcPetAdventure_AdventureTitleEfficiency(myselfData)
    maxFlagArray[4] = calcPetAdventure_AdventureTitleEfficiency
    roleEff.adventureTitleEff = adventureTitleEff
    local cardEff, calcPetAdventure_AdventureSavedCardEfficiency = CommonFun.calcPetAdventure_AdventureSavedCardEfficiency(myselfData)
    maxFlagArray[5] = calcPetAdventure_AdventureSavedCardEfficiency
    roleEff.cardEff = cardEff
    local headwearEff, calcPetAdventure_AdventureSavedHeadWearEfficiency = CommonFun.calcPetAdventure_AdventureSavedHeadWearEfficiency(myselfData)
    maxFlagArray[6] = calcPetAdventure_AdventureSavedHeadWearEfficiency
    roleEff.headwearEff = headwearEff
    result = result + roleEff.refineEff + roleEff.enchantEff + roleEff.adventureTitleEff
        + roleEff.AstrolabeEff + roleEff.headwearEff + roleEff.cardEff
    self.tipData.role = roleEff
    self.tipData.maxEffConfig = maxFlagArray
    return result
end

local areaFilter = {}

function PetAdventureProxy:GetAreaFilter(filterData)
    TableUtility.ArrayClear(areaFilter)
    for k, v in pairs(filterData) do
        table.insert(areaFilter, k)
    end
    table.sort(areaFilter,
        function(l, r)
            return l < r
        end)
    return areaFilter
end

function PetAdventureProxy:GetQuestProcess()
    local result = 0
    for i = 1, #self.questData do
        local data = self.questData[i]
        if data and data.status == PetAdventureProxy.QuestPhase.UNDERWAY
            or data.status == PetAdventureProxy.QuestPhase.FINISHED then
            result = result + 1
        end
    end
    return result
end
