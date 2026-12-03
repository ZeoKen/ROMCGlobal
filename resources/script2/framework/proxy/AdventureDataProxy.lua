-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/AdventureDataProxy.txt

AdventureDataProxy = class("AdventureDataProxy", pm.Proxy)
AdventureDataProxy.Instance = nil
AdventureDataProxy.NAME = "AdventureDataProxy"
autoImport("AdventureBagData")
autoImport("AdventureCollectionGroupData")
autoImport("WholeQuestData")
autoImport("Table_ItemBeTransformedWay")
autoImport("Table_AdventureValue")
autoImport("Table_AdventureItem")
autoImport("Table_AdventureSkill")
autoImport("PersonalPictureManager")
autoImport("MySceneryPictureManager")
AdventureDataProxy.Instance = nil
AdventureDataProxy.InitBag = {
    SceneManual_pb.EMANUALTYPE_FASHION, SceneManual_pb.EMANUALTYPE_CARD,
    SceneManual_pb.EMANUALTYPE_EQUIP, SceneManual_pb.EMANUALTYPE_ITEM,
    SceneManual_pb.EMANUALTYPE_MOUNT, SceneManual_pb.EMANUALTYPE_MONSTER,
    SceneManual_pb.EMANUALTYPE_NPC, SceneManual_pb.EMANUALTYPE_MAP,
    SceneManual_pb.EMANUALTYPE_ACHIEVE, SceneManual_pb.EMANUALTYPE_SCENERY,
    SceneManual_pb.EMANUALTYPE_COLLECTION, SceneManual_pb.EMANUALTYPE_RESEARCH,
    SceneManual_pb.EMANUALTYPE_HAIRSTYLE, SceneManual_pb.EMANUALTYPE_PET,
    SceneManual_pb.EMANUALTYPE_MATE, SceneManual_pb.EMANUALTYPE_TOY,
    SceneManual_pb.EMANUALTYPE_PRESTIGE, SceneManual_pb.EMANUALTYPE_FURNITURE
}
AdventureDataProxy.NoServerSyncType = {
    SceneManual_pb.EMANUALTYPE_EQUIP, SceneManual_pb.EMANUALTYPE_HAIRSTYLE,
    SceneManual_pb.EMANUALTYPE_ITEM
}
AdventureDataProxy.DeathDrop = {
    SceneManual_pb.EMANUALTYPE_CARD, SceneManual_pb.EMANUALTYPE_FASHION,
    SceneManual_pb.EMANUALTYPE_EQUIP, SceneManual_pb.EMANUALTYPE_ITEM,
    SceneManual_pb.EMANUALTYPE_MOUNT, SceneManual_pb.EMANUALTYPE_COLLECTION
}
AdventureDataProxy.FilterPropType = {
    "AttrChange", "AddBuff", "BattleAttr", "ChangeScale", "ForceAttr", "ImmuneStatus",
    "ResistStatus", "StatusChange", "HSPChange"
}
AdventureDataProxy.FilterSkillType = {
    "AffactSkill", "DeepHide", "AddSkillCD", "BuffSpeedUp", "DelSkillStatus", "GetSkill",
    "ReplaceSkill", "UseSkill"
}
AdventureDataProxy.NoItemTipStageType = { ShowLeft = 1, ShowRight = 2, ShowAll = 3, CloseAll = 4 }
AdventureDataProxy.LabelType = { Common = 1, Status = 2, Count = 3 }
AdventureDataProxy.MonthCardTabId = 1052
AdventureDataProxy.RefineLvAttrMenuId = 6400
local tempArrayData = {}

function AdventureDataProxy:ctor(proxyName, data)
    self.proxyName = proxyName or AdventureDataProxy.NAME
    if AdventureDataProxy.Instance == nil then
        AdventureDataProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.validAdventureType = {}
    self:InitMapRange()
    self:initTableItemTypeAdventure()
    self.bagMap = {}
    self.NpcCount = 0
    self.NpcCount = Table_AdventureValue.npc.count
    for k, v in pairs(AdventureDataProxy.InitBag) do
        local bagData = AdventureBagData.new(nil, v)
        self.bagMap[v] = bagData
    end
    self.finishGenThumbnail = true
    self.tobeGenList = {}
    self.collectionGroupDatas = {}
    self.tempScenerys = {}
    self.tempAlbumTime = 0
    self:initBagData()
    self.hasCountNpsDeathDrop = {}
    self.hasCountNps = {}
    self.hasCountMap = {}
    self.hasCountMenu = {}
    self.hasCountCollection = {}
    self.adventurePropClassify = {}
    self.fashionGroupData = {}
    self.propTypeDatas = {}
    self.zoneProcessDatas = {}
    self.collectionManualDatas = {}
    self:initFashionGroupData()
    self:InitBuffStateEffectMap()
end

function AdventureDataProxy:InitBuffStateEffectMap()
    if not self.buffStateEffectMap then
        self.buffStateEffectMap = {}
    end
    local datas = GameConfig.PropTag.CombatTag
    local tagets = GameConfig.StateEffect2PropTag
    if not datas or not tagets then
        return
    end
    for i = 1, #datas do
        for k = 1, #tagets do
            if tagets[k] == i then
                self.buffStateEffectMap[ tagets[k] ] = k
            end
        end
    end
end

function AdventureDataProxy:GetBuffStateEffectMapValue(key)
    return self.buffStateEffectMap[key]
end

local tempTable = {}

