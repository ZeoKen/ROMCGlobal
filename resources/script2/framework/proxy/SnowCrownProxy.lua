-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/SnowCrownProxy.txt

SnowCrownProxy = class("SnowCrownProxy", pm.Proxy)
SnowCrownProxy.Instance = nil
SnowCrownProxy.NAME = "SnowCrownProxy"
SnowCrownProxy.SNOW_CROWN_ITEM_ID = 45563
local SnowCrownProxy2 = SnowCrownProxy
SnowCrownProxy2.SNOW_MANUAL_RED_TIP_ID = SceneTip_pb.EREDSYS_SNOWMANUAL or 10788

function SnowCrownProxy.GetSnowManualGemRedTipParam(slotIndex, gemIndex)
    return 100 + slotIndex * 10 + gemIndex
end

local function IsSnowEquipValidForSlot(itemData, slotIndex)
    local slotConfig = Table_SnowEquip and Table_SnowEquip[slotIndex]
    if slotConfig and slotConfig.NoOpen == 1 then
        return false
    end
    local validPos = slotConfig and slotConfig.ValidEquipPos
    if not validPos then
        return true
    end
    local equipType = itemData.equipInfo.GetEquipType and itemData.equipInfo:GetEquipType()
    local typeConfig = equipType and GameConfig.EquipType and GameConfig.EquipType[equipType]
    local sites = typeConfig and typeConfig.site
    if not sites then
        return false
    end
    for _, site in ipairs(sites) do
        for _, validSite in ipairs(validPos) do
            if site == validSite then
                return true
            end
        end
    end
    return false
end

local function GetSnowEquipSites(itemData)
    if not itemData or not itemData.equipInfo then
        return nil
    end
    local equipType = itemData.equipInfo.GetEquipType and itemData.equipInfo:GetEquipType()
    local typeConfig = equipType and GameConfig.EquipType and GameConfig.EquipType[equipType]
    return typeConfig and typeConfig.site
end

local function GetRoleSnowEquipSites()
    local occupiedSites = {}
    local roleEquip = BagProxy.Instance and BagProxy.Instance.roleEquip
    local items = roleEquip and roleEquip:GetItems()
    local num = 1
    local value = items or {}
    for i = num, #value do
        local itemData = items[i]
        if itemData and itemData.equipInfo and itemData.equipInfo:IsSnowEquip() then
            local sites = GetSnowEquipSites(itemData)
            local ipairs2 = ipairs
            local value2 = sites or _EmptyTable
            for _, site in ipairs2(value2) do
                occupiedSites[site] = true
            end
        end
    end
    return occupiedSites
end

local function IsSnowEquipSiteOccupied(itemData, occupiedSites)
    local sites = GetSnowEquipSites(itemData)
    local ipairs2 = ipairs
    local value = sites or _EmptyTable
    for _, site in ipairs2(value) do
        if occupiedSites[site] then
            return true
        end
    end
    return false
end

local function IsSnowGemProfessionValid(stoneId)
    local stoneConfig = Table_SnowStone and Table_SnowStone[stoneId]
    if not stoneConfig or not stoneConfig.ClassID or #stoneConfig.ClassID == 0 then
        return true
    end
    local myClass = MyselfProxy.Instance and MyselfProxy.Instance:GetMyProfession() or 0
    if myClass == 0 then
        return false
    end
    return 0 < TableUtility.ArrayFindIndex(stoneConfig.ClassID, myClass)
end

SnowCrownProxy.ModeEnum = { Min = 0, Atk = 1, Def = 2, Ele = 3 }

function SnowCrownProxy.GetFashionConfig(pos, index)
    if not pos or not index or not Table_SnowFashion then
        return nil
    end
    for id, config in pairs(Table_SnowFashion) do
        if config and config.Pos == pos and config.Index == index then
            return config, id
        end
    end
    return nil
end

function SnowCrownProxy.GetFashionGroup(pos, index)
    local config = SnowCrownProxy.GetFashionConfig(pos, index)
    local value
    if config then
        value = config.Group or 1
    else
        value = nil
    end
    return value
end

function SnowCrownProxy.CheckFashionIndexesSameGroup(index1, index2, index3)
    local group = nil
    local indexes = { index1, index2, index3 }
    for pos = 1, 3 do
        local index = indexes[pos]
        if not (not index or not (0 < index)) then
            local curGroup = SnowCrownProxy.GetFashionGroup(pos, index)
            if not curGroup then
                return false
            end
            if group and group ~= curGroup then
                return false
            end
            group = curGroup
        end
    end
    return true
end

function SnowCrownProxy.ResolveFashionBody(index1, index2)
    if not index1 or not (0 < index1) or not index2 or not (0 < index2) then
        if not index1 or not (0 < index1) then
            if index2
                and 0 < index2
                and GameConfig.Snow
                and GameConfig.Snow.Fashion
                and GameConfig.Snow.Fashion[index2] then
                local fashionConfig = GameConfig.Snow.Fashion[index2]
                if fashionConfig[1] then
                    return fashionConfig[1]
                end
            end
        elseif GameConfig.Snow and GameConfig.Snow.Fashion and GameConfig.Snow.Fashion[1] then
            local fashionConfig = GameConfig.Snow.Fashion[1]
            if fashionConfig[index1] then
                return fashionConfig[index1]
            end
        end
    elseif GameConfig.Snow and GameConfig.Snow.Fashion and GameConfig.Snow.Fashion[index2] then
        local fashionConfig = GameConfig.Snow.Fashion[index2]
        if fashionConfig[index1] then
            return fashionConfig[index1]
        end
    end
    return nil
end

