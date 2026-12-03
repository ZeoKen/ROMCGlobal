-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Bag/BagMainTab.txt

autoImport("BagTabData")
BagMainTab = class("BagMainTab", BagTabData)

function BagMainTab:ctor()
    self.holdPlaceData = ItemData.new("PlaceHolder", 0)
    BagMainTab.super.ctor(self)
end

function BagMainTab:ResetPlaceHolder(item)
    if self.holdPlaceData.index ~= item.index then
        self.dirty = true
        self.holdPlaceData.index = item.index
    end
end

function BagMainTab:ClearPlaceHolder()
    self.dirty = true
    self.holdPlaceData.index = 0
end

function BagMainTab:ReArrange(serverSortedItems)
    self.dirty = true
    self:ClearPlaceHolder()
    if serverSortedItems == nil then
        return
    end
    for i = 1, #serverSortedItems do
        local sItem = serverSortedItems[i]
        local item = self.itemsMap[sItem.guid]
        if item ~= nil then
            item.index = sItem.index
            item.isNew = false
        end
    end
end

function BagMainTab:GetItems()
    if self.dirty ~= true then
        return self.parsedItems
    end
    self.parsedItems = { unpack(self.items) }
    table.sort(self.parsedItems,
        function(l, r)
            return self:sortFunc(l, r)
        end)
    self.dirty = false
    if 0 < self.holdPlaceData.index then
        table.insert(self.parsedItems, 1, self.holdPlaceData)
    end
    return self.parsedItems
end

function BagMainTab:sortFunc(left, right)
    if left == nil then
        return false
    end
    if right == nil then
        return true
    end
    return left.index > right.index
end

BagFashionTab = class("BagFashionTab", BagTabData)

function BagFashionTab:GetItems()
    if self.dirty == true then
        self.parsedItems = { unpack(self.items) }
        table.sort(self.parsedItems,
            function(l, r)
                return self:sortFunc(l, r)
            end)
        self.dirty = false
    end
    return self.parsedItems
end

function BagFashionTab:sortFunc(left, right)
    if left.num == right.num then
        if left.staticData.Type == right.staticData.Type then
            if left.staticData.Quality == right.staticData.Quality then
                return left.staticData.id > right.staticData.id
            else
                return left.staticData.Quality > right.staticData.Quality
            end
        else
            return left.staticData.Type < right.staticData.Type
        end
    else
        return left.num > right.num
    end
end

BagEquipTab = class("BagEquipTab", BagTabData)

function BagEquipTab:SetProfess(pro)
    self.profess = pro
end

function BagEquipTab:sortFunc(left, right)
    if not left.equipInfo or not right.equipInfo then
        return false
    end
    local leftCanEquip = left.equipInfo:CanUseByProfess(self.profess)
    local rightCanEquip = right.equipInfo:CanUseByProfess(self.profess)
    if left.equipInfo.equipData.EquipType == right.equipInfo.equipData.EquipType then
        if leftCanEquip ~= rightCanEquip then
            return leftCanEquip
        end
        if left.staticData.Type == right.staticData.Type then
            if left.staticData.Quality == right.staticData.Quality then
                return left.staticData.id > right.staticData.id
            else
                return left.staticData.Quality > right.staticData.Quality
            end
        else
            return left.staticData.Type < right.staticData.Type
        end
    else
        return left.equipInfo.equipData.EquipType < right.equipInfo.equipData.EquipType
    end
end

function BagEquipTab:FilterStrengthItems(strengthMaxLv, includeFashion)
    if not strengthMaxLv and includeFashion then
        return { unpack(self.items) }
    end
    if not strengthMaxLv then
        strengthMaxLv = 99999
    end
    local fitItems = {}
    local item = nil
    for i = 1, #self.items do
        item = self.items[i]
        local equipMaxLv = GameConfig.StrengthMaxLv[item.staticData.Quality]
        local strLv = item.equipInfo and item.equipInfo.strengthlv or 0
        local fit = equipMaxLv == nil or strLv < equipMaxLv
        if strLv < strengthMaxLv and fit then
            if includeFashion or not item:IsFashion() then
                fitItems[#fitItems + 1] = item
            end
        end
    end
    return fitItems
end

function BagEquipTab:FilterFashionItems(includeFashion)
    if includeFashion then
        return { unpack(self.items) }
    end
    local fitItems = {}
    local item = nil
    for i = 1, #self.items do
        item = self.items[i]
        if not item:IsFashion() then
            fitItems[#fitItems + 1] = item
        end
    end
    return fitItems
end

function BagEquipTab:GetNotFashionItems(sortFunc)
    local fitItems = self:FilterFashionItems()
    if not sortFunc then
        sortFunc = function(l, r)
            if l.staticData.id == r.staticData.id then
                if l.equipInfo.strengthlv == r.equipInfo.strengthlv then
                    return l.equipInfo.refinelv < r.equipInfo.refinelv
                else
                    return l.equipInfo.strengthlv < r.equipInfo.strengthlv
                end
            else
                return l.staticData.id < r.staticData.id
            end
        end
    end
    table.sort(fitItems, sortFunc)
    return fitItems
end

function BagEquipTab:GetStrengthItems(strengthMaxLv, includeFashion)
    local fitItems = self:FilterStrengthItems(strengthMaxLv, includeFashion)
    table.sort(fitItems,
        function(l, r)
            if l.staticData.id == r.staticData.id then
                local lstrLv = l.equipInfo and l.equipInfo.strengthlv or 0
                local rstrLv = r.equipInfo and r.equipInfo.strengthlv or 0
                return rstrLv < lstrLv
            else
                return l.staticData.id > r.staticData.id
            end
        end)
    return fitItems
end

function BagEquipTab:GetFitItems(staticID, refinelv, strengthlv)
    local res = {}
    if not refinelv then
        refinelv = 0
    end
    if not strengthlv then
        strengthlv = 0
    end
    local item = nil
    for i = 1, #self.items do
        item = self.items[i]
        if item.staticData.id == staticID
            and item.equipInfo.refinelv == refinelv
            and item.equipInfo.strengthlv == strengthlv then
            res[#res + 1] = item
        end
    end
    return res
end
