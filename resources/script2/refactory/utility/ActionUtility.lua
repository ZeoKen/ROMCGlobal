-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/ActionUtility.txt

ActionUtility = class("ActionUtility")
local nameHashMap = {}
local nameWithPrefixMap = {}
local nameWithSuffixMap = {}
local nameWithPrefixSuffixMap = {}
local NameSeparator = "_"
local tempArray = {}

local function _BuildName_1(name, prefix)
    local tempArray2 = tempArray
    tempArray2[1] = prefix
    tempArray2[2] = name
    return table.concat(tempArray2, NameSeparator, 1, 2)
end

local function _BuildName_2(name, suffix)
    local tempArray2 = tempArray
    tempArray2[1] = name
    tempArray2[2] = suffix
    return table.concat(tempArray2, NameSeparator, 1, 2)
end

local function _BuildName_3(name, prefix, suffix)
    local tempArray2 = tempArray
    tempArray2[1] = prefix
    tempArray2[2] = name
    tempArray2[3] = suffix
    return table.concat(tempArray2, NameSeparator, 1, 3)
end

function ActionUtility.GetNameHash(name)
    local nameHash = nameHashMap[name]
    if nil == nameHash then
        nameHash = Animator.StringToHash(name)
        nameHashMap[name] = nameHash
    end
    return nameHash
end

function ActionUtility.BuildName(name, prefix, suffix)
    if nil == prefix or nil == suffix then
        if nil == prefix then
            if nil == suffix then
                return name
            end
            local fullName2
            do
                local map = nameWithSuffixMap
                local info = map[name]
                if nil == info then
                    local fullName
                    info = {}
                    fullName = _BuildName_2(name, suffix)
                    info[suffix] = fullName
                    map[name] = info
                    return fullName
                end
                fullName2 = info[suffix]
                if nil == fullName2 then
                    fullName2 = _BuildName_2(name, suffix)
                    info[suffix] = fullName2
                end
            end
            return fullName2
        end
        local fullName2
        do
            local map = nameWithPrefixMap
            local info = map[name]
            if nil == info then
                local fullName
                info = {}
                fullName = _BuildName_1(name, prefix)
                info[prefix] = fullName
                map[name] = info
                return fullName
            end
            fullName2 = info[prefix]
            if nil == fullName2 then
                fullName2 = _BuildName_1(name, prefix)
                info[prefix] = fullName2
            end
        end
        return fullName2
    end
    local map = nameWithPrefixSuffixMap
    local info = map[name]
    if nil == info then
        local fullName
        do
            local subInfo = {}
            fullName = _BuildName_3(name, prefix, suffix)
            subInfo[suffix] = fullName
            info = {}
            info[prefix] = subInfo
            map[name] = info
        end
        return fullName
    end
    local subInfo = info[prefix]
    if nil == subInfo then
        subInfo = {}
        local fullName = _BuildName_3(name, prefix, suffix)
        subInfo[suffix] = fullName
        info[prefix] = subInfo
        return fullName
    end
    local fullName = subInfo[suffix]
    if nil == fullName then
        fullName = _BuildName_3(name, prefix, suffix)
        subInfo[suffix] = fullName
    end
    return fullName
end
