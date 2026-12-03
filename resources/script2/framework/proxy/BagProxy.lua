-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/BagProxy.txt

autoImport("BagData")
autoImport("PetBagData")
autoImport("FashionBagData")
autoImport("RoleEquipBagData")
autoImport("FashionEquipBagData")
autoImport("CardBagData")
autoImport("ShadowBagData")
autoImport("Table_ItemBeTransformedWay")
autoImport("ItemFun")
local BagProxy = class("BagProxy", pm.Proxy)
BagProxy.Instance = nil
BagProxy.NAME = "BagProxy"
BagProxy.BagType = {
    MainBag = SceneItem_pb.EPACKTYPE_MAIN,
    RoleEquip = SceneItem_pb.EPACKTYPE_EQUIP,
    RoleFashionEquip = SceneItem_pb.EPACKTYPE_FASHIONEQUIP,
    Storage = SceneItem_pb.EPACKTYPE_STORE,
    Card = SceneItem_pb.EPACKTYPE_CARD,
    Fashion = SceneItem_pb.EPACKTYPE_FASHION,
    PersonalStorage = SceneItem_pb.EPACKTYPE_PERSONAL_STORE,
    Temp = SceneItem_pb.EPACKTYPE_TEMP_MAIN,
    Barrow = SceneItem_pb.EPACKTYPE_BARROW,
    Quest = SceneItem_pb.EPACKTYPE_QUEST,
    Food = SceneItem_pb.EPACKTYPE_FOOD,
    Pet = SceneItem_pb.EPACKTYPE_PET,
    Furniture = SceneItem_pb.EPACKTYPE_FURNITURE,
    AttributeGem = SceneItem_pb.EPACKTYPE_GEM_ATTR,
    SkillGem = SceneItem_pb.EPACKTYPE_GEM_SKILL,
    Home = SceneItem_pb.EPACKTYPE_HOME,
    Wallet = SceneItem_pb.EPACKTYPE_WALLET,
    PersonalArtifact = SceneItem_pb.EPACKTYPE_ARTIFACT,
    PersonalArtifactFragment = SceneItem_pb.EPACKTYPE_ARTIFACT_FLAGMENT,
    ShadowEquip = SceneItem_pb.EPACKTYPE_SHADOWEQUIP,
    SecretLand = SceneItem_pb.EPACKTYPE_GEM_SECRETLAND,
    Memory = SceneItem_pb.EPACKTYPE_MEMORY,
    SpecialFashion = SceneItem_pb.EPACKTYPE_SPECIAL_FASHION
}
BagEquipType = { Equip = 1, ViceEquip = 2, EquipMemory = 3 }
BagProxy.ItemTypeGroup = { Card = 2 }
BagProxy.EquipUpgrade_RefreshBagType = { [1] = 1, [2] = 1 }

function BagProxy:ctor(proxyName, data)
    self.proxyName = proxyName or BagProxy.NAME
    if BagProxy.Instance == nil then
        BagProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:InitItemKind()
    self.bagData = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.MainBag)
    self:InitFashionBag()
    self.repositoryBag = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.Storage)
    self.personalRepositoryBag = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.PersonalStorage)
    self.homeRepositoryBag = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.Home)
    self.barrowBag = BagData.new({
            { data = GameConfig.ItemPage[1], class = BagEquipTab },
            { data = GameConfig.ItemPage[2] }, { data = GameConfig.ItemPage[3] },
            { data = GameConfig.ItemPage[4] }
        },
        nil, BagProxy.BagType.Barrow)
    self.tempBagData = BagData.new(nil, nil, BagProxy.BagType.Temp)
    self.questBagData = BagData.new({ { data = GameConfig.ItemPage[5] } }, nil,
        BagProxy.BagType.Quest)
    self.petBagData = PetBagData.new(nil, nil, BagProxy.BagType.Pet)
    self.attributeGemBagData = BagData.new(nil, nil, BagProxy.BagType.AttributeGem)
    self.skillGemBagData = BagData.new(nil, nil, BagProxy.BagType.SkillGem)
    self.secretLandGemBagData = BagData.new(nil, nil, BagProxy.BagType.SecretLand)
    self.furnitureBagData = BagData.new(nil, nil, BagProxy.BagType.Furniture)
    self.walletBagData = BagData.new({
            { data = GameConfig.Wallet.PackageWallet[1] },
            { data = GameConfig.Wallet.PackageWallet[2] },
            { data = GameConfig.Wallet.PackageWallet[3] }
        },
        nil, BagProxy.BagType.Wallet)
    self.personalArtifactBagData = BagData.new(nil, nil, BagProxy.BagType.PersonalArtifact)
    self.personalArtifactFragmentBagData = BagData.new(nil, nil,
        BagProxy.BagType.PersonalArtifactFragment)
    self.memoryBagData = BagData.new(nil, nil, BagProxy.BagType.Memory)
    self.specialFashionBagData = BagData.new(nil, nil, BagProxy.BagType.SpecialFashion)
    local FoodPackPage = GameConfig.FoodPackPage
    if FoodPackPage then
        self.foodBagData = BagData.new({ { data = FoodPackPage[1] }, { data = FoodPackPage[2] } },
            nil, BagProxy.BagType.Food)
    end
    self.bagMap = {}
    self.bagMap[BagProxy.BagType.MainBag] = self.bagData
    self.bagMap[BagProxy.BagType.RoleEquip] = self.roleEquip
    self.bagMap[BagProxy.BagType.RoleFashionEquip] = self.fashionEquipBag
    self.bagMap[BagProxy.BagType.Storage] = self.repositoryBag
    self.bagMap[BagProxy.BagType.PersonalStorage] = self.personalRepositoryBag
    self.bagMap[BagProxy.BagType.Home] = self.homeRepositoryBag
    self.bagMap[BagProxy.BagType.Temp] = self.tempBagData
    self.bagMap[BagProxy.BagType.Fashion] = self.fashionBag
    self.bagMap[BagProxy.BagType.Card] = self.cardBag
    self.bagMap[BagProxy.BagType.Barrow] = self.barrowBag
    self.bagMap[BagProxy.BagType.Quest] = self.questBagData
    self.bagMap[BagProxy.BagType.Food] = self.foodBagData
    self.bagMap[BagProxy.BagType.Pet] = self.petBagData
    self.bagMap[BagProxy.BagType.Furniture] = self.furnitureBagData
    self.bagMap[BagProxy.BagType.AttributeGem] = self.attributeGemBagData
    self.bagMap[BagProxy.BagType.SkillGem] = self.skillGemBagData
    self.bagMap[BagProxy.BagType.SecretLand] = self.secretLandGemBagData
    self.bagMap[BagProxy.BagType.Wallet] = self.walletBagData
    self.bagMap[BagProxy.BagType.PersonalArtifact] = self.personalArtifactBagData
    self.bagMap[BagProxy.BagType.PersonalArtifactFragment] = self.personalArtifactFragmentBagData
    self.bagMap[BagProxy.BagType.ShadowEquip] = self.shadowBagData
    self.bagMap[BagProxy.BagType.Memory] = self.memoryBagData
    self.bagMap[BagProxy.BagType.SpecialFashion] = self.specialFashionBagData
    FunctionCDCommand.Me():StartCDProxy(BagCDRefresher, 33)
    FunctionCDCommand.Me():StartCDProxy(BagItemDataFunctionCD, 33, self)
    self._moneyGet = {}
    self._moneyGet[GameConfig.MoneyId.Zeny] = function()
        return MyselfProxy.Instance:GetROB()
    end
    self._moneyGet[GameConfig.MoneyId.Lottery] = function()
        return MyselfProxy.Instance:GetLottery()
    end
    self._moneyGet[GameConfig.MoneyId.BcatDiamond or 166] = function()
        return MyselfProxy.Instance:GetBcatDiamond()
    end
    self.callBattletime = false
    self.curEquipType = BagEquipType.Equip
