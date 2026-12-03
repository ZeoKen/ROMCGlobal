-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/json/json.txt

local math = require("math")
local string = require("string")
local table = require("table")
local base = _G
module("json")
local decode_scanArray, decode_scanComment, decode_scanConstant, decode_scanNumber, decode_scanObject, decode_scanString, decode_scanWhitespace, encodeString, isArray, isEncodable = nil

function encode(v)
    if v == nil then
        return "null"
    end
    local vtype = base.type(v)
    if vtype == "string" then
        return '"' .. encodeString(v) .. '"'
    end
    if vtype == "number" or vtype == "boolean" then
        return base.tostring(v)
    end
    if vtype == "table" then
        local rval = {}
        local bArray, maxCount = isArray(v)
        if bArray then
            for i = 1, maxCount do
                table.insert(rval, encode(v[i]))
            end
        else
            for i, j in base.pairs(v) do
                if isEncodable(i) and isEncodable(j) then
                    table.insert(rval, '"' .. encodeString(i) .. '":' .. encode(j))
                end
            end
        end
        if bArray then
            return "[" .. table.concat(rval, ",") .. "]"
        else
            return "{" .. table.concat(rval, ",") .. "}"
        end
    elseif vtype ~= "function" or v ~= null then
        base.assert(false,
            "encode attempt to encode unsupported type " .. vtype .. ":" .. base.tostring(v))
        return
    else
        return "null"
    end
end

function decode(s, startPos)
    if not startPos or not startPos then
        startPos = 1
    end
    startPos = decode_scanWhitespace(s, startPos)
    base.assert(startPos <= string.len(s),
        "Unterminated JSON encoded object found at position in [" .. s .. "]")
    local curChar = string.sub(s, startPos, startPos)
    if curChar == "{" then
        return decode_scanObject(s, startPos)
    end
    if curChar == "[" then
        return decode_scanArray(s, startPos)
    end
    if string.find("+-0123456789.e", curChar, 1, true) then
        return decode_scanNumber(s, startPos)
    end
    if curChar == '"' or curChar == "'" then
        return decode_scanString(s, startPos)
    end
    if string.sub(s, startPos, startPos + 1) == "/*" then
        return decode(s, decode_scanComment(s, startPos))
    else
        return decode_scanConstant(s, startPos)
    end
end

function null()
    return null
end

decode_scanArray = function(s, startPos)
    local array = {}
    local stringLen = string.len(s)
    base.assert(string.sub(s, startPos, startPos) == "[",
        "decode_scanArray called but array does not start at position " .. startPos
            .. [[ in string:
]]
            .. s)
    startPos = startPos + 1
    repeat
        startPos = decode_scanWhitespace(s, startPos)
        base.assert(startPos <= stringLen, "JSON String ended unexpectedly scanning array.")
        local curChar = string.sub(s, startPos, startPos)
        if curChar == "]" then
            return array, startPos + 1
        end
        if curChar == "," then
            startPos = decode_scanWhitespace(s, startPos + 1)
        end
        base.assert(startPos <= stringLen, "JSON String ended unexpectedly scanning array.")
        object, startPos = decode(s, startPos)
        table.insert(array, object)
    until false
end
decode_scanComment = function(s, startPos)
    base.assert(string.sub(s, startPos, startPos + 1) == "/*",
        "decode_scanComment called but comment does not start at position " .. startPos)
    local endPos = string.find(s, "*/", startPos + 2)
    base.assert(endPos ~= nil, "Unterminated comment in string at " .. startPos)
    return endPos + 2
end
decode_scanConstant = function(s, startPos)
    local consts = { ["true"] = true, ["false"] = false, null = nil }
    local constNames = { "true", "false", "null" }
    for i, k in base.pairs(constNames) do
        if string.sub(s, startPos, startPos + string.len(k) - 1) == k then
            return consts[k], startPos + string.len(k)
        end
    end
    base.assert(nil,
        "Failed to scan constant from string " .. s .. " at starting position " .. startPos)
