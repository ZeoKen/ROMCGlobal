-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Bag/FashionBagData.txt

autoImport("ItemData")
autoImport("BagTabData")
autoImport("BagMainTab")
autoImport("BagData")
FashionBagData = class("FashionBagData", BagData)

function FashionBagData:ctor(tabs, tabClass, type)
    self.ownedNum = 0
    FashionBagData.super.ctor(self, tabs, tabClass, type)
    self.wholeTab = BagFashionTab.new()
    self.InitGuidProfix = "Local_Init_"
    self:InitFashionBag()
end

function FashionBagData:GetOwnedNum()
    return self.ownedNum or 0
end

function FashionBagData:InitFashionBag()
    local fashions = GameConfig.ItemFashion
    local typeMap = {}
    for _, o in pairs(fashions) do
        local typeIDs = o.types
        for i = 1, #typeIDs do
            typeMap[ typeIDs[i] ] = typeIDs[i]
        end
    end
end

function FashionBagData:RemoveItemByGuid(itemId)
    local item = self:GetItemByGuid(itemId)
    if item ~= nil then
        self.ownedNum = self.ownedNum - 1
        item.id = self.InitGuidProfix .. item.staticData.id
        item.equiped = 0
        item.num = 0
        self:ChangeGuid(itemId, item.id)
    end
end

function FashionBagData:ChangeGuid(itemOldID, itemNewID)
    local item = self:GetItemByGuid(itemOldID)
    if item == nil then
        return
    end
    self.wholeTab:ChangeGuid(itemOldID, itemNewID)
    do
        local tab = self.itemMapTab[item.staticData.Type]
        if tab ~= nil then
            tab:ChangeGuid(itemOldID, itemNewID)
        end
    end
end

function FashionBagData:UpdateItems(serverItems)
    self.wholeTab:SetDirty()
    for i = 1, #serverItems do
        local sItem = serverItems[i]
        local sItemData = sItem.base
        local item = self:GetItemByGuid(sItemData.guid)
        if item == nil then
            item = self:GetItemByGuid(self.InitGuidProfix .. sItemData.id)
            if item == nil then
                if sItemData.id ~= 0 then
                    error("背包中未找到物品" .. sItemData.id)
                end
            else
                self.ownedNum = self.ownedNum + 1
                self:UpdateItem(item, sItem)
                self:ChangeGuid(self.InitGuidProfix .. sItemData.id, item.id)
            end
        else
            local tab = self.itemMapTab[item.staticData.Type]
            if tab ~= nil then
                tab:SetDirty()
            end
            self:UpdateItem(item, sItem)
        end
    end
end

function FashionBagData:GetItems(tabType)
    if tabType == nil then
        return self.wholeTab:GetItems()
    end
    local tab = self.tabs[tabType]
    if tab == nil then
        return self.wholeTab:GetItems()
    else
        return tab:GetItems()
    end
end

function FashionBagData:GetMount()
    local mountSite = 13
    local items = self:GetItems()
    for i = 1, #items do
        if items[i].index == mountSite and items[i]:IsMount() then
            return items[i]
        end
    end
    return nil
end
