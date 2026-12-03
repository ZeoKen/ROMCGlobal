-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/BusinessmanMakeProxy.txt

autoImport("BusinessmanMakeData")
BusinessmanMakeProxy = class("BusinessmanMakeProxy", pm.Proxy)
BusinessmanMakeProxy.Instance = nil
BusinessmanMakeProxy.NAME = "BusinessmanMakeProxy"
BusinessmanMakeProxy.Category = {
    AttributeWeapon = 5,
    MagicStone = 3,
    SharpGold = 4,
    Medicine = 8,
    Property = 9,
    Runestone = 11,
    HGold = 12
}
BusinessmanMakeProxy.Skill = {
    Businessman = {
        Type = 3,
        Category = {
            BusinessmanMakeProxy.Category.AttributeWeapon, BusinessmanMakeProxy.Category.MagicStone,
            BusinessmanMakeProxy.Category.SharpGold
        }
    },
    Alchemist = {
        Type = 4,
        Category = {
            BusinessmanMakeProxy.Category.Medicine, BusinessmanMakeProxy.Category.Property
        }
    },
    Knight = { Type = 5, Category = { BusinessmanMakeProxy.Category.Runestone } },
    Hollgrehenn = { Type = 6, Category = { BusinessmanMakeProxy.Category.HGold } }
}

function BusinessmanMakeProxy:ctor(proxyName, data)
    self.proxyName = proxyName or BusinessmanMakeProxy.NAME
    if BusinessmanMakeProxy.Instance == nil then
        BusinessmanMakeProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
end

function BusinessmanMakeProxy:InitItemList(Type)
    if Type == nil then
        return
    end
    if self.initMap == nil then
        self.initMap = {}
    end
    if self.initMap[Type] then
        return
    end
    if self.itemList == nil then
        self.itemList = {}
    end
    for k, v in pairs(Table_Compose) do
        if v.Type == Type then
            local itemList = self.itemList[v.Category]
            if itemList == nil then
                itemList = {}
                self.itemList[v.Category] = itemList
            end
            local data = BusinessmanMakeData.new(v.id)
            TableUtility.ArrayPushBack(itemList, data)
        end
    end
    self.initMap[Type] = true
end

function BusinessmanMakeProxy:GetItemList(skill)
    if self.itemList == nil then
        return
    else
        return self.itemList[skill]
    end
end

function BusinessmanMakeProxy:GetMakeData(composeId)
    if composeId == nil then
        return nil
    end
    if self.itemList == nil then
        return nil
    end
    for k, v in pairs(self.itemList) do
        for i = 1, #v do
            if v[i].id == composeId then
                return v[i]
            end
        end
    end
    return nil
end

function BusinessmanMakeProxy:CheckItemType(itemData)
    if not itemData.staticData then
        return nil
    end
    if BagProxy.CheckIs3DTypeItem(itemData.staticData.Type) then
        return FloatAwardView.ShowType.ModelType
    else
        return nil
    end
end
