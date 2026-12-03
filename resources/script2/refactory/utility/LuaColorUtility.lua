-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/LuaColorUtility.txt

LuaColorUtility = class("LuaColorUtility")
local tempColor = LuaColor.white

function LuaColorUtility.Destroy(v)
    if nil ~= v then
        v:Destroy()
    end
    return nil
end

function LuaColorUtility.AlmostEqual(v1, v2)
    for i = 1, 4 do
        local diff = v1[i] - v2[i]
        if diff < -0.01 or 0.01 < diff then
            return false
        end
    end
    return true
end

function LuaColorUtility.Asign(to, from)
    if nil == to then
        to = LuaColor.Better_Clone(from)
    else
        LuaColor.Better_Set(to, from[1], from[2], from[3], from[4])
    end
    return to
end

function LuaColorUtility.TryAsign(to, from)
    if nil == from then
        return to
    else
        return LuaColorUtility.Asign(to, from)
    end
end

function LuaColorUtility.TryLerp(cur, from, to, progress)
    if nil == from or nil == to then
        return LuaColorUtility.TryAsign(cur, to)
    end
    LuaColor.Better_Lerp(from, to, tempColor, progress)
    return LuaColorUtility.Asign(cur, tempColor)
end
