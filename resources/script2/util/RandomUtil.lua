-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/RandomUtil.txt

RandomUtil = {}

function RandomUtil.Clamp(value, min, max)
    if value < min then
        return min
    end
    if max < value then
        return max
    else
        return value
    end
end

function RandomUtil.Range(min, max)
    local p = math.random()
    p = min + p * (max - min)
    return p
end

function RandomUtil.RoundTableSelect(arg)
    local p = math.random()
    local lastIndex = 0
    local mark = 0
    for i, v in ipairs(arg) do
        mark = mark + v
        lastIndex = i
        if p <= mark then
            break
        end
    end
    return lastIndex, p
end

function RandomUtil.RoundInt(p)
    local p1 = math.floor(p)
    if p1 + 0.5 <= p then
        p = math.ceil(p)
    else
        p = p1
    end
    return p
end

function RandomUtil.RandomInTable(t)
    if not t or not (0 < #t) then
        return nil
    else
        return t[math.random(1, #t)]
    end
end

function RandomUtil.RandomInCircle(range)
    if not range then
        range = 1
    end
    return RandomUtil.Range(-1, 1) * range, RandomUtil.Range(-1, 1) * range
end

function RandomUtil.RandomInSphere(range)
    if not range then
        range = 1
    end
    return RandomUtil.Range(-1, 1) * range, RandomUtil.Range(-1, 1) * range, RandomUtil.Range(-1, 1)
        * range
end

function RandomUtil.PingPong(v, min, max)
    local dirChanged = false
    if v < min then
        local dist = max - min
        repeat
            v = v + dist
        until min < v
        v = max - v
        dirChanged = true
    elseif max < v then
        local dist = max - min
        repeat
            v = v - dist
        until v < max
        v = max - v
        dirChanged = true
    end
    return v, dirChanged
end
