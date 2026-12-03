-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/BusinessmanMake/BusinessmanMakeData.txt

BusinessmanMakeData = class("BusinessmanMakeData")
local PACKAGECHECK = GameConfig.PackageMaterialCheck.produce

function BusinessmanMakeData:ctor(data)
    self:SetData(data)
end

function BusinessmanMakeData:SetData(data)
    self.id = data
    local compose = Table_Compose[data]
    if not compose then
        return
    end
    if compose.Product and compose.Product.id then
        self.itemData = ItemData.new(nil, compose.Product.id)
        self.productNum = compose.Product.num or 1
    end
    if compose.GreatProduct and compose.GreatProduct.id then
        self.produceItemData = ItemData.new(nil, compose.GreatProduct.id)
        self.greatProductNum = compose.GreatProduct.num
    end
end

function BusinessmanMakeData:IsLock()
    local composeData = Table_Compose[self.id]
    return not (not composeData.MenuID or FunctionUnLockFunc.Me():CheckCanOpen(composeData.MenuID))
end

function BusinessmanMakeData.GetCanMakeTimes(id)
    local times = nil
    local compose = Table_Compose[id]
    if compose and compose.BeCostItem then
        local _BagProxy = BagProxy.Instance
        for i = 1, #compose.BeCostItem do
            local item = compose.BeCostItem[i]
            local haveCount = _BagProxy:GetItemNumByStaticID(item.id, PACKAGECHECK)
            local itemTimes = math.floor(haveCount / item.num)
            if times == nil or itemTimes < times then
                times = itemTimes
            end
        end
    end
    return times or 0
end

function BusinessmanMakeData:GetCanMakeNum()
    if self:IsLock() then
        return 0
    end
    return self.productNum == nil and 0
        or self.productNum * BusinessmanMakeData.GetCanMakeTimes(self.id)
end

function BusinessmanMakeData:GetProductNum()
    return self.productNum or 0
end
