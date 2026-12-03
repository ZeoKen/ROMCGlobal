-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/prep/EquipMemoryProxy.txt

EquipMemoryProxy = class("EquipMemoryProxy", pm.Proxy)
EquipMemoryProxy.Instance = nil
EquipMemoryProxy.NAME = "EquipMemoryProxy"
autoImport("EquipMemoryData")
EquipMemoryProxy.SortValue = { attack = 1, defence = 2, special = 3, legend = 4 }
EquipMemoryProxy.EquipPosGroup = nil
EquipMemoryProxy.PosEnumItemID = { [1] = 4703, [2] = 4706, [3] = 4709, [4] = 4714 }
EquipMemoryProxy.PosEnumUpgradeItemID = { [1] = 4753, [2] = 4756, [3] = 4759, [4] = 4764 }

function EquipMemoryProxy.GetEquipPosGroupEnum(equipPos)
    if not Game or not Game.GetEquipPosGroupEnum then
        return nil
    else
        return Game.GetEquipPosGroupEnum(equipPos)
    end
end

function EquipMemoryProxy.GetSpecialEffectIds(equipPos)
    if not Game or not Game.GetSpecialEffectIds then
        return {}
    else
        return Game.GetSpecialEffectIds(equipPos)
    end
end

function EquipMemoryProxy.GetSpecialEffectIdsByEnum(groupEnum)
    if not Game or not Game.GetSpecialEffectIdsByEnum then
        return {}
    else
        return Game.GetSpecialEffectIdsByEnum(groupEnum)
    end
end

function EquipMemoryProxy.GetUpgradeSpecialEffectIdsByEnum(groupEnum)
    if not Game or not Game.GetUpgradeSpecialEffectIdsByEnum then
        return {}
    else
        return Game.GetUpgradeSpecialEffectIdsByEnum(groupEnum)
    end
end

function EquipMemoryProxy.GetUpgradeSpecialEffectIds(equipPos)
    if not Game or not Game.GetUpgradeSpecialEffectIds then
        return {}
    else
        return Game.GetUpgradeSpecialEffectIds(equipPos)
    end
end

function EquipMemoryProxy.InitEnumReferences()
    if Game and Game.EquipPosGroup then
        EquipMemoryProxy.EquipPosGroup = Game.EquipPosGroup
    end
end

function EquipMemoryProxy:ctor(proxyName, data)
    self.proxyName = proxyName or EquipMemoryProxy.NAME
    if EquipMemoryProxy.Instance == nil then
        EquipMemoryProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function EquipMemoryProxy:Init()
    self.equipPosData = {}
    EquipMemoryProxy.InitEnumReferences()
    self.balanceMemorys = {}
end

