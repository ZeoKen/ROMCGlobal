-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Structure/Structure_Stack.txt

function Structure.StackPush(array, v)
    TableUtility.ArrayPushBack(array, v)
end

function Structure.StackPop(array)
    return TableUtility.ArrayPopBack(array)
end

function Structure.StackPeek(array)
    if #array <= 0 then
        return nil
    else
        return array[#array]
    end
end

function Structure.StackPeekByIndex(array, index)
    if not (0 < #array) or not (index <= #array) then
        return nil
    else
        return array[#array - index + 1]
    end
end
