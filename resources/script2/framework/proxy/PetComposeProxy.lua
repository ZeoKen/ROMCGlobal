-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/PetComposeProxy.txt

autoImport("PetComposeDendrogram")
PetComposeProxy = class("PetComposeProxy", pm.Proxy)
PetComposeProxy.Instance = nil
PetComposeProxy.NAME = "PetComposeProxy"
local _ArrayPushBack = TableUtility.ArrayPushBack
local _ArrayClear = TableUtility.ArrayClear
local mask_config = GameConfig.Pet.cancel_special_effects
local PET_SKIN_CFG = {
    [500010] = { 700010, 700160 },
    [500020] = { 700020 },
    [500030] = { 700030 },
    [500040] = { 700040 },
    [500050] = { 700050 }
}

function PetComposeProxy:ctor(proxyName, data)
    self.proxyName = proxyName or PetComposeProxy.NAME
    if PetComposeProxy.Instance == nil then
        PetComposeProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.countPet = 1
    self:InitProxy()
end

function PetComposeProxy:InitProxy()
    self.petMap = {}
    self.petMapContract = {}
    self.unlockIgnorePosItems = {}
    self.unlockItems = {}
    self.petSkinCfg = GameConfig.PetAdvance and GameConfig.PetAdvance or PET_SKIN_CFG
    self:InitActivePetSkin()
end

local Equip_Pos = { 8, 9, 10, 11, 12 }

function PetComposeProxy:InitActivePetSkin()
    self.staticActivePet = {}
    for k, v in pairs(Table_UseItem) do
        if v.UseEffect and v.UseEffect.type == "pet" and v.UseEffect.body then
            self.staticActivePet[v.UseEffect.body.id] = v.id
        end
    end
end

function PetComposeProxy:SetUnlockItems(specPetEquip)
    for i = 1, #specPetEquip do
        local bodyId = specPetEquip[i].bodyid
        local epos = specPetEquip[i].epos
        local itemId = specPetEquip[i].itemid
        if nil == self.unlockItems[bodyId] then
            self.unlockItems[bodyId] = {}
        end
        if 0 == epos then
            for j = 1, #Equip_Pos do
                local pos = Equip_Pos[j]
                if nil == self.unlockItems[bodyId][pos] then
                    self.unlockItems[bodyId][pos] = {}
                end
                table.insert(self.unlockItems[bodyId][pos], itemId)
            end
        else
            if nil == self.unlockItems[bodyId][epos] then
                self.unlockItems[bodyId][epos] = {}
            end
            table.insert(self.unlockItems[bodyId][epos], itemId)
        end
    end
end

