-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Item/PetEggInfo.txt

PetEggInfo = class("PetEggInfo")

function PetEggInfo:ctor(staticData)
    if staticData then
        self.itemid = staticData.id
    end
    self:InitData()
end

function PetEggInfo:InitData()

end

function PetEggInfo:Server_SetData(serverdata)
    self.name = serverdata.name
    self.guid = serverdata.guid
    self.petid = serverdata.id
    self.lv = serverdata.lv
    self.exp = serverdata.exp
    self.friendlv = serverdata.friendlv
    self.friendexp = serverdata.friendexp
    self.rewardexp = serverdata.rewardexp
    self.body = serverdata.body
    self.relivetime = serverdata.relivetime
    self.hp = serverdata.hp
    self.restoretime = serverdata.restoretime
    self.cdtime = serverdata.cdtime
    self.hatched_by_char = serverdata.hatched_by_char or 0
    self.char_quick_pack_slots = nil
    if serverdata.char_quick_pack_slots then
        self.char_quick_pack_slots = {}
        for i = 1, #serverdata.char_quick_pack_slots do
            local slotData = serverdata.char_quick_pack_slots[i]
            self.char_quick_pack_slots[i] = { charid = slotData.charid, slot = slotData.slot }
        end
    end
    self.time_happly = serverdata.time_happly
    self.time_excite = serverdata.time_excite
    self.time_happiness = serverdata.time_happiness
    self.friendlyData = Table_Pet_FriendLevel[self.petid]
    local petCfg = Table_Pet[self.petid] and Table_Pet[self.petid].Skill_5
    local server_skillids = serverdata.skillids
    if server_skillids then
        self.skillids = {}
        for i = 1, #server_skillids do
            local server_skill = server_skillids[i]
            table.insert(self.skillids, server_skill)
            if petCfg and 0 < #petCfg and server_skill // 1000 == petCfg[1] // 1000 then
                self.petWorkSkillID = server_skill
            end
        end
    end
    self.curWears = {}
    if serverdata.wears then
        for i = 1, #serverdata.wears do
            self.curWears[serverdata.wears[i].epos] = serverdata.wears[i].itemid
        end
    end
    self.defaultwears = {}
    if serverdata.defaultwears then
        for i = 1, #serverdata.defaultwears do
            self.defaultwears[serverdata.defaultwears[i].epos] = serverdata.defaultwears[i].itemid
        end
    end
    local server_equips = serverdata.equips
    if not server_equips then
        return
    end
    self.equips = {}
    for i = 1, #server_equips do
        local serverEquip = server_equips[i]
        local itemData = ItemData.new()
        itemData:ParseFromServerData(serverEquip)
        if itemData.staticData then
            table.insert(self.equips, itemData)
        else
            helplog("PetEggInfo EquipError:", serverEquip.base.id)
        end
    end
end

function PetEggInfo:GetFakeParts()
    local bodyID = Table_Monster[self.petid].Body
    local fakeParts = Asset_Role.CreatePartArray()
    local partIndex = Asset_Role.PartIndex
    local partID = self:GetPartsId()
    local monsterStatic = Table_Monster[partID]
    fakeParts[partIndex.Body] = Table_Monster[partID] and Table_Monster[partID].Body
    fakeParts[partIndex.Hair] = monsterStatic.Hair or 0
    fakeParts[partIndex.Head] = self.curWears[8] or self.defaultwears[8] or monsterStatic.Head or 0
    fakeParts[partIndex.Face] = self.curWears[9] or self.defaultwears[9] or monsterStatic.Face or 0
    fakeParts[partIndex.Mouth] = self.curWears[10] or self.defaultwears[10] or 0
    fakeParts[partIndex.Wing] = self.curWears[11]
        or self.defaultwears[11]
        or monsterStatic.Wing
        or 0
    fakeParts[partIndex.Tail] = self.curWears[12]
        or self.defaultwears[12]
        or monsterStatic.Tail
        or 0
    fakeParts[partIndex.LeftWeapon] = monsterStatic.LeftHand or 0
    fakeParts[partIndex.RightWeapon] = monsterStatic.RightHand or 0
    return fakeParts
