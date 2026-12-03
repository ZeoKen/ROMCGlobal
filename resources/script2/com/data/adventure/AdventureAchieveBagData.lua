-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Adventure/AdventureAchieveBagData.txt

AdventureAchieveBagData = class("AdventureAchieveBagData")
autoImport("AdventureAchieveTab")
autoImport("AdventureAchieveData")

function AdventureAchieveBagData:ctor(tabClass, type)
    self.tabs = {}
    self.itemMapTab = {}
    self.type = type
    self.tableData = Table_Achievement[self.type]
    self.wholeTab = AdventureAchieveTab.new()
    self.wholeTab:setBagTypeData(self.type)
    self:initTabDatas()
end

function AdventureAchieveBagData:initTabDatas()
    local categorys = AdventureAchieveProxy.Instance:getTabsByCategory(self.type)
    if not categorys or not categorys.childs then
        return
    end
    for k, v in pairs(categorys.childs) do
        local tabData = AdventureAchieveTab.new(v.staticData)
        self.tabs[k] = tabData
        for i = 1, #v.types do
            self.itemMapTab[v.types[i].id] = tabData
        end
    end
end

function AdventureAchieveBagData:getTabByItemAndType(item)
    return self.itemMapTab[item.staticData.id]
end

function AdventureAchieveBagData:AddItems(items, tabType)
    if tabType == nil then
        self.wholeTab:AddItems(items)
        return
    end
    do
        local tab = self.tabs[tabType]
        if tab ~= nil then
            tab:AddItems(items)
        end
        self.wholeTab:AddItems(items)
    end
end

function AdventureAchieveBagData:AddItem(item)
    local tab = self:getTabByItemAndType(item)
    if tab ~= nil then
        tab:AddItem(item)
        item.tabData = tab.tab
    end
    self.wholeTab:AddItem(item)
end

function AdventureAchieveBagData:UpdateItems(manualData)
    local serverItems = manualData.items
    for i = 1, #serverItems do
        local sItem = serverItems[i]
        local item = self:GetItemByStaticID(sItem.id)
        if item == nil then
            item = AdventureAchieveData.new(sItem)
            if item.staticData then
                self:UpdateItem(item, sItem)
                if item.staticData ~= nil then
                    local tab = self:getTabByItemAndType(item)
                    self:AddItem(item)
                end
            end
        else
            self:UpdateItem(item, sItem)
            local tab = self:getTabByItemAndType(item)
            if tab then
                tab:SetDirty()
            end
        end
    end
end

function AdventureAchieveBagData:UpdateItem(item, serverItem)
    if not item then
        item = self:GetItemByStaticID(serverItem.id)
    end
    if item == nil then
        return
    end
    item:updateServerData(serverItem)
    do
        local tab = self:getTabByItemAndType(item)
        if tab ~= nil then
            tab:SetDirty(true)
        end
        self.wholeTab:SetDirty(true)
    end
end

function AdventureAchieveBagData:GetTab(tabType)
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

function AdventureAchieveBagData:GetItems(tabType)
    return self:GetItemsForce(tabType, false)
end

function AdventureAchieveBagData:GetItemsForce(tabType, isForce)
    if tabType == nil then
        return self.wholeTab:GetItems(isForce)
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return self.wholeTab:GetItems(isForce)
    else
        return tab:GetItems(isForce)
    end
end

function AdventureAchieveBagData:GetItemByStaticID(id)
    return self.wholeTab:GetItemByStaticID(id)
end

function AdventureAchieveBagData:GetItem(tabType, id)
    if tabType == nil then
        return self.wholeTab:GetItemByStaticID(id)
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return self.wholeTab:GetItemByStaticID(id)
    else
        return tab:GetItemByStaticID(id)
    end
end
