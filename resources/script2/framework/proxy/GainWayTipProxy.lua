-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/GainWayTipProxy.txt

autoImport("GainWayItemData")
autoImport("Table_ItemOrigin")
autoImport("Table_ItemAccess")
GainWayTipProxy = class("GainWayTipProxy", pm.Proxy)
GainWayTipProxy.Instance = nil
GainWayTipProxy.NAME = "GainWayTipProxy"
GainWayTipProxy.MonsterAddWayID = 1

function GainWayTipProxy:ctor(proxyName, data)
    self.proxyName = proxyName or GainWayTipProxy.NAME
    if GainWayTipProxy.Instance == nil then
        GainWayTipProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function GainWayTipProxy:Init()
    self:InitItemAccess()
end

local function ItemAccessSort(a, b)
    return a.id < b.id
end

function GainWayTipProxy:InitItemAccess()
    self.itemAccess_map = {}
    if not Table_ItemAccess then
        return
    end
    for k, v in pairs(Table_ItemAccess) do
        if self.itemAccess_map[v.ItemID] == nil then
            self.itemAccess_map[v.ItemID] = {}
        end
        table.insert(self.itemAccess_map[v.ItemID], v)
    end
    for k, v in pairs(self.itemAccess_map) do
        table.sort(v, ItemAccessSort)
    end
end

function GainWayTipProxy:GetItemAccessByItemId(itemid)
    if itemid == 900012 then
        return
    else
        return self.itemAccess_map[itemid]
    end
end

function GainWayTipProxy:GetDataByStaticID(id)
    if id then
        return GainWayItemData.new(id)
    else
        return
    end
end

function GainWayTipProxy:GetItemOriginMonster(staticId)
    local gainData = self:GetDataByStaticID(staticId)
    if gainData then
        return gainData:GetFirstMonsterOrigin()
    else
        return
    end
end

function GainWayTipProxy:GetMonsterOrderOriMap(monsterId)
    local result = {}
    local oriMaps = Table_MonsterOrigin[monsterId]
    if not oriMaps or not (0 < #oriMaps) then
        return result
    end
    do
        local list = {}
        for i = 1, #oriMaps do
            local single = oriMaps[i]
            local mapID = single.mapID
            list[mapID] = list[mapID] or {}
            table.insert(list[mapID], single)
        end
        for _, mapCfgs in pairs(list) do
            table.insert(result, mapCfgs)
        end
        table.sort(result,
            function(a, b)
                return #a > #b
            end)
    end
    return result
end