function AdventureDataProxy:initFashionGroupData()
    TableUtility.ArrayClear(self.fashionGroupData)
    for k, v in pairs(Table_Equip) do
        if v.GroupID and not v.GroupID ~= k then
            local tb = self.fashionGroupData[v.GroupID] or {}
            tb[#tb + 1] = v
            self.fashionGroupData[v.GroupID] = tb
        end
    end
    for k, v in pairs(self.fashionGroupData) do
        table.sort(v,
            function(l, r)
                return l.id < r.id
            end)
    end
end

function AdventureDataProxy:initBagData()
    for i = 1, #Table_AdventureItem do
        local id = Table_AdventureItem[i]
        local staticData = Table_Item[id]
        if staticData and not staticData.Delete then
            tempTable.id = id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_UNLOCK
            for i2 = 1, #AdventureDataProxy.NoServerSyncType do
                local type = AdventureDataProxy.NoServerSyncType[i2]
                local bagData = self.bagMap[type]
                local item = AdventureItemData.new(tempTable, type)
                local tab = bagData:getTabByItemAndType(item, type)
                if tab and tab.tab.id ~= AdventureDataProxy.MonthCardTabId then
                    bagData:AddItem(item, type)
                    break
                end
            end
        end
    end
    local type = SceneManual_pb.EMANUALTYPE_MATE
    local bagData = self.bagMap[type]
    for k, v in pairs(Table_MercenaryCat) do
        if v.AdventureValue == -1 and v.MonsterID then
            tempTable.id = v.MonsterID
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            local item = AdventureItemData.new(tempTable, type)
            item:setCatId(v.id)
            local tab = bagData:getTabByItemAndType(item, type)
            if tab then
                bagData:AddItem(item, type)
            end
        end
    end
    type = SceneManual_pb.EMANUALTYPE_COLLECTION
    bagData = self.bagMap[type]
    self.advRewardCollectionNameMap = {}
    for k, v in pairs(Table_Collection) do
        local groupData = AdventureCollectionGroupData.new(k)
        self.collectionGroupDatas[#self.collectionGroupDatas + 1] = groupData
        for i = 1, #v.ItemId do
            local single = v.ItemId[i]
            local oldItem = bagData:GetItemByStaticID(single)
            if oldItem then
                oldItem:setCollectionGroupId(v.GroupID)
            else
                tempTable.id = single
                tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
                local item = AdventureItemData.new(tempTable, type)
                item:setCollectionGroupId(k)
                item:SetQuestId(v.Quests and v.Quests[i])
                local tab = bagData:getTabByItemAndType(item, type)
                if tab then
                    bagData:AddItem(item, type)
                    groupData:addCollectionData(item)
                end
            end
        end
        for _, team in pairs(v.AdventureReward) do
            self.advRewardCollectionNameMap[team] = v.Name
        end
    end
    local tb = GameConfig.Pet.cancel_special_effects or {}
    type = SceneManual_pb.EMANUALTYPE_PET
    bagData = self.bagMap[type]
    for k, v in pairs(Table_Pet) do
        if TableUtility.ArrayFindIndex(tb, v.id) == 0 then
            tempTable.id = v.id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            local item = AdventureItemData.new(tempTable, type)
            local tab = item.staticData and bagData:getTabByItemAndType(item, type)
            if tab then
                bagData:AddItem(item, type)
            end
        end
    end
    local itemData = nil
    local HideMounts = GameConfig.Pet.HideMounts
    tb = HideMounts or _EmptyTable
    type = SceneManual_pb.EMANUALTYPE_MOUNT
    bagData = self.bagMap[type]
    for k, v in pairs(Table_Mount) do
        if TableUtility.ArrayFindIndex(tb, v.id) == 0 then
            itemData = Table_Item[v.id]
            if itemData
                and itemData.AdventureValue
                and itemData.AdventureValue ~= 0
                and itemData.Type ~= 101 then
                tempTable.id = v.id
                tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
                local item = AdventureItemData.new(tempTable, type)
                local tab = bagData:getTabByItemAndType(item, type)
                if tab then
                    bagData:AddItem(item, type)
                end
            end
        end
    end
    type = SceneManual_pb.EMANUALTYPE_PRESTIGE
    bagData = self.bagMap[type]
    for k, v in pairs(Table_Prestige) do
        tempTable.id = v.id
        tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
        local item = AdventureItemData.new(tempTable, type)
        local tab = bagData:getTabByItemAndType(item, type)
        if tab then
            bagData:AddItem(item, type)
        end
    end
    type = SceneManual_pb.EMANUALTYPE_FURNITURE
    bagData = self.bagMap[type]
    for k, v in pairs(Table_HomeFurniture) do
        itemData = Table_Item[v.id]
        if v.HideInAdventure ~= 1 and itemData and itemData.AdventureValue ~= 0 then
            tempTable.id = v.id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            local item = AdventureItemData.new(tempTable, type)
            local tab = bagData:getTabByItemAndType(item, type)
            if tab then
                bagData:AddItem(item, type)
            end
        end
    end
    for k, v in pairs(Table_HomeFurnitureMaterial) do
        itemData = Table_Item[v.id]
        if v.HideInAdventure ~= 1 and itemData and itemData.AdventureValue ~= 0 then
            tempTable.id = v.id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            local item = AdventureItemData.new(tempTable, type)
            local tab = bagData:getTabByItemAndType(item, type)
            if tab then
                bagData:AddItem(item, type)
            end
        end
    end
end

function AdventureDataProxy:initTableItemTypeAdventure()
    self.categoryDatas = {}
    self.categoryDatas[SceneManual_pb.EMANUALTYPE_HOMEPAGE] = {
        staticData = Table_ItemTypeAdventureLog[SceneManual_pb.EMANUALTYPE_HOMEPAGE]
    }
    for k, v in pairs(Table_ItemTypeAdventureLog) do
        if v.type and self:GetAdventureTypeExist(v.type, k) then
            local categorys = self.categoryDatas[v.type]
                or { staticData = Table_ItemTypeAdventureLog[v.type] }
            local childs = categorys.childs or {}
            local child = childs[k] or { staticData = v }
            local types = child.types or {}
            for k1, v1 in pairs(Table_ItemType) do
                if v1.AdventureLogGroup and v1.AdventureLogGroup == k then
                    table.insert(types, v1.id)
                end
            end
            child.types = types
            childs[k] = child
            categorys.childs = childs
            self.categoryDatas[v.type] = categorys
        end
        if v.Classify then
            local classifyData = Table_ItemTypeAdventureLog[v.Classify]
            if classifyData and self:GetAdventureTypeExist(classifyData.type, v.Classify) then
                local categorys = self.categoryDatas[classifyData.type]
                    or { staticData = Table_ItemTypeAdventureLog[classifyData.type] }
                local childs = categorys.childs or {}
                local child = childs[classifyData.id] or { staticData = classifyData }
                local classifys = child.classifys or {}
                table.insert(classifys, v)
                child.classifys = classifys
                childs[classifyData.id] = child
                categorys.childs = childs
                self.categoryDatas[classifyData.type] = categorys
            end
        end
    end
end

function AdventureDataProxy:GetCollectionGroup(groupId)
    for i = 1, #self.collectionGroupDatas do
        local single = self.collectionGroupDatas[i]
        if single.staticId == groupId then
            return single
        end
    end
end

function AdventureDataProxy:GetAllUnlockCollectionGroups()
    local list = {}
    for i = 1, #self.collectionGroupDatas do
        local single = self.collectionGroupDatas[i]
        if single:IsUnlock() then
            list[#list + 1] = single
        end
    end
    return list
end

function AdventureDataProxy:GetCollectionsByGroup(groupId)
    local groupData = self:GetCollectionGroup(groupId)
    if groupData then
        return groupData.collections
    else
        return
    end
end

function AdventureDataProxy:CheckItemIsCollection(itemdata)
    local bagData = self.bagMap[SceneManual_pb.EMANUALTYPE_COLLECTION]
    local tab
    return not (not bagData or tab == nil)
end

function AdventureDataProxy:NewMapAdd(mapId)
    if self.hasCountMap[mapId] then
        return
    end
    self.hasCountMap[mapId] = true
    local mapData = Table_Map[mapId]
    if not mapData then
        return
    end
    self:NewCollectionAdd(mapId)
    do
        local sceneName = mapData.NameEn
        sceneName = "Scene_" .. sceneName
        local sceneInfo = autoImport(sceneName)
        local scenePartInfo = nil
        if sceneInfo and sceneInfo.PVE then
            scenePartInfo = sceneInfo.PVE
            if scenePartInfo and scenePartInfo.nps and 0 < #scenePartInfo.nps then
                local nps = scenePartInfo.nps
                for i = 1, #nps do
                    local npcId = nps[i].ID
                    self:NewMonsterAdd(npcId)
                end
            end
        end
        package.loaded[getFullPath(sceneName)] = nil
        for k, v in pairs(Table_Boss) do
            for i = 1, #v.Map do
                local single = v.Map[i]
                if mapId == single then
                    self:NewMonsterAdd(k)
                end
            end
        end
        if not GameConfig.Card.worldboss then
            return
        end
        for k, v in pairs(GameConfig.Card.worldboss) do
            for i = 1, #v.Map do
                local single = v.Map[i]
                if mapId == single then
                    self:NewMonsterAdd(k)
                end
            end
        end
    end
end

function AdventureDataProxy:NewMonsterAdd(monsterId)
    if self.hasCountNps[monsterId] then
        return
    end
    self.hasCountNps[monsterId] = true
    local type, data = nil
    if NpcMonsterUtility.IsMonsterByID(monsterId) then
        type = SceneManual_pb.EMANUALTYPE_MONSTER
        self:NewMonsterDeathDropAdd(monsterId)
        data = Table_Monster[monsterId]
    elseif NpcMonsterUtility.IsNpcByID(monsterId) then
        type = SceneManual_pb.EMANUALTYPE_NPC
        data = Table_Npc[monsterId]
    end
    if not type or not data or not data.AdventureValue or data.AdventureValue == 0 then
        return
    end
    tempTable.id = monsterId
    tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
    do
        local item = AdventureItemData.new(tempTable, type)
        local bagData = self.bagMap[type]
        local tab = bagData:getTabByItemAndType(item, type)
        local oldItem = bagData:GetItemByStaticID(monsterId)
        if tab and not oldItem then
            bagData:AddItem(item, type)
        end
    end
end

function AdventureDataProxy:NewMonsterDeathDropAdd(monsterId)
    if self.hasCountNpsDeathDrop[monsterId] then
        return
    end
    self.hasCountNpsDeathDrop[monsterId] = true
    local items = ItemUtil.GetDeath_Drops(monsterId)
    if not items or not (0 < #items) then
        return
    end
    for i = 1, #items do
        local itemData = items[i].itemData
        if itemData.AdventureValue and itemData.AdventureValue ~= 0 then
            tempTable.id = itemData.id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            for i2 = 1, #AdventureDataProxy.DeathDrop do
                local type = AdventureDataProxy.DeathDrop[i2]
                local item = AdventureItemData.new(tempTable, type)
                local bagData = self.bagMap[type]
                local tab = bagData:getTabByItemAndType(item, type)
                local oldItem = bagData:GetItemByStaticID(itemData.id)
                if tab and not oldItem then
                    bagData:AddItem(item, type)
                end
            end
        end
        local productId = ItemUtil.GetComposeItemByBlueItem(itemData)
        local productItem = Table_Item[productId]
        if productItem and productItem.AdventureValue and productItem.AdventureValue ~= 0 then
            tempTable.id = productItem.id
            tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
            for i2 = 1, #AdventureDataProxy.DeathDrop do
                local type = AdventureDataProxy.DeathDrop[i2]
                local item = AdventureItemData.new(tempTable, type)
                local bagData = self.bagMap[type]
                local tab = bagData:getTabByItemAndType(item, type)
                local oldItem = bagData:GetItemByStaticID(productItem.id)
                if tab and not oldItem then
                    bagData:AddItem(item, type)
                end
            end
        end
    end
end

function AdventureDataProxy:NewMenusAdd(menuIds)
    if not menuIds or not (0 < #menuIds) then
        return
    end
    for i = 1, #menuIds do
        self:NewMenuAdd(menuIds[i])
    end
end

function AdventureDataProxy:NewMenuAdd(menuId)
    if self.hasCountMenu[menuId] then
        return
    end
    self.hasCountMenu[menuId] = true
    local menuData = Table_Menu[menuId]
    if not menuData then
        return
    end
    do
        local eventType = menuData.event.type
        if not eventType or eventType ~= "unlockmanual" then
            if eventType and eventType == "scenery" then
                for i = 1, #menuData.event.param do
                    self:NewSceneryAdd(menuData.event.param[i])
                end
            end
        elseif not menuData.event.param
            or menuData.event.param[1] ~= SceneManual_pb.EMANUALTYPE_MONSTER then
            if not menuData.event.param
                or menuData.event.param[1] ~= SceneManual_pb.EMANUALTYPE_COLLECTION then
                if menuData.event.param
                    and menuData.event.param[1] == SceneManual_pb.EMANUALTYPE_MAP then
                    for i = 2, #menuData.event.param do
                        self:NewCollectionAdd(menuData.event.param[i])
                    end
                end
            else
                for i = 2, #menuData.event.param do
                    self:NewSingleCollectionAdd(menuData.event.param[i])
                end
            end
        else
            for i = 2, #menuData.event.param do
                self:NewMonsterAdd(menuData.event.param[i])
            end
        end
    end
end

function AdventureDataProxy:NewSingleCollectionAdd(itemId)
    local itemData = Table_Item[itemId]
    if not itemData or not itemData.AdventureValue or itemData.AdventureValue == 0 then
        return
    end
    tempTable.id = itemId
    tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
    do
        local type = SceneManual_pb.EMANUALTYPE_COLLECTION
        local item = AdventureItemData.new(tempTable, type)
        local bagData = self.bagMap[type]
        local tab = bagData:getTabByItemAndType(item, type)
        local oldItem = bagData:GetItemByStaticID(itemId)
        if tab and not oldItem then
            bagData:AddItem(item, type)
        end
    end
end

function AdventureDataProxy:NewCollectionAdd(collectionId)
    if self.hasCountCollection[collectionId] then
        return
    end
    self.hasCountCollection[collectionId] = true
    for i = 1, #self.collectionGroupDatas do
        local single = self.collectionGroupDatas[i]
        if single.staticData.mapID == collectionId then
            single:setUnlock(true)
        end
    end
end

function AdventureDataProxy:NewSceneryAdd(sceneryId)
    local sceneryData = Table_Viewspot[sceneryId]
    if not sceneryData or not sceneryData.AdventureValue or sceneryData.AdventureValue == 0 then
        return
    end
    tempTable.id = sceneryId
    tempTable.status = SceneManual_pb.EMANUALSTATUS_DISPLAY
    do
        local type = SceneManual_pb.EMANUALTYPE_SCENERY
        local item = AdventureItemData.new(tempTable, type)
        local bagData = self.bagMap[type]
        local tab = bagData:getTabByItemAndType(item, type)
        local oldItem = bagData:GetItemByStaticID(sceneryId)
        if tab and not oldItem then
            bagData:AddItem(item, type)
        end
    end
end

function AdventureDataProxy:thumbCpCallback(data)
    self:thumbnailCompleteCallback(data.baID, data.bytes)
end

function AdventureDataProxy:thumbPgCallback(data)
    self:thumbnailProgressCallback(data.baID, data.progress)
end

function AdventureDataProxy:onRegister()

end

function AdventureDataProxy:getRidTipsByCategoryId(id)
    local redTipIds = {}
    local categorys = AdventureDataProxy.Instance:getTabsByCategory(id)
    if not categorys or not categorys.childs then
        return redTipIds
    end
    for k, v in pairs(categorys.childs) do
        local redId = v.staticData.RidTip
        if not redId or type(redId) ~= "number" then
            if redId and type(redId) == "table" then
                for i = 1, #redId do
                    table.insert(redTipIds, redId[i])
                end
            end
        else
            table.insert(redTipIds, redId)
        end
        if id == 19 then
            local reds = self:getRidTipsByCategoryId(5)
            for i = 1, #reds do
                table.insert(redTipIds, reds[i])
            end
        end
    end
    return redTipIds
end

function AdventureDataProxy:checkSceneryRedTips(bagType)
    local tmpList = ReusableTable.CreateArray()
    local categorys, bgData, list, addRed, single, append, equipData, isNotShow = nil
    for k1, v1 in pairs(self.categoryDatas) do
        categorys = v1
        if k1 ~= SceneManual_pb.EMANUALTYPE_ACHIEVE then
            if bagType and bagType == k1 or bagType == nil then
                bgData = self.bagMap[k1]
                if categorys and categorys.childs and bgData then
                    for k, v in pairs(categorys.childs) do
                        local redId = v.staticData.RidTip
                        if redId then
                            list = bgData:GetItems(k)
                            addRed = false
                            for i = 1, #list do
                                single = list[i]
                                TableUtility.ArrayClear(tmpList)
                                append = single:getCompleteNoRewardAppend(tmpList)
                                if 0 < #append then
                                    equipData = Table_Equip[single.staticId]
                                    isNotShow = equipData ~= nil
                                        and equipData.ShowInBook ~= nil
                                        and equipData.ShowInBook == 1
                                    if not AdventureDataProxy.IsShowMech() and not isNotShow then
                                        isNotShow = GameConfig.Mount2Body[single.staticId] ~= nil
                                    end
                                    if isNotShow then
                                        break
                                    end
                                    addRed = true
                                    break
                                elseif not (single.status
                                    ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
                                    or single:getCollectionGroupId()) then
                                    equipData = Table_Equip[single.staticId]
                                    isNotShow = equipData ~= nil
                                        and equipData.ShowInBook ~= nil
                                        and equipData.ShowInBook == 1
                                    if not AdventureDataProxy.IsShowMech() and not isNotShow then
                                        isNotShow = GameConfig.Mount2Body[single.staticId] ~= nil
                                    end
                                    if isNotShow then
                                        break
                                    end
                                    addRed = true
                                    break
                                end
                            end
                            for i = 1, #redId do
                                if addRed then
                                    RedTipProxy.Instance:UpdateRedTip(redId[i])
                                else
                                    RedTipProxy.Instance:RemoveWholeTip(redId[i])
                                end
                            end
                        end
                    end
                end
                if bagType ~= SceneManual_pb.EMANUALTYPE_COLLECTION or not bgData then
                    if bagType == SceneManual_pb.EMANUALTYPE_EQUIP and bgData then
                        self:checkWeaponsRedTips()
                    end
                else
                    self:checkCollectionRedTips()
                end
                if bagType then
                    break
                end
            end
        end
    end
    ReusableTable.DestroyAndClearArray(tmpList)
end

function AdventureDataProxy:checkCollectionRedTips()
    for i = 1, #self.collectionGroupDatas do
        local single = self.collectionGroupDatas[i]
        local hasRed = single:hasToBeUnlockItem()
        if not single:IsUnlock() and not single:isTotalUnComplete() then
            single:setUnlock(true)
        end
        if hasRed then
            RedTipProxy.Instance:UpdateRedTip(single.staticData.RedTip)
        else
            RedTipProxy.Instance:RemoveWholeTip(single.staticData.RedTip)
        end
    end
end

function AdventureDataProxy:checkFoodRedTips()
    local food_cook_info = FoodProxy.Instance.food_cook_info
    local tmpTable = ReusableTable.CreateTable()
    local adventureValue, foodData, hardLv = nil
    for k, v in pairs(food_cook_info) do
        local itemData = v.itemData
        if itemData then
            local staticData = v.itemData.staticData
            adventureValue = staticData and v.itemData.staticData.AdventureValue
        else
            adventureValue = itemData
        end
        if adventureValue
            and adventureValue ~= 0
            and ItemUtil.CheckDateValidByItemId(v.itemData.staticData.id) then
            foodData = Table_Food[k]
            hardLv = math.floor((foodData.CookHard + 1) / 2)
            if v.status == SceneFood_pb.EFOODSTATUS_ADD and not tmpTable[hardLv] then
                tmpTable[hardLv] = true
                RedTipProxy.Instance:UpdateRedTip(GameConfig.AdventureFoodRedTip[hardLv])
            end
        end
    end
    for i = 1, #GameConfig.AdventureFoodRedTip do
        if not tmpTable[i] then
            RedTipProxy.Instance:RemoveWholeTip(GameConfig.AdventureFoodRedTip[i])
        end
    end
    ReusableTable.DestroyAndClearTable(tmpTable)
end

function AdventureDataProxy:checkWeaponsRedTips()
    local weaponConfig = GameConfig.AdventureWeaponConfig
    local singleData, hasRed, weapons = nil
    for id, config in pairs(weaponConfig) do
        if config.RedTip then
            weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                false, config.weapontab)
            hasRed = false
            if weapons then
                for i = 1, #weapons do
                    singleData = weapons[i]
                    if singleData:CheckEquipCanShowInFashion() and singleData:canBeClick() then
                        hasRed = true
                        break
                    end
                end
            end
            if hasRed then
                RedTipProxy.Instance:UpdateRedTip(config.RedTip)
            else
                RedTipProxy.Instance:RemoveWholeTip(config.RedTip)
            end
        end
    end
end

function AdventureDataProxy:getTabsByCategory(categoryId)
    return self.categoryDatas[categoryId]
end

function AdventureDataProxy:isCard(type)
    local categorys = self.categoryDatas[SceneManual_pb.EMANUALTYPE_CARD]
    if not categorys or not categorys.childs then
        return
    end
    for k, v in pairs(categorys.childs) do
        for i = 1, #v.types do
            local single = v.types[i]
            if type == single then
                return true
            end
        end
    end
end

function AdventureDataProxy:HasLockedCard(quality, card_type, card_cardType)
    local lineGroup = ((FunctionLogin.Me())):getCurServerData().linegroup or 1
    local table = ReusableTable.CreateTable()
    local ArrayFindIndex = TableUtility.ArrayFindIndex
    local serverIds = nil
    for index, data in pairs(Table_Card) do
        serverIds = data.ServerID
        if (not serverIds or not next(serverIds) or 0 < ArrayFindIndex(serverIds, lineGroup))
            and data.Quality == quality then
            local itemData
            if card_type and data.Type == card_type
                or card_cardType and data.CardType == card_cardType then
                itemData = Table_Item[index]
                if itemData and itemData.AdventureValue then
                    table[data.id] = true
                end
            end
        end
    end
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
    local list = bgData and bgData:GetItems()
    local flag = false
    local id = nil
    if list then
        for i = 1, #list do
            id = list[i].staticData.id
            if table[id] then
                table[id] = nil
                if list[i].status == SceneManual_pb.EMANUALSTATUS_DISPLAY then
                    flag = true
                    break
                end
            end
        end
    end
    if not flag and next(table) then
        flag = true
    end
    ReusableTable.DestroyAndClearTable(table)
    return flag
end

function AdventureDataProxy:onRemove()

end

function AdventureDataProxy:SetIsNewFlag(package, value)
    local bag = self.bagMap[package]
    local items = bag:GetItems()
    for i = 1, #items do
        items[i].isNew = value
    end
end

function AdventureDataProxy:setPointData(value)
    self.totalData = value
end

function AdventureDataProxy:getPointData()
    return self.totalData or 0
end

function AdventureDataProxy:setManualLevel(value)
    local cur = self:getManualLevel()
    self.manualLevel = value
    if cur < value then
        GameFacade.Instance:sendNotification(SceneUserEvent.LevelUp, self,
            SceneUserEvent.ManualLevelUp)
    end
end

function AdventureDataProxy:getManualLevel()
    return self.manualLevel or 1
end

function AdventureDataProxy:IsNpcUnlock(npcId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_NPC]
    if not bgData then
        return
    end
    local npcData = bgData:GetItemByStaticID(npcId)
    if not npcData then
        return
    end
    return npcData.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsSceneryUnlock(sceneryId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(sceneryId)
    if not data then
        return
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsFashionUnlock(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if not data then
        return
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsFashionNeverDisplay(itemId, forGroup)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    local packageCheck = GameConfig.PackageMaterialCheck.Exist
    if not bgData then
        return
    end
    local groupID = Table_Equip[itemId] and Table_Equip[itemId].GroupID
    local data = nil
    if groupID then
        data = bgData:GetItemByStaticID(groupID)
        if not data then
            return true
        end
        local isStored = false
        if forGroup then
            isStored = 0 < #data.savedItemDatas
                or data.status > SceneManual_pb.EMANUALSTATUS_DISPLAY
        else
            for j = 1, #data.savedItemDatas do
                if data.savedItemDatas[j].staticData.id == itemId then
                    isStored = true
                    break
                end
            end
        end
        if isStored or 0 ~= BagProxy.Instance:GetItemNumByStaticID(itemId, packageCheck) then
            return
        else
            return true
        end
    end
    data = bgData:GetItemByStaticID(itemId)
    if not data or data.status == SceneManual_pb.EMANUALSTATUS_DISPLAY then
        return true
    else
        return
    end
end

function AdventureDataProxy:IsFashionStored(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if data then
        return data.store
    else
        return
    end
end

function AdventureDataProxy:IsHeadFashionStored(itemId, include_display)
    if Table_Equip[itemId] then
        local isGroup = Table_Equip[itemId].GroupID
    end
    local equipData = Table_Equip[itemId]
    if not equipData then
        return
    end
    local id = equipData.GroupID or itemId
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(id)
    if not data then
        return
    end
    if equipData.GroupID then
        return nil ~= data.savedItemDatasMap[itemId]
    end
    if not include_display then
        return data.store
    end
    local store = data.store
    if store then
        return store
    end
    return data.status > SceneManual_pb.EMANUALSTATUS_DISPLAY
end

function AdventureDataProxy:IsCardUnlock(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
    if not bgData then
        return false
    end
    local data = bgData:GetItemByStaticID(itemId)
    if not data then
        return false
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsCardStored(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
    if not bgData then
        return false
    end
    local data = bgData:GetItemByStaticID(itemId)
    if data then
        return data.store
    else
        return false
    end
end

function AdventureDataProxy:IsFurnitureUnlock(itemId, includeClientUnlock)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FURNITURE]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if not data then
        return
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
        or includeClientUnlock == true and data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
end

function AdventureDataProxy:IsFurnitureStored(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FURNITURE]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if data then
        return data.store
    else
        return
    end
end

function AdventureDataProxy:IsFashionOrMountUnlock(itemId)
    return self:IsFashionUnlock(itemId) or self:IsMountUnlock(itemId)
end

function AdventureDataProxy:IsMountUnlock(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MOUNT]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if not data then
        return
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsMountGet(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MOUNT]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if not data then
        return
    end
    if data.store or data.status > SceneManual_pb.EMANUALSTATUS_DISPLAY then
        return true
    else
        return
    end
end

function AdventureDataProxy:IsMountStored(itemId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MOUNT]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(itemId)
    if data then
        return data.store
    else
        return
    end
end

function AdventureDataProxy:GetSceneryData(sceneryId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if bgData then
        return bgData:GetItemByStaticID(sceneryId)
    else
        return
    end
end

function AdventureDataProxy:IsSceneryHasTakePic(sceneryId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(sceneryId)
    if not data then
        return
    end
    return data.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
end

function AdventureDataProxy:IsSceneryDisplay(sceneryId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(sceneryId)
    if not data then
        return
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_DISPLAY
end

function AdventureDataProxy:IsSceneryUpload(sceneryId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(sceneryId)
    if data then
        return data.attrUnlock
    else
        return
    end
end

function AdventureDataProxy:IsCollectionGained(collectionId)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_COLLECTION]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(collectionId)
    if not data then
        return
    end
    return data.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
end

function AdventureDataProxy:IsToyStored(toyid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_TOY]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(toyid)
    if data then
        return data.store
    else
        return
    end
end

function AdventureDataProxy:IsToyUnlock(toyid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_TOY]
    if not bgData then
        return false
    end
    local data = bgData:GetItemByStaticID(toyid)
    if not data then
        return false
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:IsEquipStored(equipid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_EQUIP]
    if not bgData then
        return
    end
    local data = bgData:GetItemByStaticID(equipid)
    if data then
        return data.store
    else
        return
    end
end

function AdventureDataProxy:IsEquipUnlock(equipid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_EQUIP]
    if not bgData then
        return false
    end
    local data = bgData:GetItemByStaticID(equipid)
    if not data then
        return false
    end
    return data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
end

function AdventureDataProxy:getBag(type)
    return self.bagMap[type]
end

function AdventureDataProxy:getAllUploadedScenerys()
    local ret = {}
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return ret
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.attrUnlock then
                table.insert(ret, single)
            end
        end
    end
    return ret
end

function AdventureDataProxy:getCanAndHasUnlockedScenerys()
    local ret = {}
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return ret
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
                or single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
                table.insert(ret, single)
            end
        end
    end
    return ret
end

function AdventureDataProxy:getUnlockNumByType(type)
    local bgData = self.bagMap[type] or self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    local num = 0
    if not bgData then
        return tostring(num)
    end
    local list = bgData:GetItems()
    for i = 1, #list do
        local single = list[i]
        if single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK then
            num = num + 1
        end
    end
    return tostring(num)
end

function AdventureDataProxy:getTotalCanBeClickNum(list)
    local num = 0
    local items, single = nil
    for _, bgData in pairs(self.bagMap) do
        items = bgData:GetItems()
        for i = 1, #items do
            single = items[i]
            if single:canBeClick() then
                num = num + 1
                if list then
                    table.insert(list, single)
                end
            end
        end
    end
    return num
end

function AdventureDataProxy:getCollectionNumWithRewardCanGet()
    local num = 0
    for _, data in pairs(self.collectionManualDatas) do
        if data.status == 1 then
            num = num + 1
        end
    end
    return num
end

function AdventureDataProxy:getUnuploadScenerys()
    local ret = {}
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_SCENERY]
    if not bgData then
        return ret
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if not single.attrUnlock then
                table.insert(ret, single)
            end
        end
    end
    return ret
end

function AdventureDataProxy:getUnLockMonsterByType(type, status)
    local ret = {}
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MONSTER]
    if not bgData then
        return #ret
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.staticData
                and type == NpcData.NpcDetailedType[single.staticData.Type]
                and status < single.status then
                table.insert(ret, single)
            end
        end
    end
    return #ret
end

function AdventureDataProxy:getNextAchievement()
    local manualLevel = self:getManualLevel()
    for i = 1, #Table_AdventureLevel do
        local single = Table_AdventureLevel[i]
        if manualLevel < single.id then
            return single
        end
    end
end

function AdventureDataProxy:getNumOfStoredHeaddress(Quality)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    local num = 0
    if not bgData then
        return num
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.staticData and single.staticData.Quality == Quality and single.store then
                num = num + 1
            end
        end
    end
    return num
end

function AdventureDataProxy:getNumOfStoredCard(Quality)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
    local num = 0
    if not bgData then
        return num
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.staticData and single.staticData.Quality == Quality and single.store then
                num = num + 1
            end
        end
    end
    return num
end

function AdventureDataProxy:GetCurAdventureAppellation()
    local achData = MyselfProxy.Instance:GetCurManualAppellation()
    if achData then
        return achData.id
    else
        return
    end
end

function AdventureDataProxy:getCurAchievement()
    local manualLevel = self:getManualLevel()
    for i = 1, #Table_AdventureLevel do
        local single = Table_AdventureLevel[i]
        if single.id == manualLevel then
            return single
        end
    end
end

function AdventureDataProxy:getAdventureSkillByAppellation(appellation)
    local skills = Table_AdventureSkill[appellation]
    if skills then
        return { unpack(skills) }
    else
        return
    end
end

function AdventureDataProxy:getAppendRewardByTargetId(targetId, type)
    TableUtility.ArrayClear(tempArrayData)
    for k, v in pairs(Table_AdventureAppend) do
        if v.targetID == targetId and type == v.Content and v.Reward then
            table.insert(tempArrayData, v.Reward)
        end
    end
    return tempArrayData
end

function AdventureDataProxy:GetAppendDatas(targetId, type, customData)
    local appendDatas = {}
    for k, v in pairs(Table_AdventureAppend) do
        if v.targetID == targetId and type == v.Content then
            table.insert(appendDatas, AdventureAppendData.new({ id = v.id }))
        end
    end
    return appendDatas
end

function AdventureDataProxy:checkHasMonsterDropCard(id)
    if not id then
        return false
    end
    do
        local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
        if not bgData then
            return false
        end
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.staticId == id and single.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY then
                return true
            end
        end
    end
    return false
end

function AdventureDataProxy:getItemsByCategoryAndClassify(classify, profession, id)
    if not classify then
        return
    end
    TableUtility.ArrayClear(tempArrayData)
    local types = {}
    for i, v in pairs(Table_ItemTypeAdventureLog) do
        local idFit = true
        if id ~= nil then
            idFit = id == v.id
        end
        if v.Classify == classify and idFit then
            table.insert(types, v)
        end
    end
    table.sort(types,
        function(l, r)
            return l.Order < r.Order
        end)
    for i = 1, #types do
        local single = types[i]
        local bgData = self.bagMap[single.type]
        if bgData then
            local list = bgData:GetItems(single.id)
            for i2 = 1, #list do
                local single2 = list[i2]
                if not profession or not single2.equipInfo then
                    tempArrayData[#tempArrayData + 1] = single2
                else
                    local profess = MyselfProxy.Instance:GetMyProfession()
                    if single2.equipInfo:CanUseByProfess(profess) then
                        tempArrayData[#tempArrayData + 1] = single2
                    end
                end
            end
        end
    end
    return tempArrayData
end

function AdventureDataProxy:getItemsByCategoryAndClassifyNew(classify, profession, id, jobId)
    if not classify then
        return
    end
    TableUtility.ArrayClear(tempArrayData)
    local types = {}
    for i, v in pairs(Table_ItemTypeAdventureLog) do
        local idFit = true
        if id ~= nil then
            idFit = id == v.id
        end
        if v.Classify == classify and idFit then
            table.insert(types, v)
        end
    end
    table.sort(types,
        function(l, r)
            return l.Order < r.Order
        end)
    for i = 1, #types do
        local single = types[i]
        local bgData = self.bagMap[single.type]
        if bgData then
            local list = bgData:GetItems(single.id)
            for i2 = 1, #list do
                local single2 = list[i2]
                if not profession or not single2.equipInfo then
                    tempArrayData[#tempArrayData + 1] = single2
                else
                    local profess = jobId
                    if single2.equipInfo:CanUseByProfess(profess) then
                        tempArrayData[#tempArrayData + 1] = single2
                    end
                end
            end
        end
    end
    return tempArrayData
end

function AdventureDataProxy:getLockNumInfoByClassify(classify)
    local total = 0
    local unlock = 0
    if not classify then
        return unlock, total
    end
    for i, v in pairs(Table_ItemTypeAdventureLog) do
        if v.Classify == classify then
            local bgData = self.bagMap[v.type]
            if bgData then
                local list = bgData:GetItems(v.id)
                for i2 = 1, #list do
                    local single = list[i2]
                    if single.type == SceneManual_pb.EMANUALTYPE_EQUIP then
                        if self:checkEquipIsUnlock(single.staticId) then
                            unlock = unlock + 1
                        end
                    elseif single.type == SceneManual_pb.EMANUALTYPE_HAIRSTYLE
                        or single.type == SceneManual_pb.EMANUALTYPE_ITEM then
                        if self:checkShopItemIsUnlock(single.staticId) then
                            unlock = unlock + 1
                        end
                    elseif single.type == SceneManual_pb.EMANUALTYPE_MATE
                        and self:checkMercenaryCatIsUnlock(single:getCatId()) then
                        unlock = unlock + 1
                    end
                    total = total + 1
                end
            end
        end
    end
    return unlock, total
end

function AdventureDataProxy:getMenuLockInfo()
    local total = 0
    local unlock = 0
    for i, v in pairs(Table_GameFunction) do
        local menuId = v.MenuID
        if FunctionUnLockFunc.Me():CheckCanOpen(menuId) then
            unlock = unlock + 1
        end
        total = total + 1
    end
    return unlock, total
end

function AdventureDataProxy:checkMercenaryCatIsUnlock(id)
    local data = Table_MercenaryCat[id]
    return (not data or not data.MenuID or FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID))
        and true
        or false
end

function AdventureDataProxy:checkPetIsInManual(id)
    local type = SceneManual_pb.EMANUALTYPE_PET
    local bagData = self.bagMap[type]
    if not bagData then
        return
    end
    local itemData = bagData:GetItemByStaticID(id)
    if itemData then
        return true, itemData
    else
        return false
    end
end

function AdventureDataProxy:checkEquipIsUnlock(id)
    for k, v in pairs(Table_Compose) do
        if v.Product and v.Product.id == id and not FunctionUnLockFunc.Me():CheckCanOpen(v.MenuID) then
            return false
        end
    end
    return true
end

function AdventureDataProxy:checkShopItemIsUnlock(id)
    local staticData = Table_MenuUnclock[id]
    local MenuID
    return (not staticData or FunctionUnLockFunc.Me():CheckCanOpen(MenuID)) and true or false
end

function AdventureDataProxy:GetMenuDesById(id)
    local staticData = Table_MenuUnclock[id]
    if staticData then
        local MenuDes = staticData.MenuDes
        return MenuDes
    else
        return nil
    end
end

local function NeedReverse(i)
    if BranchMgr.IsChina() or BranchMgr.IsSEA() or BranchMgr.IsNA() or BranchMgr.IsEU() then
        return false
    end
    return i == 1 or i == 2 or i == 3 or i == 4 or i == 5 or i == 7 or i == 8 or i == 9
end

local function LinkWord(i)
    if i ~= 5 then
        return " "
    end
    if BranchMgr.IsJapan() then
        return "と"
    end
    return (BranchMgr.IsKorea()
        or BranchMgr.IsNOKR()
        or BranchMgr.IsSEA()
        or BranchMgr.IsNA()
        or BranchMgr.IsEU())
        and "와(과) "
        or " "
end

function AdventureDataProxy.getUnlockCondition(data, notItem)
    local str = ""
    if not data.staticData or not data.staticData.Condition then
        str = "please check Excel!!!"
        return str
    end
    local condition = data.staticData.Condition
    local will_reverse = false
    if notItem then
        local pre = ""
        if data.staticData.Type ~= "MVP"
            and data.staticData.Type ~= "MINI"
            and data.type == SceneManual_pb.EMANUALTYPE_MONSTER then
            pre = ZhString.MonsterScoreTip_Condition
        end
        local AdventureUnlockCodition = GameConfig.AdventureUnlockCodition[condition]
        str = AdventureUnlockCodition or ""
        if NeedReverse(condition) then
            str = data:GetName() .. LinkWord(condition) .. str
            return str
        end
        str = pre .. str .. " " .. data:GetName()
    else
        local linkword = ""
        for i = 1, #GameConfig.AdventureUnlockCodition do
            if BitUtil.band(condition, i - 1) ~= 0 then
                if str == "" then
                    str = GameConfig.AdventureUnlockCodition[i]
                    if NeedReverse(i) then
                        will_reverse = true
                        linkword = LinkWord(i)
                    end
                else
                    str = str .. ZhString.Common_Comma .. GameConfig.AdventureUnlockCodition[i]
                end
            end
        end
        if string.sub(str, -1) ~= " " then
            str = str .. " "
        end
        if will_reverse then
            str = data:GetName() .. linkword .. str
            return str
        end
        str = str .. data:GetName()
    end
    return str
end

function AdventureDataProxy:getUnlockRewardStr(staticData, splitStr)
    local advReward = staticData.AdventureReward
    if not splitStr then
        splitStr = "\n"
    end
    if type(advReward) ~= "table" or type(advReward.buffid) ~= "table" then
        return
    end
    local str = ""
    for i = 1, #advReward.buffid do
        local value = advReward.buffid[i]
        local bufferData = Table_Buffer[value]
        if bufferData and bufferData.Dsc ~= "" then
            if str ~= "" then
                str = str .. splitStr
            end
            local desc = OverSea.LangManager.Instance():GetLangByKey(bufferData.Dsc)
            str = str .. (desc or "")
        end
    end
    return str
end

function AdventureDataProxy:QueryUnresolvedPhotoManualCmd(data)
    local photos = data.photos
    self.tempAlbumTime = data.time
    self.tempScenerys = {}
    if not photos or not (0 < #photos) then
        return
    end
    for i = 1, #photos do
        local single = photos[i]
        local playerData = {}
        local scenerys = nil
        playerData.name = single.name
        playerData.roleId = single.charid
        for j = 1, #single.photos do
            local singleData = single.photos[j]
            local tempData = {}
            tempData.staticId = singleData.id
            tempData.roleId = single.charid
            tempData.time = singleData.time
            if not scenerys then
                scenerys = {}
            end
            scenerys[#scenerys + 1] = tempData
            MySceneryPictureManager.Instance():log("QueryUnresolvedPhotoManualCmd:",
                tostring(singleData.id), tostring(singleData.time), single.name, single.charid)
        end
        if scenerys then
            playerData.scenerys = scenerys
            self.tempScenerys[#self.tempScenerys + 1] = playerData
        end
    end
end

function AdventureDataProxy:UpdateResolvedPhotoManualCmd(data)
    local roleId = data.charid
    local sceneryId = data.sceneryid
    if not self.tempScenerys then
        return
    end
    for i = 1, #self.tempScenerys do
        local single = self.tempScenerys[i]
        if not (single.roleId ~= roleId or not single.scenerys or not (0 < #single.scenerys)) then
            for j = 1, #single.scenerys do
                local singleScenery = single.scenerys[j]
                if singleScenery.staticId == sceneryId then
                    table.remove(single.scenerys, j)
                    break
                end
            end
            if #single.scenerys == 0 then
                table.remove(self.tempScenerys, i)
                break
            end
        end
    end
end

function AdventureDataProxy:GetAllTempScenerys()
    return self.tempScenerys
end

function AdventureDataProxy:HasTempSceneryExsit()
    return 0 < #self.tempScenerys
end

function AdventureDataProxy:getIntoPackageRewardStr(staticData, splitStr)
    local advReward = staticData.StorageReward
    if not splitStr then
        splitStr = "\n"
    end
    if type(advReward) ~= "table" or type(advReward.buffid) ~= "table" then
        return
    end
    local str = ""
    for i = 1, #advReward.buffid do
        local value = advReward.buffid[i]
        local bufferData = Table_Buffer[value]
        if bufferData and bufferData.Dsc ~= "" then
            if str ~= "" then
                str = str .. splitStr
            end
            local desc = OverSea.LangManager.Instance():GetLangByKey(bufferData.Dsc)
            str = str .. (desc or "")
        end
    end
    return str
end

function AdventureDataProxy:getIntoPackageRefineRewardStr(staticData, splitStr, isStored, refinelv,
    inactiveColorCode)
    if AdventureDataProxy.RefineLvAttrMenuId
        and not FunctionUnLockFunc.Me():CheckCanOpen(AdventureDataProxy.RefineLvAttrMenuId) then
        return
    end
    if not isStored or not refinelv then
        refinelv = 0
    end
    if not splitStr then
        splitStr = "\n"
    end
    if not inactiveColorCode then
        inactiveColorCode = "[717782]"
    end
    local refineAdvReward = staticData.RefineStorageReward
    local strs = {}
    if type(refineAdvReward) ~= "table" then
        return
    end
    for k, v in pairs(refineAdvReward) do
        if v.lv and v.buffid and type(v.buffid) == "table" then
            local str = ""
            for i = 1, #v.buffid do
                local value = v.buffid[i]
                local bufferData = Table_Buffer[value]
                if bufferData and bufferData.Dsc ~= "" then
                    if str ~= "" then
                        str = str .. splitStr
                    end
                    local desc = OverSea.LangManager.Instance():GetLangByKey(bufferData.Dsc)
                    str = str .. (desc or "")
                end
            end
            if refinelv < v.lv then
                str = string.format("[c]%s%s%s[-][/c]", inactiveColorCode, str,
                    string.format(ZhString.AdventurePanel_AvailOnRefineLv, v.lv))
            end
            table.insert(strs, str)
        end
    end
    return strs
end

function AdventureDataProxy:getIntoPackageRefineRewardGroup(staticData, splitStr, isStored, refinelv,
    inactiveColorCode)
    if AdventureDataProxy.RefineLvAttrMenuId
        and not FunctionUnLockFunc.Me():CheckCanOpen(AdventureDataProxy.RefineLvAttrMenuId) then
        return
    end
    if not isStored or not refinelv then
        refinelv = 0
    end
    if not splitStr then
        splitStr = "\n"
    end
    if inactiveColorCode then

    end
    local refineAdvReward = staticData.RefineStorageReward
    local strs = {}
    if type(refineAdvReward) ~= "table" then
        return
    end
    for k, v in pairs(refineAdvReward) do
        if v.lv and v.buffid and type(v.buffid) == "table" then
            local str = ""
            for i = 1, #v.buffid do
                local value = v.buffid[i]
                local bufferData = Table_Buffer[value]
                if bufferData and bufferData.Dsc ~= "" then
                    if str ~= "" then
                        str = str .. splitStr
                    end
                    local desc = OverSea.LangManager.Instance():GetLangByKey(bufferData.Dsc)
                    str = str .. (desc or "")
                end
            end
            str = string.format(ZhString.AdventurePanel_AvailOnRefineLvUpper, v.lv)
                .. ZhString.FunctionDialogEvent_And .. str
            local value = { text = str, unlock = v.lv <= refinelv }
            table.insert(strs, value)
        end
    end
    return strs
end

function AdventureDataProxy:getNextAppellationProp()
    local achData = MyselfProxy.Instance:GetCurManualAppellation()
    local str = ""
    if not achData then
        return str
    end
    do
        local staticData = Table_Appellation[achData.staticData.PostID]
        if not staticData then
            return str
        end
        str = string.format(ZhString.AdventureHomePage_TitleDes, staticData.Name)
        for k, v in pairs(staticData.BaseProp) do
            local prop = Game.Config_PropName[k]
            if prop and 0 < v then
                str = str .. "\n" .. prop.RuneName .. "+" .. v
            end
        end
        str = str .. "[-][/c]"
    end
    return str
end

function AdventureDataProxy:getNextAdventureLevelProp(curLv)
    if not curLv then
        curLv = self:getManualLevel()
    end
    local str = ""
    local nextLv = curLv + 1
    local staticData = Table_AdventureLevel[nextLv]
    if not staticData or not staticData.AdventureAttr or not next(staticData.AdventureAttr) then
        return str
    end
    do
        local i = 0
        for k, v in pairs(staticData.AdventureAttr) do
            local prop = Game.Config_PropName[k]
            if prop and 0 < v then
                if i == 0 then
                    str = prop.RuneName .. "+" .. v
                else
                    str = str .. "\n" .. prop.RuneName .. "+" .. v
                end
            end
            i = i + 1
        end
    end
    return str
end

local tempPropMap = {}
local tempPropArray = {}

function AdventureDataProxy:GetAppellationPropsWithNames(propNames)
    TableUtility.TableClear(tempPropMap)
    TableUtility.ArrayClear(tempPropArray)
    local id = self:GetCurAdventureAppellation()
    if not id then
        return tempPropArray
    end
    do
        local count = id - 1000
        for i = 1, count do
            local num = i + 1000
            local staticData = Table_Appellation[num]
            if staticData then
                for k, v in pairs(staticData.BaseProp) do
                    local prop = Game.Config_PropName[k]
                    if prop then
                        local data = tempPropMap[k]
                        if data then
                            data.value = data.value + v
                        else
                            data = {}
                            data.value = v
                            data.prop = prop
                            tempPropMap[k] = data
                        end
                    end
                end
            end
        end
        local _, allPropsMap = self:GetAllAdventureProp()
        for k, prop in pairs(allPropsMap) do
            if tempPropMap[k] then
                tempPropMap[k].value = tempPropMap[k].value + prop.value
            else
                tempPropMap[k] = prop
            end
        end
        for _, v in ipairs(propNames) do
            if tempPropMap[v] then
                table.insert(tempPropArray, tempPropMap[v])
            end
        end
    end
    return tempPropArray
end

function AdventureDataProxy:GetAppellationProp()
    TableUtility.ArrayClear(tempArrayData)
    local id = self:GetCurAdventureAppellation()
    local tempPropMap = {}
    if not id then
        return tempArrayData
    end
    do
        local count = id - 1000
        for i = 1, count do
            local num = i + 1000
            local staticData = Table_Appellation[num]
            if staticData and next(staticData.BaseProp) then
                for k, v in pairs(staticData.BaseProp) do
                    local prop = Game.Config_PropName[k]
                    if prop then
                        local data = tempPropMap[k]
                        if data then
                            data.value = data.value + v
                        else
                            data = {}
                            data.value = v
                            data.prop = prop
                            tempArrayData[#tempArrayData + 1] = data
                        end
                        tempPropMap[k] = data
                    end
                end
            end
        end
    end
    return tempArrayData
end

function AdventureDataProxy:GetPropsByBufferId(buff, tempArrayData, tempMap)
    if not buff or not next(buff) then
        return
    end
    for j = 1, #buff do
        local bufferData = Table_Buffer[ buff[j] ]
        if bufferData
            and bufferData.BuffEffect.type == "AttrChange"
            and bufferData.Condition == _EmptyTable then
            for k, v in pairs(bufferData.BuffEffect) do
                local prop = Game.Config_PropName[k]
                if prop then
                    local _value = nil
                    if type(v) ~= "table" or not v.type then
                        _value = v
                    else
                        _value = CommonFun.calcBuffValue(Game.Myself.data, Game.Myself.data, v.type,
                            v.a, v.b, v.c, v.d)
                    end
                    local data = tempMap[k]
                    if data then
                        data.value = data.value + _value
                    else
                        data = {}
                        data.value = _value
                        data.prop = prop
                        tempArrayData[#tempArrayData + 1] = data
                    end
                    tempMap[k] = data
                end
            end
        end
    end
end

function AdventureDataProxy:GetPropsByItemData(type, props, tempMap)
    local bgData = self.bagMap[type]
    if not bgData then
        return
    end
    do
        local list = bgData:GetItems()
        for i = 1, #list do
            local single = list[i]
            if single.staticData
                and next(single.staticData.AdventureReward)
                and single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK then
                local buff = single.staticData.AdventureReward.buffid
                self:GetPropsByBufferId(buff, props, tempMap)
            end
            if single.staticData and next(single.staticData.StorageReward) and single.store then
                local buff = single.staticData.StorageReward.buffid
                self:GetPropsByBufferId(buff, props, tempMap)
            end
            if (not AdventureDataProxy.RefineLvAttrMenuId
                or FunctionUnLockFunc.Me():CheckCanOpen(AdventureDataProxy.RefineLvAttrMenuId))
                and single.staticData
                and next(single.staticData.RefineStorageReward)
                and single.store then
                local equipInfo = single.savedItemDatas
                    and single.savedItemDatas[1]
                    and single.savedItemDatas[1].equipInfo
                local refinelv = equipInfo and equipInfo.refinelv or 0
                local refineStorageReward = single.staticData.RefineStorageReward
                local lvStorageReward, lvBuff = nil
                if 0 < refinelv then
                    for i2 = 1, #refineStorageReward do
                        lvStorageReward = refineStorageReward[i2]
                        if lvStorageReward.lv <= refinelv then
                            lvBuff = lvStorageReward.buffid
                            self:GetPropsByBufferId(lvBuff, props, tempMap)
                        end
                    end
                end
            end
        end
    end
end

function AdventureDataProxy:GetPropsByPetData(props, tempMap)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_PET]
    if not bgData then
        return
    end
    local list = bgData:GetItems()
    for i = 1, #list do
        local single = list[i]
        local petData = single.staticData
        if petData
            and next(petData.AdventureReward)
            and single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK then
            local buff = petData.AdventureReward.buffid
            self:GetPropsByBufferId(buff, props, tempMap)
        end
    end
end

function AdventureDataProxy:GetPropsByCollectGroupData(tempArrayData, tempMap)
    for i = 1, #self.collectionGroupDatas do
        local single = self.collectionGroupDatas[i]
        if single:isTotalComplete() and single.staticData.RewardProperty then
            for k, v in pairs(single.staticData.RewardProperty) do
                local prop = Game.Config_PropName[k]
                if prop then
                    local data = tempMap[k]
                    if data then
                        data.value = data.value + v
                    else
                        data = {}
                        data.value = v
                        data.prop = prop
                        tempArrayData[#tempArrayData + 1] = data
                    end
                    tempMap[k] = data
                end
            end
        end
    end
end

function AdventureDataProxy:GetPropsByTitleData(tempArrayData, tempMap)
    local props = TitleProxy.Instance:GetAllTitleProp()
    for k, v in pairs(props) do
        local prop = Game.Config_PropName[k]
        if prop then
            local data = tempMap[k]
            if data then
                data.value = data.value + v
            else
                data = {}
                data.value = v
                data.prop = prop
                tempArrayData[#tempArrayData + 1] = data
            end
            tempMap[k] = data
        end
    end
end

function AdventureDataProxy:GetPropsByAchievementData(tempArrayData, tempMap)
    local props = AdventureAchieveProxy.Instance:getAllUnlockedAchieveProp()
    for k, v in pairs(props) do
        local prop = Game.Config_PropName[k]
        if prop then
            local data = tempMap[k]
            if data then
                data.value = data.value + v
            else
                data = {}
                data.value = v
                data.prop = prop
                tempArrayData[#tempArrayData + 1] = data
            end
            tempMap[k] = data
        end
    end
end

function AdventureDataProxy:GetPropsByAppellationData(tempArrayData, tempMap)
    local id = self:GetCurAdventureAppellation()
    if not id then
        return
    end
    do
        local count = id - 1000
        for i = 1, count do
            local num = i + 1000
            local staticData = Table_Appellation[num]
            if staticData and next(staticData.BaseProp) then
                for k, v in pairs(staticData.BaseProp) do
                    local prop = Game.Config_PropName[k]
                    if prop then
                        local data = tempMap[k]
                        if data then
                            data.value = data.value + v
                        else
                            data = {}
                            data.value = v
                            data.prop = prop
                            tempArrayData[#tempArrayData + 1] = data
                        end
                        tempMap[k] = data
                    end
                end
            end
        end
    end
end

function AdventureDataProxy:GetPropsByBufferData(tempArrayData, tempMap)

end

function AdventureDataProxy:GetPropsByFoodData(tempArrayData, tempMap)
    local food_cook_info = FoodProxy.Instance.food_cook_info
    for k, cookInfo in pairs(food_cook_info) do
        if cookInfo.itemData
            and cookInfo.itemData.staticData
            and cookInfo.itemData.staticData.AdventureValue
            and cookInfo.itemData.staticData.AdventureValue ~= 0 then
            local foodInfo = Table_Food[cookInfo.itemid]
            if cookInfo and cookInfo.level == 10 and next(foodInfo.CookLvAttr) then
                for k2, v in pairs(foodInfo.CookLvAttr) do
                    local prop = Game.Config_PropName[k2]
                    if prop then
                        local data = tempMap[k2]
                        if data then
                            data.value = data.value + v
                        else
                            data = {}
                            data.value = v
                            data.prop = prop
                            tempArrayData[#tempArrayData + 1] = data
                        end
                        tempMap[k2] = data
                    end
                end
            end
            local tasteInfo = FoodProxy.Instance:Get_FoodEatExpInfo(cookInfo.itemid)
            if tasteInfo and tasteInfo.level == 10 and next(foodInfo.TasteLvAttr) then
                for k2, v in pairs(foodInfo.TasteLvAttr) do
                    local prop = Game.Config_PropName[k2]
                    if prop then
                        local data = tempMap[k2]
                        if data then
                            data.value = data.value + v
                        else
                            data = {}
                            data.value = v
                            data.prop = prop
                            tempArrayData[#tempArrayData + 1] = data
                        end
                        tempMap[k2] = data
                    end
                end
            end
        end
    end
end

function AdventureDataProxy:GetAllAdventureProp()
    TableUtility.ArrayClear(tempArrayData)
    local tempPropMap = {}
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_CARD, tempArrayData, tempPropMap)
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_FASHION, tempArrayData, tempPropMap)
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_COLLECTION, tempArrayData, tempPropMap)
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_MOUNT, tempArrayData, tempPropMap)
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_FURNITURE, tempArrayData, tempPropMap)
    self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_TOY, tempArrayData, tempPropMap)
    self:GetPropsByPetData(tempArrayData, tempPropMap)
    self:GetPropsByFoodData(tempArrayData, tempPropMap)
    self:GetPropsByTitleData(tempArrayData, tempPropMap)
    self:GetPropsByAchievementData(tempArrayData, tempPropMap)
    self:GetPropsByCollectGroupData(tempArrayData, tempPropMap)
    return tempArrayData, tempPropMap
end

AdventureDataProxy.BriefType = {
    Monster = SceneManual_pb.EMANUALTYPE_MONSTER,
    Fashion = SceneManual_pb.EMANUALTYPE_FASHION,
    Pet = SceneManual_pb.EMANUALTYPE_PET,
    Food = SceneManual_pb.EMANUALTYPE_FOOD,
    Npc = SceneManual_pb.EMANUALTYPE_NPC,
    Scenery = SceneManual_pb.EMANUALTYPE_SCENERY,
    Card = SceneManual_pb.EMANUALTYPE_CARD,
    Collection = SceneManual_pb.EMANUALTYPE_COLLECTION,
    Furniture = SceneManual_pb.EMANUALTYPE_FURNITURE,
    Toy = SceneManual_pb.EMANUALTYPE_TOY,
    Achieve = SceneManual_pb.EMANUALTYPE_ACHIEVE
}

function AdventureDataProxy:GetAdventurePropByBriefType(briefType)
    TableUtility.ArrayClear(tempArrayData)
    local tempPropMap = {}
    if briefType == SceneManual_pb.EMANUALTYPE_CARD
        or briefType == SceneManual_pb.EMANUALTYPE_FASHION
        or briefType == SceneManual_pb.EMANUALTYPE_FURNITURE
        or briefType == SceneManual_pb.EMANUALTYPE_TOY then
        self:GetPropsByItemData(briefType, tempArrayData, tempPropMap)
    elseif briefType == SceneManual_pb.EMANUALTYPE_PET then
        self:GetPropsByPetData(tempArrayData, tempPropMap)
        self:GetPropsByItemData(SceneManual_pb.EMANUALTYPE_MOUNT, tempArrayData, tempPropMap)
    elseif briefType == SceneManual_pb.EMANUALTYPE_FOOD then
        self:GetPropsByFoodData(tempArrayData, tempPropMap)
    elseif briefType == SceneManual_pb.EMANUALTYPE_ACHIEVE then
        self:GetPropsByTitleData(tempArrayData, tempPropMap)
        self:GetPropsByAchievementData(tempArrayData, tempPropMap)
    elseif briefType == SceneManual_pb.EMANUALTYPE_COLLECTION then
        self:GetPropsByItemData(briefType, tempArrayData, tempPropMap)
        self:GetPropsByCollectGroupData(tempArrayData, tempPropMap)
    end
    return tempArrayData
end

function AdventureDataProxy:CheckFashionCanMake(staticId)
    local cid = Table_ItemBeTransformedWay[staticId]
        and Table_ItemBeTransformedWay[staticId].composeWay
        or 0
    local composeData = Table_Compose[cid]
    if not composeData then
        return false
    end
    local costItem = composeData.BeCostItem
    local tbItem = Table_Item
    local bagtype = BagProxy.Instance:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.adventureProduce)
    for i = 1, #costItem do
        local single = costItem[i]
        local itemData = tbItem[single.id]
        if not (not itemData or itemData.Type == 50) then
            local itemDatas = BagProxy.Instance:GetMaterialItems_ByItemId(single.id, bagtype)
            local exsitNum = 0
            if itemDatas and 0 < #itemDatas then
                for j = 1, #itemDatas do
                    local single2 = itemDatas[j]
                    exsitNum = exsitNum + single2.num
                end
            end
            local need = single.num or 0
            if exsitNum < need then
                return false
            end
        end
    end
    return true
end

function AdventureDataProxy:GetAllFixProp()
    TableUtility.ArrayClear(tempArrayData)
    local tempPropMap = {}
    self:GetPropsByFoodData(tempArrayData, tempPropMap)
    self:GetPropsByCollectGroupData(tempArrayData, tempPropMap)
    self:GetPropsByTitleData(tempArrayData, tempPropMap)
    self:GetPropsByAppellationData(tempArrayData, tempPropMap)
    self:GetPropsByBufferData(tempArrayData, tempPropMap)
    local props = RolePropsContainer.CreateAsTable()
    if props then
        for _, o in pairs(props.configs) do
            props:SetValueById(o.id, 0)
        end
    end
    local datas = {}
    for k, v in pairs(Game.Config_PropName) do
        local prop = props[k]
        local value = 0
        local buffValue = MyselfProxy.Instance.buffersProps:GetValueByName(k)
        local otherValue = 0
        if tempPropMap[k] and 0 < tempPropMap[k].value then
            otherValue = tempPropMap[k].value
        end
        value = otherValue + buffValue
        if value ~= 0 then
            local data = {}
            if prop.propVO.isPercent then
                value = value * 1000
            end
            prop:SetValue(value)
            data.prop = prop
            data.type = BaseAttributeView.cellType.fixed
            table.insert(datas, data)
        end
    end
    return datas
end

function AdventureDataProxy:checkFashionCanStore(itemData)
    local card = itemData.type == SceneManual_pb.EMANUALTYPE_CARD
    local toy = itemData.type == SceneManual_pb.EMANUALTYPE_TOY
    if card or toy then
        return BagProxy.Instance:GetItemByStaticID(itemData.staticId)
    end
    if itemData.type ~= SceneManual_pb.EMANUALTYPE_MOUNT or not itemData:IsPetMount() then
        local tempArrayData = self:GetFashionEquipByStatic(itemData)
        if not tempArrayData or not (0 < #tempArrayData) then
            return
        else
            return true
        end
    end
    local itemDatas = BagProxy.Instance:GetItemsByStaticID(itemData.staticId, BagProxy.BagType.Pet)
    if not itemDatas then
        return false
    end
    for i = 1, #itemDatas do
        if itemDatas[i]:CanEquip(true) then
            return true
        end
    end
    return false
end

function AdventureDataProxy:insertPropData(datas, roleDatas)
    for i = 1, #roleDatas do
        local single = roleDatas[i]
        datas[#datas + 1] = single
    end
end

function AdventureDataProxy:getSinglePropDatas(propData, keys)
    local datas = {}
    if not keys or #keys == 0 then
        if propData.subTable and next(propData.subTable) then
            for k, v in pairs(propData.subTable) do
                for k1, v1 in pairs(v) do
                    if v1.roleDatas then
                        self:insertPropData(datas, v1.roleDatas)
                    end
                end
            end
        end
    else
        for i = 1, #keys do
            local single = keys[i]
            if single.roleDatas then
                self:insertPropData(datas, single.roleDatas)
            end
        end
    end
    return datas
end

function AdventureDataProxy:getCollectionItemsByFilterData(items, propData, keys)
    if propData.propId == 7 then
        TableUtility.ArrayClear(items)
        return items
    end
    local retDatas = {}
    local otherDatas = {}
    local datas = self:getSinglePropDatas(propData, keys)
    for i = 1, #items do
        local single = items[i]
        local find = false
        if single.staticData.RewardProperty then
            for j = 1, #datas do
                local singleProp = datas[j]
                if single.staticData.RewardProperty[singleProp.VarName] then
                    retDatas[#retDatas + 1] = single
                    find = true
                    break
                end
            end
        end
        if not find then
            otherDatas[#otherDatas + 1] = single
        end
    end
    if propData.propId == 8 then
        return otherDatas
    else
        return retDatas
    end
end

function AdventureDataProxy:CheckBufferisSkillType(buffType)
    for k, v in pairs(AdventureDataProxy.FilterSkillType) do
        if buffType == v then
            return true
        end
    end
end

function AdventureDataProxy:CheckBufferisPropType(buffType)
    for k, v in pairs(AdventureDataProxy.FilterPropType) do
        if buffType == v then
            return true
        end
    end
end

function AdventureDataProxy:CheckBufferisOtherRequire(buff, keys)
    for k, v in pairs(GameConfig.AdventurePropClassify) do
        local datas = self:getKeywords(k, v)
        local subTable = datas.subTable
        if k ~= 8 then
            datas = self:getSinglePropDatas(datas)
            resutl = self:CheckBufferisRequire(buff, datas, k, keys)
            if resutl then
                return true
            end
        end
    end
end

function AdventureDataProxy:CheckBufferisRequire(buff, datas, propid, keys)
    if not buff or not next(buff) or not datas then
        return
    end
    for i = 1, #buff do
        local bufferData = Table_Buffer[ buff[i] ]
        if bufferData then
            if propid == 7 and self:CheckBufferisSkillType(bufferData.BuffEffect.type) then
                return true
            end
            if self:CheckBufferisPropType(bufferData.BuffEffect.type) then
                local prop2, singleProp, combatTags, id, type
                if bufferData.BuffEffect.type == "AddBuff" then
                    if self:CheckBufferisRequire(bufferData.BuffEffect.id, datas, propid, keys) then
                        return true
                    end
                    for k, v in pairs(bufferData.BuffEffect) do
                        prop2 = Game.Config_PropName[k]
                        if prop2 then
                            for j = 1, #datas do
                                singleProp = datas[j]
                                if prop2.id == singleProp.id then
                                    return true
                                end
                            end
                        end
                    end
                    if not (not keys or not bufferData.BuffEffect.StateEffect) then
                        combatTags = keys
                        id, type = nil
                        for k2 = 1, #combatTags do
                            id = combatTags[k2].id
                            type = self:GetBuffStateEffectMapValue(id)
                            if type == bufferData.BuffEffect.StateEffect then
                                return true
                            end
                        end
                    end
                elseif bufferData.BuffEffect.type == "ImmuneStatus"
                    or bufferData.BuffEffect.type == "ResistStatus" then
                    local st = bufferData.BuffEffect.status[1]
                    local propKey = GameConfig.Status2RoleData and GameConfig.Status2RoleData[st]
                    prop = Game.Config_PropName[propKey]
                    if prop then
                        for j2 = 1, #datas do
                            local singleProp2 = datas[j2]
                            if prop.id == singleProp2.id then
                                return true
                            end
                        end
                        for k, v in pairs(bufferData.BuffEffect) do
                            prop2 = Game.Config_PropName[k]
                            if prop2 then
                                for j = 1, #datas do
                                    singleProp = datas[j]
                                    if prop2.id == singleProp.id then
                                        return true
                                    end
                                end
                            end
                        end
                        if not (not keys or not bufferData.BuffEffect.StateEffect) then
                            combatTags = keys
                            id, type = nil
                            for k2 = 1, #combatTags do
                                id = combatTags[k2].id
                                type = self:GetBuffStateEffectMapValue(id)
                                if type == bufferData.BuffEffect.StateEffect then
                                    return true
                                end
                            end
                        end
                    else
                        for k, v in pairs(bufferData.BuffEffect) do
                            prop2 = Game.Config_PropName[k]
                            if prop2 then
                                for j = 1, #datas do
                                    singleProp = datas[j]
                                    if prop2.id == singleProp.id then
                                        return true
                                    end
                                end
                            end
                        end
                        if not (not keys or not bufferData.BuffEffect.StateEffect) then
                            combatTags = keys
                            id, type = nil
                            for k2 = 1, #combatTags do
                                id = combatTags[k2].id
                                type = self:GetBuffStateEffectMapValue(id)
                                if type == bufferData.BuffEffect.StateEffect then
                                    return true
                                end
                            end
                        end
                    end
                else
                    for k, v in pairs(bufferData.BuffEffect) do
                        prop2 = Game.Config_PropName[k]
                        if prop2 then
                            for j = 1, #datas do
                                singleProp = datas[j]
                                if prop2.id == singleProp.id then
                                    return true
                                end
                            end
                        end
                    end
                    if not (not keys or not bufferData.BuffEffect.StateEffect) then
                        combatTags = keys
                        id, type = nil
                        for k2 = 1, #combatTags do
                            id = combatTags[k2].id
                            type = self:GetBuffStateEffectMapValue(id)
                            if type == bufferData.BuffEffect.StateEffect then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

function AdventureDataProxy:getNorItemsByFilterData(items, propData, keys)
    local retDatas = {}
    local datas = self:getSinglePropDatas(propData, keys)
    local buffers = {}
    for i = 1, #items do
        local single = items[i]
        local beIn = false
        TableUtility.ArrayClear(buffers)
        if single.staticData and next(single.staticData.AdventureReward) then
            local buff = single.staticData.AdventureReward.buffid
            beIn = self:CheckBufferisRequire(buff, datas, propData.propId, keys)
            buffers[#buffers + 1] = buff
        end
        if not beIn and single.staticData and next(single.staticData.StorageReward) then
            local buff = single.staticData.StorageReward.buffid
            beIn = self:CheckBufferisRequire(buff, datas, propData.propId, keys)
            buffers[#buffers + 1] = buff
        end
        if not beIn and single.cardInfo then
            local buff = single.cardInfo.BuffEffect.buff
            beIn = self:CheckBufferisRequire(buff, datas, propData.propId, keys)
            buffers[#buffers + 1] = buff
        end
        if not beIn and single.equipInfo and single.equipInfo.equipData then
            local buff = single.equipInfo.equipData.UniqueEffect.buff
            beIn = self:CheckBufferisRequire(buff, datas, propData.propId, keys)
            buffers[#buffers + 1] = buff
        end
        if beIn then
            retDatas[#retDatas + 1] = single
        end
        if not beIn and propData.propId == 8 then
            local find = false
            for j = 1, #buffers do
                local single2 = buffers[j]
                find = self:CheckBufferisOtherRequire(single2, keys)
                if find then
                    break
                end
            end
            if not find then
                retDatas[#retDatas + 1] = single
            end
        end
    end
    return retDatas
end

function AdventureDataProxy:getItemsByExtraProp(items, extraType)
    retDatas = {}
    local single, beIn = nil
    for i = 1, #items do
        single = items[i]
        beIn = false
        if extraType == "canunlock" then
            beIn = single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
                or single:canBeClick()
            if not beIn and single:isCollectionGroup() then
                if single:isTotalComplete() then
                    beIn = false
                else
                    beIn = not single:isTotalUnComplete()
                end
            end
        elseif extraType == "availbutnotsaved" then
            beIn = not single.store
            if beIn then
                beIn = single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
                    or single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK
                    or single:canBeClick()
                if not beIn and single:isCollectionGroup() then
                    if single:isTotalComplete() then
                        beIn = false
                    else
                        beIn = not single:isTotalUnComplete()
                    end
                end
            end
        elseif extraType == "notsaved" then
            beIn = not single.store
        elseif extraType == "saved" then
            beIn = single.store
        elseif extraType == "myprofession" then
            if single.equipInfo and single.equipInfo.equipData then
                local profess = MyselfProxy.Instance:GetMyProfession()
                beIn = single.equipInfo:CanUseByProfess(profess)
            end
        elseif extraType == "locked" then
            beIn = single.status == SceneManual_pb.EMANUALSTATUS_DISPLAY
                or single.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
        elseif extraType == "available" then
            beIn = single.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
        end
        if beIn then
            retDatas[#retDatas + 1] = single
        end
    end
    return retDatas
end

function AdventureDataProxy:getItemsByFilterData(type, items, propData, keys, customProps,
    qualityProps)
    if not propData or #items == 0 then
        if customProps then
            items = self:getItemsByCustomFilter(type, items, customProps)
        end
        if type == SceneManual_pb.EMANUALTYPE_CARD and qualityProps then
            items = self:getCardItemsByQuality(items, qualityProps)
        end
        return items
    end
    if propData.extraType then
        items = self:getItemsByExtraProp(items, propData.extraType)
    elseif type == SceneManual_pb.EMANUALTYPE_COLLECTION then
        items = self:getCollectionItemsByFilterData(items, propData, keys)
    else
        items = self:getNorItemsByFilterData(items, propData, keys)
    end
    if customProps then
        items = self:getItemsByCustomFilter(type, items, customProps)
    end
    if type == SceneManual_pb.EMANUALTYPE_CARD and qualityProps then
        items = self:getCardItemsByQuality(items, qualityProps)
    end
    return items
end

function AdventureDataProxy:getCardItemsByQuality(items, qualityProps)
    if not qualityProps or #qualityProps == 0 then
        return items
    end
    local qualityMap = {}
    for i = 1, #qualityProps do
        qualityMap[ qualityProps[i] ] = true
    end
    local retDatas = {}
    for i = 1, #items do
        local single = items[i]
        if single.staticData and qualityMap[single.staticData.Quality] then
            retDatas[#retDatas + 1] = single
        end
    end
    return retDatas
end

function AdventureDataProxy:getItemsByCustomFilter(type, items, customProps)
    if not customProps or #customProps == 0 then
        return items
    end
    if type == SceneManual_pb.EMANUALTYPE_CARD then
        return self:getCardItemsByCustomProps(items, customProps)
    end
    if type == SceneManual_pb.EMANUALTYPE_FASHION then
        return self:getFashionItemsByCustomProps(items, customProps)
    end
    if type == SceneManual_pb.EMANUALTYPE_COLLECTION then
        return self:getCollectionItemsByCustomProps(items, customProps)
    end
    if type == SceneManual_pb.EMANUALTYPE_FURNITURE then
        return self:getFurnitureItemsByCustomProps(items, customProps)
    else
        return items
    end
end

function AdventureDataProxy:getCardItemsByCustomProps(items, customProps)
    xdlog("卡片自定义机制")
    local retDatas = {}
    for i = 1, #items do
        local single = items[i]
        local shouldInclude = false
        for j = 1, #customProps do
            local customPropId = customProps[j]
            if customPropId == 2 then
                if single.cardInfo and single.cardInfo.ComposeCardType == 2 then
                    shouldInclude = true
                    break
                end
            elseif customPropId == 3 and single.cardInfo and single.cardInfo.ComposeCardType == 3 then
                shouldInclude = true
                break
            end
        end
        if shouldInclude then
            retDatas[#retDatas + 1] = single
        end
    end
    return retDatas
end

function AdventureDataProxy:getFashionItemsByCustomProps(items, customProps)
    return items
end

function AdventureDataProxy:getCollectionItemsByCustomProps(items, customProps)
    return items
end

function AdventureDataProxy:getFurnitureItemsByCustomProps(items, customProps)
    return items
end

function AdventureDataProxy:getRoleDatas(filter, tag, id)
    local roleDatas = {}
    for k, v in pairs(Table_RoleData) do
        local ret = v[tag] and 0 < v[tag] & 2 ^ (id - 1)
        if next(filter) then
            for k1, v1 in pairs(filter) do
                for i = 1, #v1 do
                    local ret2 = v[k1] and 0 < v[k1] & 2 ^ (v1[i].id - 1)
                    if ret and ret2 then
                        roleDatas[#roleDatas + 1] = v
                    end
                end
            end
        elseif ret then
            roleDatas[#roleDatas + 1] = v
        end
    end
    return roleDatas
end

function AdventureDataProxy:getKeywords(propId, data)
    local tRet = self.propTypeDatas[propId]
    if tRet then
        return tRet
    end
    local defaultGroup = data.defaultGroup
    local group = data.group
    local filterTable = {}
    for k, v in pairs(defaultGroup) do
        local fdata = filterTable[k] or {}
        local ptdata = GameConfig.PropTag[k]
        if ptdata then
            for k1, v1 in pairs(ptdata) do
                if 0 < v & 2 ^ (k1 - 1) then
                    fdata[#fdata + 1] = { id = k1, name = v1, tag = k }
                end
            end
        end
        filterTable[k] = fdata
    end
    local subTable = {}
    for k, v in pairs(group) do
        local fdata = subTable[k] or {}
        local ptdata = GameConfig.PropTag[k]
        if ptdata then
            for k1, v1 in pairs(ptdata) do
                if 0 < v & 2 ^ (k1 - 1) then
                    local roleDatas = self:getRoleDatas(filterTable, k, k1)
                    fdata[#fdata + 1] = { id = k1, name = v1, tag = k, roleDatas = roleDatas }
                end
            end
        end
        subTable[k] = fdata
    end
    tRet = {
        subTable = subTable,
        filterTable = filterTable,
        propId = propId,
        extraType = data.extraType
    }
    self.propTypeDatas[propId] = tRet
    return tRet
end

function AdventureDataProxy:GetFashionEquipByStatic(itemData)
    if itemData:IsWeapon() or itemData:IsShield() then
        return self:GetWeaponsByStaticID(itemData.staticId, true)
    end
    local equipInfo = itemData.equipInfo
    if not equipInfo or not equipInfo.equipData then
        return
    end
    local GroupID = equipInfo.equipData.GroupID
    TableUtility.ArrayClear(tempArrayData)
    if GroupID then
        local equipDatas = self.fashionGroupData[GroupID]
        if equipDatas then
            for i = 1, #equipDatas do
                local single = equipDatas[i]
                local data = BagProxy.Instance:GetItemByStaticIDWithoutCard(single.id)
                if data then
                    tempArrayData[#tempArrayData + 1] = data
                end
            end
        end
    else
        tempArrayData[#tempArrayData + 1] = BagProxy.Instance:GetItemByStaticIDWithoutCard(itemData.staticId)
    end
    return tempArrayData
end

function AdventureDataProxy:GetStoreType(data)
    if not data then
        return
    end
    local storeType = nil
    local isAdventureFashion = data:IsFashion() or data:IsAdventureWeaponOrShield()
    if data.showFrom ~= "bag"
        or GameConfig.Item.forbid_fashion_quick_store == 1
        or data.equiped == 1
        or not isAdventureFashion then
        if data:IsMount() then
            storeType = SceneManual_pb.EMANUALTYPE_MOUNT
        elseif data:IsCard() then
            storeType = SceneManual_pb.EMANUALTYPE_CARD
        elseif data:IsToy() then
            storeType = SceneManual_pb.EMANUALTYPE_TOY
        end
    else
        storeType = data:IsFashion() and SceneManual_pb.EMANUALTYPE_FASHION
            or SceneManual_pb.EMANUALTYPE_EQUIP
    end
    return storeType
end

function AdventureDataProxy:CheckCanStore(data)
    local storeType = self:GetStoreType(data)
    local canStore = false
    if storeType and data.showFrom == "bag" then
        local staticid = data.staticData.id
        local advTab = self:getBag(storeType).itemMapTab[data.staticData.Type]
        if not advTab then
            return
        end
        local advManualData = nil
        if storeType == SceneManual_pb.EMANUALTYPE_EQUIP then
            canStore = self:CheckEquipCanStore(staticid)
        else
            advManualData = advTab.itemsMap[Table_Equip[staticid] and Table_Equip[staticid].GroupID
                or staticid]
            if advManualData then
                canStore = not advManualData.savedItemDatasMap[staticid]
            end
        end
    end
    if data and data:IsExtraction() then
        canStore = false
    end
    return canStore
end

function AdventureDataProxy:CheckEquipCanStore(staticid)
    local canStore = true
    local canshow = false
    local replaceID = BagProxy.GetReplaceEquipIds(staticid) or { staticid }
    for i = 1, #replaceID do
        local type = ItemData.SIsFashion(staticid) and SceneManual_pb.EMANUALTYPE_FASHION
            or SceneManual_pb.EMANUALTYPE_EQUIP
        local advData = self:GetItemByStaticIDFromBag(replaceID[i], type)
        if advData then
            if advData.store then
                canStore = false
                break
            end
            if advData:CheckEquipCanShowInFashion() then
                canshow = true
            end
        end
    end
    return canStore and canshow
end

function AdventureDataProxy:CheckHeadFashionCanStoreByStaticID(id, igoreCanEquip)
    if not igoreCanEquip and not self:CheckEquipCanStore(id) then
        return false
    end
    local equipData = Table_Equip[id]
    if not equipData then
        return
    end
    local GroupID = equipData.GroupID
    TableUtility.ArrayClear(tempArrayData)
    if GroupID then
        local equipDatas = self.fashionGroupData[GroupID]
        if equipDatas then
            for i = 1, #equipDatas do
                local single = equipDatas[i]
                if single.id == id then
                    local data = BagProxy.Instance:GetItemByStaticIDWithoutCard(id)
                    if data then
                        tempArrayData[#tempArrayData + 1] = data
                    end
                end
            end
        end
    else
        tempArrayData[#tempArrayData + 1] = BagProxy.Instance:GetItemByStaticIDWithoutCard(id)
    end
    return 0 < #tempArrayData
end

function AdventureDataProxy:GetFashionGroupEquipsByGroupId(groupId)
    return self.fashionGroupData[groupId]
end

function AdventureDataProxy:GetFashionEquipByStaticNormal(itemData)
    if itemData:IsWeapon() or itemData:IsShield() then
        return self:GetWeaponsByStaticID(itemData.staticId)
    end
    local equipInfo = itemData.equipInfo
    if not equipInfo or not equipInfo.equipData then
        return
    end
    local GroupID = equipInfo.equipData.GroupID
    TableUtility.ArrayClear(tempArrayData)
    if GroupID then
        local equipDatas = self.fashionGroupData[GroupID]
        if equipDatas then
            for i = 1, #equipDatas do
                local single = equipDatas[i]
                local data = BagProxy.Instance:GetItemByStaticID(single.id)
                if data then
                    tempArrayData[#tempArrayData + 1] = data
                end
            end
        end
    else
        tempArrayData[#tempArrayData + 1] = BagProxy.Instance:GetItemByStaticID(itemData.staticId)
    end
    return tempArrayData
end

function AdventureDataProxy:GetWeaponsByStaticID(itemStaticID, withoutCard)
    TableUtility.ArrayClear(tempArrayData)
    local equipIDs = BagProxy.GetReplaceEquipIds(itemStaticID)
    if not equipIDs or not (0 < #equipIDs) then
        self:AddEquipToListByStaticID(tempArrayData, itemStaticID, withoutCard)
    else
        for i = 1, #equipIDs do
            self:AddEquipToListByStaticID(tempArrayData, equipIDs[i], withoutCard)
        end
    end
    return tempArrayData
end

function AdventureDataProxy:AddEquipToListByStaticID(targetList, itemStaticID, withoutCard)
    local equipData = nil
    if withoutCard then
        equipData = BagProxy.Instance:GetItemByStaticIDWithoutCard(itemStaticID)
    else
        equipData = BagProxy.Instance:GetItemByStaticID(itemStaticID)
    end
    if equipData then
        targetList[#targetList + 1] = equipData
    end
end

function AdventureDataProxy:RecvCollectionRewardManualCmd(data)
    local serverDatas = data.items
    local sData, cData = nil
    for i = 1, #serverDatas do
        sData = serverDatas[i]
        if Table_Collection[sData.id] and Table_Collection[sData.id].AdventureReward[1] then
            local collectionManualData = self.collectionManualDatas[sData.id]
            cData = collectionManualData or {}
            cData.id = sData.id
            cData.status = sData.status
            self.collectionManualDatas[sData.id] = cData
        end
    end
    self:checkCollectionRedTips()
end

function AdventureDataProxy:GetCollectionRewardManualData(collectionid)
    return self.collectionManualDatas[collectionid]
end

function AdventureDataProxy:RecvNpcZoneDataManualCmd(data)
    if data.bupdate == false then
        TableUtility.TableClear(self.zoneProcessDatas)
    end
    local serverDatas = data.datas
    local sData, cData, staticData = nil
    for i = 1, #serverDatas do
        sData = serverDatas[i]
        local zoneProcessData = self.zoneProcessDatas[sData.id]
        cData = zoneProcessData or {}
        cData.id = sData.id
        staticData = Table_ManualZone[sData.id]
        cData.visitNum = sData.npc_reward and staticData and staticData.NpcNum or sData.visit_num
        cData.killNum = sData.perfect_reward and staticData and staticData.MonsterNum
            or sData.kill_num
        cData.photoNum = sData.perfect_reward and staticData and staticData.MonsterNum
            or sData.photo_num
        cData.npcRewardGot = sData.npc_reward
        cData.goodRewardGot = sData.good_reward
        cData.perfectRewardGot = sData.perfect_reward
        self.zoneProcessDatas[sData.id] = cData
    end
end

function AdventureDataProxy:GetNpcZoneManualVisitNum(mapid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_NPC]
    local list = bgData and bgData:GetItemsBySubID(nil, mapid)
    if not list or not (0 < #list) then
        return 0
    end
    local count = 0
    for i = 1, #list do
        if list[i].status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY then
            count = count + 1
        end
    end
    return count
end

function AdventureDataProxy:ReloadNpcZoneManualVisitNum(zoneID)
    if self.zoneProcessDatas[zoneID] then
        local curVisitNum = self:GetNpcZoneManualVisitNum(zoneID)
        self.zoneProcessDatas[zoneID].visitNum = curVisitNum
    end
end

function AdventureDataProxy:GetMonsterZonePhotoNum(mapid)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MONSTER]
    local list = bgData and bgData:GetItemsBySubID(nil, mapid)
    if not list or not (0 < #list) then
        return 0
    end
    local count = 0
    for i = 1, #list do
        if list[i].attrUnlock then
            count = count + 1
        end
    end
    return count
end

function AdventureDataProxy:ReloadMonsterZonePhotoNum(zoneID)
    if self.zoneProcessDatas[zoneID] then
        local photoNum = self:GetMonsterZonePhotoNum(zoneID)
        self.zoneProcessDatas[zoneID].photoNum = photoNum
    end
end

function AdventureDataProxy:GetMonsterKillNum(zoneID)
    local bgData = self.bagMap[SceneManual_pb.EMANUALTYPE_MONSTER]
    local list = bgData and bgData:GetItemsBySubID(nil, zoneID)
    if not list or not (0 < #list) then
        return 0
    end
    local count = 0
    for i = 1, #list do
        if list[i].status > SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            count = count + 1
        end
    end
    return count
end

function AdventureDataProxy:ReloadMonsterKillNum(zoneID)
    if self.zoneProcessDatas[zoneID] then
        local monsterKillCount = self:GetMonsterKillNum(zoneID)
        self.zoneProcessDatas[zoneID].killNum = monsterKillCount
    end
end

function AdventureDataProxy:GetZoneProcessData(zoneID)
    self:ReloadNpcZoneManualVisitNum(zoneID)
    self:ReloadMonsterZonePhotoNum(zoneID)
    self:ReloadMonsterKillNum(zoneID)
    return self.zoneProcessDatas[zoneID]
end

function AdventureDataProxy:Test()
    local list = {}
    for i = 1, 3 do
        local data = {}
        data.name = "xx：" .. i
        data.charid = i * 10000 + i * 10
        local scenerys = {}
        for j = 1, 10 do
            local tempData = {}
            tempData.id = j
            tempData.time = 10000
            scenerys[#scenerys + 1] = tempData
        end
        data.photos = scenerys
        list[#list + 1] = data
    end
    local data = {}
    data.photos = list
    self:QueryUnresolvedPhotoManualCmd(data)
end

function AdventureDataProxy:GetItemByStaticIDFromBag(itemStaticId, bagType)
    if not bagType then
        LogUtility.WarningFormat("You must indicate a certain bag type before getting AdventureItemData!")
        return nil
    end
    local bag = self.bagMap[bagType]
    return bag and bag:GetItemByStaticID(itemStaticId)
end

function AdventureDataProxy.IsShowMech()
    local myProfId = MyselfProxy.Instance:GetMyProfession()
    return ProfessionProxy.GetTypeBranchFromProf(myProfId) == 61
        and 2 <= ProfessionProxy.GetJobDepth(myProfId)
end

local function ReUniteCellData(datas, perRowNum)
    local newData = {}
    if datas == nil or not (0 < #datas) then
        return newData
    end
    for i = 1, #datas do
        local i1 = math.floor((i - 1) / perRowNum) + 1
        local i2 = math.floor((i - 1) % perRowNum) + 1
        newData[i1] = newData[i1] or {}
        if datas[i] == nil then
            newData[i1][i2] = nil
        else
            newData[i1][i2] = datas[i]
        end
    end
    return newData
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

function AdventureDataProxy:InitAdventureEquipComposeList()
    if self.inited then
        return
    end
    self.equipComposeClassify = {}
    self.inited = true
    local tempData = {}
    local replaceID
    for k, v in pairs(Table_EquipCompose) do
        local valid = true
        local idNeedCheck = Table_FuncState[16] and Table_FuncState[16].ItemID
        if idNeedCheck and 0 < TableUtility.ArrayFindIndex(idNeedCheck, v.id) then
            valid = FunctionUnLockFunc.checkFuncStateValid(16)
        end
        if valid then
            idNeedCheck = Table_FuncState[137] and Table_FuncState[137].ItemID
            if idNeedCheck and 0 < TableUtility.ArrayFindIndex(idNeedCheck, v.id) then
                valid = FunctionUnLockFunc.checkFuncStateValid(137)
            end
        end
        if valid and replaceID ~= 1 then
            local tempTable = { id = v.id, status = SceneManual_pb.EMANUALSTATUS_UNLOCK }
            local itemData = AdventureItemData.new(tempTable, SceneManual_pb.EMANUALTYPE_EQUIP)
            itemData:SetCardSlot()
            itemData:SetVID()
            TableUtility.ArrayPushBack(tempData, itemData)
        end
    end
    xdlog("初始化魔能灌注数据", #tempData)
    table.sort(tempData,
        function(l, r)
            return l.staticId < r.staticId
        end)
    local sortedData = {}
    for i = 1, #tempData do
        if TableUtility.ArrayFindIndex(sortedData, tempData[i].staticId) == 0 then
            TableUtility.ArrayPushBack(sortedData, tempData[i])
            for j = 1, #tempData do
                if tempData[j].VIDType == tempData[i].VIDType
                    and tempData[j].VID == tempData[i].VID
                    and tempData[j].staticId ~= tempData[i].staticId then
                    TableUtility.ArrayPushBack(sortedData, tempData[j])
                end
            end
        end
    end
    for i = 1, #sortedData do
        local itemType = sortedData[i].staticData.Type
        if itemType then
            local itemTypeConfig = Table_ItemType[itemType]
            local group = itemTypeConfig and itemTypeConfig.AdventureLogGroup
            if not self.equipComposeClassify[group] then
                self.equipComposeClassify[group] = {}
            end
            table.insert(self.equipComposeClassify[group], sortedData[i])
        end
    end
    self.composeUpgradeList = {}
    for k, v in pairs(Table_EquipCompose) do
        local materials = v.Material
        for i = 1, #materials do
            local materialID = materials[i].id
            if not self.composeUpgradeList[materialID] then
                self.composeUpgradeList[materialID] = {}
            end
            if TableUtility.ArrayFindIndex(self.composeUpgradeList[materialID], k) == 0 then
                TableUtility.ArrayPushBack(self.composeUpgradeList[materialID], k)
            end
        end
    end
end

function AdventureDataProxy:GetEquipComposeList(professionCheck, id)
    self:InitAdventureEquipComposeList()
    local bag = self.bagMap[SceneManual_pb.EMANUALTYPE_EQUIP]
    local items, single = bag:GetItems(id)
    local composeList = {}
    local professionFilter = professionCheck
        and professionCheck.extraType == "myprofession"
        and true
        or false
    local myProfession = MyselfProxy.Instance:GetMyProfession()
    if id then
        if self.equipComposeClassify[id] then
            for i = 1, #self.equipComposeClassify[id] do
                if not professionFilter
                    or self.equipComposeClassify[id][i].equipInfo:CanUseByProfess(myProfession) then
                    TableUtility.ArrayPushBack(composeList, self.equipComposeClassify[id][i])
                end
            end
        end
    else
        for k, v in pairs(self.equipComposeClassify) do
            for i = 1, #v do
                if not professionFilter or v[i].equipInfo:CanUseByProfess(myProfession) then
                    TableUtility.ArrayPushBack(composeList, v[i])
                end
            end
        end
    end
    table.sort(composeList,
        function(l, r)
            local l_type = l.staticData.Type or 9999
            local r_type = r.staticData.Type or 9999
            if l_type == r_type then
                return l.staticId < r.staticId
            else
                return l_type < r_type
            end
        end)
    composeList = ReUniteCellData(composeList, 5)
    return composeList
end

function AdventureDataProxy:GetCommonEquip(professionCheck, id, noReUnite)
    local bag = self.bagMap[SceneManual_pb.EMANUALTYPE_EQUIP]
    local items, single = bag:GetItems(id)
    local itemList = self:getItemsByFilterData(SceneManual_pb.EMANUALTYPE_EQUIP, items,
        professionCheck)
    local step1ItemList = {}
    local step2ItemList = {}
    local ancientItemList = {}
    for i = 1, #itemList do
        if itemList[i]:CheckEquipCanShowInEquipCompose() then
            local staticId = itemList[i].staticId
            local srdIDs, srcType = BagProxy.GetSurceEquipIds(staticId)
            local newSrdIDs, newSrcType = BagProxy.GetSurceEquipIds(getMax(srdIDs))
            if newSrcType == 2 then
                TableUtility.ArrayPushBack(step2ItemList, itemList[i])
            elseif not Table_EquipCompose[staticId] then
                local equipData = Table_Equip[staticId]
                if equipData then
                    if equipData.SpiritType then
                        TableUtility.ArrayPushBack(ancientItemList, itemList[i])
                    else
                        TableUtility.ArrayPushBack(step1ItemList, itemList[i])
                    end
                end
            end
        end
    end
    if not noReUnite then
        step2ItemList = ReUniteCellData(step2ItemList, 5)
        step1ItemList = ReUniteCellData(step1ItemList, 5)
        ancientItemList = ReUniteCellData(ancientItemList, 5)
    end
    return step2ItemList, step1ItemList, ancientItemList
end

function AdventureDataProxy:GetComposeUpgradeList(staticID)
    if not self.composeUpgradeList then
        return
    end
    return self.composeUpgradeList and self.composeUpgradeList[staticID]
end

AdventureDataProxy.redTipLogMap = {}
AdventureDataProxy.maxLogNum = 20

function AdventureDataProxy.RedTipLogOn()
    return AdventureDataProxy.RedTipLogOn
end

function AdventureDataProxy.RedTipLog(id, text)
    if not AdventureDataProxy.RedTipLogOn or not text then
        return
    end
    local targetArray = AdventureDataProxy.redTipLogMap[id]
    if not targetArray then
        targetArray = {}
        AdventureDataProxy.redTipLogMap[id] = targetArray
    end
    targetArray[#targetArray + 1] = text
end

function AdventureDataProxy:InitAdventureSkillDatas()
    if self.adventureSkillDatas then
        return
    end
    self.adventureSkillDataMap = {}
    self.adventureSkillUnlockLevels = {}
    local configTable = Table_AdventureLevel
    for k, v in pairs(configTable) do
        local skillIds = v.AdventureSkill
        if skillIds and 0 < #skillIds then
            local skillDatas = {}
            for _, skillId in ipairs(skillIds) do
                table.insert(skillDatas,
                    { unlockLevel = k, skillItemData = SkillItemData.new(skillId) })
            end
            self.adventureSkillDataMap[k] = skillDatas
            table.insert(self.adventureSkillUnlockLevels, k)
        end
    end
    table.sort(self.adventureSkillUnlockLevels,
        function(a, b)
            return a < b
        end)
end

function AdventureDataProxy:GetLockedAdventureSkillDatas(curLevel, minNum, maxNum)
    if not self.adventureSkillDatas then
        self:InitAdventureSkillDatas()
    end
    TableUtility.ArrayClear(tempArrayData)
    if not curLevel then
        curLevel = 0
    end
    local addedNum = 0
    local startIndex = nil
    for i, level in ipairs(self.adventureSkillUnlockLevels) do
        local reachMax = false
        if curLevel < level then
            if not startIndex then
                startIndex = i
            end
            local skillDatas = self.adventureSkillDataMap[level]
            for _, data in ipairs(skillDatas) do
                data.skillItemData:SetLearned(false)
                table.insert(tempArrayData, data)
                addedNum = addedNum + 1
                if maxNum and maxNum <= addedNum then
                    reachMax = true
                    break
                end
            end
        end
        if reachMax then
            break
        end
    end
    if not minNum or not (addedNum < minNum) then
        return tempArrayData
    end
    if startIndex then
        startIndex = startIndex - 1
    else
        startIndex = #self.adventureSkillUnlockLevels
    end
    for i = startIndex, 1, -1 do
        local reachMin = false
        local level = self.adventureSkillUnlockLevels[i]
        local skillDatas = self.adventureSkillDataMap[level]
        for j = #skillDatas, 1, -1 do
            local data = skillDatas[j]
            data.skillItemData:SetLearned(true)
            table.insert(tempArrayData, 1, data)
            addedNum = addedNum + 1
            if minNum <= addedNum then
                reachMin = true
                break
            end
        end
        if reachMin then
            break
        end
    end
    return tempArrayData
end

function AdventureDataProxy:GetAllAdventureSkillDatas(curLevel)
    if not self.adventureSkillDatas then
        self:InitAdventureSkillDatas()
    end
    if not curLevel then
        curLevel = 0
    end
    TableUtility.ArrayClear(tempArrayData)
    local startIndex = 0
    for _, level in ipairs(self.adventureSkillUnlockLevels) do
        local skillDatas = self.adventureSkillDataMap[level]
        for _, data in ipairs(skillDatas) do
            if level <= curLevel then
                startIndex = startIndex + 1
                data.skillItemData:SetLearned(true)
            else
                data.skillItemData:SetLearned(false)
            end
            table.insert(tempArrayData, data)
        end
    end
    return tempArrayData, startIndex
end

function AdventureDataProxy:GetBriefSummary_All()
    local tbl = {}
    local cateCfg = Table_ItemTypeAdventureLog

    local function checkCateUnlock(btype)
        local cfg = cateCfg[btype]
        local Position
        if cfg then
            Position = cfg.Position
            if Position then
                if 1 < cfg.Position then
                    Position = cfg.MenuID and FunctionUnLockFunc.Me():CheckCanOpen(cfg.MenuID)
                        or not cfg.MenuID
                else
                    Position = false
                end
            end
        else
            Position = cfg
        end
        return Position
    end

    if checkCateUnlock(AdventureDataProxy.BriefType.Monster) then
        tbl[#tbl + 1] = self:GetBriefSummary_Monster(true)
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Fashion) then
        tbl[#tbl + 1] = self:GetBriefSummary_Fashion()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Pet) then
        tbl[#tbl + 1] = self:GetBriefSummary_Pet()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Food) then
        tbl[#tbl + 1] = self:GetBriefSummary_Food()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Npc) then
        tbl[#tbl + 1] = self:GetBriefSummary_Npc(true)
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Scenery) then
        tbl[#tbl + 1] = self:GetBriefSummary_Scenery()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Card) then
        tbl[#tbl + 1] = self:GetBriefSummary_Card()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Collection) then
        tbl[#tbl + 1] = self:GetBriefSummary_Collection()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Furniture) then
        tbl[#tbl + 1] = self:GetBriefSummary_Furniture()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Toy) then
        tbl[#tbl + 1] = self:GetBriefSummary_Toy()
    end
    if checkCateUnlock(AdventureDataProxy.BriefType.Achieve) then
        tbl[#tbl + 1] = self:GetBriefSummary_Achieve()
    end
    return tbl
end

function AdventureDataProxy:GetBriefSummary_Monster(reload)
    local briefs = { btype = AdventureDataProxy.BriefType.Monster, splice = "Monster" }
    local bag = AdventureDataProxy.Instance.bagMap[briefs.btype]
    local ta = bag:GetUnlockNum()
    local tb = bag:GetValidItemNum()
    local good_a = 0
    local perfect_a = 0
    local b = 0
    for zoneID, zoneStaticData in pairs(Table_ManualZone) do
        local maxMonsterNum = zoneStaticData.MonsterNum or 0
        if 0 < maxMonsterNum then
            if reload then
                self:ReloadMonsterZonePhotoNum(zoneID)
                self:ReloadMonsterKillNum(zoneID)
            end
            local zoneData = self.zoneProcessDatas[zoneID]
            local killNum = zoneData and zoneData.killNum or 0
            local photoNum = zoneData and zoneData.photoNum or 0
            local a1 = maxMonsterNum <= killNum
            local a2 = maxMonsterNum <= photoNum
            if not a1 or not a2 then
                if a1 or a2 then
                    good_a = good_a + 1
                end
            else
                perfect_a = perfect_a + 1
            end
            b = b + 1
        end
    end
    briefs.t = { ta, tb }
    briefs.good = { good_a, b }
    briefs.perfect = { perfect_a, b }
    briefs.ilist = { briefs.good, briefs.perfect }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Npc(reload)
    local briefs = { btype = AdventureDataProxy.BriefType.Npc, splice = "Npc" }
    local bag = AdventureDataProxy.Instance.bagMap[briefs.btype]
    local ta = bag:GetUnlockNum()
    local tb = bag:GetValidItemNum()
    local perfect_a = 0
    local perfect_b = 0
    for zoneID, zoneStaticData in pairs(Table_ManualZone) do
        local maxNpcNum = zoneStaticData.NpcNum or 0
        if 0 < maxNpcNum then
            if reload then
                self:ReloadNpcZoneManualVisitNum(zoneID)
            end
            local zoneData = self.zoneProcessDatas[zoneID]
            local visitNum = zoneData and zoneData.visitNum or 0
            if maxNpcNum <= visitNum then
                perfect_a = perfect_a + 1
            end
            perfect_b = perfect_b + 1
        end
    end
    briefs.t = { ta, tb }
    briefs.perfect = { perfect_a, perfect_b }
    local bag2 = AdventureDataProxy.Instance.bagMap[SceneManual_pb.EMANUALTYPE_PRESTIGE]
    local mainTagDatas = bag2:GetItemsBySubID(nil, 1)
    local maxPrestigeNum = #mainTagDatas
    local graduateNum = 0
    for i = 1, #mainTagDatas do
        if PrestigeProxy.Instance:IsPrestigeGraduate(mainTagDatas[i].staticId) then
            graduateNum = graduateNum + 1
        end
    end
    briefs.full = { graduateNum, maxPrestigeNum }
    briefs.ilist = { briefs.perfect, briefs.full }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Pet()
    local briefs = { btype = AdventureDataProxy.BriefType.Pet, splice = "Pet" }
    local cnt = 0
    local tabDatas_pet = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local item
    for i = 1, #tabDatas_pet do
        item = tabDatas_pet[i]
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            cnt = cnt + 1
        end
    end
    briefs.pet = { cnt, #tabDatas_pet }
    local tabDatas_mount = AdventureNormalList.GetTabDatas4CommonShow(SceneManual_pb.EMANUALTYPE_MOUNT)
    cnt = 0
    for i = 1, #tabDatas_mount do
        item = tabDatas_mount[i]
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            cnt = cnt + 1
        end
    end
    briefs.mount = { cnt, #tabDatas_mount }
    briefs.ilist = { briefs.pet, briefs.mount }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Fashion()
    local briefs = { btype = AdventureDataProxy.BriefType.Fashion, splice = "Fashion" }
    local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local unlock_cnt = 0
    local store_cnt = 0
    local total_cnt = #tabDatas
    for i = 1, total_cnt do
        local item = tabDatas[i]
        if item.store then
            store_cnt = store_cnt + 1
        end
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            unlock_cnt = unlock_cnt + 1
        end
    end
    briefs.t = { unlock_cnt, total_cnt }
    briefs.make = { unlock_cnt, total_cnt }
    briefs.store = { store_cnt, total_cnt }
    briefs.ilist = { briefs.make, briefs.store }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Food()
    local briefs = { btype = AdventureDataProxy.BriefType.Food, splice = "Food" }
    local food_cook_info = FoodProxy.Instance.food_cook_info
    local ta = 0
    local tb = 0
    for _, v in pairs(food_cook_info) do
        if v.itemData
            and v.itemData.staticData
            and v.itemData.staticData.AdventureValue
            and v.itemData.staticData.AdventureValue ~= 0
            and ItemUtil.CheckDateValidByItemId(v.itemData.staticData.id) then
            tb = tb + 1
            if v.status == SceneFood_pb.EFOODSTATUS_CLICKED then
                ta = ta + 1
            end
        end
    end
    briefs.t = { ta, tb }
    local cook_lv = Game.Myself.data.userdata:Get(UDEnum.COOKER_LV) or 1
    local cook_max = Table_CookerLevel and #Table_CookerLevel
    local taste_lv = Game.Myself.data.userdata:Get(UDEnum.TASTER_LV) or 1
    local taste_max = Table_TasterLevel and #Table_TasterLevel
    briefs.cook = { cook_lv, cook_max }
    briefs.taste = { taste_lv, taste_max }
    briefs.ilist = { briefs.cook, briefs.taste }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Scenery()
    local briefs = { btype = AdventureDataProxy.BriefType.Scenery, splice = "Scenery" }
    local bag = AdventureDataProxy.Instance.bagMap[briefs.btype]
    local ta = bag:GetUnlockNum()
    local tb = bag:GetValidItemNum()
    briefs.t = { ta, tb }
    briefs.ilist = { briefs.t }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Card()
    local briefs = { btype = AdventureDataProxy.BriefType.Card, splice = "Card" }
    local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local unlock_cnt = 0
    local store_cnt = 0
    local total_cnt = #tabDatas
    for i = 1, total_cnt do
        local item = tabDatas[i]
        if item.store then
            store_cnt = store_cnt + 1
        end
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            unlock_cnt = unlock_cnt + 1
        end
    end
    briefs.t = { unlock_cnt, total_cnt }
    briefs.unlock = { unlock_cnt, total_cnt }
    briefs.store = { store_cnt, total_cnt }
    briefs.ilist = { briefs.unlock, briefs.store }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Collection()
    local briefs = { btype = AdventureDataProxy.BriefType.Collection, splice = "Collection" }
    local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local cnt = 0
    local total_cnt = #tabDatas
    for i = 1, total_cnt do
        local item = tabDatas[i]
        if not item.isCollectionGroup or not item:isCollectionGroup() then
            if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
                and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
                cnt = cnt + 1
            end
        elseif item.isTotalComplete and item:isTotalComplete() then
            cnt = cnt + 1
        end
    end
    briefs.t = { cnt, total_cnt }
    briefs.ilist = { briefs.t }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Furniture()
    local briefs = { btype = AdventureDataProxy.BriefType.Furniture, splice = "Furniture" }
    local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local cnt = 0
    for i = 1, #tabDatas do
        local item = tabDatas[i]
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            cnt = cnt + 1
        end
    end
    briefs.t = { cnt, #tabDatas }
    briefs.ilist = { briefs.t }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Toy()
    local briefs = { btype = AdventureDataProxy.BriefType.Toy, splice = "Toy" }
    local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(briefs.btype)
    local cnt = 0
    for i = 1, #tabDatas do
        local item = tabDatas[i]
        if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
            and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
            cnt = cnt + 1
        end
    end
    briefs.t = { cnt, #tabDatas }
    briefs.ilist = { briefs.t }
    return briefs
end

function AdventureDataProxy:GetBriefSummary_Achieve()
    local briefs = { btype = AdventureDataProxy.BriefType.Achieve, splice = "Achieve" }
    local unlock, total = AdventureAchieveProxy.Instance:getTotalAchieveProgress()
    briefs.t = { unlock, total }
    briefs.ilist = { briefs.t }
    return briefs
end

function AdventureDataProxy:IsItemLocked(type, itemid)
    local bagData = nil
    local exchangeType = Table_ItemTypeAdventureLog[type]
        and Table_ItemTypeAdventureLog[type].ExchangeType
    if not exchangeType or exchangeType ~= 2 then
        bagData = self.bagMap[SceneManual_pb.EMANUALTYPE_FASHION]
    else
        bagData = self.bagMap[SceneManual_pb.EMANUALTYPE_CARD]
    end
    if not bagData then
        return
    end
    local data = bagData:GetItemByStaticID(itemid)
    if not data then
        return true
    end
    return data.status <= SceneManual_pb.EMANUALSTATUS_DISPLAY
end

function AdventureDataProxy:GetUnlockBrief_Fashion()
    local bType = AdventureDataProxy.BriefType.Fashion
    local bTabs = { 1040, 1041, 1043, 1042, 1044 }
    autoImport("AdventureNormalList")

    local function getUnlockCount(type, tab)
        local tabDatas = AdventureNormalList.GetTabDatas4CommonShow(type, tab)
        local unlock_cnt = 0
        local store_cnt = 0
        local total_cnt = #tabDatas
        for i = 1, total_cnt do
            local item = tabDatas[i]
            if item.store then
                store_cnt = store_cnt + 1
            end
            if item.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
                and item.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
                unlock_cnt = unlock_cnt + 1
            end
        end
        return unlock_cnt
    end

    local tbl = {}
    local total = 0
    local unlock = nil
    for i = 1, #bTabs do
        unlock = getUnlockCount(bType, bTabs[i])
        tbl[#tbl + 1] = unlock
        total = total + unlock
    end
    return total, unpack(tbl)
end

function AdventureDataProxy:GetAdventureItemData(bagType, itemId)
    local bagData = bagType and self.bagMap[bagType]
    if bagData then
        return bagData:GetItemByStaticID(itemId)
    else
        return
    end
end

function AdventureDataProxy:GetAdventureAppendDataByAppendId(appendId)
    local appendConfig = Table_AdventureAppend[appendId]
    if not appendConfig then
        return
    end
    local adventureItemData = self:GetAdventureItemData(SceneManual_pb.EMANUALTYPE_MONSTER,
        appendConfig.targetID)
    if adventureItemData then
        return adventureItemData:getAppendDataById(appendId)
    else
        return
    end
end

function AdventureDataProxy:InitMapRange()
    if not GameConfig.AdventureCategoryMapType then
        return
    end
    local existMapRange = {}
    for mapid, mapinfo in pairs(Table_Map) do
        local range = mapinfo.Range
        if range and not existMapRange[range] then
            existMapRange[range] = 1
        end
    end
    for range, info in pairs(GameConfig.AdventureCategoryMapType) do
        if existMapRange[range] or range == "default" then
            for type, advType in pairs(info) do
                if not self.validAdventureType[type] then
                    self.validAdventureType[type] = {}
                end
                local itemTypeData = Table_ItemType[advType]
                if itemTypeData and itemTypeData.AdventureLogGroup then
                    self.validAdventureType[type][itemTypeData.AdventureLogGroup] = 1
                end
            end
        end
    end
end

function AdventureDataProxy:GetAdventureTypeExist(type, advType)
    if self.validAdventureType[type] then
        return self.validAdventureType[type][advType]
    else
        return true
    end
end