function SnowCrownProxy.ResolveFashionEffect(index3, useUIPath)
    if not index3 or index3 <= 0 then
        return nil
    end
    local effectPath = GameConfig.Snow
        and GameConfig.Snow.FashionEffect
        and GameConfig.Snow.FashionEffect[index3]
    if effectPath and useUIPath then
        effectPath = string.gsub(effectPath, "sfx", "ufx")
        effectPath = string.gsub(effectPath, "Common", "UI")
    end
    return effectPath
end

function SnowCrownProxy:ctor(proxyName, data)
    self.proxyName = proxyName or SnowCrownProxy.NAME
    if SnowCrownProxy.Instance == nil then
        SnowCrownProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function SnowCrownProxy:Init()
    self.snowData = nil
    self.currentGuid = nil
    self.globalSlotListCache = nil
    self.globalCircle = nil
    self.globalFirstEnterHandled = false
    self.innerTab = nil
    self.snowManualData = { positions = {}, stoneBook = {}, equippedStoneIDs = {} }
end

function SnowCrownProxy:UpdateSnowManualRedTip()
    local snowCrownItem = BagProxy
        and BagProxy.Instance
        and BagProxy.Instance:GetItemByStaticID(SnowCrownProxy.SNOW_CROWN_ITEM_ID,
            BagProxy.BagType.RoleEquip)
        or BagProxy
            and BagProxy.Instance
            and BagProxy.Instance:GetItemByStaticID(SnowCrownProxy.SNOW_CROWN_ITEM_ID,
                BagProxy.BagType.MainBag)
    if snowCrownItem then
        local hasRedTip = false
        local redTipParams = {}
        local redTipParamSet = {}
        local manualData = self.snowManualData
        local positions = manualData and manualData.positions or {}
        local emptyEquipSlots = {}
        local equippedEquipIds = {}
        local equippedEquipStaticIds = {}
        local roleSnowEquipSites = GetRoleSnowEquipSites()
        for _, posData in pairs(positions) do
            local equipData = posData and posData.equip
            if equipData then
                if equipData.id then
                    equippedEquipIds[equipData.id] = true
                end
                if equipData.guid then
                    equippedEquipIds[equipData.guid] = true
                end
                local staticData = equipData.staticData
                if staticData and staticData.id then
                    equippedEquipStaticIds[staticData.id] = true
                end
            end
        end
        for slotIndex = 1, 3 do
            local slotConfig = Table_SnowEquip and Table_SnowEquip[slotIndex]
            local posData = positions[slotIndex]
            local isNoOpen = slotConfig and slotConfig.NoOpen == 1
            local isEmpty
            if posData then
                isEmpty = not posData.equip
            else
                isEmpty = true
            end
            if not isNoOpen and isEmpty then
                emptyEquipSlots[slotIndex] = true
            end
        end
        if next(emptyEquipSlots) and BagProxy.Instance then
            local bagTypes = GameConfig.PackageMaterialCheck
                and GameConfig.PackageMaterialCheck.default
            if bagTypes then
                for i = 1, #bagTypes do
                    local bagData = BagProxy.Instance:GetBagByType(bagTypes[i])
                    local items = bagData and bagData:GetItems()
                    local num = 1
                    local value = items or {}
                    for j = num, #value do
                        local itemData = items[j]
                        local staticId = itemData and itemData.staticData and itemData.staticData.id
                        local equipConfig = staticId and Table_Equip and Table_Equip[staticId]
                        local equipId = itemData and (itemData.id or itemData.guid)
                        local isAlreadyEquipped = equipId and equippedEquipIds[equipId]
                            or staticId and equippedEquipStaticIds[staticId]
                        if itemData
                            and itemData.equipInfo
                            and equipConfig
                            and equipConfig.IsNew == 2
                            and not isAlreadyEquipped
                            and not IsSnowEquipSiteOccupied(itemData, roleSnowEquipSites) then
                            for slotIndex in pairs(emptyEquipSlots) do
                                if IsSnowEquipValidForSlot(itemData, slotIndex) then
                                    hasRedTip = true
                                    if not redTipParamSet[slotIndex] then
                                        redTipParamSet[slotIndex] = true
                                        table.insert(redTipParams, slotIndex)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        if manualData and manualData.stoneBook then
            local equippedStoneIDs = manualData.equippedStoneIDs or {}
            for slotIndex = 1, 3 do
                local slotConfig = Table_SnowEquip and Table_SnowEquip[slotIndex]
                local posData = positions[slotIndex]
                local isNoOpen = slotConfig and slotConfig.NoOpen == 1
                local stoneids = posData and posData.stoneids or {}
                local hasEmptyStoneSlot = not stoneids[1]
                    or stoneids[1] <= 0
                    or not stoneids[2]
                    or stoneids[2] <= 0
                if not isNoOpen and hasEmptyStoneSlot then
                    for stoneId in pairs(manualData.stoneBook) do
                        local professionValid = IsSnowGemProfessionValid(stoneId)
                        if not equippedStoneIDs[stoneId] and professionValid then
                            hasRedTip = true
                            for gemIndex = 1, 2 do
                                if not stoneids[gemIndex] or stoneids[gemIndex] <= 0 then
                                    local gemParam = SnowCrownProxy.GetSnowManualGemRedTipParam(slotIndex,
                                        gemIndex)
                                    if not redTipParamSet[gemParam] then
                                        redTipParamSet[gemParam] = true
                                        table.insert(redTipParams, gemParam)
                                    end
                                end
                            end
                            break
                        end
                    end
                end
            end
        end
        if not RedTipProxy or not RedTipProxy.Instance then
            return
        end
        if hasRedTip then
            RedTipProxy.Instance:UpdateRedTip(SnowCrownProxy.SNOW_MANUAL_RED_TIP_ID, redTipParams)
        else
            RedTipProxy.Instance:RemoveWholeTip(SnowCrownProxy.SNOW_MANUAL_RED_TIP_ID)
        end
        return
    end
    if RedTipProxy and RedTipProxy.Instance then
        RedTipProxy.Instance:RemoveWholeTip(SnowCrownProxy.SNOW_MANUAL_RED_TIP_ID)
    end
