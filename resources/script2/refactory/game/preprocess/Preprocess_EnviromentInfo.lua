-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/Preprocess/Preprocess_EnviromentInfo.txt

function Game.Preprocess_EnviromentInfo()
    if nil == Table_Enviroment then
        return
    end
    for k, v in pairs(Table_Map) do
        if nil == EnviromentInfo[k] then
            EnviromentInfo[k] = autoImport("Enviroment_" .. k)
        end
    end
end