end

function PetEggInfo:GetNatureIcon()
    local data = Table_Monster[self.petid]
    if data then
        return data.Nature
    else
        return
    end
end

function PetEggInfo:PetMountCanEquip()
    local c = Table_Pet[self.petid] and Table_Pet[self.petid].CanEquip == 1
    if not c then
        return false
    end
    c = Table_Pet[self.petid].EquipCondition.friendlv
    return not (not c or not (c <= self.friendlv))
end

function PetEggInfo:IsQuickPet()
    return 0 < self:GetQuickPackSlot()
end

function PetEggInfo:IsFighting()
    return self.hatched_by_char ~= nil and self.hatched_by_char ~= 0
end

function PetEggInfo:IsFightingByMyself()
    local myCharId = Game.Myself and Game.Myself.data and Game.Myself.data.id
    return myCharId ~= nil and self.hatched_by_char == myCharId
end

function PetEggInfo:IsFightingByOther()
    local myCharId = Game.Myself and Game.Myself.data and Game.Myself.data.id
    return self.hatched_by_char ~= nil
        and self.hatched_by_char ~= 0
        and self.hatched_by_char ~= myCharId
end

function PetEggInfo:GetQuickPackSlot()
    local slots = self.char_quick_pack_slots
    local myCharId = Game.Myself and Game.Myself.data and Game.Myself.data.id
    if not slots or not myCharId then
        return 0
    end
    for i = 1, #slots do
        local data = slots[i]
        if not (not data or data.charid ~= myCharId) then
            return data.slot or 0
        end
    end
    return 0
end

function PetEggInfo:IsPvpPet()
    local petCfg = Table_Pet[self.petid]
    return not (not petCfg or not petCfg.IsPvpPet or not (0 < petCfg.IsPvpPet))
end

function PetEggInfo:GetRaceIcon()
    local data = Table_Monster[self.petid]
    if not data then
        return
    end
    do
        local race = data.Race
        for _, v in pairs(Table_Pet_AdventureCond) do
            if v.TypeID == "Race" and v.Param[1] == race then
                return v.Icon
            end
        end
    end
end

function PetEggInfo:GetPetFriendPercent()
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
    return math.min(1, overflow_exp / uplv_exp), overflow_exp, uplv_exp
end

function PetEggInfo:GetHeadIcon()
    local bodyId = self.body
    if bodyId == 0 then
        bodyId = self.petid
    end
    local bodyData = Table_Monster[bodyId]
    if bodyData then
        return bodyData.Icon
    else
        return
    end
end

function PetEggInfo:GetPartsId()
    if not self.body or self.body == 0 then
        return self.petid
    else
        return self.body
    end
end

function PetEggInfo:CanExchange()
    return false
end

function PetEggInfo:GetPetSkillLvl(skillID)
    for i = 1, #self.skillids do
        if math.floor(self.skillids[i] / 1000) == skillID then
            return self.skillids[i] % 1000
        end
    end
    return nil
end

function PetEggInfo:bOwnSkill(skillParam)
    if nil == skillParam or #skillParam < 2 then
        helplog("skillParam 配置错误")
        return false
    end
    local lvl = self:GetPetSkillLvl(skillParam[1])
    return not (not lvl or not (skillParam[2] <= lvl))
end

function PetEggInfo:GetContractSkillLevel()
    local cfg = Table_Pet[self.petid]
    if not cfg or not cfg.ContractSkill or not cfg.ContractSkill[1] then
        return 0
    end
    if self:IsFightingByMyself() and PetProxy and PetProxy.Instance then
        local petData = PetProxy.Instance:GetMyPetInfoData(self.petid)
        if petData and petData.GetContractSkillLevel then
            local petLv = petData:GetContractSkillLevel()
            if petLv and 0 < petLv then
                return petLv
            end
        end
    end
    local baseId = cfg.ContractSkill[1]
    local baseFloor = math.floor(baseId / 1000)
    local maxLv = cfg.ContractSkill[2] or 0
    if not self.skillids then
        return 0
    end
    local bestLv = 0
    for i = 1, #self.skillids do
        local sid = self.skillids[i]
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

