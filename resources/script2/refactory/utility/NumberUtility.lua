-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/NumberUtility.txt

NumberUtility = class("NumberUtility")

function NumberUtility.RoundToInt(num)
    if 0 <= num then
        return math.floor(num + 0.5)
    else
        return math.ceil(num - 0.5)
    end
end

function NumberUtility.Repeat(a, len)
    return a - math.floor(a / len) * len
end

local repeatFunc = NumberUtility.Repeat

function NumberUtility.AlmostEqualWithDiff(a, b, diff)
    local c = a - b
    return -diff < c and c < diff
end

function NumberUtility.AlmostEqual(a, b)
    local c = a - b
    return -0.01 < c and c < 0.01
end

function NumberUtility.AlmostEqualAngle(a, b)
    return NumberUtility.AlmostEqualWithDiff(repeatFunc(a - b, 360), 0, 0.1)
end

function NumberUtility.Sign(a)
    return 0 < a and 1 or -1
end

function NumberUtility.Square(a)
    return a * a
end

function NumberUtility.Clamp01(a)
    if a < 0 then
        return 0
    end
    return 1 < a and 1 or a
end

function NumberUtility.Clamp(a, min, max)
    if a < min then
        return min
    end
    if max < a then
        return max
    else
        return a
    end
end

function NumberUtility.DeltaAngle(a, b)
    local c = repeatFunc(b - a, 360)
    if 180 < c then
        c = c - 360
    end
    return c
end

function NumberUtility.MoveTowards(a, b, max)
    local diff = b - a
    if 0 < diff then
        if diff <= max then
            return b
        else
            return a + max
        end
    elseif -max <= diff then
        return b
    else
        return a - max
    end
end

function NumberUtility.MoveTowardsAngle(a, b, max)
    b = a + NumberUtility.DeltaAngle(a, b)
    b = NumberUtility.MoveTowards(a, b, max)
    b = repeatFunc(b, 360)
    return b
end

function NumberUtility.Lerp(a, b, t)
    return a + (b - a) * NumberUtility.Clamp01(t)
end

function NumberUtility.LerpUnclamped(a, b, t)
    return a + (b - a) * t
end

function NumberUtility.TryLerpUnclamped(a, b, t)
    if nil == a or nil == b then
        return b
    else
        return NumberUtility.LerpUnclamped(a, b, t)
    end
end

function NumberUtility.LerpAngle(a, b, t)
    return a + NumberUtility.DeltaAngle(a, b) * NumberUtility.Clamp01(t)
end

function NumberUtility.LerpAngleUnclamped(a, b, t)
    return a + NumberUtility.DeltaAngle(a, b) * t
end

function NumberUtility.TryLerpAngleUnclamped(a, b, t)
    if a == nil or b == nil then
        return b
    else
        return NumberUtility.LerpAngleUnclamped(a, b, t)
    end
end
