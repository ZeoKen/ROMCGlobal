-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Pet/PetInfoData.txt

PetInfoData = class("PetInfoData")
PetInfoData.KeyValue = {
    [ScenePet_pb.EPETDATA_NAME] = "name",
    [ScenePet_pb.EPETDATA_LV] = "lv",
    [ScenePet_pb.EPETDATA_EXP] = "exp",
    [ScenePet_pb.EPETDATA_FRIENDLV] = "friendlv",
    [ScenePet_pb.EPETDATA_FRIENDEXP] = "friendexp",
    [ScenePet_pb.EPETDATA_REWARDEXP] = "rewardexp",
    [ScenePet_pb.EPETDATA_RELIVETIME] = "relivetime",
    [ScenePet_pb.EPETDATA_TIME_HAPPLY] = "time_happly",
    [ScenePet_pb.EPETDATA_TIME_EXCITE] = "time_excite",
    [ScenePet_pb.EPETDATA_TIME_HAPPINESS] = "time_happiness",
    [ScenePet_pb.EPETDATA_TOUCH_TICK] = "touch_tick",
    [ScenePet_pb.EPETDATA_TOUCH_COUNT] = "touch_count",
    [ScenePet_pb.EPETDATA_FEED_TICK] = "feed_tick",
    [ScenePet_pb.EPETDATA_FEED_COUNT] = "feed_count",
    [ScenePet_pb.EPETDATA_REWARD_COUNT] = "reward_count",
    [ScenePet_pb.EPETDATA_BODY] = "body",
    [ScenePet_pb.EPETDATA_SKILL] = "skills",
    [ScenePet_pb.EPETDATA_SKILLSWITCH] = "skilloff"
}
local _HeadUpdateKey = {
    [ScenePet_pb.EPETDATA_NAME] = 1,
    [ScenePet_pb.EPETDATA_LV] = 1,
    [ScenePet_pb.EPETDATA_BODY] = 1
}

function PetInfoData:ctor()

end

