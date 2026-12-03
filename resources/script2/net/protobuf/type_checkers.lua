-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/Protobuf/type_checkers.txt

local type2 = type
local error2 = error
local string2 = string
local print2 = print
module("type_checkers")

function TypeChecker(acceptable_types)
    local acceptable_types2 = acceptable_types
    return function(proposed_value)
        local t = type2(proposed_value)
        if acceptable_types2[type2(proposed_value)] == nil then
            error2(string2.format("%s has type %s, but expected one of: %s", proposed_value,
                type2(proposed_value), acceptable_types2))
        end
    end
end

function Int32ValueChecker()
    local _MIN = -2147483648
    local _MAX = 2147483647
    return function(proposed_value)
        if type2(proposed_value) ~= "number" then
            error2(string2.format("%s has type %s, but expected one of: number", proposed_value,
                type2(proposed_value)))
        end
        if proposed_value < _MIN or _MAX < proposed_value then
            error2("Value out of range: " .. proposed_value)
        end
    end
end

function Int64ValueChecker()
    local _MIN = -562949953421312
    local _MAX = 562949953421312
    return function(proposed_value)
        if type2(proposed_value) ~= "number" then
            error2(string2.format("%s has type %s, but expected one of: number", proposed_value,
                type2(proposed_value)))
        end
        if proposed_value < _MIN or _MAX < proposed_value then
            error2("Value out of range: " .. proposed_value)
        end
    end
end

function Uint32ValueChecker(IntValueChecker)
    local _MIN = 0
    local _MAX = 4294967295
    return function(proposed_value)
        if type2(proposed_value) ~= "number" then
            error2(string2.format("%s has type %s, but expected one of: number", proposed_value,
                type2(proposed_value)))
        end
        if proposed_value < _MIN or _MAX < proposed_value then
            error2("Value out of range: " .. proposed_value)
        end
    end
end

function Uint64ValueChecker(IntValueChecker)
    local _MIN = 0
    local _MAX = 9223372036854775807
    return function(proposed_value)
        if type2(proposed_value) ~= "number" then
            error2(string2.format("%s has type %s, but expected one of: number", proposed_value,
                type2(proposed_value)))
        end
        if proposed_value < _MIN or _MAX < proposed_value then
            error2("Value out of range: " .. proposed_value)
        end
    end
end

function UnicodeValueChecker()
    return function(proposed_value)
        if type2(proposed_value) ~= "string" then
            error2(string2.format("%s has type %s, but expected one of: string", proposed_value,
                type2(proposed_value)))
        end
    end
end
