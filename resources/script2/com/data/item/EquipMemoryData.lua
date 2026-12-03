-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Item/EquipMemoryData.txt

EquipMemoryData = class("EquipMemoryData")

function EquipMemoryData:ctor(guid, serverData)
    if not guid or guid == "" then
        self.memoryAttrs = {}
        self.previewAttrs = {}
        return
    end
    self.itemGuid = guid or nil
    self.memoryAttrs = {}
    self.previewAttrs = {}
end

function EquipMemoryData:SetMyServerData(serverData)
    self.staticId = serverData.itemid
    self.level = serverData.lv
    local staticData = Table_ItemMemory[self.staticId]
    if not staticData then
        redlog("记忆载体错误", self.staticId)
        return
    end
    self.maxLevel = staticData.MaxLevel
    local randomAttrLv = staticData and staticData.RandomAttr
    local _attrCount = 0
    for _stepLv, _ in pairs(randomAttrLv) do
        _attrCount = _attrCount + 1
    end
    self.maxAttrCount = _attrCount
    TableUtility.TableClear(self.memoryAttrs)
    TableUtility.TableClear(self.previewAttrs)
    local effects = serverData.effects or {}
    local totalExcessLv = 0
    for i = 1, #effects do
        local _singleAttr = effects[i]
        local value = {
            id = _singleAttr.id,
            level = _singleAttr.level,
            wax_level = _singleAttr.wax_level
        }
        value.excess_level = _singleAttr.excess_level or 0
        totalExcessLv = totalExcessLv + value.excess_level
        value.previewid = {}
        TableUtility.ArrayShallowCopy(value.previewid, _singleAttr.previewid)
        local debugStr = string.format("装备记忆词条数据 id:%s， level:%s, wax_level: %s, excess_level: %s ",
            value.id, value.level, value.wax_level, value.excess_level)
        if value.previewid and 0 < #value.previewid then
            debugStr = debugStr .. string.format(" 预览词条数量  %s 条", #value.previewid)
        end
        table.insert(self.memoryAttrs, value)
    end
    self.excess_lv = totalExcessLv
end

function EquipMemoryData:HasCacheRefreshAttr()
    local hasCache = false
    local cacheIndex = 0
    if not self.memoryAttrs or not (0 < #self.memoryAttrs) then
        return hasCache, cacheIndex
    end
    for i = 1, #self.memoryAttrs do
        if self.memoryAttrs[i].previewid and 0 < #self.memoryAttrs[i].previewid then
            hasCache = true
            cacheIndex = i
            break
        end
    end
    return hasCache, cacheIndex
end

function EquipMemoryData:CheckHasPreviewAttr(index)
    return not (not self.memoryAttrs
        or not self.memoryAttrs[index]
        or not self.memoryAttrs[index].previewid
        or not (0 < #self.memoryAttrs[index].previewid))
end

function EquipMemoryData:IsRandomResult()
    if not self.memoryAttrs or not self.memoryAttrs[3] then
        return false
    end
    local previewids = self.memoryAttrs[3].previewid
    return not (not previewids or #previewids ~= 1)
end

function EquipMemoryData:IsHighValue()
    local isHighValue = false
    local staticData = Table_Item[self.staticId]
    if staticData and 4 <= staticData.Quality then
        isHighValue = true
    end
    if isHighValue or not self.memoryAttrs or not (0 < #self.memoryAttrs) then
        return isHighValue
    end
    local effectType
    for i = 1, #self.memoryAttrs do
        local attrId = self.memoryAttrs[i].id
        if attrId
            and Game.ItemMemoryEffect
            and Game.ItemMemoryEffect[attrId]
            and effectType == "special" then
            isHighValue = true
            break
        end
    end
    return isHighValue
end

function EquipMemoryData:GetValuePower()
    local finalValue = 0
    local staticData = Table_Item[self.staticId]
    if self.level and 0 < self.level then
        finalValue = finalValue + self.level * 100
    end
    if self.excess_lv and 0 < self.excess_lv then
        finalValue = finalValue + self.excess_lv * 10
    end
    if staticData and staticData.Quality then
        finalValue = finalValue + staticData.Quality * 1000
    end
    if not self.memoryAttrs or not (0 < #self.memoryAttrs) then
        return finalValue
    end
    local effectType
    for i = 1, #self.memoryAttrs do
        local attrId = self.memoryAttrs[i].id
        if attrId
            and Game.ItemMemoryEffect
            and Game.ItemMemoryEffect[attrId]
            and effectType == "special" then
            finalValue = finalValue + 10000
        end
    end
    return finalValue
end

function EquipMemoryData:GetWaxCount()
    local count = 0
    if not self.memoryAttrs or not (0 < #self.memoryAttrs) then
        return count
    end
    for i = 1, #self.memoryAttrs do
        if self.memoryAttrs[i].wax_level and 0 < self.memoryAttrs[i].wax_level then
            count = count + 1
        end
    end
    return count
end

function EquipMemoryData:GetAttrID(index)
    if self.memoryAttrs[index] then
        return self.memoryAttrs[index].id
    else
        return 0
    end
end

function EquipMemoryData:CheckCanAdvance()
    local staticData = Table_ItemMemory[self.staticId]
    if not staticData then
        return false
    end
    local upgradeID = staticData.UpgradeID
    return upgradeID ~= nil
end

function EquipMemoryData:Clone()
    local equipMemoryData = EquipMemoryData.new(self.itemGuid)
    equipMemoryData.staticId = self.staticId
    equipMemoryData.level = self.level
    equipMemoryData.maxLevel = self.maxLevel
    equipMemoryData.maxAttrCount = self.maxAttrCount
    local totalExcessLv = 0
    for i = 1, #self.memoryAttrs do
        local _singleAttrData = {}
        local _singleAttr = self.memoryAttrs[i]
        local tbl = {
            id = _singleAttr.id,
            level = _singleAttr.level,
            wax_level = _singleAttr.wax_level
        }
        tbl.excess_level = _singleAttr.excess_level or 0
        totalExcessLv = totalExcessLv + tbl.excess_level
        tbl.previewid = {}
        TableUtility.ArrayShallowCopy(tbl.previewid, _singleAttr.previewid)
        equipMemoryData.memoryAttrs[i] = tbl
    end
    equipMemoryData.excess_lv = totalExcessLv
    return equipMemoryData
end
