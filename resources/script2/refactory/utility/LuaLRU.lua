-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/LuaLRU.txt

local ArrayPushBack = TableUtility.ArrayPushBack
local ArrayPopBack = TableUtility.ArrayPopBack
local ArrayFindIndex = TableUtility.ArrayFindIndex
local ArrayRemove = TableUtility.ArrayRemove
local tableRemove = table.remove
local CreateArray = ReusableTable.CreateArray
local DestroyAndClearArray = ReusableTable.DestroyAndClearArray
LuaLRUKeyTable = class("LuaLRUKeyTable")
local FAST_MODE = GAME_FAST_MODE

function LuaLRUKeyTable:ctor(key_limit, container_limit)
    self[1] = key_limit
    self[2] = container_limit
    self[3] = {}
    self[4] = {}
end

local function MoveElementToLast(array, element)
    local count = #array
    if array[count] == element then
        return
    end
    for i = count - 1, 1, -1 do
        if array[i] == element then
            tableRemove(array, i)
            array[count] = element
            return
        end
    end
end

function LuaLRUKeyTable:Add(key, obj)
    local array = self[4][key]
    local removed, removes = nil
    if array == nil then
        array = CreateArray()
        self[4][key] = array
        self[3][#self[3] + 1] = key
        if #self[3] > self[1] and self[1] ~= 0 then
            local result, result2 = self:RemoveByKey(self[3][1])
            removes = result2
        end
    elseif self[1] ~= 0 then
        MoveElementToLast(self[3], key)
    end
    if #array >= self[2] then
        return false, nil
    end
    if FAST_MODE or ArrayFindIndex(array, obj) == 0 then
        ArrayPushBack(array, obj)
        return true, removes
    end
    LogUtility.ErrorFormat("LuaLRUKeyTable already has this obj {0} {1}", tostring(key),
        tostring(obj))
end

function LuaLRUKeyTable:RemoveByKey(key)
    local array = self[4][key]
    if array then
        ArrayRemove(self[3], key)
        self[4][key] = nil
        return true, array
    else
        return false, nil
    end
end

function LuaLRUKeyTable:TryGetValue(key)
    local array = self[4][key]
    if not array then
        return
    end
    if self[1] ~= 0 then
        MoveElementToLast(self[3], key)
    end
    local element = ArrayPopBack(array)
    if #array ~= 0 then
        return element
    end
    do
        local removed, removes = self:RemoveByKey(key)
        if removes ~= nil then
            DestroyAndClearArray(removes)
        end
    end
    return element
end

function LuaLRUKeyTable:TryGetValueNoRemove(key)
    local array = self[4][key]
    if not array then
        return
    end
    if self[1] ~= 0 then
        MoveElementToLast(self[3], key)
    end
    if 0 < #array then
        return array[#array]
    else
        return nil
    end
end

function LuaLRUKeyTable:GetKeyCount()
    return #self[3]
end

function LuaLRUKeyTable:GetElementCountByKey(key)
    local array = self[4][key]
    if array then
        return #array
    else
        return 0
    end
end

function LuaLRUKeyTable:KeyIsFull()
    return #self[3] >= self[1] and self[1] ~= 0
end

function LuaLRUKeyTable:GetKeyLimit()
    return self[1]
end

function LuaLRUKeyTable:ElementsFull(key)
    local array = self[4][key]
    if not array then
        return false
    end
    return #array >= self[2]
end

function LuaLRUKeyTable:Clear()
    TableUtility.ArrayClear(self[3])
    TableUtility.TableClear(self[4])
end

SimpleLuaLRU = class("LuaSimpleLuaLRULRU")

function SimpleLuaLRU:ctor(capacity)
    self[1] = capacity
    self[2] = {}
end

function SimpleLuaLRU:GetObjs()
    return self[2]
end

function SimpleLuaLRU:Add(obj)
    local newAdd = nil
    if obj == nil then
        return nil, newAdd
    end
    local array = self[2]
    local index = ArrayFindIndex(array, obj)
    newAdd = index == 0
    if not newAdd then
        tableRemove(array, index)
        array[#array + 1] = obj
        return nil, newAdd
    end
    local count = #array
    array[#array + 1] = obj
    if count == self[1] then
        return tableRemove(array, 1), newAdd
    else
        return nil, newAdd
    end
end

function SimpleLuaLRU:Remove(obj)
    if obj == nil then
        return
    end
    return ArrayRemove(self[2], obj) ~= 0
end

function SimpleLuaLRU:Dispose(removeCb)
    local item = self[2]
    local rmObj = nil
    for i = 1, #item do
        rmObj = tableRemove(item, 1)
        if removeCb then
            removeCb(rmObj)
        end
    end
    self[1] = nil
    self[2] = nil
end
