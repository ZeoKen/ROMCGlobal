-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Geometry/LuaGeometryRay.txt

LuaGeometryRay = {}

function LuaGeometryRay.RayHitSegment(sx, sz, dx, dz, ax, az, bx, bz, limit)
    local num = bx - ax
    local ez = bz - az
    local num2 = ax - sx
    local rz = az - sz
    local det = num * dz - dx * ez
    if det == 0 then
        return nil
    end
    local t = (num * rz - num2 * ez) / det
    local u = (dx * rz - dz * num2) / det
    if t < 0 or limit < t or u < 0 or 1 < u then
        return nil
    end
    local nlen = math.sqrt(num * num + ez * ez)
    if nlen <= 0 then
        return nil
    end
    local nx = ez / nlen
    local nz = -num / nlen
    if 0 < nx * dx + nz * dz then
        nx, nz = -nx, -nz
    end
    return t, nx, nz
end

function LuaGeometryRay.RayHitCircle(sx, sz, dx, dz, cx, cz, r, limit)
    local num = sx - cx
    local oz = sz - cz
    local b = num * dx + oz * dz
    local c = num * num + oz * oz - r * r
    local disc = b * b - c
    if disc < 0 then
        return nil
    end
    local sq = math.sqrt(disc)
    local t = -b - sq
    if t < 0 then
        t = -b + sq
    end
    if t < 0 or limit < t then
        return nil
    end
    local num2 = sx + dx * t
    local hz = sz + dz * t
    local num3 = num2 - cx
    local nz = hz - cz
    local nlen = math.sqrt(num3 * num3 + nz * nz)
    local nx
    if nlen <= 0 then
        nx, nz = -dx, -dz
    else
        nx, nz = num3 / nlen, nz / nlen
    end
    return t, nx, nz
end

function LuaGeometryRay.SegmentHitCircle(sx, sz, dx, dz, cx, cz, r, limit)
    local num = sx - cx
    local oz = sz - cz
    local c = num * num + oz * oz - r * r
    if c < 0 then
        return 0, -dx, -dz
    end
    local b = num * dx + oz * dz
    local disc = b * b - c
    if disc < 0 then
        return nil
    end
    local t = -b - math.sqrt(disc)
    if t < 0 or limit < t then
        return nil
    end
    local num2 = sx + dx * t
    local hz = sz + dz * t
    local num3 = num2 - cx
    local nz = hz - cz
    local nlen = math.sqrt(num3 * num3 + nz * nz)
    local nx
    if nlen <= 0 then
        nx, nz = -dx, -dz
    else
        nx, nz = num3 / nlen, nz / nlen
    end
    return t, nx, nz
end

return LuaGeometryRay
