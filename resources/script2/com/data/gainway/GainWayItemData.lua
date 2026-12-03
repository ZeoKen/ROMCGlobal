-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GainWay/GainWayItemData.txt

GainWayItemData = class("GainWayItemData")
autoImport("GainWayItemCellData")
GainWayItemData.TypeOrder = { [1] = 3, [2] = 4, [3] = 2, [4] = 5, [5] = 1 }
GainWayItemData.MonsterOrigin_ID = 1
GainWayItemData.DeadBossOrigin_ID = 4
GainWayItemData.GuildBossOrigin_ID = 1101
GainWayItemData.FoodOrigin_ID = 1120
GainWayItemData.MonsterList_ID = 6348

function GainWayItemData:ctor(staticID)
    self.staticID = staticID
    self.itemOriginData = Table_ItemOrigin[staticID]
    self.datas = {}
    self:ParseEquipComposeGainWay()
    self:ParseEquipUpgradeGainWay()
    self:ParseNormalGainWay()
    self:ParseMonsterGainWay()
    self:ParseGuildBossGainWay()
    self:ParseFoodGainWay()
    self:ParseMonsterListGainWay()
    self:LastSort()
end

function GainWayItemData:ParseEquipComposeGainWay()
    local data = Table_EquipCompose[self.staticID]
    if data == nil then
        return
    end
    do
        local srcId = data.Material[1].id
        local cellData = GainWayItemCellData.new(self.staticID)
        local succ = cellData:ParseItemGainWay(srcId, 2)
        if succ then
            table.insert(self.datas, cellData)
        end
    end
end

local function getMin(tbl)
    if type(tbl) ~= "table" then
        return
    end
    local min, e = nil
    for i = 1, #tbl do
        e = tbl[i]
        if not min then
            min = e
        end
        if e < min then
            min = e
        end
    end
    return min
end

local function getMax(tbl)
    if type(tbl) ~= "table" then
        return
    end
    local max, e = nil
    for i = 1, #tbl do
        e = tbl[i]
        if not max then
            max = e
        end
        if max < e then
            max = e
        end
    end
    return max
end

function GainWayItemData:ParseEquipUpgradeGainWay()
    local srdIDs, srcType = BagProxy.GetSurceEquipIds(self.staticID)
    local newSrdIDs, newSrcType = BagProxy.GetSurceEquipIds(getMax(srdIDs))
    if newSrcType == 2 then
        local cellData = GainWayItemCellData.new(self.staticID)
        local inferior = getMin(newSrdIDs)
        local succ = inferior and cellData:ParseItemGainWay(inferior, 3)
        if succ then
            local origData = Table_ItemOrigin[inferior] and Table_ItemOrigin[inferior][1]
            if origData then
                for _, addWayId in pairs(origData) do
                    if GainWayItemCellData.CheckAddWayDataIsManufacturer(addWayId) then
                        cellData.addWayID = addWayId
                        break
                    end
                end
            end
            table.insert(self.datas, cellData)
        end
    elseif srcType == 2 and newSrcType == 0 then
        local inferior = getMin(srdIDs)
        local origData = Table_ItemOrigin[inferior] and Table_ItemOrigin[inferior][1]
        if origData then
            for _, addWayId in pairs(origData) do
                if GainWayItemCellData.CheckAddWayDataIsManufacturer(addWayId) then
                    local cellData = GainWayItemCellData.new(self.staticID)
                    cellData:ParseItemGainWay(inferior, addWayId)
                    cellData.desc = ZhString.GainWayTip_FromReplacedMakeableEquipment
                    table.insert(self.datas, cellData)
                    break
                end
            end
        end
    end
end

function GainWayItemData:ParseNormalGainWay()
    local normalOrigins = self.itemOriginData and self.itemOriginData[1]
    if not normalOrigins then
        return
    end
    for i = 1, #normalOrigins do
        local addWayID = normalOrigins[i]
        if addWayID
            and addWayID ~= GainWayItemData.MonsterOrigin_ID
            and addWayID ~= GainWayItemData.DeadBossOrigin_ID
            and addWayID ~= GainWayItemData.GuildBossOrigin_ID
            and addWayID ~= GainWayItemData.MonsterList_ID
            and addWayID ~= GainWayItemData.FoodOrigin_ID then
            local cellData = GainWayItemCellData.new(self.staticID)
            local parseSuc = cellData:ParseSingleNormalGainWay(addWayID)
            if parseSuc and cellData.isOpen then
                if not cellData:IsTradeOrigin() or ItemData.CheckItemCanTrade(self.staticID) then
                    table.insert(self.datas, cellData)
                end
            end
        end
    end
end

