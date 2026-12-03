-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Bag/BagData.txt

autoImport("ItemData")
autoImport("BagTabData")
autoImport("BagMainTab")
BagData = class("BagData")

function BagData:ctor(tabs, tabClass, type)
    self.uplimit = 0
    self.tabs = {}
    self.itemMapTab = {}
    self.type = type
    self.wholeTab = BagMainTab.new()
    if not tabClass then
        tabClass = BagTabData
    end
    if tabs == nil then
        return
    end
    for i = 1, #tabs do
        local class = tabs[i].class or tabClass
        local tabData = class.new(tabs[i].data)
        self.tabs[tabs[i].data] = tabData
        local types = tabs[i].data.types
        for j = 1, #types do
            self.itemMapTab[ types[j] ] = tabData
        end
    end
end

function BagData:AddItems(items, tabType)
    if tabType == nil then
        self.wholeTab:AddItems(items)
        self:TryRefreshPetEggQuickPackCount()
        BagProxy.Instance:RefreshUpgradeCheckInfo(self)
        return
    end
    do
        local tab = self.tabs[tabType]
        if tab ~= nil then
            tab:AddItems(items)
        end
        self.wholeTab:AddItems(items)
        self:TryRefreshPetEggQuickPackCount()
        BagProxy.Instance:RefreshUpgradeCheckInfo(self)
    end
end

function BagData:AddItem(item)
    local tab = self.itemMapTab[item.staticData.Type]
    if tab ~= nil then
        tab:AddItem(item)
    end
    self.wholeTab:AddItem(item)
    self:TryRefreshPetEggQuickPackCount()
end

function BagData:RemoveItems(items, recordMap)
    for i = 1, #items do
        recordMap[items[i].base.guid] = 1
        self:RemoveItemByGuid(items[i].base.guid)
    end
end

function BagData:RemoveItemsByGuid(itemIds)
    for i = 1, #itemIds do
        self:RemoveItemByGuid(itemIds[i])
    end
    BagProxy.Instance:RefreshUpgradeCheckInfo(self)
end

function BagData:RemoveItemByGuid(itemId)
    local item = self:GetItemByGuid(itemId)
    if item == nil then
        self:TryRefreshPetEggQuickPackCount()
        return
    end
    self.wholeTab:RemoveItemByGuid(itemId)
    do
        local tab = self.itemMapTab[item.staticData.Type]
        if tab ~= nil then
            tab:RemoveItemByGuid(itemId)
        end
        self:TryRefreshPetEggQuickPackCount()
    end
end

function BagData:UpdateItems(serverItems, recordMap)
    for i = 1, #serverItems do
        local sItem = serverItems[i]
        local sItemData = sItem.base
        local item = self:GetItemByGuid(sItemData.guid)
        if sItemData.index == self.wholeTab.holdPlaceData.index and sItemData.id ~= 0 then
            self.wholeTab:ClearPlaceHolder()
        end
        if item == nil then
            item = ItemData.new(sItemData.guid, sItemData.id)
            self:UpdateItem(item, sItem)
            if item.staticData == nil then
                if sItemData.id == 0 then
                    self.wholeTab:ResetPlaceHolder(sItemData)
                else
                    redlog("未找到物品配置" .. sItemData.id)
                end
            else
                self:AddItem(item)
            end
        else
            self:UpdateTab(item, sItem.base.count)
            self:UpdateItem(item, sItem)
        end
        recordMap[item.id] = 1
    end
    self:TryRefreshPetEggQuickPackCount()
    BagProxy.Instance:RefreshUpgradeCheckInfo(self)
end

function BagData:UpdateTab(item, count)
    local tab = self.itemMapTab[item.staticData.Type]
    if nil ~= tab then
        tab:Update_StaticIdNum(item, count)
    end
    self.wholeTab:Update_StaticIdNum(item, count)
end

function BagData:UpdateItem(item, serverItem)
    local sItemData = serverItem.base
    if not item then
        item = self:GetItemByGuid(sItemData.guid)
    end
    if item == nil then
        return
    end
    if sItemData.index ~= item.index then
        self.wholeTab:SetDirty(true)
    end
    item:ParseFromServerData(serverItem)
    item.isactive = sItemData.isactive
    if item.isactive then
        self.activeItemId = item.id
    elseif self.activeItemId == item.id then
        self.activeItemId = nil
    end
end

function BagData:GetActiveItem()
    if not self.activeItemId then
        return
    end
    local item = self:GetItemByGuid(self.activeItemId)
    if not item then
        self.activeItemId = nil
    end
    return item
