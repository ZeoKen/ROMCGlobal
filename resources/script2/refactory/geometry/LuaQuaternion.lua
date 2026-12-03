-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Geometry/LuaQuaternion.txt

local setmetatable2 = setmetatable
local getmetatable2 = getmetatable
local type2 = type
local clamp2 = clamp
local acos = math.acos
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local error2 = error
local min = math.min
local max = math.max
local abs = math.abs
local pow = math.pow
local Time = UnityEngine.Time
local ToAngle = 57.29578
local DoubleToAngle = ToAngle * 2
local ToRad = 0.01745329
local Epsilon = 0.00001
local Infinite = 1 / 0
local Sqrt2 = 0.7071067811865476
local PI = 3.141592653589793
local destroy = ReusableTable.DestroyVector2

local function clamp3(v, min, max)
    return max < v and max or v < min and min or v
end

local function lerpf(a, b, t)
    t = clamp3(t, 0, 1)
    return a + (b - a) * t
end

local LuaQuaternion = { __typename = "Quaternion" }
local I = { __typename = "Quaternion", __typeReuse = true }
_G.LuaQuaternion = LuaQuaternion
local get = {}
local set = {}

function LuaQuaternion.__index(t, k)
    local f = rawget(LuaQuaternion, k)
    if f then
        return f
    end
    local f2 = rawget(get, k)
    if f2 then
        return f2(t)
    end
    error2("Not found " .. k)
end

function LuaQuaternion.__newindex(t, k, v)
    local f = rawget(set, k)
    if f then
        return f(t, v)
    end
    error2("Not found " .. k)
end

function I.__index(t, k)
    local f = rawget(I, k)
    if f then
        return f
    end
    local f2 = rawget(get, k)
    if f2 then
        return f2(t)
    end
    error2("Not found " .. k)
end

function I.__newindex(t, k, v)
    local f = rawget(set, k)
    if f then
        return f(t, v)
    end
    error2("Not found " .. k)
end

function I:__tostring()
    return string.format("LuaQuaternion(%f, %f, %f, %f)", self[1], self[2], self[3], self[4])
end

function I.__div(a, b)
    return LuaQuaternion.New(a[1] / b, a[2] / b, a[3] / b, a[4] / b)
end

function I.__mul(a, b, target)
    if getmetatable2(b).__typename == "Vector3" then
        local vector = LuaVector3.New(0, 0, 0)
        local num = a[1] * 2
        local num2 = a[2] * 2
        local num3 = a[3] * 2
        local num4 = a[1] * num
        local num5 = a[2] * num2
        local num6 = a[3] * num3
        local num7 = a[1] * num2
        local num8 = a[1] * num3
        local num9 = a[2] * num3
        local num10 = a[4] * num
        local num11 = a[4] * num2
        local num12 = a[4] * num3
        vector[1] = (1 - (num5 + num6)) * b[1] + (num7 - num12) * b[2] + (num8 + num11) * b[3]
        vector[2] = (num7 + num12) * b[1] + (1 - (num4 + num6)) * b[2] + (num9 - num10) * b[3]
        vector[3] = (num8 - num11) * b[1] + (num9 + num10) * b[2] + (1 - (num4 + num5)) * b[3]
        return vector
    end
    local num = a[4] * b[1] + a[1] * b[4] + a[2] * b[3] - a[3] * b[2]
    local num2 = a[4] * b[2] + a[2] * b[4] + a[3] * b[1] - a[1] * b[3]
    local num3 = a[4] * b[3] + a[3] * b[4] + a[1] * b[2] - a[2] * b[1]
    local w = a[4] * b[4] - a[1] * b[1] - a[2] * b[2] - a[3] * b[3]
    if target then
        target[1], target[2], target[3], target[4] = num, num2, num3, w
        return
    else
        return LuaQuaternion.New(num, num2, num3, w)
    end
end

