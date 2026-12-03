-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/CardMake/CardMakeData.txt

autoImport("CardMakeMaterialData")
CardMakeData = class("CardMakeData")

function CardMakeData:ctor(data)
    self:SetData(data)
end

function CardMakeData:SetData(data)
    if not data then
        return
    end
    self.id = data
    do
        local compose = Table_Compose[data]
        if not compose then
            self:SetChoose(false)
            return
        end
        if compose.Product and compose.Product.id then
            self.itemData = ItemData.new("CardMake", compose.Product.id)
        end
        local beCostItem = compose.BeCostItem
        if not beCostItem then
            self:SetChoose(false)
            return
        end
        self.materialItems = {}
        self.cardCount = {}
        self.materialSlotCount = {}
        for i = 1, #beCostItem do
            local data2 = CardMakeMaterialData.new(beCostItem[i], i)
            TableUtility.ArrayPushBack(self.materialItems, data2)
            if not self.cardCount[data2.id] then
                self.cardCount[data2.id] = 0
            end
            self.cardCount[data2.id] = self.cardCount[data2.id] + data2.itemData.num
            self.materialSlotCount[#self.materialSlotCount + 1] = self.cardCount[data2.id]
        end
        self:SetChoose(false)
    end
end

function CardMakeData:IsLock()
    local compose = Table_Compose[self.id]
    return not (not compose.MenuID or FunctionUnLockFunc.Me():CheckCanOpen(compose.MenuID))
end

function CardMakeData:SetChoose(isChoose)
    self.isChoose = isChoose
end

function CardMakeData:CanMake()
    return not self:IsLock()
end

function CardMakeData:CheckCanMake(materialData)
    if not materialData then
        return false
    end
    local id = materialData.id
    return CardMakeProxy.Instance:GetItemNumByStaticIDExceptFavoriteCard(id) >= self.cardCount[id]
end

function CardMakeData:CheckMaterialSlotCanMake(slotId)
    local material = self.materialItems[slotId]
    if not material then
        return false
    end
    return CardMakeProxy.Instance:GetItemNumByStaticIDExceptFavoriteCard(material.id)
        >= self.materialSlotCount[slotId]
end

function CardMakeData:ClearCount()
    if not self.cardCount then
        return
    end
    for k, v in pairs(self.cardCount) do
        self.cardCount[k] = 0
    end
end

function CardMakeData:GetMaterials()
    return self.materialItems
end

function CardMakeData:GetNeedMaterialNumBySlotId(slotId)
    local material = self.materialItems[slotId]
    if material then
        return math.max(material.itemData.num
                - CardMakeProxy.Instance:GetItemNumByStaticIDExceptFavoriteCard(material.id),
            1)
    else
        return 0
    end
end

function CardMakeData:IsMakeable()
    for itemId, count in pairs(self.cardCount) do
        local bagNum = CardMakeProxy.Instance:GetItemNumByStaticIDExceptFavoriteCard(itemId)
        if bagNum < count then
            return false
        end
    end
    return true
end
