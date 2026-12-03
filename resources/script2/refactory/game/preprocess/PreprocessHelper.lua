-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/Preprocess/PreprocessHelper.txt

function Game.PreprocessHelper_BuildMap(array, idKey)
    if nil == array or not (0 < #array) then
        return nil
    end
    local map = {}
    for i = 1, #array do
        local v = array[i]
        local vID = v[idKey]
        if nil ~= vID and 0 ~= vID then
            map[vID] = v
        end
    end
    return map
end