function LuaQuaternion.Better_MulVector3(q, v, t)
    local num = q[1] * 2
    local num2 = q[2] * 2
    local num3 = q[3] * 2
    local num4 = q[1] * num
    local num5 = q[2] * num2
    local num6 = q[3] * num3
    local num7 = q[1] * num2
    local num8 = q[1] * num3
    local num9 = q[2] * num3
    local num10 = q[4] * num
    local num11 = q[4] * num2
    local num12 = q[4] * num3
    local item = v[1]
    local item2 = v[2]
    local v3 = v[3]
    if not t then
        t = LuaVector3.New(0, 0, 0)
    end
    t[1] = (1 - (num5 + num6)) * item + (num7 - num12) * item2 + (num8 + num11) * v3
    t[2] = (num7 + num12) * item + (1 - (num4 + num6)) * item2 + (num9 - num10) * v3
    t[3] = (num8 - num11) * item + (num9 + num10) * item2 + (1 - (num4 + num5)) * v3
    return t
end

function LuaQuaternion.Mul(a, b)
    return I.__mul(a, b, a)
end

function LuaQuaternion.Equal(a, b)
    return 0.999999 < LuaQuaternion.Dot(a, b)
end

function I:Equal(b)
    return 0.999999 < LuaQuaternion.Dot(self, b)
end

function LuaQuaternion.New(x, y, z, w)
    local tbl = {}
    local value = x or 0
    local value2 = y or 0
    local value3 = z or 0
    local value4 = w or 1
    tbl[1] = value
    tbl[2] = value2
    tbl[3] = value3
    tbl[4] = value4
    setmetatable2(tbl, I)
    rawset(tbl, "_alive", true)
    return tbl
end

function LuaQuaternion.__call(t, x, y, z, w)
    return LuaQuaternion.New(x, y, z, w)
end

function get.identity()
    return LuaQuaternion.New(0, 0, 0, 1)
end

function get:x()
    return self[1]
end

function get:y()
    return self[2]
end

function get:z()
    return self[3]
end

function get:w()
    return self[4]
end

function set:x(v)
    self[1] = v
end

function set:y(v)
    self[2] = v
end

function set:z(v)
    self[3] = v
end

function set:w(v)
    self[4] = v
end

function LuaQuaternion.Identity()
    return LuaQuaternion.New(0, 0, 0, 1)
end

local QuaternionGetEulerAngles = VectorHelper.QuaternionGetEulerAngles

function get:eulerAngles()
    return LuaVector3(QuaternionGetEulerAngles(self))
end

local QuaternionSetEulerAngles = VectorHelper.QuaternionSetEulerAngles

function set:eulerAngles(v)
    local result, result2, result3, result4 = QuaternionSetEulerAngles(self, v)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

function LuaQuaternion.Better_SetEulerAngles(q, v)
    local result, result2, result3, result4 = QuaternionSetEulerAngles(q, v)
    q[4] = result4
    q[3] = result3
    q[2] = result2
    q[1] = result
end

function LuaQuaternion.Better_GetEulerAngles(q, v)
    local result, result2, result3 = QuaternionGetEulerAngles(q)
    v[3] = result3
    v[2] = result2
    v[1] = result
end

function I:Better_GetEulerAngles(v)
    v:Set(QuaternionGetEulerAngles(self))
end

function I:Alive()
    return self._alive ~= false
end

function LuaQuaternion.Better_Set(q, x, y, z, w)
    q[1], q[2], q[3], q[4] = x, y, z, w
end

function I:Set(x, y, z, w)
    self[1], self[2], self[3], self[4] = x, y, z, w
end

function I:Clone()
    return LuaQuaternion.New(self[1], self[2], self[3], self[4])
end

function LuaQuaternion.Clone(q)
    return LuaQuaternion.New(q[1], q[2], q[3], q[4])
end

local QuaternionAngleAxis = VectorHelper.QuaternionAngleAxis

function LuaQuaternion.AngleAxis(angle, axis)
    return LuaQuaternion(QuaternionAngleAxis(angle, axis))
end

function LuaQuaternion.Better_AngleAxis(q, angle, axis)
    local result, result2, result3, result4 = QuaternionAngleAxis(angle, axis)
    q[4] = result4
    q[3] = result3
    q[2] = result2
    q[1] = result
end

function I:AngleAxis(angle, axis)
    local result, result2, result3, result4 = QuaternionAngleAxis(angle, axis)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local QuaternionToAngleAxis = VectorHelper.QuaternionToAngleAxis

