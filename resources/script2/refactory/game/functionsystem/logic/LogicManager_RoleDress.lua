-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/LogicManager_RoleDress.txt

LogicManager_RoleDress = class("LogicManager_RoleDress")
LogicManager_RoleDress.Priority = {
    Normal = 1,
    Friend = 2,
    Guild = 3,
    GroupTeam = 4,
    Team = 5,
    _Count = 5
}
local GetSystemMemorySize = ApplicationInfo.GetSystemMemorySize
local ScreenCountHighLM = 20
local ScreenCountMidLM = 10
local ScreenCountLowLM = 5
local ArrayPushBack = TableUtility.ArrayPushBack
local ArrayPopBack = TableUtility.ArrayPopBack
local ArrayRemove = TableUtility.ArrayRemove

local function FindHighAndLowPriorityCreature(creatures, highPriorityCreature, highPriority,
    lowPriorityCreature, lowPriority, enemyFirstPriority)
    local highIndex = 0
    local lowIndex = 0
    local creatureCount = #creatures
    local creature, priority, cellPriority = nil
    local firstCellPriority = 999999
    local lastCellPriority = 0
    local priorityCount = LogicManager_RoleDress.Priority._Count
    if enemyFirstPriority then
        if highPriority == 1 then
            highPriority = highPriority + priorityCount
        end
        if lowPriority == 1 then
            lowPriority = lowPriority + priorityCount
        end
    end
    if 0 < creatureCount then
        for i = 1, creatureCount do
            creature = creatures[i]
            priority = creature:GetDressPriority()
            cellPriority = creature:GetCellPriority()
            if not enemyFirstPriority or priority ~= 1 then
                if highPriority < priority then
                    highPriorityCreature = creature
                    highPriority = priority
                    firstCellPriority = cellPriority
                    highIndex = i
                elseif priority == highPriority and cellPriority < firstCellPriority then
                    highPriorityCreature = creature
                    highPriority = priority
                    firstCellPriority = cellPriority
                    highIndex = i
                end
                if priority < lowPriority then
                    lowPriorityCreature = creature
                    lowPriority = priority
                    lastCellPriority = cellPriority
                    lowIndex = i
                elseif priority == lowPriority and lastCellPriority < cellPriority then
                    lowPriorityCreature = creature
                    lowPriority = priority
                    lastCellPriority = cellPriority
                    lowIndex = i
                end
            else
                priority = priority + priorityCount
            end
        end
    end
    if not enemyFirstPriority then
        return highPriorityCreature, highPriority, highIndex, lowPriorityCreature, lowPriority, lowIndex
    end
    if priorityCount < highPriority then
        highPriority = highPriority - priorityCount
    end
    if priorityCount < lowPriority then
        lowPriority = lowPriority - priorityCount
    end
    return highPriorityCreature, highPriority, highIndex, lowPriorityCreature, lowPriority, lowIndex
end

local function FindHighPriorityCreature(creatures, highPriorityCreature, highPriority,
    enemyFirstPriority)
    local index = 0
    local creatureCount = #creatures
    local creature, priority, cellPriority = nil
    local firstCellPriority = 9999999
    local priorityCount = LogicManager_RoleDress.Priority._Count
    if enemyFirstPriority and highPriority == 1 then
        highPriority = highPriority + priorityCount
    end
    if 0 < creatureCount then
        for i = 1, creatureCount do
            creature = creatures[i]
            priority = creature:GetDressPriority()
            cellPriority = creature:GetCellPriority()
            if enemyFirstPriority and priority == 1 then
                priority = priority + priorityCount
            end
            if highPriority < priority then
                highPriorityCreature = creature
                highPriority = priority
                firstCellPriority = cellPriority
                index = i
            elseif priority == highPriority and cellPriority < firstCellPriority then
                highPriorityCreature = creature
                highPriority = priority
                firstCellPriority = cellPriority
                index = i
            end
        end
    end
    if enemyFirstPriority and priorityCount < highPriority then
        highPriority = highPriority - priorityCount
    end
    return highPriorityCreature, highPriority, index
end

function LogicManager_RoleDress:ctor()
    self.dressedCreatures = {}
    self.dressedCount = 0
    self.dressedEnemyCount = 0
    self.undressedCreatures = {}
    self.undressedCount = 0
    for i = 1, LogicManager_RoleDress.Priority._Count do
        self.dressedCreatures[i] = {}
        self.undressedCreatures[i] = {}
    end
    self.limitCount = 0
    self.dressDisable = false
    self.waitingDressedCreatures = {}
    self.waitingUndressedCreatures = {}
end

function LogicManager_RoleDress:Add(creature)
    if creature:IsDressEnable() then
        ArrayPushBack(self.waitingDressedCreatures, creature)
    else
        ArrayPushBack(self.waitingUndressedCreatures, creature)
    end
end