function PetComposeProxy:InitPetEquipList(serverData)
    for i = 1, #serverData.items do
        self.unlockIgnorePosItems[#self.unlockIgnorePosItems + 1] = serverData.items[i]
    end
    self:SetUnlockItems(serverData.bodyitems)
end

function PetComposeProxy:IsItemUnlock(bodyid, epos, itemid)
    if not epos then
        epos = Equip_Pos[1]
    end
    if 0 ~= TableUtility.ArrayFindIndex(self.unlockIgnorePosItems, itemid) then
        return true
    end
    local unlockItems = self.unlockItems[bodyid]
        and self.unlockItems[bodyid]
        and self.unlockItems[bodyid][epos]
    if unlockItems then
        for i = 1, #unlockItems do
            if unlockItems[i] == itemid then
                return true
            end
        end
    end
    if not AdventureDataProxy.Instance:IsFashionStored(itemid) then
        return false
    end
    local forbidBit = Table_Equip[itemid] and Table_Equip[itemid].ForbidFuncBit
    if not forbidBit then
        return false
    end
    return forbidBit & 8 <= 0
end

function PetComposeProxy:ResetComposeGuilds()
    if nil == self.composeEggGuids then
        self.composeEggGuids = {}
    else
        TableUtility.TableClear(self.composeEggGuids)
    end
    if nil == self.composeMaterialItemGuids then
        self.composeMaterialItemGuids = {}
    else
        TableUtility.TableClear(self.composeMaterialItemGuids)
    end
end

function PetComposeProxy:AddComposeGuid(index, guid)
    self.composeEggGuids[index] = guid
end

function PetComposeProxy:GetComposeGuid(index)
    if nil == self.composeEggGuids then
        return nil
    else
        return self.composeEggGuids[index]
    end
end

function PetComposeProxy:SetComposeMaterialItemGuid(materialId, guid)
    if self.composeMaterialItemGuids == nil then
        self.composeMaterialItemGuids = {}
    end
    self.composeMaterialItemGuids[materialId] = guid
end

function PetComposeProxy:GetComposeMaterialItemGuid(materialId)
    if self.composeMaterialItemGuids == nil then
        return nil
    else
        return self.composeMaterialItemGuids[materialId]
    end
end

function PetComposeProxy:GetGuids()
    return self.composeEggGuids
end

function PetComposeProxy:CanCompose()
    if nil == self.curPet then
        return false
    end
    local queryCfg = Table_PetCompose[self.curPet]
    for i = 1, 3 do
        local materialPet = queryCfg["MaterialPet" .. i]
        if materialPet and materialPet.id and nil == self.composeEggGuids[i] then
            return false
        end
    end
    local _bagProxy = BagProxy.Instance
    local _materialItem = queryCfg.MaterialItem
    if not _materialItem then
        return true
    end
    for i = 1, #_materialItem do
        local entry = _materialItem[i]
        local itemid = entry.id or entry[1]
        local need = entry.count or entry[2]
        if not (not itemid or not need) then
            local have = _bagProxy:GetItemNumByStaticID(itemid) or 0
            if have < need then
                return false
            end
        end
    end
    return true
end

function PetComposeProxy:UpdatePetEquipList(serverData)
    for i = 1, #serverData.additems do
        self.unlockIgnorePosItems[#self.unlockIgnorePosItems + 1] = serverData.additems[i]
    end
    self:SetUnlockItems(serverData.addbodyitems)
end

local function SortPetFunc(left, right)
    if left == nil or right == nil then
        return false
    else
        return
    end
end

function PetComposeProxy:GetPetData()

end

function PetComposeProxy:SetCurPet(id)
    self.curPet = id
end

function PetComposeProxy:GetCurPet()
    return self.curPet
end

function PetComposeProxy:GetDendrogramData(pet_id)
    local data = PetComposeDendrogram.new(pet_id)
    data = data:GetUIData()
    return data
end

local validDateArray = {}

local function PetHasContractSkill(petCsv)
    return petCsv and petCsv.ContractSkill and petCsv.ContractSkill[1] and petCsv.ContractSkill[2]
end

function PetComposeProxy:InitStaticData()
    TableUtility.TableClear(self.petMap)
    self.petMapContract = {}
    for _, v in pairs(Table_Pet) do
        if AdventureDataProxy.Instance:checkPetIsInManual(v.id) then
            local staticdata = Table_Item[v.EggID]
            if staticdata then
                validDateArray[1] = staticdata.ValidDate
                validDateArray[2] = staticdata.TFValidDate
            end
            if ItemUtil.CheckDateValid(validDateArray) then
                if PetHasContractSkill(v) then
                    if not self.petMapContract[v.Star] then
                        self.petMapContract[v.Star] = {}
                    end
                    _ArrayPushBack(self.petMapContract[v.Star], v.id)
                else
                    if not self.petMap[v.Star] then
                        self.petMap[v.Star] = {}
                    end
                    _ArrayPushBack(self.petMap[v.Star], v.id)
                end
            end
        end
    end
end

function PetComposeProxy:GetPetsIDByStar()
    return self.petMap
end

function PetComposeProxy:GetPetComposeTableRows()
    local rows = {}

    local function pushRow(sortKey, row)
        local list = row.value
        if list and 0 < #list then
            row.sortKey = sortKey
            rows[#rows + 1] = row
        end
    end

    local value = pushRow
    local num = 60
    local tbl = { contractSymbol = true, star = 3 }
    tbl.value = self.petMapContract[3] or {}
    value(num, tbl)
    local value2 = pushRow
    local num2 = 50
    local tbl2 = { contractSymbol = true, star = 2 }
    tbl2.value = self.petMapContract[2] or {}
    value2(num2, tbl2)
    local value3 = pushRow
    local num3 = 40
    local tbl3 = { contractSymbol = true, star = 1 }
    tbl3.value = self.petMapContract[1] or {}
    value3(num3, tbl3)
    local value4 = pushRow
    local num4 = 30
    local tbl4 = { star = 3 }
    tbl4.value = self.petMap[3] or {}
    value4(num4, tbl4)
    local value5 = pushRow
    local num5 = 20
    local tbl5 = { star = 2 }
    tbl5.value = self.petMap[2] or {}
    value5(num5, tbl5)
    local value6 = pushRow
    local num6 = 10
    local tbl6 = { star = 1 }
    tbl6.value = self.petMap[1] or {}
    value6(num6, tbl6)
    table.sort(rows,
        function(a, b)
            return a.sortKey > b.sortKey
        end)
    return rows
end

local defaultLv = 1

function PetComposeProxy:GetPetAttr(classtype)
    return CommonFun.PetAttrShow(defaultLv, classtype)
end

function PetComposeProxy:GetAllPetsData()

end