function LuaQuaternion.Better_ToAngleAxis(q)
    local angle = acos(q[4]) * 2
    if abs(angle - 0) < Epsilon then
        angle = angle * ToAngle
        return angle, LuaVector3.New(1, 0, 0)
    end
    angle = angle * ToAngle
    local div = 1 / sqrt(1 - q[4] ^ 2)
    return angle, LuaVector3.New(q[1] * div, q[2] * div, q[3] * div)
end

function I:ToAngleAxis()
    local angle = acos(self[4]) * 2
    if abs(angle - 0) < Epsilon then
        angle = angle * ToAngle
        return angle, LuaVector3.New(1, 0, 0)
    end
    angle = angle * ToAngle
    local div = 1 / sqrt(1 - self[4] ^ 2)
    return angle, LuaVector3.New(self[1] * div, self[2] * div, self[3] * div)
end

local QuaternionInverse = VectorHelper.QuaternionInverse

function LuaQuaternion.Inverse(q)
    return LuaQuaternion(QuaternionInverse(q))
end

function LuaQuaternion.Better_Inverse(q)
    local result, result2, result3, result4 = QuaternionInverse(q)
    q[4] = result4
    q[3] = result3
    q[2] = result2
    q[1] = result
end

function I:Inverse()
    local result, result2, result3, result4 = QuaternionInverse(self)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local SetFromToRotation = VectorHelper.QuaternionSetFromToRotation

function LuaQuaternion.FromToRotation(from, to)
    local q = LuaQuaternion.identity
    q:SetFromToRotation(from, to)
    return q
end

function LuaQuaternion.Better_FromToRotation(from, to, target)
    local result, result2, result3, result4 = SetFromToRotation(target, from, to)
    target[4] = result4
    target[3] = result3
    target[2] = result2
    target[1] = result
    return target
end

function I:SetFromToRotation(from, to)
    local result, result2, result3, result4 = SetFromToRotation(self, from, to)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local SetLookRotation = VectorHelper.QuaternionSetLookRotation
local lookRotUp = LuaVector3.Up()

function LuaQuaternion.LookRotation(forward, up)
    local q = LuaQuaternion.identity
    q:SetLookRotation(forward, up)
    return q
end

function LuaQuaternion.Better_LookRotation(target, forward, up)
    if not up then
        up = lookRotUp
    end
    local result, result2, result3, result4 = SetLookRotation(target, forward, up)
    target[4] = result4
    target[3] = result3
    target[2] = result2
    target[1] = result
    return target
end

function I:SetLookRotation(view, up)
    if not up then
        up = lookRotUp
    end
    local result, result2, result3, result4 = SetLookRotation(self, view, up)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local QuaternionEuler = VectorHelper.QuaternionEuler

function LuaQuaternion.Euler(x, y, z)
    return LuaQuaternion(QuaternionEuler(x, y, z))
end

function LuaQuaternion.Better_Euler(q, x, y, z)
    local result, result2, result3, result4 = QuaternionEuler(x, y, z)
    q[4] = result4
    q[3] = result3
    q[2] = result2
    q[1] = result
end

function LuaQuaternion.EulerTable(euler)
    return LuaQuaternion(QuaternionEuler(euler[1], euler[2], euler[3]))
end

function LuaQuaternion.Angle(a, b)
    return acos(min(abs(a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4]), 1)) * DoubleToAngle
end

function LuaQuaternion.Dot(a, b)
    return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] + a[4] * b[4]
end

function LuaQuaternion.Normalize(q)
    q = q:Clone()
    local m = LuaQuaternion.Dot(q, q)
    q[1], q[2], q[3], q[4] = q[1] / m, q[2] / m, q[3] / m, q[4] / m
    return q
end

function LuaQuaternion.Normalized(q)
    local m = LuaQuaternion.Dot(q, q)
    q[1], q[2], q[3], q[4] = q[1] / m, q[2] / m, q[3] / m, q[4] / m
    return q
end

