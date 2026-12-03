-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Structure/Structure.txt

Structure = class("Structure")

function Structure.Empty(array)
    return nil == array or #array <= 0
end

function Structure.Clear(array)
    TableUtility.ArrayClear(array)
end

autoImport("Structure_Stack")
autoImport("Structure_Queue")