function GainWayItemData:ParseMonsterGainWay()
    local monsterOrigins = self.itemOriginData and self.itemOriginData[2]
    if not monsterOrigins then
        return
    end
    local list = ReusableTable.CreateArray()
    local list2 = ReusableTable.CreateArray()
    local deadbossCellDatas = ReusableTable.CreateArray()
    local filterMap = {}
    for i = 1, #monsterOrigins do
        local mOriData = monsterOrigins[i]
        if mOriData then
            local cellData = GainWayItemCellData.new(self.staticID)
            local parseSuc = cellData:ParseSingleMonsterGainWay(mOriData)
            if parseSuc and not filterMap[cellData.monsterID] then
                filterMap[cellData.monsterID] = 1
                if cellData.monsterType == "Monster" then
                    table.insert(list, cellData)
                elseif cellData.monsterType == "MINI" or cellData.monsterType == "MVP" then
                    table.insert(list2, cellData)
                elseif cellData.monsterType == "Deadboss" then
                    table.insert(deadbossCellDatas, cellData)
                end
            end
        end
    end
    local limitlv = MyselfProxy.Instance:RoleLevel() + 5

    local function sortRules(a, b)
        local aDeltalv = limitlv - a.level
        local bDeltalv = limitlv - b.level
        local aUnderlv = 0 <= aDeltalv
        local bUnderLv = 0 <= bDeltalv
        if aUnderlv ~= bUnderLv then
            return aUnderlv
        end
        if aUnderlv or aDeltalv == bDeltalv then
            return a.dropProbability > b.dropProbability
        else
            return bDeltalv < aDeltalv
        end
    end

    if 0 < #list then
        if 1 < #list then
            table.sort(list, sortRules)
        end
        for i = 1, 4 do
            local mdata = list[i]
            if mdata then
                table.insert(self.datas, mdata)
            end
        end
        self.firstMonsterCellData = list[1]
    else
        if 0 < #list2 then
            table.sort(list2, sortRules)
            table.insert(self.datas, list2[1])
            self.firstMonsterCellData = list2[1]
        end
        if 0 < #deadbossCellDatas then
            table.sort(deadbossCellDatas, sortRules)
            table.insert(self.datas, deadbossCellDatas[1])
            self.firstMonsterCellData = deadbossCellDatas[1]
        end
    end
    ReusableTable.DestroyAndClearArray(list)
    ReusableTable.DestroyAndClearArray(list2)
    ReusableTable.DestroyAndClearArray(deadbossCellDatas)
end

function GainWayItemData:ParseGuildBossGainWay()
    local guildBossOrigins = self.itemOriginData and self.itemOriginData[3]
    if not guildBossOrigins then
        return
    end
    local origin, cellData, succ = nil
    for i = 1, #guildBossOrigins do
        origin = guildBossOrigins[i]
        cellData = GainWayItemCellData.new(self.addWayID)
        succ = cellData:ParseGuildBossGainWay(origin)
        if succ then
            table.insert(self.datas, cellData)
        end
    end
end

function GainWayItemData:ParseFoodGainWay()
    local foodOrigins = self.itemOriginData and self.itemOriginData[4]
    if not foodOrigins then
        return
    end
    for i = 1, #foodOrigins do
        local origin = foodOrigins[i]
        local cellData = GainWayItemCellData.new(self.staticID)
        cellData:ParseFoodGainWay(origin)
        table.insert(self.datas, cellData)
    end
end

function GainWayItemData:ParseMonsterListGainWay()
    local monsterListOrigins = self.itemOriginData and self.itemOriginData[5]
    if not monsterListOrigins then
        return
    end
    local origin, cellData, succ = nil
    for i = 1, #monsterListOrigins do
        cellData = GainWayItemCellData.new(self.addWayID)
        succ = cellData:ParseMonsterListGainWay(monsterListOrigins[i])
        if succ then
            table.insert(self.datas, cellData)
        end
    end
end

function GainWayItemData:LastSort()
    local itemData = Table_Item[self.staticID]
    local orderTable = Table_ItemType[itemData.Type]
    if orderTable then
        orderTable = orderTable.Order1
    end
    local typeOrder = GainWayItemData.TypeOrder
    table.sort(self.datas,
        function(a, b)
            if a.isOpen == b.isOpen then
                if not a.addWayType or not b.addWayType or a.addWayType == b.addWayType then
                    if not orderTable
                        or not a.addWayID
                        or not b.addWayID
                        or a.addWayID == b.addWayID then
                        return false
                    end
                    local aIndex = TableUtil.FindKeyByValue(orderTable, a.addWayID) or 10000
                    local bIndex = TableUtil.FindKeyByValue(orderTable, b.addWayID) or 10000
                    return aIndex < bIndex
                end
                local aI = typeOrder[a.addWayType] or 10000
                local bI = typeOrder[b.addWayType] or 10000
                return aI < bI
            else
                return a.isOpen == true
            end
        end)
end

function GainWayItemData:GetFirstMonsterOrigin()
    return self.firstMonsterCellData
end