function LuaQuaternion.InnerLerpXYZW(q1, q2, t)
    local item = q1[1]
    local item2 = q1[2]
    local item3 = q1[3]
    local q1W = q1[4]
    local item4 = q2[1]
    local item5 = q2[2]
    local item6 = q2[3]
    local q2W = q2[4]
    local dot = item * item4 + item2 * item5 + item3 * item6 + q1W * q2W
    local x, y, z, w = nil
    if dot < 0 then
        x, y, z, w = item + t * (-item4 - item), item2 + t * (-item5 - item2), item3 + t * (-item6
            - item3), q1W + t * (-q2W - q1W)
    else
        x, y, z, w = item + t * (item4 - item), item2 + t * (item5 - item2), item3 + t * (item6
            - item3), q1W + t * (q2W - q1W)
    end
    dot = x ^ 2 + y ^ 2 + z ^ 2 + w ^ 2
    return x / dot, y / dot, z / dot, w / dot
end

local InnerLerpXYZW = LuaQuaternion.InnerLerpXYZW

function LuaQuaternion.Lerp(q1, q2, t)
    t = clamp3(t, 0, 1)
    return LuaQuaternion(InnerLerpXYZW(q1, q2, t))
end

function LuaQuaternion.Better_Lerp(q1, q2, q3, t)
    t = clamp3(t, 0, 1)
    local result, result2, result3, result4 = InnerLerpXYZW(q1, q2, t)
    q3[4] = result4
    q3[3] = result3
    q3[2] = result2
    q3[1] = result
    return q3
end

function I:LerpTo(q2, t)
    t = clamp3(t, 0, 1)
    local result, result2, result3 = InnerLerpXYZW(self, q2, t)
    self[3] = result3
    self[2] = result2
    self[1] = result
end

function LuaQuaternion.LerpUnclamped(q1, q2, t)
    return LuaQuaternion(InnerLerpXYZW(q1, q2, t))
end

function LuaQuaternion.Better_LerpUnclamped(q1, q2, q3, t)
    local result, result2, result3, result4 = InnerLerpXYZW(q1, q2, t)
    q3[4] = result4
    q3[3] = result3
    q3[2] = result2
    q3[1] = result
    return q3
end

function I:LerpUnclampedTo(q2, t)
    local result, result2, result3 = InnerLerpXYZW(self, q2, t)
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local QuaternionSlerp = VectorHelper.QuaternionSlerp

function LuaQuaternion.Slerp(q1, q2, t)
    return LuaQuaternion(QuaternionSlerp(q1, q2, t))
end

function LuaQuaternion.Better_Slerp(q1, q2, q3, t)
    local result, result2, result3, result4 = QuaternionSlerp(q1, q2, t)
    q3[4] = result4
    q3[3] = result3
    q3[2] = result2
    q3[1] = result
    return q3
end

function I:SLerpTo(q2, t)
    local result, result2, result3, result4 = QuaternionSlerp(self, q2, t)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local QuaternionSlerpUnclamped = VectorHelper.QuaternionSlerpUnclamped

function LuaQuaternion.SlerpUnclamped(q1, q2, t)
    return LuaQuaternion(QuaternionSlerpUnclamped(q1, q2, t))
end

function LuaQuaternion.Better_SlerpUnclamped(q1, q2, q3, t)
    local result, result2, result3, result4 = QuaternionSlerpUnclamped(q1, q2, t)
    q3[4] = result4
    q3[3] = result3
    q3[2] = result2
    q3[1] = result
    return q3
end

function I:SlerpUnclamped(q2, t)
    local result, result2, result3, result4 = QuaternionSlerpUnclamped(self, q2, t)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

local QuaternionRotateTowards = VectorHelper.QuaternionRotateTowards

function LuaQuaternion.RotateTowards(from, to, maxDegreesDelta)
    return LuaQuaternion(QuaternionRotateTowards(from, to, maxDegreesDelta))
end

function LuaQuaternion.Better_RotateTowards(from, to, target, maxDegreesDelta)
    local result, result2, result3, result4 = QuaternionRotateTowards(from, to, maxDegreesDelta)
    target[4] = result4
    target[3] = result3
    target[2] = result2
    target[1] = result
    return target
end

function I:RotateTowards(to, maxDegreesDelta)
    local result, result2, result3, result4 = QuaternionRotateTowards(self, to, maxDegreesDelta)
    self[4] = result4
    self[3] = result3
    self[2] = result2
    self[1] = result
end

function I:Destroy()

end

function LuaQuaternion:Destroy()

end

setmetatable2(LuaQuaternion, LuaQuaternion)
