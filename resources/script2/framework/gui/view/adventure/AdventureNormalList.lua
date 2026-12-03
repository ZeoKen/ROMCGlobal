-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Adventure/AdventureNormalList.txt

autoImport("ItemNormalList")
AdventureNormalList = class("AdventureNormalList", ItemNormalList)
autoImport("WrapListCtrl")
autoImport("BagCombineItemCell")
autoImport("PhotographResultPanel")
AdventureNormalList.UpdateCellRedTip = "AdventureNormalList_UpdateCellRedTip"

function AdventureNormalList:ctor(go, tipHolder, control, isAddMouseClickEvent)
    if go then
        self.gameObject = go
        self.control = control or BagCombineItemCell
        self.tipHolder = tipHolder
        if isAddMouseClickEvent == true or isAddMouseClickEvent == nil then
            self.isAddMouseClickEvent = true
        else
            self.isAddMouseClickEvent = false
        end
        self.ItemTabLst = {}
        self.NewTagLst = {}
        self:Init()
        self.itemDatas = nil
    else
        error("can not find itemListObj")
    end
    self.selectData = nil
end

function AdventureNormalList:ShowItemTip(data)
    self.m_type = data.type
    local chooseState = self:removeTip()
    if not data then
        return
    end
    self:sendNotification(AdventurePanel.NoItemStage, AdventureDataProxy.NoItemTipStageType.CloseAll)
    self:Show(self.normalListSp)
    if data.type == SceneManual_pb.EMANUALTYPE_NPC
        or data.type == SceneManual_pb.EMANUALTYPE_PRESTIGE then
        self.tip = self:ShowNpcScoreTip(self.tipHolder, data)
    elseif data.type == SceneManual_pb.EMANUALTYPE_PET then
        self.tip = self:ShowPetScoreTip(self.tipHolder, data)
    elseif data.type == SceneManual_pb.EMANUALTYPE_MONSTER then
        self.tip = self:ShowMonsterScoreTip(self.tipHolder, data)
    elseif data.type == SceneManual_pb.EMANUALTYPE_COLLECTION then
        if data.tabData.id == AdventureDataProxy.MonthCardTabId then
            self.tip = self:ShowMonthScoreTip(self.tipHolder, data)
        else
            self.tip = self:ShowCollectScoreTip(self.tipHolder, data)
        end
    elseif data:isCollectionGroup() then
        self:Hide(self.normalListSp)
        self.tip = self:ShowCollectGroupScoreTip(self.tipHolder, data)
    elseif data.type == SceneManual_pb.EMANUALTYPE_HAIRSTYLE
        or data.type == SceneManual_pb.EMANUALTYPE_ITEM then
        xdlog("发型  道具处理")
        self.tip = self:ShowCollectScoreTip(self.tipHolder, data)
    else
        self.tip = self:ShowItemScoreTip(self.tipHolder, data, chooseState)
    end
end

function AdventureNormalList:CheckCanReUseTip(data)
    if not self.tip then
        return
    end
    local tipData = self.tip.data
    if tipData.type ~= data.type then
        return
    end
    return (data:isCollectionGroup() or data.tabData.id == tipData.tabData.id) and true or false
end

function AdventureNormalList:ShowPetScoreTip(container, itemdata)
    local scoreTip = PetScoreTip.new(container)
    scoreTip:SetData(itemdata)
    return scoreTip
end

function AdventureNormalList:ShowItemScoreTip(container, itemdata, chooseState)
    local scoreTip = ItemScoreTip.new(container)
    scoreTip:SetData(itemdata, chooseState)
    return scoreTip
end

function AdventureNormalList:ShowMonthScoreTip(container, itemdata)
    local scoreTip = MonthScoreTip.new(container)
    scoreTip:SetData(itemdata)
    return scoreTip
end

function AdventureNormalList:ShowCollectGroupScoreTip(container, itemdata)
    local scoreTip = CollectGroupScoreTip.new(container)
    scoreTip:SetData(itemdata)
    return scoreTip
end

function AdventureNormalList:ShowCollectScoreTip(container, itemdata)
    local scoreTip = CollectScoreTip.new(container)
    scoreTip:SetData(itemdata)
    return scoreTip
end

function AdventureNormalList:ShowMonsterScoreTip(container, monsterdata)
    local scoreTip = MonsterScoreTip.new(container)
    scoreTip:SetData(monsterdata)
    return scoreTip
end

function AdventureNormalList:ShowNpcScoreTip(container, npcdata)
    local scoreTip = NpcScoreTip.new(container)
    scoreTip:SetData(npcdata)
    return scoreTip