function LogicManager_RoleDress:Remove(creature)
    local priority = creature:GetDressPriority()
    if creature:IsDressEnable() then
        if 0 < self:RemoveFromDressedArray(creature, priority) then
            return
        end
        ArrayRemove(self.waitingDressedCreatures, creature)
    else
        if 0 < self:RemoveFromUndressedArray(creature, priority) then
            return
        end
        ArrayRemove(self.waitingUndressedCreatures, creature)
    end
end

function LogicManager_RoleDress:RefreshPriority(creature, oldPriority, newPriority)
    if oldPriority == newPriority then
        return
    end
    if creature:IsDressEnable() then
        if 0 < self:RemoveFromDressedArray(creature, oldPriority) then
            if oldPriority < newPriority then
                self:PushToDressedArray(creature, newPriority)
            else
                ArrayPushBack(self.waitingDressedCreatures, creature)
            end
        end
    elseif 0 < self:RemoveFromUndressedArray(creature, oldPriority) then
        if newPriority < oldPriority then
            self:PushToUndressedArray(creature, newPriority)
            ArrayPushBack(self.undressedCreatures[newPriority], creature)
        else
            ArrayPushBack(self.waitingUndressedCreatures, creature)
        end
    end
end

function LogicManager_RoleDress:SetLimitCount(count)
    count = self:UpdateLimitCount(count)
    if self.limitCount == count then
        return
    end
    self.limitCount = count
    redlog("LogicManager_RoleDress:SetLimitCount", count)
end

function LogicManager_RoleDress:UpdateLimitCount(count)
    if not (GetSystemMemorySize() <= 2048) then
        return count
    end
    local func = FunctionPerformanceSetting.Me()
    local setting = func:GetSetting()
    local screenCountLevel = func:GetScreenCountLevel(setting.screenCount)
    if screenCountLevel == EScreenCountLevel.High and setting.screenCount == count then
        return ScreenCountHighLM
    end
    if screenCountLevel == EScreenCountLevel.Mid and setting.screenCount == count then
        return ScreenCountMidLM
    end
    if screenCountLevel ~= EScreenCountLevel.Low or setting.screenCount ~= count then
        return count
    else
        return ScreenCountLowLM
    end
end

function LogicManager_RoleDress:GetLimitCount(count)
    return self.dressDisable and 0 or self.limitCount
end

function LogicManager_RoleDress:SetDressDisable(disable)
    self.dressDisable = disable
end

function LogicManager_RoleDress:Update(time, deltaTime)
    if self.dressedCount < self:GetLimitCount()
        and #self.waitingDressedCreatures <= 0
        and #self.waitingUndressedCreatures <= 0
        and self.undressedCount <= 0 then
        return
    end
    local highPriorityCreature = nil
    local highPriority = 0
    local highPriorityCreatureArray = nil
    local highPriorityIndex = 0
    local lowPriorityCreature = nil
    local lowPriority = 9999999
    local lowPriorityIndex = 0
    local enemyFirstPriority = self:ShouldDressEnemy()
    local creatures = self.waitingDressedCreatures
    highPriorityCreature, highPriority, highPriorityIndex, lowPriorityCreature, lowPriority, lowPriorityIndex = FindHighAndLowPriorityCreature(self.waitingDressedCreatures,
        highPriorityCreature, highPriority, lowPriorityCreature, lowPriority, enemyFirstPriority)
    if 0 < highPriorityIndex then
        highPriorityCreatureArray = self.waitingDressedCreatures
    end
    local newHighPriorityCreature, newHighPriority, newHighPriorityIndex = FindHighPriorityCreature(self.waitingUndressedCreatures,
        highPriorityCreature, highPriority, enemyFirstPriority)
    if 0 < newHighPriorityIndex then
        highPriorityCreatureArray = self.waitingUndressedCreatures
        highPriorityCreature = newHighPriorityCreature
        highPriority = newHighPriority
        highPriorityIndex = newHighPriorityIndex
    end
    if nil == highPriorityCreature or not self:_TryDress(highPriorityCreature, highPriority) then
        self:_TryDressOne()
    else
        table.remove(highPriorityCreatureArray, highPriorityIndex)
        if highPriorityCreature == lowPriorityCreature then
            lowPriorityCreature = nil
        end
    end
    if nil == lowPriorityCreature or not self:_TryUndress(lowPriorityCreature, lowPriority) then
        self:_TryUndressOne()
    else
        table.remove(self.waitingDressedCreatures, lowPriorityIndex)
    end
end

function LogicManager_RoleDress:_TryDress(creature, priority)
    if self.dressedCount < self:GetLimitCount() then
        self:PushToDressedArray(creature, priority)
        creature:SetDressEnable(true)
        return true
    end
    local startIndex = 1
    local endIndex = priority - 1
    local priorityCount = LogicManager_RoleDress.Priority._Count
    if self:ShouldDressEnemy() then
        startIndex = 2
        if priority == 1 then
            endIndex = priorityCount + 1
        end
    end
    for i = startIndex, endIndex do
        local priorityIndex = priorityCount < i and i - priorityCount or i
        local replacedCreature = self:PopFromDressedArray(priorityIndex)
        if replacedCreature ~= nil then
            self:PushToUndressedArray(replacedCreature, priorityIndex)
            replacedCreature:SetDressEnable(false)
            self:PushToDressedArray(creature, priority)
            creature:SetDressEnable(true)
            return true
        end
    end
    return false