function PetEggInfo:SetContractSkillLevel(level)
    local cfg = Table_Pet[self.petid]
    if not cfg or not cfg.ContractSkill or not cfg.ContractSkill[1] then
        return
    end
    local maxLv = cfg.ContractSkill[2] or 0
    local result = tonumber(level)
    level = result or 0
    if level <= 0 or maxLv < level then
        return
    end
    local baseId = cfg.ContractSkill[1]
    local baseFloor = math.floor(baseId / 1000)
    local fullSkillId = baseId - baseId % 1000 + level
    self.skillids = self.skillids or {}
    local replaced = false
    for i = 1, #self.skillids do
        if math.floor(self.skillids[i] / 1000) == baseFloor then
            self.skillids[i] = fullSkillId
            replaced = true
        end
    end
    if not replaced then
        table.insert(self.skillids, fullSkillId)
    end
end

function PetEggInfo:GetSkillDisplayDatasForUI()
    local result = {}
    if not self.skillids or #self.skillids == 0 then
        return result
    end
    local cfg = Table_Pet[self.petid]
    if cfg then
        local usedIndex = {}
        local contractCfg = cfg.ContractSkill
        local contractBase = contractCfg and contractCfg[1]
        local contractBaseFloor = contractBase and math.floor(contractBase / 1000)
        local contractMaxLv = contractCfg and contractCfg[2] or 0
        local contractLv = self:GetContractSkillLevel()
        local petProxy = PetProxy and PetProxy.Instance
        local fightingPetInfo = self:IsFightingByMyself()
            and petProxy
            and petProxy:GetMyPetInfoData(self.petid)
            or nil
        local fightingPetGuid = fightingPetInfo and fightingPetInfo.guid or nil

        local function GetBestSkillId(skillCfg, isContract)
            if not skillCfg or not skillCfg[1] then
                return nil, nil
            end
            local baseFloor = math.floor(skillCfg[1] / 1000)
            local bestSkillId, bestLv, bestIndex, fallbackSkillId, fallbackLv, fallbackIndex = nil
            for i = 1, #self.skillids do
                if not usedIndex[i] then
                    local skillId = self.skillids[i]
                    local skillFloor = math.floor(skillId / 1000)
                    local lv = skillId % 1000
                    if skillFloor == baseFloor then
                        if not contractBaseFloor or isContract or skillFloor ~= contractBaseFloor then
                            if isContract and 0 < contractMaxLv then
                                lv = math.min(lv, contractMaxLv)
                            end
                            if not fallbackLv or fallbackLv < lv then
                                fallbackSkillId = skillId
                                fallbackLv = lv
                                fallbackIndex = i
                            end
                            if Table_Skill[skillId] then
                                if not bestLv or bestLv < lv then
                                    bestSkillId = skillId
                                    bestLv = lv
                                    bestIndex = i
                                end
                            end
                        end
                    end
                end
            end
            if bestSkillId then
                return bestSkillId, bestIndex
            end
            if not fallbackSkillId then
                return nil, nil
            end
            local displayLv = fallbackLv or skillCfg[2] or 1
            local displaySkillId = skillCfg[1] - skillCfg[1] % 1000 + displayLv
            if Table_Skill[displaySkillId] then
                return displaySkillId, fallbackIndex
            end
            if Table_Skill[ skillCfg[1] ] then
                return skillCfg[1], fallbackIndex
            else
                return fallbackSkillId, fallbackIndex
            end
        end

        local sortedIndex = {
            "Skill_1", "ContractSkill", "Skill_3", "Skill_4", "Skill_2", "Skill_5"
        }
        local contractConfig = GameConfig.Pet.Contract
        local skillReqLevel = contractConfig and contractConfig.skill_req_level or {}
        for i = 1, #sortedIndex do
            local key = sortedIndex[i]
            local isContract = key == "ContractSkill"
            local skillSlot = tonumber(string.match(key, "^Skill_(%d+)$"))
            local skillId, rawIndex = GetBestSkillId(cfg[key], isContract)
            if skillId then
                local reqLevel = skillReqLevel[string.lower(key)]
                local value = {
                    skillId = skillId,
                    petid = self.petid,
                    guid = fightingPetGuid,
                    inactive = contractBase ~= nil
                        and not isContract
                        and reqLevel ~= nil
                        and contractLv < reqLevel,
                    isContract = isContract,
                    canUpgradeContract = false,
                    skillSlot = skillSlot
                }
                if isContract then
                    value.level = contractLv
                    value.maxLevel = contractMaxLv
                end
                table.insert(result, value)
                usedIndex[rawIndex] = true
            end
        end
        for i = 1, #self.skillids do
            if not usedIndex[i] then
                table.insert(result, self.skillids[i])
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
    for i = 1, #self.skillids do
        table.insert(result, self.skillids[i])
    end
    return result
