-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/BitUtil.txt

BitUtil = {}
bit = require("bit")
BitUtil.data32 = {}
for i = 1, 32 do
    BitUtil.data32[i] = 2 ^ (32 - i)
end
local int32 = {}
for i = 0, 31 do
    int32[i] = 2 ^ i
end

function BitUtil.valid(num, index)
    return int32[index] <= num
end

function BitUtil.band(num, index)
    return bit.band(num, int32[index])
end

function BitUtil.bandOneZero(num, index)
    return 0 < bit.band(num, int32[index]) and 1 or 0
end

function BitUtil.bor(num, index)
    return bit.bor(num, int32[index])
end

function BitUtil.setbit(num, index)
    return 0 < BitUtil.band(num, index) and num or num + int32[index]
end

function BitUtil.unsetbit(num, index)
    return BitUtil.band(num, index) <= 0 and num or num - int32[index]
end

function BitUtil.d2b(arg)
    if not arg then
        arg = 0
    end
    local bits = {}
    for i = 1, 32 do
        if BitUtil.data32[i] <= arg then
            bits[i] = 1
            arg = arg - BitUtil.data32[i]
        else
            bits[i] = 0
        end
    end
    return bits
end

function BitUtil.b2d(arg)
    local nr = 0
    for i = 1, 32 do
        if arg[i] == 1 then
            nr = nr + 2 ^ (32 - i)
        end
    end
    return nr
end

function BitUtil.lshift(a, n)
    local op1 = BitUtil.d2b(a)
    local r = BitUtil.d2b(0)
    if not (n < 32) or not (0 < n) then
        return BitUtil.b2d(r)
    end
    for i = 1, n do
        for i2 = 1, 31 do
            op1[i2] = op1[i2 + 1]
        end
        op1[32] = 0
    end
    r = op1
    return BitUtil.b2d(r)
end