function EquipMemoryProxy:RecvUpdateMemoryPosItemCmd(data)
    local pos = data.pos
    TableUtility.TableClear(self.equipPosData)
    if not pos or not (0 < #pos) then
        return
    end
    for i = 1, #pos do
        local single = pos[i]
        local _equipPos = single.pos
        local itemid = single.memory.itemid
        if itemid and itemid ~= 0 then
            local memoryData = EquipMemoryData.new(_equipPos)
            memoryData:SetMyServerData(single.memory)
            self.equipPosData[_equipPos] = memoryData
        end
    end
end

function EquipMemoryProxy:GetTotalEquipMemoryLevels(fullfire)
    local memoryLevels = {}

    local function addMemoryLevel(attrid, excess_level)
        if not attrid or attrid == 0 then
            return
        end
        local stage = excess_level or 0
        if not memoryLevels[attrid] then
            memoryLevels[attrid] = {}
        end
        memoryLevels[attrid][stage] = (memoryLevels[attrid][stage] or 0) + 1
    end

    local function processMemoryAttrs(posData)
        if not posData then
            return
        end
        local attrs = posData.memoryAttrs or {}
        for i = 1, #attrs do
            local attrData = attrs[i]
            if attrData and attrData.id then
                addMemoryLevel(attrData.id, attrData.excess_level or 0)
            end
        end
    end

    if fullfire then
        for i = 1, 12 do
            local roleEquip = BagProxy.Instance:GetEquipBySite(i)
            local posData = self:GetPosData(i, true)
            if not roleEquip or not posData then
                local posEnum = EquipMemoryProxy.GetEquipPosGroupEnum(i)
                local balanceMemory = self:GetBalanceMemory(posEnum)
                addMemoryLevel(balanceMemory, 0)
                local upgradeMemory = self:GetUpgradeMemory(posEnum)
                addMemoryLevel(upgradeMemory, 0)
            else
                processMemoryAttrs(posData)
            end
        end
    else
        for _pos, _memoryData in pairs(self.equipPosData) do
            local roleEquip = BagProxy.Instance:GetEquipBySite(_pos)
            if roleEquip then
                processMemoryAttrs(self:GetPosData(_pos, false))
            end
        end
    end
    return memoryLevels
end

function EquipMemoryProxy:GetPosData(pos, fullFire)
    if not self.equipPosData or not self.equipPosData[pos] then
        return
    end
    if not fullFire then
        return self.equipPosData[pos]:Clone()
    end
    local baseMemoryData = self.equipPosData[pos]:Clone()
    baseMemoryData.level = baseMemoryData.maxLevel
    local posEnum = EquipMemoryProxy.GetEquipPosGroupEnum(pos)
    local balanceMemory = self:GetBalanceMemory(posEnum)
    if balanceMemory and balanceMemory ~= 0 then
        local memoryAttrs = baseMemoryData.memoryAttrs
        if memoryAttrs then
            if #memoryAttrs < 3 then
                table.insert(memoryAttrs, { id = balanceMemory, level = 1 })
            else
                memoryAttrs[3].id = balanceMemory
                memoryAttrs[3].level = 1
            end
        else
            baseMemoryData.memoryAttrs = { { id = balanceMemory, level = 1 } }
        end
    end
    local upgradeMemory = self:GetUpgradeMemory(posEnum)
    if upgradeMemory and upgradeMemory ~= 0 then
        local memoryAttrs = baseMemoryData.memoryAttrs
        if memoryAttrs then
            while #memoryAttrs < 4 do
                table.insert(memoryAttrs, { id = 0, level = 1 })
            end
            memoryAttrs[4].id = upgradeMemory
            memoryAttrs[4].level = 1
        else
            local memoryAttrs2 = {}
            local tbl = { id = 0, level = 1 }
            local tbl2 = { id = 0, level = 1 }
            local tbl3 = {}
            tbl3.id = balanceMemory or 0
            tbl3.level = 1
            memoryAttrs2[1] = tbl
            memoryAttrs2[2] = tbl2
            memoryAttrs2[3] = tbl3
            memoryAttrs2[4] = { id = upgradeMemory, level = 1 }
            baseMemoryData.memoryAttrs = memoryAttrs2
        end
    end
    if upgradeMemory and upgradeMemory ~= 0 then
        local upgradeItemId = EquipMemoryProxy.PosEnumUpgradeItemID[posEnum]
        if upgradeItemId then
            baseMemoryData.staticId = upgradeItemId
            local upgradeStaticData = Table_ItemMemory[upgradeItemId]
            if upgradeStaticData then
                baseMemoryData.maxLevel = upgradeStaticData.MaxLevel or baseMemoryData.maxLevel
                local randomAttrLv = upgradeStaticData.RandomAttr
                if randomAttrLv then
                    local _attrCount = 0
                    for _stepLv, _ in pairs(randomAttrLv) do
                        _attrCount = _attrCount + 1
                    end
                    baseMemoryData.maxAttrCount = _attrCount
                end
            end
        end
    end
    local attrs = baseMemoryData.memoryAttrs
    if not attrs or not (4 < #attrs) then
        return baseMemoryData
    end
    while 4 < #attrs do
        table.remove(attrs)
    end
    return baseMemoryData
end

function EquipMemoryProxy.DebugPrintSpecialEffectMap()
    if not Game or not Game.EquipMemorySpecialEffectMap or not Game.EquipPosGroup then
        print("=== 特殊效果映射表未初始化 ===")
        return
    end
    print("=== 特殊效果映射表 ===")
    local enumNames = {
        [Game.EquipPosGroup.WEAPON] = "WEAPON{5,6,7}",
        [Game.EquipPosGroup.ARMOR] = "ARMOR{2,3,4}",
        [Game.EquipPosGroup.ACCESSORY] = "ACCESSORY{8,9,10}",
        [Game.EquipPosGroup.SPECIAL] = "SPECIAL{1,11,12}"
    }
    for groupEnum, memoryIds in pairs(Game.EquipMemorySpecialEffectMap) do
        local groupName = enumNames[groupEnum] or "未知组(" .. groupEnum .. ")"
        print(string.format("装备位置组 [%s] 的特殊效果ID: %s", groupName,
            table.concat(memoryIds, ",")))
    end
end

function EquipMemoryProxy:RecvBalanceModeMemoryUpdateItemCmd(data)
    local balanceMemorys = data.balance_memory
    if not balanceMemorys or not (0 < #balanceMemorys) then
        return
    end
    for i = 1, #balanceMemorys do
        local balanceMemory = balanceMemorys[i]
        local pos = balanceMemory.pos
        local effects = balanceMemory.effects
        local posEnum = EquipMemoryProxy.GetEquipPosGroupEnum(pos)
        if not self.balanceMemorys[posEnum] then
            self.balanceMemorys[posEnum] = {}
        end
        for j = 1, #effects do
            local index = effects[j].index
            local effectid = effects[j].effect_id
            if index == 2 then
                self.balanceMemorys[posEnum][2] = effectid
            elseif index == 3 then
                self.balanceMemorys[posEnum][3] = effectid
            end
        end
    end
end

function EquipMemoryProxy:GetBalanceMemory(posEnum, index)
    if not self.balanceMemorys or not self.balanceMemorys[posEnum] then
        return
    end
    if index then
        return self.balanceMemorys[posEnum][index]
    else
        return self.balanceMemorys[posEnum][2]
    end
end

function EquipMemoryProxy:GetUpgradeMemory(posEnum)
    return self:GetBalanceMemory(posEnum, 3)
end