end

function SnowCrownProxy:ParseServerItemData(serverItemData)
    if not serverItemData then
        return nil
    end
    if not serverItemData.base then
        return nil
    end
    if not serverItemData.base.id or serverItemData.base.id == 0 then
        return
    end
    local itemData = ItemData.new(serverItemData.base.guid, serverItemData.base.id)
    itemData:ParseFromServerData(serverItemData)
    return itemData
end

function SnowCrownProxy:GetHashTableCount(t)
    if not t then
        return 0
    end
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

SnowCrownProxy.EquipOperEnum = { MIN = 0, STORE = 1, TAKEOUT = 2 }
SnowCrownProxy.StoneOperEnum = { MIN = 0, STORE = 1, TAKEOUT = 2, LEVELUP = 3 }

function SnowCrownProxy:RequestQuerySnowManual()
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallQuerySnowManualSnowCmd()
    end
end

function SnowCrownProxy:RecvQuerySnowManualSnowCmd(data)
    if not data then
        return
    end
    self.snowManualData.positions = {}
    self.snowManualData.stoneBook = {}
    self.snowManualData.equippedStoneIDs = {}
    if data.pos then
        local equipped = self.snowManualData.equippedStoneIDs
        for i = 1, #data.pos do
            local posData = data.pos[i]
            if posData and posData.id then
                local equipData = self:ParseServerItemData(posData.equip)
                local stoneids = {}
                if posData.stoneids then
                    TableUtility.ArrayShallowCopy(stoneids, posData.stoneids)
                end
                self.snowManualData.positions[posData.id] = {
                    id = posData.id,
                    equip = equipData,
                    stoneids = stoneids
                }
                for j = 1, #stoneids do
                    local sid = stoneids[j]
                    if sid and 0 < sid then
                        equipped[sid] = true
                    end
                end
                xdlog("装备数据", posData.id, equipData and equipData.id or 0, #stoneids)
            end
        end
    end
    if not data.stone_book then
        self:UpdateSnowManualRedTip()
        return
    end
    for i = 1, #data.stone_book do
        local stoneData = data.stone_book[i]
        if stoneData and stoneData.id then
            local stoneBook = self.snowManualData.stoneBook
            local id = stoneData.id
            local tbl = {}
            tbl.lv = stoneData.lv or 0
            tbl.advlv = stoneData.advlv or 0
            tbl.advexp = stoneData.advexp or 0
            tbl.overflow = stoneData.overflow or 0
            stoneBook[id] = tbl
        end
    end
    self:UpdateSnowManualRedTip()
end

function SnowCrownProxy:RecvSnowManualUpdateSnowCmd(data)
    if not data or not data.updates then
        return
    end
    local progressChanges = {}
    local overflowChanges = {}
    for i = 1, #data.updates do
        local stoneData = data.updates[i]
        if stoneData and stoneData.id then
            local stoneId = stoneData.id
            local oldData = self.snowManualData.stoneBook[stoneId]
            local tbl = {}
            tbl.lv = stoneData.lv or 0
            tbl.advlv = stoneData.advlv or 0
            tbl.advexp = stoneData.advexp or 0
            tbl.overflow = stoneData.overflow or 0
            local progressInfo, overflowInfo = self:CompareStoneData(stoneId, oldData, tbl)
            if progressInfo then
                table.insert(progressChanges, progressInfo)
            end
            if overflowInfo then
                table.insert(overflowChanges, overflowInfo)
            end
            self.snowManualData.stoneBook[stoneId] = {
                lv = tbl.lv,
                advlv = tbl.advlv,
                advexp = tbl.advexp,
                overflow = 0
            }
        end
    end
    if 0 < #progressChanges or 0 < #overflowChanges then
        self:ShowGemRewardPopup(progressChanges, overflowChanges)
    end
    self:sendNotification(ServiceEvent.SnowCmdSnowManualUpdateSnowCmd)
    self:UpdateSnowManualRedTip()
end

function SnowCrownProxy:CompareStoneData(stoneId, oldData, newData)
    if not newData then
        return nil, nil
    end
    local isNewStone = oldData == nil
    local oldAdvlv = oldData and oldData.advlv or 0
    local oldAdvexp = oldData and oldData.advexp or 0
    local newAdvlv = newData.advlv or 0
    local newAdvexp = newData.advexp or 0
    local overflow = newData.overflow or 0
    local stoneConfig = Table_SnowStone and Table_SnowStone[stoneId]
    local itemConfig = stoneConfig and Table_Item and Table_Item[stoneId]
    local quality = itemConfig and itemConfig.Quality or 1
    local stoneAdvanceCount = GameConfig.Snow and GameConfig.Snow.StoneAdvanceCount or {}
    local maxCount = stoneAdvanceCount[newAdvlv + 1] or 1
    local progressInfo = nil
    local hasProgressChange = isNewStone or newAdvlv ~= oldAdvlv or newAdvexp ~= oldAdvexp
    if hasProgressChange then
        local oldProgress = 0
        local newProgress = 0
        if oldAdvlv == newAdvlv then
            oldProgress = oldAdvexp / maxCount
            newProgress = newAdvexp / maxCount
        else
            newProgress = newAdvexp / maxCount
        end
        local progressDelta = newProgress - oldProgress
        progressInfo = {
            stoneId = stoneId,
            quality = quality,
            oldAdvlv = oldAdvlv,
            oldAdvexp = oldAdvexp,
            newAdvlv = newAdvlv,
            newAdvexp = newAdvexp,
            maxCount = maxCount,
            progressDelta = progressDelta,
            level = newData.lv,
            isNewStone = isNewStone
        }
    end
    local overflowInfo = nil
    if 0 < overflow then
        overflowInfo = {
            stoneId = stoneId,
            quality = quality,
            overflow = overflow,
            level = newData.lv,
            newAdvlv = newAdvlv
        }
    end
    return progressInfo, overflowInfo
end

function SnowCrownProxy:ShowGemRewardPopup(progressChanges, overflowChanges)
    if not progressChanges or #progressChanges == 0 then
        if not overflowChanges or #overflowChanges == 0 then
            return
        end
    end
    local Instance = GameFacade.Instance
    local sendNotification = Instance.sendNotification
    local JumpPanel = UIEvent.JumpPanel
    local tbl = { view = PanelConfig.SnowGemRewardPopup }
    local viewdata = {}
    viewdata.progressChanges = progressChanges or {}
    viewdata.overflowChanges = overflowChanges or {}
    tbl.viewdata = viewdata
    sendNotification(Instance, JumpPanel, tbl)
end

function SnowCrownProxy:RecvSnowManualEquipUpdateSnowCmd(data)
    if not data or not data.pos then
        return
    end
    local pos = data.pos
    if not self.snowManualData.positions[pos] then
        self.snowManualData.positions[pos] = { id = pos, equip = nil, stoneids = {} }
    end
    self.snowManualData.positions[pos].equip = self:ParseServerItemData(data.update)
    xdlog("RecvSnowManualEquipUpdateSnowCmd | pos:", pos, "| hasEquip:", data.update ~= nil)
    self:sendNotification(ServiceEvent.SnowCmdSnowManualEquipUpdateSnowCmd, { pos = pos })
    self:UpdateSnowManualRedTip()
end

function SnowCrownProxy:RecvSnowManualStoneUpdateSnowCmd(data)
    if not data then
        return
    end
    local equipPos = data.equip_pos
    local stonePos = data.stone_pos
    local stoneId = data.update
    if not self.snowManualData.positions[equipPos] then
        self.snowManualData.positions[equipPos] = { id = equipPos, equip = nil, stoneids = {} }
    end
    local posData = self.snowManualData.positions[equipPos]
    local stoneids = {}
    if posData.stoneids then
        TableUtility.ArrayShallowCopy(stoneids, posData.stoneids)
    end
    posData.stoneids = stoneids
    local idx = stonePos + 1
    local oldStoneId = stoneids[idx]
    local equipped = self.snowManualData.equippedStoneIDs
    if oldStoneId and 0 < oldStoneId then
        equipped[oldStoneId] = nil
    end
    if stoneId and 0 < stoneId then
        equipped[stoneId] = true
    end
    stoneids[idx] = stoneId
    xdlog("RecvSnowManualStoneUpdateSnowCmd | equipPos:", equipPos, "| stonePos:", stonePos,
        "| stoneId:", stoneId)
    self:UpdateSnowManualRedTip()
end

function SnowCrownProxy:RequestOperSnowEquip(oper, pos, equipGuid)
    xdlog("RequestOperSnowEquip", oper, pos, equipGuid)
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallOperSnowEquipSnowCmd(oper, pos, equipGuid)
    end
end

function SnowCrownProxy:RequestOperSnowStone(oper, equipPos, stonePos, stoneId)
    xdlog("RequestOperSnowStone", oper, equipPos, stonePos, stoneId)
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallOperSnowStoneSnowCmd(oper, equipPos, stonePos, stoneId)
    end
end

function SnowCrownProxy:GetSlotEquipData(slotIndex)
    local posData = self.snowManualData.positions[slotIndex]
    if not posData or not posData.equip then
        return nil
    else
        return posData.equip
    end
end

function SnowCrownProxy:GetSlotGemData(slotIndex, gemIndex)
    local posData = self.snowManualData.positions[slotIndex]
    if not posData or not posData.stoneids then
        return nil
    end
    local stoneId = posData.stoneids[gemIndex]
    if not stoneId or not (0 < stoneId) then
        return nil
    end
    local bookData = self.snowManualData.stoneBook[stoneId]
    local tbl = { id = stoneId }
    tbl.level = bookData and bookData.lv or 0
    tbl.starLevel = bookData and bookData.advlv or 0
    tbl.advexp = bookData and bookData.advexp or 0
    return tbl
end

function SnowCrownProxy:GetStoneBookData(stoneId)
    return self.snowManualData.stoneBook[stoneId]
end

function SnowCrownProxy:GetGemLevel(gemId)
    local bookData = self.snowManualData.stoneBook[gemId]
    if not bookData then
        return 0
    end
    return bookData.lv or 0
end

function SnowCrownProxy:GetGemAdvanceLevel(gemId)
    local bookData = self.snowManualData.stoneBook[gemId]
    if not bookData then
        return 0
    end
    return bookData.advlv or 0
end

function SnowCrownProxy:IsGemUnlocked(gemId)
    return self.snowManualData.stoneBook[gemId] ~= nil
end

function SnowCrownProxy:IsGemEquipped(stoneID)
    if not stoneID then
        return false
    end
    local equipped = self.snowManualData and self.snowManualData.equippedStoneIDs
    return equipped ~= nil and equipped[stoneID] == true
end

function SnowCrownProxy:GetUnlockedGemIds()
    local unlockedIds = {}
    for id, _ in pairs(self.snowManualData.stoneBook) do
        unlockedIds[id] = true
    end
    return unlockedIds
end

function SnowCrownProxy:GetCrownIdByGroupId(groupId)
    if not self.snowData or not self.snowData.crowndata or not self.snowData.crowndata.ids then
        return groupId * 100
    end
    for i = 1, #self.snowData.crowndata.ids do
        local id = self.snowData.crowndata.ids[i]
        if id // 100 == groupId then
            return id
        end
    end
    return groupId * 100
end

function SnowCrownProxy:GetSnowCrownGuidFromBag()
    if not BagProxy.Instance then
        return nil
    end
    local item = BagProxy.Instance:GetItemByStaticID(SnowCrownProxy.SNOW_CROWN_ITEM_ID)
    if item and item.staticData and item.staticData.id == SnowCrownProxy.SNOW_CROWN_ITEM_ID then
        return item.id
    end
    local items = BagProxy.Instance:GetItemsByStaticID(SnowCrownProxy.SNOW_CROWN_ITEM_ID)
    if items and 0 < #items and items[1] then
        return items[1].id
    end
    if not BagProxy.Instance.roleEquip then
        return nil
    end
    do
        local equipItems = BagProxy.Instance.roleEquip:GetItems()
        if not equipItems then
            return nil
        end
        for i = 1, #equipItems do
            local equipItem = equipItems[i]
            if equipItem
                and equipItem.staticData
                and equipItem.staticData.id == SnowCrownProxy.SNOW_CROWN_ITEM_ID then
                return equipItem.id
            end
        end
    end
    return nil
end

function SnowCrownProxy:RecvSnowHeadQuerySnowCmd(data)
    if not data then
        return
    end
    self.currentGuid = self:GetSnowCrownGuidFromBag()
    if data.data and data.data.fashiondatas then
        for i = 1, #data.data.fashiondatas do
            local fashionData = data.data.fashiondatas[i]
            if fashionData then
                if fashionData.fashionids then
                    xdlog("RecvSnowHeadQuerySnowCmd | pos:", fashionData.pos, "| fashionids:",
                        TableUtil.TableToStrEx(fashionData.fashionids))
                end
                if fashionData.useid then
                    xdlog("RecvSnowHeadQuerySnowCmd | pos:", fashionData.pos, "| useid:",
                        fashionData.useid)
                end
            end
        end
    end
    xdlog("独立ID", self.currentGuid)
    if data.data then
        self.snowData = self:CacheSnowData(data.data)
    end
end

function SnowCrownProxy:CacheSnowData(sourceData)
    if not sourceData then
        return nil
    end
    local cachedData = {}
    cachedData.batch = sourceData.batch
    cachedData.level = sourceData.level
    cachedData.open = sourceData.open
    cachedData.usemode = sourceData.usemode
    if sourceData.modedatas then
        cachedData.modedatas = {}
        for i = 1, #sourceData.modedatas do
            local modeData = sourceData.modedatas[i]
            if modeData then
                local cachedModeData = { mode = modeData.mode, activateids = {} }
                if modeData.activateids then
                    for j = 1, #modeData.activateids do
                        cachedModeData.activateids[j] = modeData.activateids[j]
                    end
                end
                cachedData.modedatas[i] = cachedModeData
            end
        end
    end
    if sourceData.fashiondatas then
        cachedData.fashiondatas = {}
        for i = 1, #sourceData.fashiondatas do
            local fashionData = sourceData.fashiondatas[i]
            if fashionData then
                local cachedFashionData = {}
                for k, v in pairs(fashionData) do
                    if type(v) == "table" then
                        if v[1] then
                            cachedFashionData[k] = {}
                            for j = 1, #v do
                                cachedFashionData[k][j] = v[j]
                            end
                        else
                            cachedFashionData[k] = {}
                            for key, val in pairs(v) do
                                cachedFashionData[k][key] = val
                            end
                        end
                    else
                        cachedFashionData[k] = v
                    end
                end
                cachedData.fashiondatas[i] = cachedFashionData
            end
        end
    end
    if not sourceData.crowndata then
        return cachedData
    end
    cachedData.crowndata = {}
    if not sourceData.crowndata.ids then
        return cachedData
    end
    cachedData.crowndata.ids = {}
    for i = 1, #sourceData.crowndata.ids do
        cachedData.crowndata.ids[i] = sourceData.crowndata.ids[i]
    end
    return cachedData
end

function SnowCrownProxy:GetCurrentLevel()
    return (not self.snowData or not self.snowData.level) and 0 or self.snowData.level
end

function SnowCrownProxy:GetCurrentBatch()
    return (not self.snowData or not self.snowData.batch) and 1 or self.snowData.batch
end

function SnowCrownProxy:GetCurrentUseMode()
    if not self.snowData or not self.snowData.usemode then
        return SnowCrownProxy.ModeEnum.Atk
    else
        return self.snowData.usemode
    end
end

function SnowCrownProxy:ModeEnumToString(modeEnum)
    if modeEnum == SnowCrownProxy.ModeEnum.Atk then
        return "Atk"
    end
    if modeEnum == SnowCrownProxy.ModeEnum.Def then
        return "Def"
    end
    return modeEnum == SnowCrownProxy.ModeEnum.Ele and "Element" or "Atk"
end

function SnowCrownProxy:StringToModeEnum(modeString)
    if modeString == "Atk" then
        return SnowCrownProxy.ModeEnum.Atk
    end
    if modeString == "Def" then
        return SnowCrownProxy.ModeEnum.Def
    end
    if modeString == "Element" then
        return SnowCrownProxy.ModeEnum.Ele
    else
        return SnowCrownProxy.ModeEnum.Atk
    end
end

function SnowCrownProxy:GetActivatedIdsByMode(modeEnum)
    if not self.snowData or not self.snowData.modedatas then
        return {}
    end
    for i = 1, #self.snowData.modedatas do
        local modeData = self.snowData.modedatas[i]
        if modeData and modeData.mode == modeEnum and modeData.activateids then
            return modeData.activateids
        end
    end
    return {}
end

function SnowCrownProxy:GetNodeDatasByBatchAndMode(batch, modeEnum)
    local nodeDatas = {}
    local activatedIds = self:GetActivatedIdsByMode(modeEnum)
    local activatedIdsMap = {}
    for i = 1, #activatedIds do
        activatedIdsMap[ activatedIds[i] ] = true
    end
    for id, config in pairs(Table_SnowMode) do
        if config.Batch == batch and config.Mode == modeEnum then
            local isUnlocked = activatedIdsMap[id] == true
            table.insert(nodeDatas,
                { id = id, config = config, isActivated = isUnlocked, isUnlocked = isUnlocked })
        end
    end
    table.sort(nodeDatas,
        function(a, b)
            local idA = a.id or 0
            local idB = b.id or 0
            return idA < idB
        end)
    return nodeDatas
end

SnowCrownProxy.StageMenuIdMap = { [1] = nil, [2] = 19393, [3] = 19394 }

function SnowCrownProxy:IsStageUnlocked(stage)
    local currentBatch = self:GetCurrentBatch()
    return stage <= currentBatch
end

function SnowCrownProxy:GetStageLabelText(stage)
    local isUnlocked = self:IsStageUnlocked(stage)
    if isUnlocked then
        if GameConfig.Snow and GameConfig.Snow.BatchInfo and GameConfig.Snow.BatchInfo[stage] then
            local name = GameConfig.Snow.BatchInfo[stage].name
            if name and name ~= "" then
                return name
            end
        end
        local stageTextKey = "CrownCustomPage_Stage" .. stage
        return ZhString[stageTextKey] or "阶段" .. stage
    end
    local menuId = SnowCrownProxy.StageMenuIdMap[stage]
    if not menuId or not Table_Menu[menuId] then
        return ""
    end
    return Table_Menu[menuId].text or ""
end

function SnowCrownProxy:GetFashionDatas()
    return (not self.snowData or not self.snowData.fashiondatas) and {}
        or self.snowData.fashiondatas
end

function SnowCrownProxy:GetTotalAttrsByMode(modeEnum)
    if not self.snowData then
        return {}
    end
    local activatedIds = self:GetActivatedIdsByMode(modeEnum)
    if not activatedIds or #activatedIds == 0 then
        return {}
    end
    local activatedIdsMap = {}
    for i = 1, #activatedIds do
        activatedIdsMap[ activatedIds[i] ] = true
    end
    local attrSumMap = {}
    for id, config in pairs(Table_SnowMode) do
        if config.Mode == modeEnum and activatedIdsMap[id] and config.Attr then
            for attrName, attrValue in pairs(config.Attr) do
                if not attrSumMap[attrName] then
                    attrSumMap[attrName] = 0
                end
                attrSumMap[attrName] = attrSumMap[attrName] + (attrValue or 0)
            end
        end
    end
    local attrList = {}
    for varName, totalValue in pairs(attrSumMap) do
        local propConfig = Game.Config_PropName and Game.Config_PropName[varName]
        local roleDataId = propConfig and propConfig.id or 9999
        table.insert(attrList,
            {
                varName = varName,
                value = totalValue,
                roleDataId = roleDataId,
                propConfig = propConfig
            })
    end
    table.sort(attrList,
        function(a, b)
            return a.roleDataId < b.roleDataId
        end)
    return attrList
end

function SnowCrownProxy:RequestLevelUp()
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallSnowHeadLvupSnowCmd(nil)
    end
end

function SnowCrownProxy:RequestActive(id)
    if not id then
        return
    end
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallSnowHeadActiveSnowCmd(nil, id)
    end
end

function SnowCrownProxy:RequestModeChange(modeEnum)
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallSnowHeadModeChangeSnowCmd(nil, modeEnum)
    end
end

function SnowCrownProxy:RequestQuery()
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallSnowHeadQuerySnowCmd()
    end
end

SnowCrownProxy.GlobalTab = 2

function SnowCrownProxy:IsGlobalRow(v)
    return v ~= nil and v.Tab == SnowCrownProxy.GlobalTab and v.Circle ~= nil and v.Slot ~= nil
end

function SnowCrownProxy:GetGlobalSlotList(circle)
    if not circle or not Table_SnowCrown then
        return {}
    end
    self.globalSlotListCache = self.globalSlotListCache or {}
    if self.globalSlotListCache[circle] then
        return self.globalSlotListCache[circle]
    end
    local slots = {}
    local slotMap = {}
    for id, v in pairs(Table_SnowCrown) do
        if v.Tab == SnowCrownProxy.GlobalTab and v.Circle == circle and v.Slot then
            local isLock = v.IsLock == 1
            local batch = v.Batch or 1
            local info = slotMap[v.Slot]
            if info then
                local value = v.Level or 0
                if info.maxLevel < value then
                    info.maxLevel = v.Level
                end
                if isLock then
                    info.isLock = true
                end
                if batch < info.batch then
                    info.batch = batch
                end
            else
                local tbl = { slot = v.Slot, groupId = id // 100 }
                tbl.maxLevel = v.Level or 1
                tbl.isLock = isLock
                tbl.batch = batch
                info = tbl
                slotMap[v.Slot] = info
                slots[#slots + 1] = info
            end
        end
    end
    table.sort(slots,
        function(a, b)
            return a.slot < b.slot
        end)
    self.globalSlotListCache[circle] = slots
    return slots
end

function SnowCrownProxy:IsGlobalCircleUnlocked(circle)
    local slots = self:GetGlobalSlotList(circle)
    if #slots == 0 then
        return false
    end
    local circleBatch = slots[1].batch
    for i = 2, #slots do
        if slots[i].batch and slots[i].batch < circleBatch then
            circleBatch = slots[i].batch
        end
    end
    if not circleBatch then
        return false
    end
    return circleBatch <= self:GetCurrentBatch()
end

function SnowCrownProxy:GetGlobalSlotInfo(circle, slot)
    local slots = self:GetGlobalSlotList(circle)
    for i = 1, #slots do
        if slots[i].slot == slot then
            return slots[i]
        end
    end
    return nil
end

function SnowCrownProxy:GetGlobalSlotLevel(circle, slot)
    local info = self:GetGlobalSlotInfo(circle, slot)
    if info then
        local id = self:GetCrownIdByGroupId(info.groupId)
        return id % 100
    else
        return 0
    end
end

function SnowCrownProxy:GetGlobalSlotData(circle, slot)
    local info = self:GetGlobalSlotInfo(circle, slot)
    if not info then
        return nil
    end
    local level = self:GetGlobalSlotLevel(circle, slot)
    local id = info.groupId * 100 + level
    local staticData = Table_SnowCrown[id]
    if not staticData then
        level = 0
        staticData = Table_SnowCrown[info.groupId * 100 + 1]
    end
    local tbl = {
        id = id,
        level = level,
        staticData = staticData,
        isLock = info.isLock,
        isGrey = level <= 0,
        tab = SnowCrownProxy.GlobalTab,
        circle = circle,
        slot = slot
    }
    return tbl
end

function SnowCrownProxy:RequestGlobalActive(id)
    if not id then
        return
    end
    if ServiceSnowCmdProxy.Instance then
        ServiceSnowCmdProxy.Instance:CallSnowCrownActiveSnowCmd(id, false)
    end
end

function SnowCrownProxy:GetGlobalCircle()
    return self.globalCircle
end

function SnowCrownProxy:SetGlobalCircle(circle)
    self.globalCircle = circle
end

function SnowCrownProxy:IsGlobalFirstEnterHandled()
    return self.globalFirstEnterHandled == true
end

function SnowCrownProxy:MarkGlobalFirstEnterHandled()
    self.globalFirstEnterHandled = true
end

function SnowCrownProxy:GetInnerTab()
    return self.innerTab
end

function SnowCrownProxy:SetInnerTab(index)
    self.innerTab = index
end

function SnowCrownProxy:IsGlobalCircleMaxed(circle)
    local slots = self:GetGlobalSlotList(circle)
    if #slots == 0 then
        return false
    end
    for i = 1, #slots do
        local info = slots[i]
        local globalSlotLevel = self:GetGlobalSlotLevel(circle, info.slot)
        if globalSlotLevel < (info.maxLevel or 0) then
            return false
        end
    end
    return true
end

function SnowCrownProxy:ClearGlobalSlotCache()
    self.globalSlotListCache = nil
end

SnowCrownProxy.TestData = {
    guid = "test_guid_001",
    data = {
        batch = 2,
        level = 10,
        open = true,
        usemode = SnowCrownProxy.ModeEnum.Atk,
        modedatas = {
            { mode = SnowCrownProxy.ModeEnum.Atk, activateids = { 1, 3, 5, 7, 9 } },
            {
                mode = SnowCrownProxy.ModeEnum.Def,
                activateids = { 46, 48, 50, 52, 54, 56, 58, 60, 62 }
            },
            { mode = SnowCrownProxy.ModeEnum.Ele, activateids = { 91, 93 } }
        },
        fashiondatas = { { pos = 1, useid = 45563, fashionids = { 45563, 45564 } } },
        crowndata = { ids = { 1001, 1002 } }
    }
}

function SnowCrownProxy:GetEquippedHeadFashionIds(userData)
    if not userData then
        return {}
    end
    local bytes = userData:GetBytes(UDEnum.HEAD_FASHION)
    if not bytes or bytes == "" then
        return {}
    end
    local fashionIds = {}
    local rets = string.split(bytes, ";")
    for i = 1, #rets do
        local fashionId = tonumber(rets[i])
        if fashionId and 0 < fashionId then
            table.insert(fashionIds, fashionId)
        end
    end
    return fashionIds
end

function SnowCrownProxy:GetUnlockedFashionIdsByPos(pos)
    if not self.snowData or not self.snowData.fashiondatas then
        return {}
    end
    for i = 1, #self.snowData.fashiondatas do
        local fashionData = self.snowData.fashiondatas[i]
        if fashionData and fashionData.pos == pos and fashionData.fashionids then
            return fashionData.fashionids
        end
    end
    return {}
end

function SnowCrownProxy:GetEquippedFashionIdByPos(pos)
    if not self.snowData or not self.snowData.fashiondatas then
        return nil
    end
    for i = 1, #self.snowData.fashiondatas do
        local fashionData = self.snowData.fashiondatas[i]
        if not (not fashionData or fashionData.pos ~= pos) then
            local useid = fashionData.useid or 0
            return useid
        end
    end
    return nil
end

function SnowCrownProxy:IsFashionIndexInGroup(pos, index, group)
    if not pos or not index or not group or index <= 0 then
        return false
    end
    return SnowCrownProxy.GetFashionGroup(pos, index) == group
end

function SnowCrownProxy:GetFirstFashionIndexByGroup(pos, group, unlockedOnly)
    if not pos or not group then
        return nil
    end
    local fashionList = self:GetFashionDataListByPos(pos)
    for i = 1, #fashionList do
        local fashionData = fashionList[i]
        if not (not fashionData or fashionData.group ~= group) then
            if not unlockedOnly or fashionData.isUnlocked then
                return fashionData.index
            end
        end
    end
    return nil
end

function SnowCrownProxy:GetCurrentFashionGroup()
    for pos = 1, 3 do
        local index = self:GetEquippedFashionIdByPos(pos)
        local group = SnowCrownProxy.GetFashionGroup(pos, index)
        if group then
            return group
        end
    end
    return nil
end

function SnowCrownProxy:GetCompatibleFashionIndex(pos, group, allowEmpty, forceFirstUnlocked)
    if forceFirstUnlocked then
        local index = self:GetFirstFashionIndexByGroup(pos, group, true)
        if index then
            return index
        end
        return allowEmpty and 0 or nil
    end
    local equippedIndex = self:GetEquippedFashionIdByPos(pos)
    if self:IsFashionIndexInGroup(pos, equippedIndex, group) then
        return equippedIndex
    end
    local index = self:GetFirstFashionIndexByGroup(pos, group, true)
    if index then
        return index
    end
    return allowEmpty and 0 or nil
end

function SnowCrownProxy:GetCompatibleFashionIndexes(selectedPos, selectedIndex,
    forceFirstUnlockedWhenSwitchGroup)
    if not selectedPos or not selectedIndex or selectedIndex <= 0 then
        return nil
    end
    local group = SnowCrownProxy.GetFashionGroup(selectedPos, selectedIndex)
    if not group then
        return nil
    end
    local currentGroup = self:GetCurrentFashionGroup()
    local forceFirstUnlocked = forceFirstUnlockedWhenSwitchGroup
        and currentGroup
        and currentGroup ~= group
    local indexes = {}
    for pos = 1, 3 do
        local allowEmpty = pos == 3 and selectedPos ~= 3
        if pos ~= selectedPos or forceFirstUnlocked then
            indexes[pos] = self:GetCompatibleFashionIndex(pos, group, allowEmpty, forceFirstUnlocked)
        else
            indexes[pos] = selectedIndex
        end
        if (not indexes[pos] or indexes[pos] <= 0) and not allowEmpty then
            return nil
        end
    end
    return indexes
end

function SnowCrownProxy:GetCompatibleFashionUseOps(selectedPos, selectedIndex,
    forceFirstUnlockedWhenSwitchGroup)
    local indexes = self:GetCompatibleFashionIndexes(selectedPos, selectedIndex,
        forceFirstUnlockedWhenSwitchGroup)
    if not indexes then
        return nil
    end
    local ops = {}
    for pos = 1, 3 do
        local currentIndex = self:GetEquippedFashionIdByPos(pos) or 0
        local targetIndex = indexes[pos] or 0
        if currentIndex ~= targetIndex then
            if 0 < targetIndex or pos == 3 then
                table.insert(ops, { pos = pos, index = targetIndex })
            end
        end
    end
    table.sort(ops,
        function(a, b)
            if a.pos == selectedPos then
                return true
            end
            if b.pos == selectedPos then
                return false
            end
            return a.pos < b.pos
        end)
    return ops, indexes
end

function SnowCrownProxy:GetFashionIdsByPos(pos)
    local fashionIds = {}
    for id, config in pairs(Table_SnowFashion) do
        if config.Pos == pos then
            table.insert(fashionIds, id)
        end
    end
    return fashionIds
end

function SnowCrownProxy:GetFashionDataListByPos(pos, group)
    local unlockedIndexes = self:GetUnlockedFashionIdsByPos(pos)
    local unlockedIndexMap = {}
    for i = 1, #unlockedIndexes do
        unlockedIndexMap[ unlockedIndexes[i] ] = true
    end
    local equippedIndex = self:GetEquippedFashionIdByPos(pos)
    local fashionList = {}
    for id, config in pairs(Table_SnowFashion) do
        local configGroup = config.Group or 1
        if config.Pos == pos then
            if not group or configGroup == group then
                local isUnlocked = not config.Menu
                    or config.Menu == 0
                    or config.Index and unlockedIndexMap[config.Index] == true
                local isEquipped
                if equippedIndex == nil or not (0 < equippedIndex) then
                    isEquipped = false
                else
                    isEquipped = config.Index and equippedIndex == config.Index
                end
                local unlockDesc = ""
                if not isUnlocked and config.Menu then
                    local menuConfig = Table_Menu[config.Menu]
                    if menuConfig and menuConfig.Tip then
                        unlockDesc = menuConfig.Tip
                    end
                end
                local itemId = config.item
                table.insert(fashionList,
                    {
                        id = id,
                        itemId = itemId,
                        index = config.Index,
                        group = configGroup,
                        isUnlocked = isUnlocked,
                        isEquipped = isEquipped,
                        unlockDesc = unlockDesc,
                        config = config
                    })
            end
        end
    end
    table.sort(fashionList,
        function(a, b)
            if not a.index or not b.index then
                return (a.id or 0) < (b.id or 0)
            else
                return (a.index or 0) < (b.index or 0)
            end
        end)
    return fashionList
end

function SnowCrownProxy:LoadTestData()
    local testData = SnowCrownProxy.TestData
    if testData and testData.data then
        self.currentGuid = testData.guid
        self.snowData = testData.data
        helplog("SnowCrownProxy:LoadTestData 已加载测试数据", "batch:", self.snowData.batch,
            "level:", self.snowData.level)
    end
end