end
decode_scanNumber = function(s, startPos)
    local endPos = startPos + 1
    local stringLen = string.len(s)
    local acceptableChars = "+-0123456789.e"
    while not (not string.find(acceptableChars, string.sub(s, endPos, endPos), 1, true)
        or not (endPos <= stringLen)) do
        endPos = endPos + 1
    end
    local stringValue = "return " .. string.sub(s, startPos, endPos - 1)
    local stringEval = base.loadstring(stringValue)
    base.assert(stringEval,
        "Failed to scan number [ " .. stringValue .. "] in JSON string at position " .. startPos
            .. " : " .. endPos)
    return stringEval(), endPos
end
decode_scanObject = function(s, startPos)
    local object = {}
    local stringLen = string.len(s)
    local key, value = nil
    base.assert(string.sub(s, startPos, startPos) == "{",
        "decode_scanObject called but object does not start at position " .. startPos
            .. [[ in string:
]]
            .. s)
    startPos = startPos + 1
    repeat
        startPos = decode_scanWhitespace(s, startPos)
        base.assert(startPos <= stringLen, "JSON string ended unexpectedly while scanning object.")
        local curChar = string.sub(s, startPos, startPos)
        if curChar == "}" then
            return object, startPos + 1
        end
        if curChar == "," then
            startPos = decode_scanWhitespace(s, startPos + 1)
        end
        base.assert(startPos <= stringLen, "JSON string ended unexpectedly scanning object.")
        key, startPos = decode(s, startPos)
        base.assert(startPos <= stringLen,
            "JSON string ended unexpectedly searching for value of key " .. key)
        startPos = decode_scanWhitespace(s, startPos)
        base.assert(startPos <= stringLen,
            "JSON string ended unexpectedly searching for value of key " .. key)
        base.assert(string.sub(s, startPos, startPos) == ":",
            "JSON object key-value assignment mal-formed at " .. startPos)
        startPos = decode_scanWhitespace(s, startPos + 1)
        base.assert(startPos <= stringLen,
            "JSON string ended unexpectedly searching for value of key " .. key)
        value, startPos = decode(s, startPos)
        object[key] = value
    until false
end
decode_scanString = function(s, startPos)
    base.assert(startPos, "decode_scanString(..) called without start position")
    local startChar = string.sub(s, startPos, startPos)
    base.assert(startChar == "'" or startChar == '"', "decode_scanString called for a non-string")
    local escaped = false
    local endPos = startPos + 1
    local bEnded = false
    local stringLen = string.len(s)
    repeat
        local curChar = string.sub(s, endPos, endPos)
        if escaped then
            escaped = false
        elseif curChar == "\\" then
            escaped = true
        else
            bEnded = curChar == startChar
        end
        endPos = endPos + 1
        base.assert(endPos <= stringLen + 1,
            "String decoding failed: unterminated string at position " .. endPos)
    until bEnded
    local stringValue = "return " .. string.sub(s, startPos, endPos - 1)
    local stringEval = base.loadstring(stringValue)
    base.assert(stringEval,
        "Failed to load string [ " .. stringValue .. "] in JSON4Lua.decode_scanString at position "
            .. startPos .. " : " .. endPos)
    return stringEval(), endPos
end
decode_scanWhitespace = function(s, startPos)
    local whitespace = " \n\r\t"
    local stringLen = string.len(s)
    while not (not string.find(whitespace, string.sub(s, startPos, startPos), 1, true)
        or not (startPos <= stringLen)) do
        startPos = startPos + 1
    end
    return startPos
end
encodeString = function(s)
    s = string.gsub(s, "\\", "\\\\")
    s = string.gsub(s, '"', '\\"')
    s = string.gsub(s, "'", "\\'")
    s = string.gsub(s, "\n", "\\n")
    s = string.gsub(s, "\t", "\\t")
    return s
end
isArray = function(t)
    local maxIndex = 0
    for k, v in base.pairs(t) do
        if base.type(k) ~= "number" or math.floor(k) ~= k or not (1 <= k) then
            if k == "n" then
                if v ~= table.getn(t) then
                    return false
                end
            elseif isEncodable(v) then
                return false
            end
        else
            if not isEncodable(v) then
                return false
            end
            maxIndex = math.max(maxIndex, k)
        end
    end
    return true, maxIndex
end
isEncodable = function(o)
    local t = base.type(o)
    return t == "string"
        or t == "boolean"
        or t == "number"
        or t == "nil"
        or t == "table"
        or t == "function" and o == null
end
