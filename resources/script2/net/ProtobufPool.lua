-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/ProtobufPool.txt

ProtobufPool = {}
local ArrayPopBack = TableUtility.ArrayPopBack
local ArrayPushBack = TableUtility.ArrayPushBack
local pool = {}
local poolNum = 100

function ProtobufPool.Get(pb_class)
    local dataPool = pool[pb_class]
    if dataPool == nil then
        return pb_class()
    end
    local data = ArrayPopBack(dataPool)
    if data == nil then
        return pb_class()
    else
        return data
    end
end

function ProtobufPool.GetArray(arrayIndex)
    local dataPool = pool[arrayIndex]
    if dataPool == nil then
        return nil
    end
    local data = ArrayPopBack(dataPool)
    if data == nil then
        return nil
    else
        return data
    end
end

function ProtobufPool.Add(pb_class, data, num)
    if not num then
        num = poolNum
    end
    local dataPool = pool[pb_class]
    if dataPool == nil then
        dataPool = {}
        pool[pb_class] = dataPool
        ArrayPushBack(dataPool, data)
        return
    end
    if num <= #dataPool then
        return
    end
    ArrayPushBack(dataPool, data)
end

if not ApplicationInfo then
    autoImport("ApplicationInfo")
end
local pb_tag = nil
local _unUsedPool = {}
local _usedPool = {}

function ProtobufPool.GetCbOut()
    if NetProtocol.CachingSomeReceives == true then
        return {}
    end
    local t = nil
    if 0 < #_unUsedPool then
        t = table.remove(_unUsedPool)
    else
        t = {}
    end
    local cellPool = _usedPool[pb_tag]
    if cellPool == nil then
        cellPool = {}
        _usedPool[pb_tag] = cellPool
    end
    table.insert(cellPool, t)
    return t
end

function ProtobufPool.GetPbOut(key)
    pb_tag = key
    local cellPool = _usedPool[pb_tag]
    if not cellPool then
        return ProtobufPool.GetCbOut()
    end
    for i = #cellPool, 1, -1 do
        local t = cellPool[i]
        cellPool[i] = nil
        setmetatable(t, nil)
        for k, _ in pairs(t) do
            t[k] = nil
        end
        table.insert(_unUsedPool, t)
    end
    return ProtobufPool.GetCbOut()
end