end

function PetEggInfo:IsContractSkillMaxForCompose()
    local cfg = Table_Pet[self.petid]
    if not cfg or not cfg.ContractSkill or not cfg.ContractSkill[1] then
        return true
    end
    local maxLv = cfg.ContractSkill[2]
    local cur = self:GetContractSkillLevel()
    if cur == nil then
        return false
    end
    return maxLv <= cur
end

function PetEggInfo.GetPetDessParts(petid, equips)
    local roleParts = Asset_RoleUtility.CreateMonsterRoleParts(petid)
    if equips == nil or #equips == 0 then
        return roleParts
    end
    local sData = Table_Monster[petid]
    if sData == nil then
        return
    end
    local equipFake = sData.EquipFake
    local GameConfig_Equip = GameConfig.EquipType
    for i = 1, #equips do
        local eid = equips[i].staticData.id
        local dressEquipData = nil
        dressEquipData = Table_Equip[eid]
        local equipBodyIndex = GameConfig_Equip[dressEquipData.EquipType].equipBodyIndex
        local bodyIndex = equipBodyIndex and RoleDefines_EquipBodyIndex[equipBodyIndex]
        if bodyIndex then
            roleParts[bodyIndex] = eid
        end
    end
    return roleParts
end

function PetEggInfo:Clone()
    local obj = PetEggInfo.new()
    obj.itemid = self.itemid
    obj.name = self.name
    obj.guid = self.guid
    obj.petid = self.petid
    obj.lv = self.lv
    obj.exp = self.exp
    obj.friendlv = self.friendlv
    obj.friendexp = self.friendexp
    obj.rewardexp = self.rewardexp
    obj.body = self.body
    obj.relivetime = self.relivetime
    obj.hp = self.hp
    obj.restoretime = self.restoretime
    obj.cdtime = self.cdtime
    obj.hatched_by_char = self.hatched_by_char
    local slfQuickPackSlots = self.char_quick_pack_slots
    if slfQuickPackSlots then
        obj.char_quick_pack_slots = {}
        for i = 1, #slfQuickPackSlots do
            obj.char_quick_pack_slots[i] = {
                charid = slfQuickPackSlots[i].charid,
                slot = slfQuickPackSlots[i].slot
            }
        end
    end
    obj.time_happly = self.time_happly
    obj.time_excite = self.time_excite
    obj.time_happiness = self.time_happiness
    obj.friendlyData = Table_Pet_FriendLevel[obj.petid]
    obj.petWorkSkillID = self.petWorkSkillID
    local slfskillids = self.skillids
    if slfskillids then
        obj.skillids = {}
        for i = 1, #slfskillids do
            obj.skillids[i] = slfskillids[i]
        end
    end
    local slfWear = self.curWears
    if slfWear then
        obj.curWears = {}
        for i = 1, #slfWear do
            obj.curWears[i] = slfWear[i]
        end
    end
    local slfdWear = self.defaultwears
    if not slfdWear then
        return obj
    end
    obj.defaultwears = {}
    for i = 1, #slfdWear do
        obj.defaultwears[i] = slfdWear[i]
    end
    return obj
end
