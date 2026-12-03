-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Utility/KickAreaUtil.txt

autoImport("LuaGeometryRay")
KickAreaUtil = {}
local BaseFieldMapId = "MapId"
local BaseFieldAreaId = "AreaId"
local _byMap = nil

local function _BuildIndex()
    _byMap = {}
    local table_ = Table_KickArea
    if table_ == nil then
        return
    end
    for _, row in pairs(table_) do
        local mapid = tonumber(row and row[BaseFieldMapId])
        if mapid ~= nil then
            local list = _byMap[mapid]
            if list == nil then
                list = {}
                _byMap[mapid] = list
            end
            list[#list + 1] = row
        end
    end
end

local function _EnsureIndex()
    if _byMap == nil then
        _BuildIndex()
    end
end

local function _RowMapId(row)
    return tonumber(row and row[BaseFieldMapId])
end

local function _RowAreaId(row)
    return tonumber(row and row[BaseFieldAreaId])
end

local function _PointXZ(p)
    if p == nil then
        return nil, nil
    end
    local x = p[1]
    local z = p[3]
    if x == nil then
        x = p.x
    end
    if z == nil then
        z = p.z
    end
    return tonumber(x), tonumber(z)
end

local function _IsInsideRect(vertices, x, z)
    local n = vertices and #vertices or 0
    if n < 3 then
        return false
    end
    local sign = nil
    for i = 1, n do
        local ax, az = _PointXZ(vertices[i])
        local bx, bz = _PointXZ(vertices[i % n + 1])
        if not (ax == nil or az == nil or bx == nil or bz == nil) then
            local cross = (bx - ax) * (z - az) - (bz - az) * (x - ax)
            if cross ~= 0 then
                local positive = 0 < cross
                if sign == nil then
                    sign = positive
                elseif sign ~= positive then
                    return false
                end
            end
        end
    end
    return true
end

local function _IsInsideCircle(center, radius, x, z)
    local cx, cz = _PointXZ(center)
    local r = tonumber(radius)
    if cx == nil or cz == nil or r == nil or r <= 0 then
        return false
    end
    local num = x - cx
    local dz = z - cz
    return num * num + dz * dz <= r * r
end

local function _IsInside(row, x, z)
    local shape = row and row.Shape
    if shape == "rect" then
        return _IsInsideRect(row.Vertices, x, z)
    end
    if shape == "circle" then
        return _IsInsideCircle(row.Center, row.Radius, x, z)
    else
        return false
    end
end

function KickAreaUtil.FindRow(mapid, x, z)
    if mapid == nil or x == nil or z == nil then
        return nil
    end
    _EnsureIndex()
    local list = _byMap[tonumber(mapid)]
    if list == nil then
        return nil
    end
    for i = 1, #list do
        if _IsInside(list[i], x, z) then
            return list[i]
        end
    end
    return nil
end

function KickAreaUtil.FindAreaId(mapid, x, z)
    local row = KickAreaUtil.FindRow(mapid, x, z)
    return row ~= nil and _RowAreaId(row) or nil
end

function KickAreaUtil.GetRule(mapid, areaid)
    if mapid == nil or areaid == nil then
        return nil
    end
    _EnsureIndex()
    local list = _byMap[tonumber(mapid)]
    if list == nil then
        return nil
    end
    local want = tonumber(areaid)
    for i = 1, #list do
        if _RowAreaId(list[i]) == want then
            return list[i]
        end
    end
    return nil
end

function KickAreaUtil.GetCheckDistance(mapid, areaid)
    local row = KickAreaUtil.GetRule(mapid, areaid)
    return row and tonumber(row.StoneKickCheckDistance) or nil
end

function KickAreaUtil.GetMoveSpeed(mapid, areaid)
    local row = KickAreaUtil.GetRule(mapid, areaid)
    local percent = row and tonumber(row.StoneMoveSpeed)
    if percent == nil then
        return nil
    end
    return (CreatureData.MoveSpeedFactor or 1) * percent / 100
end

function KickAreaUtil.RayHitBoundary(row, startX, startZ, dirX, dirZ, limit)
    if row == nil then
        return nil
    end
    local shape = row.Shape
    if shape == "rect" then
        local vertices = row.Vertices
        local n = vertices and #vertices or 0
        if n < 3 then
            return nil
        end
        local nearest, nearestNX, nearestNZ = nil
        for i = 1, n do
            local ax, az = _PointXZ(vertices[i])
            local bx, bz = _PointXZ(vertices[i % n + 1])
            if ax ~= nil and az ~= nil and bx ~= nil and bz ~= nil then
                local t, nx, nz = LuaGeometryRay.RayHitSegment(startX, startZ, dirX, dirZ, ax, az,
                    bx, bz, limit)
                if t ~= nil then
                    if nearest == nil or t < nearest then
                        nearest, nearestNX, nearestNZ = t, nx, nz
                    end
                end
            end
        end
        return nearest, nearestNX, nearestNZ
    end
    if shape ~= "circle" then
        return nil
    end
    local cx, cz = _PointXZ(row.Center)
    local r = tonumber(row.Radius)
    if cx == nil or cz == nil or r == nil or not (0 < r) then
        return nil
    else
        return LuaGeometryRay.RayHitCircle(startX, startZ, dirX, dirZ, cx, cz, r, limit)
    end
end