function PetInfoData:Server_SetData(serverData)
    self.petid = serverData.petid
    self.guid = serverData.guid
    self.name = serverData.name
    self.staticData = Table_Pet and Table_Pet[self.petid]
    self.monsterData = Table_Monster[self.petid]
    if Table_Pet_FriendLevel then
        self.friendlyData = Table_Pet_FriendLevel[self.petid]
        self.events = {}
        self.events_map = { equip = {}, adventure = {}, body = {} }
        self.equip_events = {}
        self.body_events = {}
        self.adventure_events = {}
        local eventKey, eventConfig = nil
        for i = 1, 10 do
            eventKey = "Event_" .. i
            eventConfigs = self.friendlyData[eventKey]
            if eventConfigs then
                for j = 1, #eventConfigs do
                    local eventConfig2 = eventConfigs[j]
                    local edata = {}
                    edata[0] = i
                    for k = 1, #eventConfig2 do
                        edata[k] = eventConfig2[k]
                    end
                    table.insert(self.events, edata)
                    local mapTable = self.events_map[ eventConfig2[1] ]
                    if mapTable then
                        table.insert(mapTable, edata)
                    end
                end
            end
        end
    end
    for k, v in pairs(self.KeyValue) do
        local server_v = serverData[v]
        if server_v ~= nil then
            if type(server_v) == "boolean" then
                if server_v == true then
                    self[v] = 1
                else
                    self[v] = 0
                end
            elseif type(server_v) == "table" then
                self[v] = {}
                for i = 1, #server_v do
                    table.insert(self[v], server_v[i])
                end
            else
                self[v] = server_v
            end
        end
    end
    local server_equips = serverData.equips
    if server_equips then
        self.equips = {}
        local server_equips2 = serverData.equips
        helplog("PetInfoData server_equips count : ", #server_equips2)
        for i = 1, #server_equips2 do
            local itemData = ItemData.new()
            itemData:ParseFromServerData(server_equips2[i])
            table.insert(self.equips, itemData)
        end
    end
    local server_defaultwears = serverData.defaultwears
    if server_defaultwears then
        self.defaultWears = {}
        for i = 1, #server_defaultwears do
            local petEquipData = {
                epos = server_defaultwears[i].epos,
                itemId = server_defaultwears[i].itemid
            }
            helplog("server_defaultwears petEquipData.epos: ", petEquipData.epos, "itemid: ",
                petEquipData.itemId)
            table.insert(self.defaultWears, petEquipData)
        end
    end
    local server_curwears = serverData.wears
    if server_curwears then
        self.curWears = {}
        for i = 1, #server_curwears do
            local petEquipData = {
                epos = server_curwears[i].epos,
                itemId = server_curwears[i].itemid
            }
            helplog("server_curwears petEquipData.epos: ", petEquipData.epos, "itemid: ",
                petEquipData.itemId)
            table.insert(self.curWears, petEquipData)
        end
    end
    self.unlock_equip = {}
    local server_unlock_equip = serverData.unlock_equip
    if server_unlock_equip then
        for i = 1, #server_unlock_equip do
            table.insert(self.unlock_equip, server_unlock_equip[i])
        end
    end
    self.unlock_body = {}
    local server_unlock_body = serverData.unlock_body
    if not server_unlock_body then
        return
    end
    for i = 1, #server_unlock_body do
        if TableUtility.ArrayFindIndex(self.unlock_body, server_unlock_body[i]) == 0 then
            table.insert(self.unlock_body, server_unlock_body[i])
        end
    end
end

function PetInfoData:GetDressingWearByEpos(epos)
    for i = 1, #self.curWears do
        if self.curWears[i].epos == epos then
            return self.curWears[i]
        end
    end
    return nil
end

function PetInfoData:Server_UpdateData(petMemberDatas)
    if petMemberDatas == nil then
        return
    end
    local needUpdatePetHeadData = false
    for i = 1, #petMemberDatas do
        local single = petMemberDatas[i]
        if nil ~= _HeadUpdateKey[single.etype] then
            needUpdatePetHeadData = true
        end
        if single.etype ~= ScenePet_pb.EPETDATA_SKILL or not single.values then
            if single.etype ~= ScenePet_pb.EPETDATA_NAME or not single.data then
                local v = PetInfoData.KeyValue[single.etype]
                if v then
                    self[v] = single.value
                else
                    redlog("未定义宠物的数据类型EPetDataType ", single.etype)
                end
            else
                self.name = single.data
            end
        else
            self.skills = {}
            for j = 1, #single.values do
                table.insert(self.skills, single.values[j])
            end
        end
    end
    if needUpdatePetHeadData then
        GameFacade.Instance:sendNotification(MainViewEvent.PetInfoUpdate)
    end
end

function PetInfoData:Server_UpdatePetEquip(serverItem)
    if serverItem == nil then
        return
    end
    local guid = serverItem.base.guid
    if guid == nil or guid == "" then
        return
    end
    local item = nil
    for i = 1, #self.equips do
        if self.equips[i].id == guid then
            item = self.equips[i]
        end
    end
    if item == nil then
        item = ItemData.new()
        table.insert(self.equips, item)
    end
    item:ParseFromServerData(serverItem)
end

function PetInfoData:Server_DeletePetEquip(itemguid)
    if #self.equips == 0 or itemguid == nil or itemguid == "" then
        return
    end
    for i = #self.equips, 1, -1 do
        if self.equips[i].id == itemguid then
            table.remove(self.equips, i)
        end
    end
end

function PetInfoData:Server_UpdateUnlockInfo(server_equips, server_bodys)
    if server_equips then
        for i = 1, #server_equips do
            local unlockid = server_equips[i]
            if TableUtility.ArrayFindIndex(self.unlock_equip, unlockid) == 0 then
                table.insert(self.unlock_equip, unlockid)
            end
        end
    end
    if not server_bodys then
        return
    end
    for i = 1, #server_bodys do
        local unlockid = server_bodys[i]
        if TableUtility.ArrayFindIndex(self.unlock_body, unlockid) == 0 then
            table.insert(self.unlock_body, unlockid)
        end
    end
end

function PetInfoData:GetMyPetFriendPct()
    local config = self.friendlyData
    if config == nil then
        return 0
    end
    local exp_ConfigKey = "AmityReward_" .. self.friendlv
    if not config[exp_ConfigKey] then
        return 0
    end
    local overflow_exp = math.max(0, self.friendexp - config[exp_ConfigKey][1])
    local exp_next_ConfigKey = "AmityReward_" .. self.friendlv + 1
    local uplv_exp = 1
    local next_exp = config[exp_next_ConfigKey] and config[exp_next_ConfigKey][1]
    if next_exp then
        uplv_exp = next_exp - config[exp_ConfigKey][1]
    end
    return math.min(1, overflow_exp / uplv_exp)
end

function PetInfoData:GeMyPetFriendEvents()
    return self.events
end

function PetInfoData:GetPetFriendRatio()
    if PetFriendRatio == nil then
        return
    end
    local petFriend = self.staticData.PetFriend
    return PetFriendRatio[petFriend]
end

function PetInfoData:GetCanEquipItemIds()
    if self.staticData then
        return self.staticData.EquipID
    else
        return
    end
end

function PetInfoData:GetGiftItems()
    if self.staticData then
        return self.staticData.HobbyItem
    else
        return
    end
end

function PetInfoData:GetEquips()
    return self.equips
end

function PetInfoData:GetMoodLevel()
    local curTime = ServerTime.CurServerTime() / 1000
    local level = 0
    if self.time_happly and curTime < self.time_happly then
        level = level + 1
    end
    if self.time_excite and curTime < self.time_excite then
        level = level + 1
    end
    if self.time_happiness and curTime < self.time_happiness then
        level = level + 1
    end
    return level
end

function PetInfoData:GetUnLockBodyEvents()
    if self.events_map then
        return self.events_map.body
    else
        return
    end
end

function PetInfoData:GetUnLockEquipIds()
    return self.unlock_equip
end

function PetInfoData:GetUnLockBodys()
    return self.unlock_body
end

function PetInfoData:Get_Adventure_UnLockFriendlyLevel()
    if self.events_map == nil then
        return 1
    end
    local adventure_event = self.events_map.adventure
    if adventure_event[1] then
        return adventure_event[1][0]
    else
        return
    end
end

function PetInfoData:Get_Equip_UnlockFriendlyLevel(equipid)
    if self.events_map == nil then
        return 1
    end
    if self.cache_equipid_friendlv_map == nil then
        self.cache_equipid_friendlv_map = {}
        local equip_events = self.events_map.equip
        for i = 1, #equip_events do
            local event = equip_events[i]
            for j = 2, #event do
                local equipid2 = event[j]
                self.cache_equipid_friendlv_map[equipid2] = event[0]
            end
        end
    end
    return self.cache_equipid_friendlv_map[equipid] or 1
end

function PetInfoData:Get_Body_UnlockFriendlyLevel(bodyid)
    if self.events_map == nil then
        return 1
    end
    if self.cache_bodyid_friendlv_map == nil then
        self.cache_bodyid_friendlv_map = {}
        local body_events = self.events_map.body
        for i = 1, #body_events do
            local event = body_events[i]
            for j = 2, #event do
                local bodyid2 = event[j]
                self.cache_bodyid_friendlv_map[bodyid2] = event[0]
            end
        end
    end
    return self.cache_bodyid_friendlv_map[bodyid] or 1
end

function PetInfoData:CheckBodyIsUnLock(bodyid)
    if not self.unlock_body then
        return false
    end
    for i = 1, self.unlock_body do
        if self.unlock_body[i] == bodyid then
            return true
        end
    end
    return false
end

function PetInfoData:CheckEquipIsUnlock(equipid)
    if self.unlock_equip then
        for i = 1, #self.unlock_equip do
            if self.unlock_equip[i] == equipid then
                return true
            end
        end
    end
    local unlocklv = self:Get_Equip_UnlockFriendlyLevel(equipid)
    if unlocklv <= self.friendlv then
        return true
    else
        return false, unlocklv
    end
end

function PetInfoData:GetHeadIcon()
    local bodyData = self:GetMonsterStaticData()
    if bodyData then
        return bodyData.Icon
    else
        return
    end
end

function PetInfoData:GetMonsterStaticData()
    local mId = 0 == self.body and self.petid or self.body
    return Table_Monster[mId]
end

function PetInfoData:GetBodyId()
    local mStaticData = self:GetMonsterStaticData()
    if mStaticData then
        return mStaticData.Body
    else
        return
    end
end

function PetInfoData:IsAlive()
    local curtime = ServerTime.CurServerTime() / 1000
    return self.relivetime <= curtime
end

function PetInfoData:CanHug()
    local limitFriendLv = GameConfig.Pet.Hug_LimitFriendLv or 1
    return limitFriendLv <= self.friendlv
end

function PetInfoData:HasContractSkill()
    return self.staticData ~= nil
        and self.staticData.ContractSkill ~= nil
        and 2 <= #self.staticData.ContractSkill
end

function PetInfoData:GetContractSkillMaxLevel()
    if not self:HasContractSkill() then
        return 0
    end
    return self.staticData.ContractSkill[2] or 0
end

function PetInfoData:GetContractSkillBaseId()
    if self:HasContractSkill() then
        return self.staticData.ContractSkill[1]
    else
        return nil
    end
end

function PetInfoData:GetContractSkillLevel()
    local baseId = self:GetContractSkillBaseId()
    if baseId == nil or not self.skills then
        return 0
    end
    local baseFloor = math.floor(baseId / 1000)
    local maxLv = self:GetContractSkillMaxLevel()
    local bestLv = 0
    for i = 1, #self.skills do
        local sid = self.skills[i]
        local lv = sid % 1000
        if math.floor(sid / 1000) == baseFloor then
            lv = math.min(lv, maxLv)
        end
        if math.floor(sid / 1000) == baseFloor and bestLv < lv then
            bestLv = lv
        end
    end
    return bestLv
end

function PetInfoData:SetContractSkillLevel(level)
    local baseId = self:GetContractSkillBaseId()
    local maxLv = self:GetContractSkillMaxLevel()
    local result = tonumber(level)
    level = result or 0
    if baseId == nil or level <= 0 or maxLv < level then
        return
    end
    local baseFloor = math.floor(baseId / 1000)
    local fullSkillId = baseId - baseId % 1000 + level
    self.skills = self.skills or {}
    local replaced = false
    for i = 1, #self.skills do
        if math.floor(self.skills[i] / 1000) == baseFloor then
            self.skills[i] = fullSkillId
            replaced = true
        end
    end
    if not replaced then
        table.insert(self.skills, fullSkillId)
    end
end

local function IsPetSkillConfigPerfect(skills, skillConfig)
    if not skillConfig or not skillConfig[1] or not skillConfig[2] then
        return true
    end
    local baseFloor = math.floor(skillConfig[1] / 1000)
    local fullSkillid = skillConfig[1] - skillConfig[1] % 10 + skillConfig[2]
    local best = 0
    for i = 1, #skills do
        if math.floor(skills[i] / 1000) == baseFloor and best < skills[i] then
            best = skills[i]
        end
    end
    return fullSkillid <= best
end

function PetInfoData:IsRandomSkillPerfectForReset()
    if not self.skills or #self.skills == 0 then
        return true
    end
    if not self.staticData then
        return true
    end
    for i = 1, 5 do
        if not IsPetSkillConfigPerfect(self.skills, self.staticData["Skill_" .. i]) then
            return false
        end
    end
    return true
end

function PetInfoData:GetSkillDisplayDatasForUI()
    local result = {}
    if not self.skills or #self.skills == 0 then
        return result
    end
    local contractBase = self:GetContractSkillBaseId()
    local contractBaseFloor = contractBase and math.floor(contractBase / 1000)
    local maxCL = self:GetContractSkillMaxLevel()
    local curCL = self:GetContractSkillLevel()

    local function GetSkillByConfig(skillConfig, isContract)
        if not skillConfig or not skillConfig[1] then
            return nil
        end
        local baseFloor = math.floor(skillConfig[1] / 1000)
        local best = nil
        for i = 1, #self.skills do
            local sid = self.skills[i]
            local lv = sid % 1000
            if math.floor(sid / 1000) == baseFloor then
                if isContract then
                    lv = math.min(lv, maxCL)
                    local contractSkillId = skillConfig[1] - skillConfig[1] % 1000 + lv
                    if best == nil or best < contractSkillId then
                        best = contractSkillId
                    end
                elseif contractBaseFloor == nil or baseFloor ~= contractBaseFloor then
                    if best == nil or best < sid then
                        best = sid
                    end
                end
            end
        end
        return best
    end

    local sortedIndex = { "Skill_1", "ContractSkill", "Skill_3", "Skill_4", "Skill_2", "Skill_5" }
    local contractConfig = GameConfig.Pet.Contract
    local skillReqLevel = contractConfig and contractConfig.skill_req_level or {}
    for i = 1, #sortedIndex do
        local key = sortedIndex[i]
        local isContract = key == "ContractSkill"
        local skillSlot = tonumber(string.match(key, "^Skill_(%d+)$"))
        local sid = GetSkillByConfig(self.staticData and self.staticData[key], isContract)
        if sid ~= nil then
            local reqLevel = skillReqLevel[string.lower(key)]
            local value = {
                skillId = sid,
                petid = self.petid,
                guid = self.guid,
                inactive = contractBase ~= nil
                    and not isContract
                    and reqLevel ~= nil
                    and curCL < reqLevel,
                isContract = isContract,
                canUpgradeContract = false,
                skillSlot = skillSlot
            }
            if isContract then
                value.level = curCL
                value.maxLevel = maxCL
                if 0 < maxCL and curCL < maxCL then
                    value.canUpgradeContract = true
                end
            end
            table.insert(result, value)
        end
    end
    local relatedSkillIds = {}
    for i = 1, #result do
        if type(result[i]) == "table" and result[i].skillId then
            table.insert(relatedSkillIds, result[i].skillId)
        end
    end
    for i = 1, #result do
        if type(result[i]) == "table" then
            result[i].relatedSkillIds = relatedSkillIds
        end
    end
    return result
end

function PetInfoData:IsSkillPerfect()
    if not self.skills or #self.skills == 0 then
        return true
    end
    if not self.staticData then
        return true
    end
    if self:HasContractSkill() then
        return self:IsRandomSkillPerfectForReset()
    end
    for i = 1, 5 do
        if not IsPetSkillConfigPerfect(self.skills, self.staticData["Skill_" .. i]) then
            return false
        end
    end
    return true
end

function PetInfoData:IsAutoFighting()
    return self.skilloff ~= 1
end

function PetInfoData:GetName()
    return self.name
end