end

function LogicManager_RoleDress:_TryUndress(creature, priority)
    if self.dressedCount < self:GetLimitCount() then
        return false
    end
    self:PushToUndressedArray(creature, priority)
    creature:SetDressEnable(false)
    return true
end

function LogicManager_RoleDress:_TryDressOne()
    if self.dressedCount >= self:GetLimitCount() then
        return false
    end
    local endIndex = 1
    if self:ShouldDressEnemy() then
        endIndex = 2
        local creature = self:PopFromUndressedArray(1)
        if creature ~= nil then
            self:PushToDressedArray(creature, 1)
            creature:SetDressEnable(true)
            return true
        end
    end
    for i = LogicManager_RoleDress.Priority._Count, endIndex, -1 do
        local creature = self:PopFromUndressedArray(i)
        if creature ~= nil then
            self:PushToDressedArray(creature, i)
            creature:SetDressEnable(true)
            return true
        end
    end
    return false
end

function LogicManager_RoleDress:_TryUndressOne()
    if self.dressedCount <= self:GetLimitCount() then
        return false
    end
    local startIndex = 1
    if self:ShouldDressEnemy() then
        startIndex = 2
    end
    for i = startIndex, LogicManager_RoleDress.Priority._Count do
        local creature = self:PopFromDressedArray(i)
        if creature ~= nil then
            self:PushToUndressedArray(creature, i)
            creature:SetDressEnable(false)
            return true
        end
    end
    return false
end

function LogicManager_RoleDress:PushToDressedArray(creature, priority)
    ArrayPushBack(self.dressedCreatures[priority], creature)
    self.dressedCount = self.dressedCount + 1
    if priority == 1 then
        self.dressedEnemyCount = self.dressedEnemyCount + 1
    end
end

function LogicManager_RoleDress:PopFromDressedArray(priority)
    local arr = self.dressedCreatures[priority]
    if not arr or #arr <= 0 then
        return nil
    end
    local creature = ArrayPopBack(arr)
    if not creature then
        return creature
    end
    self.dressedCount = self.dressedCount - 1
    if priority == 1 then
        self.dressedEnemyCount = self.dressedEnemyCount - 1
    end
    return creature
end

function LogicManager_RoleDress:RemoveFromDressedArray(creature, priority)
    local arr = self.dressedCreatures[priority]
    if not arr then
        return 0
    end
    local ret = ArrayRemove(arr, creature)
    if not (0 < ret) then
        return ret
    end
    self.dressedCount = self.dressedCount - 1
    if priority == 1 then
        self.dressedEnemyCount = self.dressedEnemyCount - 1
    end
    return ret
end

function LogicManager_RoleDress:PushToUndressedArray(creature, priority)
    ArrayPushBack(self.undressedCreatures[priority], creature)
    self.undressedCount = self.undressedCount + 1
end

function LogicManager_RoleDress:PopFromUndressedArray(priority)
    local arr = self.undressedCreatures[priority]
    if not arr or #arr <= 0 then
        return nil
    end
    local creature = ArrayPopBack(arr)
    if creature then
        self.undressedCount = self.undressedCount - 1
    end
    return creature
end

function LogicManager_RoleDress:RemoveFromUndressedArray(creature, priority)
    local arr = self.undressedCreatures[priority]
    if not arr then
        return 0
    end
    local ret = ArrayRemove(arr, creature)
    if 0 < ret then
        self.undressedCount = self.undressedCount - 1
    end
    return ret
end

local BalanceEnemyModelInMapIds = GameConfig
if not BalanceEnemyModelInMapIds then
    function LogicManager_RoleDress:ShouldDressEnemy()
        local curMapId = Game.MapManager:GetMapID()
        if not curMapId or not BalanceEnemyModelInMapIds or not BalanceEnemyModelInMapIds[curMapId] then
            return false
        end
        return self.dressedEnemyCount < math.floor(self.dressedCount / 2.0)
    end

    return
end
BalanceEnemyModelInMapIds = GameConfig.GVGConfig
if BalanceEnemyModelInMapIds then
    BalanceEnemyModelInMapIds = GameConfig.GVGConfig.BalanceEnemyModelInMapIds
end

function LogicManager_RoleDress:ShouldDressEnemy()
    local curMapId = Game.MapManager:GetMapID()
    if not curMapId or not BalanceEnemyModelInMapIds or not BalanceEnemyModelInMapIds[curMapId] then
        return false
    end
    return self.dressedEnemyCount < math.floor(self.dressedCount / 2.0)
end
