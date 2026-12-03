-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/GamePhotoUtil/StringUtility.txt

StringUtility = {}

function StringUtility.Split(str, character)
    local retValue = {}
    string.gsub(str, "[^" .. character .. "]+",
        function(x)
            table.insert(retValue, x)
        end)
    return retValue
end