end

function BagData:Reset()
    self.wholeTab:Reset()
    for k, v in pairs(self.tabs) do
        v:Reset()
    end
    self:TryRefreshPetEggQuickPackCount()
end

function BagData:GetTab(tabType)
    if tabType == nil then
        return self.wholeTab
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return self.wholeTab
    else
        return tab
    end
end

function BagData:GetItems(tabType)
    if tabType == nil then
        return self.wholeTab:GetItems()
    end
    for k, v in pairs(self.tabs) do
        if k.name == tabType.name then
            return v:GetItems()
        end
    end
    return self.wholeTab:GetItems()
end

function BagData:GetItemsWithoutNoPile(tabType)
    if tabType == nil then
        return self.wholeTab:GetItemsWithoutNoPile()
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return self.wholeTab:GetItemsWithoutNoPile()
    else
        return tab:GetItemsWithoutNoPile()
    end
end

function BagData:GetItemByGuid(guid)
    return self.wholeTab:GetItemByGuid(guid)
end

function BagData:SetUplimit(limit)
    if type(limit) == "number" then
        self.uplimit = limit
    end
end

function BagData:GetUplimit()
    return self.uplimit
end

function BagData:GetVirtualUplimit()
    local noPileSlotNum = self:GetNoPileSlotItemNum()
    return self:GetUplimit() + noPileSlotNum
end

function BagData:GetSpaceItemNum()
    local items = self:GetItems()
    local result = 0
    if items then
        local virtualUplimit = self:GetVirtualUplimit()
        result = math.max(0, virtualUplimit - #items)
    end
    return result
end

function BagData:IsFull()
    if self.uplimit == 0 then
        return false
    end
    return self:GetSpaceItemNum() <= 0
end

function BagData:GetItemFreeSpaceByStaticId(itemid, collector)
    local items = self.wholeTab:GetItemsByStaticID(itemid)
    local freeSpace = 0
    collector = collector == true
    local maxnum = 1
    local itemData = Table_Item[itemid]
    local typeData = Table_ItemType[itemData.Type]
    maxnum = typeData and typeData.UseNumber
    if maxnum == nil then
        local MaxNum = Table_Item[itemid].MaxNum
        maxnum = MaxNum or 1
    end
    local spaceItemNum
    if not items then
        spaceItemNum = self:GetSpaceItemNum()
        return freeSpace + maxnum * spaceItemNum
    end
    for _, item in pairs(items) do
        local itemCollector = item.IsCollectorCard and item:IsCollectorCard()
        if itemCollector == collector then
            local itemnum = math.max(item.num, 1)
            if itemnum < maxnum then
                freeSpace = freeSpace + (maxnum - itemnum)
            end
        end
    end
    spaceItemNum = self:GetSpaceItemNum()
    return freeSpace + maxnum * spaceItemNum
end

function BagData:GetNoPileSlotItemNum()
    local num = 0
    local items = self:GetItems()
    for i = 1, #items do
        local item = items[i]
        if item:IsNoPileSlot() then
            num = num + 1
        end
    end
    return num
end

function BagData:RefreshPetEggQuickPackUsedCount()
    if self.type ~= SceneItem_pb.EPACKTYPE_PET then
        return
    end
    local items = self.wholeTab:GetItems()
    local n = 0
    if not items then
        self.petEggQuickPackUsedCount = n
        return
    end
    for i = 1, #items do
        local egg = items[i].petEggInfo
        if egg and egg:IsQuickPet() then
            n = n + 1
        end
    end
    self.petEggQuickPackUsedCount = n
end

function BagData:GetQuickItems()
    if self.type ~= SceneItem_pb.EPACKTYPE_PET then
        return _EmptyTable
    end
    local items = self.wholeTab:GetItems()
    local quickItems = {}
    for i = 1, #items do
        local egg = items[i].petEggInfo
        if egg and egg:IsQuickPet() then
            table.insert(quickItems, items[i])
        end
    end
    return quickItems
end

function BagData:GetPetEggQuickPackUsedCount()
    if self.type ~= SceneItem_pb.EPACKTYPE_PET then
        return 0
    end
    if self.petEggQuickPackUsedCount == nil then
        self:RefreshPetEggQuickPackUsedCount()
    end
    return self.petEggQuickPackUsedCount
end

function BagData:TryRefreshPetEggQuickPackCount()
    if self.type == SceneItem_pb.EPACKTYPE_PET then
        self:RefreshPetEggQuickPackUsedCount()
    end
end