end

function AdventureNormalList:ShowEquipComposeTip(container, itemData)
    local scoreTip = AdventureEquipComposeTip.new(container)
    scoreTip:SetData(itemData)
    return scoreTip
end

function AdventureNormalList:Init()
    self:InitList(self:FindGO("bag_itemContainer"), self.control)
    self.scrollView = self:FindComponent("ItemScrollView", ROUIScrollView)

    function self.scrollView.OnStop()
        self:ScrollViewRevert()
    end

    self.normalListSp = self:FindGO("normalListSp")
end

function AdventureNormalList:InitList(itemContainer, control)
    self.wraplist = WrapListCtrl.new(itemContainer, control, "AdventureBagCombineItemCell",
        WrapListCtrl_Dir.Vertical)
    if self.isAddMouseClickEvent then
        self.wraplist:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
        self.wraplist:AddEventListener(AdventureNormalList.UpdateCellRedTip, self.updateCellTip,
            self)
    end
end

function AdventureNormalList:updateCellTip(cellCtl)
    self:PassEvent(AdventureNormalList.UpdateCellRedTip, cellCtl)
end

function AdventureNormalList:UpdateList(noResetPos)
    self:SetData(self:GetTabDatas(), noResetPos)
end

function AdventureNormalList:getDefaultSelectedItemData()
    local cells = self:GetItemCells() or {}
    if not (0 < #cells) then
        return
    end
    if self.chooseItemData then
        for i = 1, #cells do
            local single = cells[i]
            if single.data then
                local tmpList = ReusableTable.CreateArray()
                local bRel = single.data.type == self.chooseItemData.type
                    and single.data.staticId == self.chooseItemData.staticId
                    and single.data.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT
                ReusableTable.DestroyAndClearArray(tmpList)
                if bRel then
                    return single
                end
            end
        end
        return
    end
    for i = 1, #cells do
        local cell = cells[i]
        if cell.data then
            local tmpList = ReusableTable.CreateArray()
            local awardList = cell.data:getCompleteNoRewardAppend(tmpList)
            if cell.data.status ~= SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT and #awardList < 1 then
                ReusableTable.DestroyAndClearArray(tmpList)
                return cell
            end
            ReusableTable.DestroyAndClearArray(tmpList)
        end
    end
end

function AdventureNormalList:removeTip()
    local chooseState = nil
    local tip
    if 0 < self.tipHolder.transform.childCount and tip and self.tip then
        chooseState = self.tip:OnExit()
    end
    self.tip = nil
    return chooseState
end

function AdventureNormalList:checkUnlockData()
    if not self.toBeUnlock then
        return
    end
    do
        local lockType = self.toBeUnlock.type
        local lockId = self.toBeUnlock.staticId
        local cells = self:GetItemCells()
        if not cells then
            return
        end
        for i = 1, #cells do
            local single = cells[i]
            if single.data then
                local singleId = single.data.staticId
                local singleType = single.data.type
                local singleSt = single.data.status
                if lockType == singleType and singleId == lockId then
                    single:PlayUnlockEffect()
                    self:HandleClickItem(single, true)
                    self.toBeUnlock = nil
                    return true
                end
            end
        end
    end
end

function AdventureNormalList:resetSelectState(datas, noResetPos)
    if noResetPos then
        return
    end
    if self.wraplist then
        self.wraplist:ResetPosition()
    end
    if self.chooseItem and self.chooseItemData then
        self.chooseItemData:setIsSelected(false)
        self.chooseItem:setIsSelected(false)
    end
    self:ClearSelectData()
end

function AdventureNormalList:SetPropData(propData, keys, customProps, qualityProps)
    self.propData = propData
    self.keys = keys
    self.customProps = customProps
    self.qualityProps = qualityProps
end

function AdventureNormalList:SetData(datas, noResetPos)
    helplog("AdventureNormalList:SetData")
    self.itemDatas = datas or {}
    for i = #self.itemDatas, 1, -1 do
        local tb = Table_Equip[self.itemDatas[i].staticId]
        if tb ~= nil and tb.ShowInBook ~= nil and tb.ShowInBook == 1 then
            table.remove(self.itemDatas, i)
        end
    end
    self:resetSelectState(self.itemDatas, noResetPos)
    self.unitedDatas = self:ReUnitData(self.itemDatas, 5)
    self.wraplist:ResetDatas(self.unitedDatas)
    local defaultItem = self:getDefaultSelectedItemData()
    self.selectData = nil
    local handleSelect = self:checkUnlockData()
    if not handleSelect then
        self:HandleClickItem(defaultItem, true)
    end
    if not noResetPos then
        self.wraplist:ResetPosition()
    end
end

function AdventureNormalList:SelectCell(itemId)
    local rowIndex, data = self:FindItemData(self.unitedDatas, itemId)
    if not rowIndex then
        return
    end
    self.wraplist:SetStartPositionByIndex(rowIndex)
    do
        local cell = self:FindCellByItemId(itemId)
        if cell then
            self:HandleClickItem(cell, true)
        end
    end
end

function AdventureNormalList:FindCellByItemId(itemId)
    local cells = self:GetItemCells()
    if not cells then
        return
    end
    for _, cell in ipairs(cells) do
        if cell.data and cell.data.staticId == itemId then
            return cell
        end
    end
end

function AdventureNormalList:FindItemData(unitedDatas, itemId)
    return nil
end

function AdventureNormalList:JumpToFirstClickableItem(force)
    local firstClickableIndex = self:FindFirstClickableItemRowIndex(self.unitedDatas)
    if not firstClickableIndex and not force then
        return
    end
    self.wraplist:SetStartPositionByIndex(firstClickableIndex or 0)
end

function AdventureNormalList:FindFirstClickableItemRowIndex(unitedDatas)
    if not unitedDatas then
        return
    end
    local rowDatas = nil
    for i = 1, #unitedDatas do
        rowDatas = unitedDatas[i]
        for j = 1, #rowDatas do
            if rowDatas[j]:canBeClick() then
                return i
            end
            if rowDatas[j]:isCollectionGroup() then
                local collectionDatas = rowDatas[j]:getCollectionData()
                for x = 1, #collectionDatas do
                    if collectionDatas[x]:canBeClick() then
                        return i
                    end
                end
            end
        end
    end
end

function AdventureNormalList:HandleClickItem(cellCtl, noClickSound)
    if cellCtl and cellCtl.data then
        local data = cellCtl.data
        if not noClickSound then
            if data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
                ServiceSceneManualProxy.Instance:CallUnlock(data.type, data.staticId)
                self:PlayUISound(AudioMap.UI.maoxianshoucedianjijiesuo)
                self.toBeUnlock = data
                return
            end
            if data:canBeClick() then
                local tmpList = ReusableTable.CreateArray()
                local appendData = data:getCompleteNoRewardAppend(tmpList)[1]
                self:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.AdventureAppendRewardPanel, viewdata = appendData })
                ReusableTable.DestroyAndClearArray(tmpList)
                self.toBeUnlock = data
                return
            end
        end
        if self.chooseItem ~= cellCtl or data ~= self.chooseItemData or noClickSound then
            if self.chooseItemData then
                self.chooseItemData:setIsSelected(false)
            end
            if self.chooseItem and self.chooseItem ~= cellCtl then
                self.chooseItem:setIsSelected(false)
            end
            if not noClickSound then
                self:PlayUISound(AudioMap.UI.Click)
            end
            data:setIsSelected(true)
            cellCtl:setIsSelected(true)
            if self:CheckCanReUseTip(data) then
                self.tip:SetData(data)
                if self.tip.scrollView and self.chooseItem ~= cellCtl then
                    self.tip.scrollView:ResetPosition()
                end
            else
                self:ShowItemTip(data)
                if self.tip and self.tip.scrollView and self.chooseItem ~= cellCtl then
                    self.tip.scrollView:ResetPosition()
                end
            end
            self.chooseItem = cellCtl
            self.chooseItemData = data
        end
    end
    if cellCtl or not self.chooseItemData then
        if not cellCtl and not self.chooseItemData then
            self:removeTip()
            self:sendNotification(AdventurePanel.NoItemStage,
                AdventureDataProxy.NoItemTipStageType.ShowLeft)
        end
    else
        local exsit = self:checkItemDataValid(self.chooseItemData)
        if exsit then
            if not noClickSound or not self.tip then
                self:ShowItemTip(self.chooseItemData)
            else
                self.tip:SetData(self.chooseItemData)
            end
        end
    end
