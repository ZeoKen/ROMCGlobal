-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/ReusedScreen/Astrolabe_ScreenCell.txt

autoImport("EventDispatcher")
Astrolabe_ScreenCell = class("Astrolabe_ScreenCell", EventDispatcher)

function Astrolabe_ScreenCell:ctor(center, size, row, col)
    self.center = LuaVector3(center[1], center[2], center[3])
    self.size = size
    self.row = row
    self.col = col
    self.pointDataMap = {}
    self.bgDataMap = {}
end

function Astrolabe_ScreenCell:Contains(v2)
    local center = self.center[1]
    local c2 = self.center[2]
    local num = self.size[1] / 2
    local s2 = self.size[2] / 2
    local num2 = center + num
    local num3 = c2 + s2
    local num4 = center - num
    local r4 = c2 - s2
    return v2[1] <= num2 and v2[2] <= num3 and num4 <= v2[1] and r4 <= v2[2]
end

function Astrolabe_ScreenCell:AddPointData(id, pointData)
    self.pointDataMap[id] = pointData
end

function Astrolabe_ScreenCell:RemovePointData(id)
    self.pointDataMap[id] = nil
end

function Astrolabe_ScreenCell:GetPointDataMap()
    return self.pointDataMap
end

function Astrolabe_ScreenCell:AddBgData(id, bgData)
    self.bgDataMap[id] = bgData
end

function Astrolabe_ScreenCell:RemoveBgData(id)
    self.bgDataMap[id] = nil
end

function Astrolabe_ScreenCell:GetBgDataMap()
    return self.bgDataMap
end

function Astrolabe_ScreenCell:ResetCenter(x, y, z)
    LuaVector3.Better_Set(self.center, x, y, z)
end

function Astrolabe_ScreenCell:ResetScreenPos(row, col)
    self.row = row
    self.col = col
end