end

BagProxy.ViceFoldedEquipConfig = {
    [1] = 1,
    [2] = 2,
    [3] = 3,
    [4] = 4,
    [5] = 5,
    [6] = 6,
    [7] = 15,
    [8] = 16,
    [9] = 101,
    [10] = 102,
    [11] = 17,
    [12] = 19
}
BagProxy.ActifactSite = { [15] = 1, [16] = 1, [17] = 1, [19] = 1 }
local QuickBuffFunctionId = 91
local QuickBuffFunctionId2 = 91
local QuickBuffMaxSelectCount = 4

local function GetQuickBuffPackageList()
    local config = GameConfig.QuickBuffPackage
    return config and config.List
end

local function HasQuickBuffFunction(functions)
    if functions == nil then
        return false
    end
    for i = 1, #functions do
        if functions[i] == QuickBuffFunctionId2 then
            return true
        end
    end
    return false
end

function BagProxy:GetQuickBuffMaxSelectCount()
    return QuickBuffMaxSelectCount
end

BagProxy.QuickBuffItemCategory = { AttrFood = 1, PvpFood = 2, OtherPotion = 3 }
local QuickBuffPvpUseLimitBit = 4

local function IsQuickBuffPvpFood(itemId)
    local useData = Table_UseItem and Table_UseItem[itemId]
    local useLimit = useData and useData.UseLimit
    return useLimit ~= nil and 0 < useLimit & QuickBuffPvpUseLimitBit
end

local function IsQuickBuffAttrFood(itemId)
    local useData = Table_UseItem and Table_UseItem[itemId]
    local useEffect = useData and useData.UseEffect
    if useEffect == nil or useEffect.type ~= "multi_gm" then
        return false
    end
    local effect = useEffect.effect
    if type(effect) ~= "table" then
        return false
    end
    for i = 1, #effect do
        if effect[i].type == "addbuff" then
            return true
        end
    end
    return false
end

function BagProxy:GetQuickBuffItemCategory(itemId)
    if itemId == nil then
        return nil
    end
    if IsQuickBuffPvpFood(itemId) then
        return BagProxy.QuickBuffItemCategory.PvpFood
    end
    if IsQuickBuffAttrFood(itemId) then
        return BagProxy.QuickBuffItemCategory.AttrFood
    else
        return BagProxy.QuickBuffItemCategory.OtherPotion
    end
end

function BagProxy:CheckIsQuickBuffPackageItem(itemData)
    local staticData = itemData and itemData.staticData
    if staticData == nil then
        return false
    end
    local specialFunction = GameConfig.SpecialItemFunction
        and GameConfig.SpecialItemFunction[staticData.id]
    if HasQuickBuffFunction(specialFunction) then
        return true
    end
    local typeData = Table_ItemType and Table_ItemType[staticData.Type]
    local ok
    if typeData == nil then
        ok = false
    else
        ok = HasQuickBuffFunction(typeData.Function)
    end
    return ok
end

function BagProxy:IsQuickBuffSelectableItem(itemId)
    local list = GetQuickBuffPackageList()
    if list == nil then
        return false
    end
    for i = 1, #list do
        if list[i] == itemId then
            return true
        end
    end
    return false
end

function BagProxy:GetQuickBuffSelectableItemIds()
    self.quickBuffSelectableItemIds = self.quickBuffSelectableItemIds or {}
    TableUtility.ArrayClear(self.quickBuffSelectableItemIds)
    local list = GetQuickBuffPackageList()
    if list == nil then
        return self.quickBuffSelectableItemIds
    end
    for i = 1, #list do
        TableUtility.ArrayPushBack(self.quickBuffSelectableItemIds, list[i])
    end
    return self.quickBuffSelectableItemIds
end

function BagProxy:GetQuickBuffConfigMap()
    self.quickBuffConfigItemMap = self.quickBuffConfigItemMap or {}
    return self.quickBuffConfigItemMap
end

function BagProxy:IsQuickBuffConfigItem(itemId)
    return self:GetQuickBuffConfigMap()[itemId] == true
end

function BagProxy:GetQuickBuffConfigCount()
    local count = 0
    for _ in pairs(self:GetQuickBuffConfigMap()) do
        count = count + 1
    end
    return count
end

function BagProxy:GetQuickBuffConfigItemIds()
    self.quickBuffConfigItemIds = self.quickBuffConfigItemIds or {}
    TableUtility.ArrayClear(self.quickBuffConfigItemIds)
    for itemId in pairs(self:GetQuickBuffConfigMap()) do
        TableUtility.ArrayPushBack(self.quickBuffConfigItemIds, itemId)
    end
    table.sort(self.quickBuffConfigItemIds)
    return self.quickBuffConfigItemIds
end

function BagProxy:RequestQuickBuffConfigItems()
    ServiceItemProxy.Instance:CallQuickBuffPackageItemCmd(false)
end

function BagProxy:SyncQuickBuffConfigItemsToServer()
    ServiceItemProxy.Instance:CallQuickBuffPackageItemCmd(true, self:GetQuickBuffConfigItemIds())
end

function BagProxy:HandleQuickBuffPackageItemCmd(data)
    if data == nil then
        return
    end
    if data.limit ~= nil and 0 < data.limit then
        QuickBuffMaxSelectCount = data.limit
    end
    if data.selected_items ~= nil then
        self:SyncQuickBuffConfigItemsFromServer(data.selected_items)
    end
end

function BagProxy:SyncQuickBuffConfigItemsFromServer(itemIds)
    self:SetQuickBuffConfigItemIds(itemIds, true)
end

function BagProxy:SetQuickBuffConfigItemIds(itemIds, fromServer)
    local map = self:GetQuickBuffConfigMap()
    TableUtility.TableClear(map)
    local count = 0
    if itemIds ~= nil then
        for i = 1, #itemIds do
            local itemId = itemIds[i]
            if count < QuickBuffMaxSelectCount
                and self:IsQuickBuffSelectableItem(itemId)
                and not map[itemId] then
                map[itemId] = true
                count = count + 1
            end
        end
    end
    if not fromServer then
        self:SyncQuickBuffConfigItemsToServer()
    end
end

function BagProxy:SetQuickBuffConfigItem(itemId, selected)
    if not self:IsQuickBuffSelectableItem(itemId) then
        return false
    end
    local map = self:GetQuickBuffConfigMap()
    if not selected then
        map[itemId] = nil
        self:SyncQuickBuffConfigItemsToServer()
        return true
    end
    if map[itemId] then
        return true
    end
    if self:GetQuickBuffConfigCount() >= QuickBuffMaxSelectCount then
        return false
    end
    map[itemId] = true
    self:SyncQuickBuffConfigItemsToServer()
    return true
end

function BagProxy:ResetQuickBuffConfigItems()
    TableUtility.TableClear(self:GetQuickBuffConfigMap())
    self:SyncQuickBuffConfigItemsToServer()
end

function BagProxy:UseQuickBuffConfigItems(triggerItemData)
    if triggerItemData == nil then
        return false
    end
    FunctionItemFunc.TryUseItem(triggerItemData, nil, 1)
    return true
end

function BagProxy:CheckForbiddenByNoviceServer(site)
    if not site then
        return true
    end
    if ItemUtil.HasMappingPos(site) and self:IsViceEquipType() then
        return FunctionUnLockFunc.CheckForbiddenByFuncState("vice_equip_forbidden", site)
    end
    if ItemUtil.IsExtractionPos(site) then
        return FunctionUnLockFunc.CheckForbiddenByFuncState("extraction_forbidden")
    end
    if ItemUtil.IsPersonalArtifactPos(site) then
        return FunctionUnLockFunc.CheckForbiddenByFuncState("personal_artifact_forbidden")
    else
        return false
    end
