-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/CullingIDUtility.txt

CullingIDUtility = class("CullingIDUtility")
local maxID = 1500
local startID = 1
local usedFlags = {}
for i = 1, maxID do
    usedFlags[i] = false
end

function CullingIDUtility.GetID()
    local i = startID
    for j = 1, maxID do
        if maxID <= i then
            i = 1
        end
        if usedFlags[i] == false then
            usedFlags[i] = true
            startID = i + 1
            break
        end
        if maxID <= j then
            errorLog("CullingIDUtility - 有效的cullingID已被用完，请扩大id池子")
            i = 0
        else
            i = i + 1
        end
    end
    return i
end

function CullingIDUtility.ClearID(i)
    if i == nil or not usedFlags[i] then
        return
    end
    usedFlags[i] = false
    startID = i
    if maxID <= i then
        startID = 1
    end
end
