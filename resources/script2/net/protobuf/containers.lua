-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/containers.txt

local setmetatable2 = setmetatable
local table2 = table
local rawset2 = rawset
local tostring2 = tostring
local error2 = error
local errorLog2 = errorLog
local ProtobufPool2 = ProtobufPool
local ProtobufPool_Get = ProtobufPool2.Get
local ProtobufPool_GetArray = ProtobufPool2.GetArray
local LogUtility2 = LogUtility
module("containers")
local _RCFC_meta = {
    add = function(self)
        local value = ProtobufPool_Get(self._message_descriptor._concrete_class)
        local listener = self._listener
        rawset2(self, #self + 1, value)
        value:_SetListener(listener)
        if listener.dirty == false then
            listener:Modified()
        end
        return value
    end,
    remove = function(self, key)
        local listener = self._listener
        table2.remove(self, key)
        listener:Modified()
    end,
    __newindex = function(self, key, value)
        if not self._isActive then
            LogUtility2.Info("<color=red>放回池子的pb array 被人持有引用并调用</color>")
            errorLog2("放回池子的pb array 被人持有引用并调用")
        end
        local listener = self._listener
        rawset2(self, #self + 1, value)
        value:_SetListener(listener)
        if listener.dirty == false then
            listener:Modified()
        end
        return value
    end
}
_RCFC_meta.__index = _RCFC_meta

function RepeatedCompositeFieldContainer(listener, message_descriptor)
    local array = ProtobufPool_GetArray(1)
    if array == nil then
        local o = {
            _isActive = true,
            _listener = listener,
            _message_descriptor = message_descriptor
        }
        return setmetatable2(o, _RCFC_meta)
    end
    array._isActive = true
    array._listener = listener
    array._message_descriptor = message_descriptor
    return array
end

local _RSFC_meta = {
    append = function(self, value)
        self._type_checker(value)
        rawset2(self, #self + 1, value)
        self._listener:Modified()
    end,
    remove = function(self, key)
        table2.remove(self, key)
        self._listener:Modified()
    end,
    __newindex = function(self, key, value)
        self._type_checker(value)
        rawset2(self, #self + 1, value)
        self._listener:Modified()
        return value
    end
}
_RSFC_meta.__index = _RSFC_meta

function RepeatedScalarFieldContainer(listener, type_checker)
    local o = {}
    o._listener = listener
    o._type_checker = type_checker
    return setmetatable2(o, _RSFC_meta)
end