end

function BagProxy:TryResetEquipType(t)
    if not t or t == self.curEquipType then
        return
    end
    self.curEquipType = t
    EventManager.Me():PassEvent(PackageEvent.EquipTypeChanged, t)
end

function BagProxy:SetPackageViewOpen(var)
    self.packageEnter = var
end

function BagProxy:SetPackageViewTab(tab)
    self.packageTab = tab
end

function BagProxy:SetBarrowOpen(var)
    self.barrowOpen = var
end

function BagProxy:IsViceEquipType()
    return self.curEquipType == BagEquipType.ViceEquip
end

function BagProxy:InitFashionBag()
    local tabs = {}
    for i = 1, #GameConfig.ItemFashion do
        tabs[#tabs + 1] = { data = GameConfig.ItemFashion[i] }
    end
    self.fashionBag = FashionBagData.new(tabs, BagFashionTab, BagProxy.BagType.Fashion)
    self.fashionEquipBag = FashionEquipBagData.new(BagProxy.BagType.RoleFashionEquip)
    self.roleEquip = RoleEquipBagData.new(nil, nil, BagProxy.BagType.RoleEquip)
    self.shadowBagData = ShadowBagData.new(BagProxy.BagType.ShadowEquip)
    tabs = {}
    for i = 1, #GameConfig.CardPage do
        tabs[#tabs + 1] = { data = GameConfig.CardPage[i] }
    end
    self.cardBag = CardBagData.new(tabs, nil, BagProxy.BagType.Card)
end

function BagProxy:InitItemKind()
    BagProxy.fashionType = {}
    local types = nil
    for i = 1, #GameConfig.ItemFashion do
        types = GameConfig.ItemFashion[i].types
        for k, v in pairs(types) do
            BagProxy.fashionType[v] = true
        end
    end
end

function BagProxy:onRegister()

end

function BagProxy:onRemove()

end

function BagProxy:SetIsNewFlag(package, value)
    local bag = self.bagMap[package]
    local items = bag:GetItems()
    for i = 1, #items do
        items[i].isNew = value
    end
end

function BagProxy:GetBagByType(t)
    return self.bagMap[t]
end

function BagProxy:GetBagUseTab()
    return self.bagData:GetTab(GameConfig.ItemPage[4])
end

function BagProxy:GetBagEquipTab()
    return self.bagData:GetTab(GameConfig.ItemPage[1])
end

function BagProxy:GetBagEquipItems()
    local items = self.bagData:GetItems()
    if self.equips == nil then
        self.equips = {}
    else
        TableUtility.ArrayClear(self.equips)
    end
    for i = 1, #items do
        if items[i].equipInfo then
            table.insert(self.equips, items[i])
        end
    end
    return self.equips
end

function BagProxy:GetBagChipTab()
    return self.bagData:GetTab(GameConfig.ItemPage[3])
end

function BagProxy:GetMainBag()
    return self.bagData
end

function BagProxy:GetFurnitureBag()
    return self.furnitureBagData
end

function BagProxy:GetRepositoryBagData()
    return self.repositoryBag
end

function BagProxy:GetSecretLandBagData()
    return self.secretLandGemBagData
end

function BagProxy:GetPersonalRepositoryBagData()
    return self.personalRepositoryBag
end

function BagProxy:GetHomeRepositoryBagData()
    return self.homeRepositoryBag
end

function BagProxy:GetRoleEquipBag()
    return self.roleEquip
end

function BagProxy:GetBagItemsByType(itemType, bagType)
    local result = {}
    if not bagType or type(bagType) ~= "table" then
        local bagData = self:GetBagByType(bagType) or self.bagData
        local bagItems = bagData:GetItems()
        for _, item in pairs(bagItems) do
            if item.staticData and item.staticData.Type == itemType then
                table.insert(result, item)
            end
        end
    else
        for i = 1, #bagType do
            local bagItems = self.bagMap[ bagType[i] ]:GetItems()
            for _, item in pairs(bagItems) do
                if item.staticData and item.staticData.Type == itemType then
                    table.insert(result, item)
                end
            end
        end
    end
    return result
end

local tmpTypes = {}

function BagProxy:GetBagItemsByTypes(types, bagType)
    if types == nil or type(types) ~= "table" then
        return nil
    end
    for k, v in pairs(types) do
        tmpTypes[v] = 1
    end
    local result = {}
    if not bagType or type(bagType) ~= "table" then
        if not bagType then
            bagType = BagProxy.BagType.MainBag
        end
        local bagItems = self.bagMap[bagType]:GetItems()
        TableUtility.TableClear(tmpTypes)
        for k, v in pairs(types) do
            tmpTypes[v] = 1
        end
        for _, item in pairs(bagItems) do
            if item.staticData and tmpTypes[item.staticData.Type] ~= nil then
                table.insert(result, item)
            end
        end
    else
        for i = 1, #bagType do
            local bagItems = self.bagMap[ bagType[i] ]:GetItems()
            for _, item in pairs(bagItems) do
                if item.staticData and tmpTypes[item.staticData.Type] ~= nil then
                    table.insert(result, item)
                end
            end
        end
    end
    return result
end

function BagProxy:GetEquipsBySites(sites, bagType)
    if not sites then
        return
    end
    local result = {}
    if not bagType or type(bagType) ~= "table" then
        if not bagType then
            bagType = BagProxy.BagType.MainBag
        end
        local bagItems = self.bagMap[bagType]:GetItems()
        for _, item in pairs(bagItems) do
            if item:IsEquip() then
                local _sites = item.equipInfo:GetEquipSite()
                if _sites and 0 < TableUtility.ArrayFindIndex(sites, _sites[1]) then
                    table.insert(result, item)
                end
            end
        end
    else
        for i = 1, #bagType do
            local bagItems = self.bagMap[ bagType[i] ]:GetItems()
            for _, item in pairs(bagItems) do
                if item:IsEquip() then
                    local _sites = item.equipInfo:GetEquipSite()
                    if _sites and 0 < TableUtility.ArrayFindIndex(sites, _sites[1]) then
                        table.insert(result, item)
                    end
                end
            end
        end
    end
    return result
end

function BagProxy:GetRoleBagSite(guid)
    return self.roleEquip:GetSite(guid)
end

function BagProxy:GetItemNumByStaticIDInCard(staticID)
    return self:GetItemNumByStaticID(staticID, BagProxy.BagType.Card)
end

function BagProxy:GetAllItemNumByStaticID(staticID)
    local itemInMain = self:GetItemNumByStaticID(staticID)
    local itemInStore = self:GetItemNumByStaticID(staticID, BagProxy.BagType.Storage)
    local itemInPersonalStore = self:GetItemNumByStaticID(staticID, BagProxy.BagType.PersonalStorage)
    local itemInHomeStore = self:GetItemNumByStaticID(staticID, BagProxy.BagType.Home)
    return itemInMain + itemInStore + itemInPersonalStore + itemInHomeStore
end

function BagProxy:GetAllItemNumByStaticIDIncludeMoney(staticID)
    if staticID == 151 then
        return MyselfProxy.Instance:GetLottery()
    end
    if staticID == 100 then
        return MyselfProxy.Instance:GetROB()
    else
        return self:GetAllItemNumByStaticID(staticID)
    end
end

function BagProxy:GetItemByGuid(guid, bagType)
    local type_bagType = type(bagType)
    if type_bagType == "number" then
        local bagData = self.bagMap[bagType]
        return bagData and bagData:GetItemByGuid(guid)
    end
    if type_bagType == "table" then
        for i = 1, #bagType do
            local item = self:GetItemByGuid(guid, bagType[i])
            if item ~= nil then
                return item
            end
        end
    else
        for _, bagData in pairs(self.bagMap) do
            local item = bagData:GetItemByGuid(guid)
            if item then
                return item
            end
        end
    end
end

function BagProxy:GetItemNumByStaticID(staticID, bagType)
    local func = self._moneyGet[staticID]
    if func ~= nil then
        return func()
    end
    local staticData = Table_Item[staticID]
    local v_type = type(bagType)
    if v_type == "nil" then
        if not Game.Config_Wallet or not Game.Config_Wallet[staticID] then
            bagType = BagProxy.BagType.MainBag
        else
            bagType = BagProxy.BagType.Wallet
        end
    elseif v_type == "table" then
        local count = 0
        for i = 1, #bagType do
            count = count + self:GetItemNumByStaticID(staticID, bagType[i])
        end
        return count
    end
    local bag = self.bagMap[bagType]
    if not staticData then
        return 0
    end
    local tab = bag.itemMapTab[staticData.Type] or bag.wholeTab
    return tab:GetItemNumByStaticID(staticID)
end

function BagProxy:GetItemsByStaticID(staticID, bagType)
    local staticData = Table_Item[staticID]
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bag = self.bagMap[bagType]
    if not staticData then
        return nil
    end
    local tab = bag.itemMapTab[staticData.Type] or bag.wholeTab
    return tab:GetItemsByStaticID(staticID)
end

function BagProxy:GetNewestItemByStaticID(staticID, bagType)
    local items = self:GetItemsByStaticID(staticID, bagType)
    local resultItem = nil
    if not items then
        return resultItem
    end
    do
        local maxtime = -1
        for i = 1, #items do
            if maxtime < items[i].createtime then
                maxtime = items[i].createtime
                resultItem = items[i]
            end
        end
    end
    return resultItem
end

function BagProxy:GetNewestTradeableItemByStaticID(staticID, bagType)
    local items = self:GetItemsByStaticID(staticID, bagType)
    local resultItem = nil
    if not items then
        return resultItem
    end
    do
        local maxtime = -1
        for i = 1, #items do
            if items[i]:CanTrade() and maxtime < items[i].createtime then
                maxtime = items[i].createtime
                resultItem = items[i]
            end
        end
    end
    return resultItem
end

function BagProxy:GetItemNumByStaticIDs(staticIDs, page)
    local tab = self.bagData:GetTab(page)
    if tab then
        return tab:GetItemNumByStaticIDs(staticIDs)
    else
        return nil
    end
end

function BagProxy:FilterEquipedCardItems(Type)
    local filterItems = {}
    self:FilterEquipedCardItemsByBagType(BagProxy.BagType.RoleEquip, Type, filterItems)
    self:FilterEquipedCardItemsByBagType(BagProxy.BagType.MainBag, Type, filterItems)
    self:FilterEquipedCardItemsByBagType(BagProxy.BagType.ShadowEquip, Type, filterItems)
    return filterItems
end

function BagProxy:FilterEquipedCardItemsByBagType(bagType, Type, filterItems)
    local items = self.bagMap[bagType]:GetItems()
    local item = nil
    for i = 1, #items do
        item = items[i]
        if self.CheckEquipTypeInCardComposeType(Type, item.staticData.Type)
            and item.cardSlotNum ~= nil
            and 0 < item.cardSlotNum then
            filterItems[#filterItems + 1] = item
        end
    end
end

function BagProxy.CheckIs3DTypeItem(type)
    local tb = Table_ItemType[type]
    if not tb or not tb.EffectShow then
        printRed("can't find itemType data by type:" .. (type or 0))
        return
    else
        return 0 < tb.EffectShow & 1
    end
end

function BagProxy.CheckIsCoinTypeItem(type)
    local tb = Table_ItemType[type]
    if not tb or not tb.EffectShow then
        printRed("can't find itemType data by type:" .. (type or 0))
        return
    else
        return 0 < tb.EffectShow & 2
    end
end

function BagProxy.CheckIsCardTypeItem(type)
    local tb = Table_ItemType[type]
    if not tb or not tb.EffectShow then
        printRed("can't find itemType data by type:" .. (type or 0))
        return
    else
        return 0 < tb.EffectShow & 4
    end
end

function BagProxy.CheckIsFoodTypeItem(type)
    local tb = Table_ItemType[type]
    if not tb or not tb.EffectShow then
        printRed("can't find itemType data by type:" .. (type or 0))
        return
    else
        return 0 < tb.EffectShow & 8
    end
end

function BagProxy.CheckEquipTypeInCardComposeType(type, equipType)
    local types = GameConfig.CardComposeType[type].types
    for i = 1, #types do
        if types[i] == equipType then
            return true
        end
    end
end

function BagProxy:GetItemByStaticID(staticID, bagType)
    local staticData = Table_Item[staticID]
    if not staticData then
        return nil
    end
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bagData = self.bagMap[bagType]
    local tab = bagData.itemMapTab[staticData.Type] or bagData.wholeTab
    return tab:GetItemByStaticID(staticID)
end

function BagProxy:GetItemByStaticIDWithoutCard(staticID)
    local staticData = Table_Item[staticID]
    if not staticData then
        return nil
    end
    do
        local tab = self.bagData.itemMapTab[staticData.Type]
        if not tab then
            return nil
        end
        local items = tab:GetItemsByStaticID(staticID)
        if not items or not (0 < #items) then
            return nil
        end
        for i = 1, #items do
            local noEquipCard = not items[i]:HasEquipedCard()
            local noStrengthlv = true
            local equipInfo = items[i].equipInfo
            if equipInfo then
                noStrengthlv = equipInfo.strengthlv == 0
            end
            if noEquipCard and noStrengthlv then
                return items[i]
            end
        end
    end
    return nil
end

function BagProxy:GetCardForManualStore(staticID)
    local staticData = Table_Item[staticID]
    if not staticData then
        return nil
    end
    local tab = self.bagData.itemMapTab[staticData.Type]
    if not tab then
        return nil
    end
    local items = tab:GetItemsByStaticID(staticID)
    if not items or #items == 0 then
        return nil
    end
    local collectorItem = nil
    for i = 1, #items do
        local item = items[i]
        if not item.IsCollectorCard or not item:IsCollectorCard() then
            return item
        end
        if not collectorItem then
            collectorItem = item
        end
    end
    return collectorItem
end

function BagProxy:SetProToEquipTab(pro)
    local bagEquipTab = self:GetBagEquipTab()
    if bagEquipTab and bagEquipTab.SetProfess then
        bagEquipTab:SetProfess(pro)
    end
end

function BagProxy:SetToEquipPos(pos)
    self.ToEquipPos = pos
end

function BagProxy:GetToEquipPos()
    return self.ToEquipPos
end

function BagProxy:GetNowActiveItem()
    return self.bagData:GetActiveItem()
end

function BagProxy.CheckEquipIsClean(item, expRefine, consider_AncientEquip)
    local equipInfo = item.equipInfo
    local enchantInfo = item.enchantInfo
    local nocards = not item:HasEquipedCard()
    if not equipInfo then
        return false
    end
    if item:HasQuench() then
        return false
    end
    local equiplvIsClean = nil
    equiplvIsClean = consider_AncientEquip and equipInfo:IsNextGen() and true
        or equipInfo.equiplv <= 0
    if not (equipInfo.strengthlv <= 0)
        or not (equipInfo.strengthlv2 <= 0)
        or not equiplvIsClean
        or not nocards then
        return false
    end
    if enchantInfo and enchantInfo:HasAttri() then
        return false
    end
    if expRefine == true then
        return true
    end
    return equipInfo.refinelv <= 0
end

function BagProxy:ServerSetBagUpLimit(bagType, limit)
    if not bagType then
        return
    end
    local bagData = self.bagMap[bagType]
    if not bagData then
        return
    end
    do
        local msgId = nil
        if bagType == BagProxy.BagType.MainBag then
            msgId = 3103
        elseif bagType == BagProxy.BagType.PersonalStorage then
            msgId = 3109
        end
        if not msgId then
            bagData:SetUplimit(limit)
            return
        end
        local oldlimit = bagData:GetUplimit()
        if oldlimit ~= 0 and oldlimit < limit then
            MsgManager.ShowMsgByIDTable(msgId, { limit - oldlimit })
        end
        bagData:SetUplimit(limit)
    end
end

function BagProxy:GetBagUpLimit(bagType)
    if not bagType then
        return
    end
    local bagData = self.bagMap[bagType]
    if bagData then
        return bagData:GetUplimit()
    else
        return
    end
end

function BagProxy:CheckBagIsFull(bagType)
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bagData = self.bagMap[bagType]
    if bagData then
        return bagData:IsFull()
    else
        return false
    end
end

function BagProxy:GetItemFreeSpaceByStaticId(bagType, itemid, collector)
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bagData = self.bagMap[bagType]
    if bagData then
        return bagData:GetItemFreeSpaceByStaticId(itemid, collector)
    else
        return 0
    end
end

function BagProxy:CheckItemCanPutIn(bagType, itemid, num, withTip, tipId)
    local itype = itemid and Table_Item[itemid] and Table_Item[itemid].Type
    local moneyTypeValues = ProtoCommon_pb.EMONEYTYPE.values
    for i = 1, #moneyTypeValues do
        local value = moneyTypeValues[i] and moneyTypeValues[i].number
        if itype == value then
            return true
        end
    end
    local spaceNum = self:GetItemFreeSpaceByStaticId(bagType, itemid)
    if not num then
        num = 1
    end
    local can = num <= spaceNum
    if can or not withTip then
        return can
    end
    if not tipId then
        tipId = 3101
    end
    MsgManager.ShowMsgByIDTable(tipId)
    return can
end

local tempEggs = {}
local PACKAGE_CHECK = GameConfig.PackageMaterialCheck.pet_workspace

function BagProxy:GetMyPetEggs()
    TableUtility.ArrayClear(tempEggs)
    for i = 1, #PACKAGE_CHECK do
        local bagData = self.bagMap[ PACKAGE_CHECK[i] ]
        if bagData then
            local items = bagData:GetItems()
            for i2 = 1, #items do
                if items[i2].petEggInfo
                    and items[i2].petEggInfo.name ~= nil
                    and items[i2].petEggInfo.name ~= "" then
                    table.insert(tempEggs, items[i2])
                end
            end
        end
    end
    return tempEggs
end

local upgradeProductKeyMap, replaceProductKeyMap, equipVidMap, upgradeReplaceInted = nil

local function InitUpgradeReplace()
    if upgradeReplaceInted then
        return
    end
    upgradeReplaceInted = true
    upgradeProductKeyMap = {}
    replaceProductKeyMap = {}
    equipVidMap = {}
    for upgradeid, upgradeData in pairs(Table_EquipUpgrade) do
        local productId = upgradeData.Product
        if productId then
            if upgradeProductKeyMap[productId] == nil then
                upgradeProductKeyMap[productId] = {}
            end
            table.insert(upgradeProductKeyMap[productId], upgradeData)
        end
    end
    for id, equipData in pairs(Table_Equip) do
        local replaceID = equipData.SubstituteID
        if replaceID then
            local composeData = Table_Compose[replaceID]
            if composeData == nil then
                error(string.format("Equip:%s SubstituteID:%s Not Config In Table_Compose ", id,
                    replaceID))
            end
            local productId = composeData.Product.id
            if productId == nil then
                error(string.format("ComposeData:%s not Find ProductId", replaceID))
                return
            end
            if replaceProductKeyMap[productId] == nil then
                replaceProductKeyMap[productId] = {}
            end
            table.insert(replaceProductKeyMap[productId], id)
        end
        local vid = equipData.VID
        if vid then
            local floor = math.floor(vid / 10000)
            local key2 = vid % 1000
            local map1 = equipVidMap[floor]
            if not map1 then
                map1 = {}
                equipVidMap[floor] = map1
            end
            local equipArray = map1[key2]
            if not equipArray then
                equipArray = {}
                map1[key2] = equipArray
            end
            equipArray[#equipArray + 1] = id
        end
    end
end

local sourceEquipMap = {}
local sourceEquipTypeMap = {}

function BagProxy.GetSurceEquipIds(equipId)
    if equipId == nil then
        return
    end
    local equipIds = sourceEquipMap[equipId]
    if equipIds ~= nil then
        return equipIds, sourceEquipTypeMap[equipId]
    end
    InitUpgradeReplace()
    equipIds = {}
    sourceEquipMap[equipId] = equipIds
    local srcType = 0
    local upgradeDatas = upgradeProductKeyMap[equipId]
    if upgradeDatas then
        for i = 1, #upgradeDatas do
            local baseid = upgradeDatas[i].id
            if TableUtility.ArrayFindIndex(equipIds, baseid) == 0 then
                srcType = srcType | 1
                table.insert(equipIds, baseid)
            end
            local surIds = BagProxy.GetSurceEquipIds(baseid)
            for j = 1, #surIds do
                if TableUtility.ArrayFindIndex(equipIds, surIds[j]) == 0 then
                    srcType = srcType | 1
                    table.insert(equipIds, surIds[j])
                end
            end
        end
    end
    local replaceIds = replaceProductKeyMap[equipId]
    if not replaceIds then
        sourceEquipTypeMap[equipId] = srcType
        return equipIds, srcType
    end
    for i = 1, #replaceIds do
        local baseid = replaceIds[i]
        if TableUtility.ArrayFindIndex(equipIds, baseid) == 0 then
            srcType = srcType | 2
            table.insert(equipIds, baseid)
        end
        local surIds = BagProxy.GetSurceEquipIds(baseid)
        for j = 1, #surIds do
            if TableUtility.ArrayFindIndex(equipIds, surIds[j]) == 0 then
                srcType = srcType | 2
                table.insert(equipIds, surIds[j])
            end
        end
    end
    sourceEquipTypeMap[equipId] = srcType
    return equipIds, srcType
end

function BagProxy.GetReplaceEquipIds(equipId)
    InitUpgradeReplace()
    local equipData = Table_Equip[equipId]
    local vid = equipData and equipData.VID
    if not vid then
        return
    end
    local floor = math.floor(vid / 10000)
    local key2 = vid % 1000
    local map = equipVidMap[floor]
    return map and map[key2]
end

function BagProxy:GetItemSiteStrengthLv(guid, pos)
    local itemdata = self.roleEquip:GetEquipBySite(pos)
    if not itemdata or not itemdata.id or itemdata.id ~= guid then
        return 0
    else
        return StrenthProxy.Instance:GetStrengthLvByPos(pos)
    end
end

local suitIdsMap = {}

function BagProxy.GetSuitIds(itemid)
    local ids = suitIdsMap[itemid]
    if ids ~= nil then
        return ids
    end
    ids = {}
    suitIdsMap[itemid] = ids
    local s1 = Table_Equip[itemid] and Table_Equip[itemid].SuitID
    for i = 1, #s1 do
        table.insert(ids, s1[i])
    end
    local surEquips = BagProxy.GetSurceEquipIds(itemid)
    for i = 1, #surEquips do
        local equipId = surEquips[i]
        local suitids = BagProxy.GetSuitIds(equipId)
        for i2 = 1, #suitids do
            if TableUtility.ArrayFindIndex(ids, suitids[i2]) == 0 then
                table.insert(ids, suitids[i2])
            end
        end
    end
    return ids
end

local suitEquipMap = {}

function BagProxy:MatchEquipSuitBySuitId(suitId)
    local suitData = Table_EquipSuit[suitId]
    if suitData == nil then
        return 0
    end
    local suitEquips = suitData.Suitid
    for i = 1, #suitEquips do
        suitEquipMap[ suitEquips[i] ] = 0
    end
    local items = self.roleEquip:GetItems()
    for i = 1, #items do
        local itemid = items[i].staticData.id
        local find = false
        if suitEquipMap[itemid] then
            find = true
            suitEquipMap[itemid] = suitEquipMap[itemid] + 1
        end
        if not find then
            local surEquips = BagProxy.GetSurceEquipIds(itemid)
            for j = 1, #surEquips do
                local surId = surEquips[j]
                if suitEquipMap[surId] then
                    suitEquipMap[surId] = suitEquipMap[surId] + 1
                    break
                end
            end
        end
    end
    local items2 = self.shadowBagData:GetItems()
    for i = 1, #items2 do
        local itemid = items2[i].staticData.id
        local find = false
        if suitEquipMap[itemid] then
            find = true
            suitEquipMap[itemid] = suitEquipMap[itemid] + 1
        end
        if not find then
            local surEquips = BagProxy.GetSurceEquipIds(itemid)
            for j = 1, #surEquips do
                local surId = surEquips[j]
                if suitEquipMap[surId] then
                    suitEquipMap[surId] = suitEquipMap[surId] + 1
                    break
                end
            end
        end
    end
    local matchCount = 0
    for k, v in pairs(suitEquipMap) do
        if 0 < v then
            matchCount = matchCount + 1
        end
    end
    TableUtility.TableClear(suitEquipMap)
    return matchCount
end

local initUnlockSpace = nil

function BagProxy:GetBagUnlockSpaceData()
    if not initUnlockSpace then
        initUnlockSpace = true
        self.unloceSpaceLvs = {}
        for id, data in pairs(Table_UnlockSpace) do
            table.insert(self.unloceSpaceLvs, data.id)
        end
        table.sort(self.unloceSpaceLvs,
            function(ida, idb)
                return ida < idb
            end)
    end
    local mylv = MyselfProxy.Instance:RoleLevel()
    local index = 0
    for i = 1, #self.unloceSpaceLvs do
        if mylv < self.unloceSpaceLvs[i] then
            index = i
            break
        end
    end
    return Table_UnlockSpace[ self.unloceSpaceLvs[index] ]
end

function BagProxy:CheckItemCanMakeByComposeID(composeID, checkBagType)
    local composeData = Table_Compose[composeID]
    if not composeData then
        return false
    end
    local tbItem = Table_Item
    local bagtype = self:Get_PackageMaterialCheck_BagTypes(checkBagType)
    local costItems = composeData.BeCostItem
    local singleCostItem, itemData, matItemDatas, matExistNum = nil
    for i = 1, #costItems do
        singleCostItem = costItems[i]
        itemData = tbItem[singleCostItem.id]
        if not (not itemData or itemData.Type == 50) then
            matItemDatas = self:GetMaterialItems_ByItemId(singleCostItem.id, bagtype)
            matExistNum = 0
            if matItemDatas then
                for j = 1, #matItemDatas do
                    matExistNum = matExistNum + matItemDatas[j].num
                end
            end
            if matExistNum < (singleCostItem.num or 0) then
                return false
            end
        end
    end
    return true
end

function BagProxy:GetMaterialItems_ByItemId(itemid, bagTypes, matchCall, matchCallParam)
    if bagTypes == nil then
        return self:GetItemsByStaticID(itemid)
    end
    local result = {}
    local mItems = nil
    for i = 1, #bagTypes do
        mItems = self:GetItemsByStaticID(itemid, bagTypes[i])
        if mItems then
            for j = 1, #mItems do
                if matchCall then
                    matchCall(matchCallParam, mItems[j])
                end
                table.insert(result, mItems[j])
            end
        end
    end
    return result
end

local upgrade_checkbagtypes_map = nil

function BagProxy:RefreshUpgradeCheckInfo(bagData)
    if bagData == nil then
        return
    end
    if upgrade_checkbagtypes_map == nil then
        upgrade_checkbagtypes_map = {}
        local upgradeCheckTypes = EquipInfo.GetEquipCheckTypes()
        for i = 1, #upgradeCheckTypes do
            upgrade_checkbagtypes_map[ upgradeCheckTypes[i] ] = 1
        end
    end
    if upgrade_checkbagtypes_map[bagData.type] == nil then
        return
    end
    local bagData2, bagTab, items = nil
    for bagType, v in pairs(self.EquipUpgrade_RefreshBagType) do
        bagData2 = self.bagMap[bagType]
        local tab = bagData2:GetTab(GameConfig.ItemPage[1])
        bagTab = tab or bagData2.wholeTab
        items = bagTab:GetItems()
        for j = 1, #items do
            if items[j].equipInfo then
                items[j].equipInfo:SetUpgradeCheckDirty()
            end
        end
    end
end

BagProxy.MaterialCheckBag_Type = {
    Produce = "produce",
    Upgrade = "upgrade",
    Equipexchange = "equipexchange",
    Exchange = "exchange",
    Refine = "refine",
    Repair = "repair",
    Enchant = "enchant",
    Guilddonate = "guilddonate",
    Restore = "restore",
    Shop = "shop",
    adventureProduce = "adventureProduce",
    Furniture = "furniture"
}

function BagProxy:Get_PackageMaterialCheck_BagTypes(key)
    local packageMaterialCheck = GameConfig.PackageMaterialCheck
    if packageMaterialCheck == nil then
        return
    end
    if packageMaterialCheck[key] == nil then
        return packageMaterialCheck.default
    else
        return packageMaterialCheck[key]
    end
end

function BagProxy:GetMarryInviteLetters()
    local result = {}
    local mainBag = self:GetBagByType(BagProxy.BagType.MainBag)
    local items = mainBag:GetItems()
    for i = 1, #items do
        if items[i]:IsMarryInviteLetter() then
            table.insert(result, items[i])
        end
    end
    return result
end

function BagProxy:NeedShowEnchantTip()
    FunctionUnLockFunc.Me():CheckCanOpenByPanelId(305, withTip, unlockType)
end

local t_srched = {}

function BagProxy:CollectQuickStorageItems(ref_recv, bagType)
    if ref_recv == nil then
        error("ref_recv is nil")
    end
    local items = self.personalRepositoryBag:GetItems()
    if items == nil then
        return
    end
    for i = 1, #items do
        local sid = items[i].staticData.id
        if items[i]:CanStack() and t_srched[sid] == nil then
            t_srched[sid] = 1
            local bitems = self:GetItemsByStaticID(sid, bagType)
            if bitems then
                for k, bitem in pairs(bitems) do
                    if bitem:CanStack() then
                        table.insert(ref_recv, bitem)
                    end
                end
            end
        end
    end
    TableUtility.TableClear(t_srched)
end

function BagProxy:CollectQuickSaleItems(ref_recv, bagType)
    if ref_recv == nil then
        error("ref_recv is nil")
    end
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local bagData = self.bagMap[bagType]
    if bagData == nil then
        return
    end
    local items = bagData:GetItems()
    if items == nil then
        return
    end
    local item, sData = nil
    for i = 1, #items do
        item = items[i]
        if self:CanQuickSell(item) then
            table.insert(ref_recv, item)
        end
    end
end

function BagProxy:CheckExistItems()
    if self.existItems then
        TableUtility.ArrayClear(self.existItems)
    else
        self.existItems = {}
    end
    local checkItems = GameConfig.AdventureExist or {}
    for i = 1, #checkItems do
        local packages = GameConfig.PackageMaterialCheck.Exist
        local count = 0 + BagProxy.Instance:GetItemNumByStaticID(checkItems[i], packages)
            + BagProxy.Instance.roleEquip:GetEquipedItemNum(checkItems[i])
        self.existItems[ checkItems[i] ] = 0 < count
    end
end

function BagProxy:CanQuickSell(item)
    if item == nil then
        return false
    end
    local sData = item.staticData
    if nil ~= Game.Config_EggPet[sData.id] then
        return false
    end
    if not ItemFun.canQuickSell(sData.id) then
        return false
    end
    if self:CheckIsFavorite(item) then
        return false
    end
    if item.equipInfo ~= nil and item.equipInfo.damage then
        return false
    end
    if item.equipInfo ~= nil and 5 <= item.equipInfo.refinelv then
        return false
    end
    local equipedCards = item.equipedCardInfo
    if equipedCards ~= nil and type(item.cardSlotNum) == "number" then
        for i = 1, item.cardSlotNum do
            if equipedCards[i] then
                return false
            end
        end
    end
    if item.equipInfo ~= nil and 0 < item.equipInfo.strengthlv then
        return false
    end
    local enchantInfo = item.enchantInfo
    local enchantAttrs = enchantInfo and enchantInfo:GetEnchantAttrs()
    return not enchantAttrs or not (0 < #enchantAttrs)
end

function BagProxy:GetFavoriteItemDatas()
    self.favoriteItemDatas = self.favoriteItemDatas or {}
    if next(self.favoriteItemDatas) then
        TableUtility.TableClear(self.favoriteItemDatas)
    end
    local allItemDatas = self.bagData:GetItems()
    local data = nil
    for i = 1, #allItemDatas do
        data = allItemDatas[i]
        if self:CheckIsFavorite(data) then
            TableUtility.ArrayPushBack(self.favoriteItemDatas, data)
        end
    end
    return self.favoriteItemDatas
end

function BagProxy:TryNegateFavoriteOfItem(itemData, packType)
    if not BagProxy.CheckIfCanDoFavoriteActions(itemData) then
        return
    end
    local wasFavorite = itemData.isFavorite
    local arr = ReusableTable.CreateArray()
    arr[1] = itemData.id
    if wasFavorite then
        self:CallDelFavoriteItems(arr, packType)
    else
        self:CallAddFavoriteItems(arr, packType)
    end
    ReusableTable.DestroyAndClearArray(arr)
end

local function findPackType(guid, bagMap)
    if not guid or not bagMap then
        return
    end
    local item = nil
    for bagType, bagData in pairs(bagMap) do
        item = bagData:GetItemByGuid(guid)
        if item then
            return bagType
        end
    end
end

local function callFavoriteItemAction(t, guids, packType, bagMap)
    if packType or not bagMap then
        ServiceItemProxy.Instance:CallFavoriteItemActionItemCmd(t, guids, packType)
        return
    end
    packType = findPackType(guids and guids[1], bagMap)
    ServiceItemProxy.Instance:CallFavoriteItemActionItemCmd(t, guids, packType)
end

function BagProxy:CallAddFavoriteItems(itemIds, packType)
    callFavoriteItemAction(SceneItem_pb.EFAVORITEACTION_ADD, itemIds, packType, self.bagMap)
end

function BagProxy:CallDelFavoriteItems(itemIds, packType)
    callFavoriteItemAction(SceneItem_pb.EFAVORITEACTION_DEL, itemIds, packType, self.bagMap)
end

function BagProxy:CheckIsFavorite(itemData, bagTypesToCheck)
    if not BagProxy.CheckIfCanDoFavoriteActions(itemData) then
        return false
    end
    if itemData.isFavorite or not bagTypesToCheck then
        return itemData.isFavorite
    end
    local typeOfParam, itemInBag = type(bagTypesToCheck)
    if typeOfParam ~= "table" or not next(bagTypesToCheck) then
        if typeOfParam == "number" then
            itemInBag = self:GetItemByGuid(itemData.id, bagTypesToCheck)
        end
    else
        for i = 1, #bagTypesToCheck do
            itemInBag = self:GetItemByGuid(itemData.id, bagTypesToCheck[i])
            if itemInBag then
                break
            end
        end
    end
    if itemInBag then
        return itemInBag.isFavorite
    else
        return itemData.isFavorite
    end
end

function BagProxy:CheckIfFavoriteCanBeMaterial(itemData, bagTypesToCheck)
    if self:CheckIsFavorite(itemData, bagTypesToCheck) then
        return not ItemFun.favoriteCheck(2, itemData.staticData.id, itemData.staticData.Type)
    else
        return nil
    end
end

function BagProxy.CheckIfCanDoFavoriteActions(itemData)
    if not itemData then
        return false
    end
    if itemData.staticData and itemData.staticData.Type == 65 then
        return false
    end
    return not GemProxy.CheckIsAttrExpStone(itemData)
end

function BagProxy:SaveBattleTimeItem(itemData, count)
    self.battletimeItem = itemData
    self.battletimeItemCount = tonumber(count) or 1
end

function BagProxy:GetBattleTimeItem()
    return self.battletimeItem
end

function BagProxy:GetBattleTimeItemCount()
    return self.battletimeItemCount or 1
end

function BagProxy:GetMountPets()
    local items = self.petBagData:GetItems()
    local pets = {}
    for i = 1, #items do
        if items[i].petEggInfo and items[i].petEggInfo:PetMountCanEquip() then
            pets[#pets + 1] = items[i]
        end
    end
    return pets
end

function BagProxy:CheckPetBagIsFull()
    return self.petBagData:IsFull()
end

function BagProxy:GetMountPetsID()
    local mountPets = self:GetMountPets()
    local ids = {}
    for i = 1, #mountPets do
        ids[#ids + 1] = mountPets[i].id
    end
    return ids
end

local function baseSortWalletFunc(lId, rId, lSort, rSort)
    if lSort == rSort then
        return lId < rId
    else
        return lSort < rSort
    end
end

local function SortWalletFunc(l, r)
    local lNew = l:IsNew()
    local rNew = r:IsNew()
    local walletCfg = Game.Config_Wallet
    local lSortId = walletCfg[l.staticData.id].Sort
    local RSortId = walletCfg[r.staticData.id].Sort
    local lId = walletCfg[l.staticData.id].id
    local rId = walletCfg[r.staticData.id].id
    if lNew and rNew then
        return baseSortWalletFunc(lId, rId, lSortId, RSortId)
    end
    if lNew or rNew then
        return lNew
    end
    if lNew ~= false or rNew ~= false then
        return baseSortWalletFunc(lId, rId, lSortId, RSortId)
    else
        return baseSortWalletFunc(lId, rId, lSortId, RSortId)
    end
end

function BagProxy:GetwalletBagData(type, isWallet, filter)
    local datas = self.walletBagData.wholeTab:GetItems()
    local result = {}
    local walletCfg = Game.Config_Wallet
    for i = 1, #datas do
        local isaccount = datas[i]:IsWalletAccountItem()
        local isRole = not isaccount
        local canAdd = true
        if filter == 1 then
            canAdd = true
        elseif filter == 2 then
            canAdd = isaccount
        else
            canAdd = isRole
        end
        if canAdd
            and datas[i].staticData
            and datas[i].staticData.id
            and walletCfg[datas[i].staticData.id].Type == type then
            datas[i].isWallet = isWallet
            result[#result + 1] = datas[i]
        end
    end
    table.sort(result,
        function(l, r)
            return SortWalletFunc(l, r)
        end)
    return result
end

function BagProxy:InitMoneyItem()
    if not Table_Wallet then
        return
    end
    if not self.bindItem and GameConfig.BindItem then
        self.bindItem = {}
        for _, v in pairs(GameConfig.BindItem) do
            self.bindItem[#self.bindItem + 1] = v
        end
    end
    self.moneyItems = {}
    for k, v in pairs(Table_Wallet) do
        local item = nil
        if v.Type == 1 and 0 == TableUtility.ArrayFindIndex(self.bindItem, v.ItemID) then
            item = ItemData.new("wallet", v.ItemID)
            local bindValue = 0
            local uName = GameConfig.Wallet.MoneyRef[v.ItemID]
            local BindItem = GameConfig.BindItem[v.ItemID]
            local bindName = nil
            if BindItem then
                bindName = GameConfig.Wallet.MoneyRef[BindItem]
                if bindName then
                    local result = Game.Myself.data.userdata:Get(bindName)
                    bindValue = result or 0
                end
            end
            local value
            if uName then
                local dnum = Game.Myself.data.userdata:Get(uName) or 0
                if bindValue then
                    local num = bindValue + dnum
                    value = num or dnum
                else
                    value = dnum
                end
            else
                local walletNum = self:GetItemNumByStaticID(v.ItemID, BagProxy.BagType.Wallet)
                if BindItem then
                    value = walletNum + self:GetItemNumByStaticID(BindItem, BagProxy.BagType.Wallet)
                else
                    value = walletNum
                end
            end
            item:SetItemNum(value)
            local keepDisplay = v.KeepDisplay == 1
            if BranchMgr.IsNOKR() and v.ItemID == 111 and value <= 0 then
                keepDisplay = false
            end
            if keepDisplay or 0 < value then
                self.moneyItems[#self.moneyItems + 1] = item
            end
        end
    end
    local debts = MyselfProxy.Instance:GetDebts()
    for i = 1, #debts do
        local item = ItemData.new("wallet", debts[i].id)
        item:SetItemNum(-debts[i].num)
        item.debtType = debts[i].type
        self.moneyItems[#self.moneyItems + 1] = item
    end
end

local function staticEquipRandomEffectsSortFunc(l, r)
    return l.id < r.id
end

function BagProxy:GetStaticEquipRandomEffectData(staticId)
    if self.staticRandomEffectMap then
        return self.staticRandomEffectMap[staticId]
    end
    self.staticRandomEffectMap = {}
    do
        local list = nil
        for _, d in pairs(Table_EquipEffect) do
            local staticRandomEffectMap = self.staticRandomEffectMap[d.EquipID]
            list = staticRandomEffectMap or {}
            TableUtility.ArrayPushBack(list, d)
            self.staticRandomEffectMap[d.EquipID] = list
        end
        for _, effects in pairs(self.staticRandomEffectMap) do
            table.sort(effects, staticEquipRandomEffectsSortFunc)
        end
    end
    return self.staticRandomEffectMap[staticId]
end

function BagProxy:GetEquipsByItemData(itemData, bagType)
    local staticID = itemData.staticData.id
    if not bagType then
        bagType = BagProxy.BagType.MainBag
    end
    local allItems = self:GetItemsByStaticID(staticID, bagType)
    if not allItems then
        redlog("没有装备", staticID)
        return
    end
    local cardNum = itemData:GetEquipedCardNum()
    local cardInfos = itemData.equipedCardInfo
    local enchantInfo = itemData.enchantInfo
    local equipInfo = itemData.equipInfo
    local matchList = {}
    for i = 1, #allItems do
        local singleItem = allItems[i]
        local cardMatch, enchantMatch, refineMatch = nil
        if singleItem:GetEquipedCardNum() == cardNum then
            if 0 < cardNum then
                local cards = singleItem.equipedCardInfo
                local allMatch = true
                for i2 = 1, cardNum do
                    if cards[i2].staticData.id ~= cardInfos[i2].staticData.id then
                        allMatch = false
                        redlog("卡片不符合")
                        break
                    end
                end
                cardMatch = allMatch
            else
                cardMatch = true
            end
        end
        if enchantInfo == nil or singleItem.enchantInfo == nil then
            if enchantInfo == nil and singleItem.enchantInfo == nil then
                enchantMatch = true
            end
        elseif enchantInfo:GetAttriStr() == singleItem.enchantInfo:GetAttriStr()
            and enchantInfo:GetCombineEffectStr() == singleItem.enchantInfo:GetCombineEffectStr() then
            enchantMatch = true
        end
        if equipInfo.refinelv == singleItem.equipInfo.refinelv then
            refineMatch = true
        end
        if cardMatch and enchantMatch and refineMatch then
            table.insert(matchList, singleItem)
        end
    end
    return matchList
end

function BagProxy:UpdateGemBagExp(value)
    helplog("--------------------------------符文袋经验同步 ", value)
    self.gemBagExp = value
end

local _packageCheck = nil

function BagProxy:GetTotalGemExp()
    _packageCheck = _packageCheck or GameConfig.PackageMaterialCheck.gem_bag
    local myRuneExp = 0
    local gemBagData = self:GetBagByType(BagProxy.BagType.AttributeGem)
    if gemBagData then
        local items = gemBagData:GetItems()
        for i = 1, #items do
            local gemAttrData
            if GemProxy.CheckIsAttrExpStone(items[i]) then
                gemAttrData = false
            else
                gemAttrData = items[i].gemAttrData
            end
            if gemAttrData then
                myRuneExp = myRuneExp + gemAttrData:GetTotalExp() * items[i].num
            end
        end
    end
    local gemBagExp = self.gemBagExp or 0
    return myRuneExp + gemBagExp
end

function BagProxy:GetTotalEquipRefineLvBySites(pack, sites)
    local totalRefineLv = 0
    local bagMap = nil
    if pack == 2 then
        bagMap = self.roleEquip
    else
        if pack ~= 20 then
            return
        end
        bagMap = self.shadowBagData
    end
    for i = 1, #sites do
        local itemData = self.roleEquip:GetEquipBySite(sites[i])
        if itemData and itemData.equipInfo then
            local refineLv = itemData.equipInfo.refinelv or 0
            totalRefineLv = totalRefineLv + refineLv
        end
    end
    return totalRefineLv
end

function BagProxy:GetEquipBySite(site)
    if self.roleEquip then
        return self.roleEquip:GetEquipBySite(site)
    else
        return
    end
end

function BagProxy:SetLastOperEquip(guid)
    self.operEquipGuid = guid
end

function BagProxy:GetLastOperEquip()
    return self.operEquipGuid
end

function BagProxy:SetEquipIntegrateIndex(index)
    self.operTogIndex = index
end

function BagProxy:GetEquipIntegrateIndex()
    return self.operTogIndex
end

function BagProxy:GetTotalEquipMemoryLevels()
    local memoryLevels = {}
    local items = self.roleEquip:GetItems()
    if items and 0 < #items then
        for i = 1, #items do
            local memoryData = items[i].equipMemoryData
            if memoryData then
                local attrs = memoryData.memoryAttrs
                for j = 1, #attrs do
                    if not memoryLevels[attrs[j].id] then
                        memoryLevels[attrs[j].id] = { levels = {} }
                    end
                    table.insert(memoryLevels[attrs[j].id].levels, attrs[j].level)
                    if 3 <= attrs[j].level and attrs[j].wax_level and 0 < attrs[j].wax_level then
                        if memoryLevels[attrs[j].id].wax_level then
                            memoryLevels[attrs[j].id].wax_level = memoryLevels[attrs[j].id].wax_level
                                + 1
                        else
                            memoryLevels[attrs[j].id].wax_level = 1
                        end
                    end
                end
            end
        end
    end
    for _id, _info in pairs(memoryLevels) do
        local _levels = _info.levels
        table.sort(_levels,
            function(l, r)
                return r < l
            end)
    end
    return memoryLevels
end

function BagProxy:SetMemoryAutoDecomposeOption(data)
    self.memoryAutoDecomposeOption = {}
    local qualities = data.quality
    if qualities and 0 < #qualities then
        TableUtility.ArrayShallowCopy(self.memoryAutoDecomposeOption, qualities)
    end
end

function BagProxy:GetMemoryAutoDecomposeOption()
    return self.memoryAutoDecomposeOption
end

function BagProxy:GetSpecialFashionDatas()
    if self.specialFashionBagData then
        return
    else
        return
    end
end

return BagProxy