end

function AdventureNormalList:checkItemDataValid(itemData)
    for i = 1, #self.itemDatas do
        if itemData.staticId == self.itemDatas[i].staticId then
            return true
        end
    end
end

function AdventureNormalList:setCategoryAndTab(category, tab)
    self.category = category
    self.tab = tab
    if self.propData and self.propData.extraType == "myprofession" then
        self:SetPropData(nil, nil, nil)
    end
end

function AdventureNormalList:OnExit()
    self:ClearSelectData()
    self:removeTip()
    self.itemDatas = nil
    if self.wraplist then
        self.wraplist:Destroy()
        self.wraplist = nil
    end
    self.scrollView = nil
    AdventureNormalList.super.OnDestroy(self)
end

function AdventureNormalList:OnEnter()

end

function AdventureNormalList:ClearSelectData()
    if self.chooseItemData then
        self.chooseItemData:setIsSelected(false)
    end
    if self.chooseItem then
        self.chooseItem:setIsSelected(false)
    end
    self.chooseItem = nil
    self.chooseItemData = nil
end

local listItems = {}

function AdventureNormalList:GetTabDatas()
    if not self.category then
        printRed("category is nil")
        return
    end
    local type = self.category.staticData.id
    local tab = self.tab and self.tab.id or nil
    local weaponConfig = GameConfig.AdventureWeaponConfig
    TableUtility.ArrayClear(listItems)
    for id, config in pairs(weaponConfig) do
        if type == config.type and tab == config.tab then
            local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                self.isMyProfession, config.weapontab)
            for i = 1, #weapons do
                if weapons[i]:CheckEquipCanShowInFashion() then
                    listItems[#listItems + 1] = weapons[i]
                end
            end
            listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems,
                self.propData, self.keys, self.customProps, self.qualityProps)
            return listItems
        end
    end
    local hairStyleConfig = GameConfig.AdventureHairStyleConfig
    for id, config in pairs(hairStyleConfig) do
        if type == config.type and tab == config.tab then
            local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                self.isMyProfession, config.adventureLogID)
            if not weapons or not (0 < #weapons) then
                listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems,
                    self.propData, self.keys, self.customProps, self.qualityProps)
                return listItems
            end
            for i = 1, #weapons do
                listItems[#listItems + 1] = weapons[i]
            end
            listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems,
                self.propData, self.keys, self.customProps, self.qualityProps)
            return listItems
        end
    end
    local bag = AdventureDataProxy.Instance.bagMap[type]
    if not bag then
        return
    end
    local items = nil
    if tab == 50003 then
        items = bag:GetItems(nil)
        local fashionItems = bag:GetItems(1045)
        local n = #fashionItems
        for i = 1, n do
            items[#items + 1] = fashionItems[i]
        end
        local weaponConfig2 = GameConfig.AdventureWeaponConfig
        for id, config in pairs(weaponConfig2) do
            if type == config.type and 1046 == config.tab then
                local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                    self.isMyProfession, config.weapontab)
                for i = 1, #weapons do
                    if weapons[i]:CheckEquipCanShowInFashion() then
                        items[#items + 1] = weapons[i]
                    end
                end
            end
        end
        for id, config in pairs(weaponConfig2) do
            if type == config.type and 1047 == config.tab then
                local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                    self.isMyProfession, config.weapontab)
                for i = 1, #weapons do
                    if weapons[i]:CheckEquipCanShowInFashion() then
                        items[#items + 1] = weapons[i]
                    end
                end
            end
        end
    else
        items = bag:GetItems(tab)
    end
    local single = nil
    if type == SceneManual_pb.EMANUALTYPE_COLLECTION then
        for i = 1, #items do
            single = items[i]
            if not single:getCollectionGroupId() then
                listItems[#listItems + 1] = single
            end
        end
        if tab == 1052 then
            if self.propData then
                TableUtility.ArrayClear(listItems)
            end
        else
            if self.propData then
                TableUtility.ArrayClear(listItems)
            end
            local groups = AdventureDataProxy.Instance:GetAllUnlockCollectionGroups()
            for i = 1, #groups do
                local single2 = groups[i]
                if single2.staticId ~= 50 or single2:isTotalComplete() then
                    listItems[#listItems + 1] = single2
                end
            end

            local function sortFunc(l, r)
                if not l.staticData.SortNum or not r.staticData.SortNum then
                    if l.staticData.SortNum or r.staticData.SortNum then
                        return not l.staticData.SortNum
                    else
                        return l.staticId < r.staticId
                    end
                else
                    return l.staticData.SortNum < r.staticData.SortNum
                end
            end

            table.sort(listItems, sortFunc)
            listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems,
                self.propData, self.keys, self.customProps, self.qualityProps)
        end
        return listItems
    end
    if type ~= SceneManual_pb.EMANUALTYPE_MOUNT or AdventureDataProxy.IsShowMech() then
        for id, config in pairs(weaponConfig) do
            if type == config.type and not tab then
                local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                    false, config.weapontab)
                for i = 1, #weapons do
                    if weapons[i]:CheckEquipCanShowInFashion() then
                        items[#items + 1] = weapons[i]
                    end
                end
            end
        end
        for id, config in pairs(hairStyleConfig) do
            if type == config.type and not tab then
                local specialItems = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                    false, config.adventureLogID)
                for i = 1, #specialItems do
                    items[#items + 1] = specialItems[i]
                end
            end
        end
        items = AdventureDataProxy.Instance:getItemsByFilterData(type, items, self.propData,
            self.keys, self.customProps)
        if (self.tab and self.tab.id) == 50003 then
            items = AdventureDataProxy.Instance:getItemsByFilterData(type, items,
                { extraType = "locked" }, self.keys, self.customProps, self.qualityProps)
        else
            items = AdventureDataProxy.Instance:getItemsByFilterData(type, items, self.propData,
                self.keys, self.customProps, self.qualityProps)
        end
        return items
    end
    local mechCfg = GameConfig.Mount2Body
    for i = 1, #items do
        single = items[i]
        if not mechCfg[single.staticData.id] then
            listItems[#listItems + 1] = single
        end
    end
    return listItems
end

function AdventureNormalList.GetTabDatas4CommonShow(type, tab, propData, keys, isMyProfession)
    local itemDatas = AdventureNormalList.GetTabDatas4CommonUsage(type, tab, propData, keys,
        isMyProfession)
    for i = #itemDatas, 1, -1 do
        local tb = Table_Equip[itemDatas[i].staticId]
        if tb ~= nil and tb.ShowInBook ~= nil and tb.ShowInBook == 1 then
            table.remove(itemDatas, i)
        end
    end
    return itemDatas
end

function AdventureNormalList.GetTabDatas4CommonUsage(type, tab, propData, keys, isMyProfession)
    local weaponConfig = GameConfig.AdventureWeaponConfig
    TableUtility.ArrayClear(listItems)
    for id, config in pairs(weaponConfig) do
        if type == config.type and tab == config.tab then
            local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                isMyProfession, config.weapontab)
            for i = 1, #weapons do
                if weapons[i]:CheckEquipCanShowInFashion() then
                    listItems[#listItems + 1] = weapons[i]
                end
            end
            listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems, propData,
                keys)
            return listItems
        end
    end
    local bag = AdventureDataProxy.Instance.bagMap[type]
    if not bag then
        return
    end
    local items, single = bag:GetItems(tab)
    if type == SceneManual_pb.EMANUALTYPE_COLLECTION then
        for i = 1, #items do
            single = items[i]
            if not single:getCollectionGroupId() then
                listItems[#listItems + 1] = single
            end
        end
        if tab == 1052 then
            if propData then
                TableUtility.ArrayClear(listItems)
            end
        else
            if propData then
                TableUtility.ArrayClear(listItems)
            end
            local groups = AdventureDataProxy.Instance:GetAllUnlockCollectionGroups()
            for i = 1, #groups do
                local single2 = groups[i]
                if single2.staticId ~= 50 or single2:isTotalComplete() then
                    listItems[#listItems + 1] = single2
                end
            end

            local function sortFunc(l, r)
                if not l.staticData.SortNum or not r.staticData.SortNum then
                    if l.staticData.SortNum or r.staticData.SortNum then
                        return not l.staticData.SortNum
                    else
                        return l.staticId < r.staticId
                    end
                else
                    return l.staticData.SortNum < r.staticData.SortNum
                end
            end

            table.sort(listItems, sortFunc)
            listItems = AdventureDataProxy.Instance:getItemsByFilterData(type, listItems, propData,
                keys)
        end
        return listItems
    end
    if type ~= SceneManual_pb.EMANUALTYPE_MOUNT or AdventureDataProxy.IsShowMech() then
        for id, config in pairs(weaponConfig) do
            if type == config.type and not tab then
                local weapons = AdventureDataProxy.Instance:getItemsByCategoryAndClassify(config.equipclassify,
                    false, config.weapontab)
                for i = 1, #weapons do
                    if weapons[i]:CheckEquipCanShowInFashion() then
                        items[#items + 1] = weapons[i]
                    end
                end
            end
        end
        items = AdventureDataProxy.Instance:getItemsByFilterData(type, items, propData, keys)
        return items
    end
    local mechCfg = GameConfig.Mount2Body
    for i = 1, #items do
        single = items[i]
        if not mechCfg[single.staticData.id] then
            listItems[#listItems + 1] = single
        end
    end
    return listItems
end

function AdventureNormalList:ItemUpdate()
    local tip = self.tip
    if tip == nil or tip.ItemUpdate == nil then
        return
    end
    tip:ItemUpdate()
end
