-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Structure/Structure_Queue.txt

function Structure.QueuePush(array, v)
    TableUtility.ArrayPushBack(array, v)
end

function Structure.QueuePop(array)
    return TableUtility.ArrayPopFront(array)
end

function Structure.QueuePeek(array)
    if #array <= 0 then
        return nil
    else
        return array[1]
    end
end

function Structure.QueuePeekByIndex(array, index)
    if not (0 < #array) or not (index <= #array) then
        return nil
    else
        return array[index]
    end
end
