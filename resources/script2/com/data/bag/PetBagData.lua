-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Bag/PetBagData.txt

autoImport("BagData")
PetBagData = class("PetBagData", BagData)

function PetBagData:AddItems(items, tabType)
    PetBagData.super.AddItems(self, items, tabType)
end

function PetBagData:AddItem(item)
    PetBagData.super.AddItem(self, item)
end

function PetBagData:RemoveItemByGuid(itemId)
    PetBagData.super.RemoveItemByGuid(self, itemId)
end

function PetBagData:UpdateItems(serverItems, recordMap)
    PetBagData.super.UpdateItems(self, serverItems, recordMap)
end

function PetBagData:Reset()
    PetBagData.super.Reset(self)
end

function PetBagData:RefreshPetEggQuickPackUsedCount()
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

function PetBagData:GetItems(tabType)
    local items = PetBagData.super.GetItems(self, tabType)
    local packItems = {}
    for i = 1, #items do
        local egg = items[i].petEggInfo
        if not egg or not egg:IsQuickPet() then
            table.insert(packItems, items[i])
        end
    end
    table.sort(packItems,
        function(left, right)
            local leftFavorite = left.isFavorite == true
            local rightFavorite = right.isFavorite == true
            if leftFavorite ~= rightFavorite then
                return leftFavorite
            end
            local value = left.index or 0
            return (right.index or 0) < value
        end)
    return packItems
end

function PetBagData:GetQuickItems()
    local items = self.wholeTab:GetItems()
    local quickItems = {}
    for i = 1, #items do
        local egg = items[i].petEggInfo
        local slot = egg and egg:GetQuickPackSlot()
        if slot and 0 < slot then
            quickItems[slot] = items[i]
        end
    end
    for i = 1, 3 do
        if not quickItems[i] then
            quickItems[i] = BagItemEmptyType.Empty
        end
    end
    return quickItems
end

function PetBagData:GetPetEggQuickPackUsedCount()
    if self.petEggQuickPackUsedCount == nil then
        self:RefreshPetEggQuickPackUsedCount()
    end
    return self.petEggQuickPackUsedCount
end

function PetBagData:RefreshPetEggQuickPackUsedCount()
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
