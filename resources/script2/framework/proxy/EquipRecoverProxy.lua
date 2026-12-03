-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/EquipRecoverProxy.txt

EquipRecoverProxy = class("EquipRecoverProxy", pm.Proxy)
EquipRecoverProxy.Instance = nil
EquipRecoverProxy.NAME = "EquipRecoverProxy"
EquipRecoverProxy.RecoverType = {
    Card = "Card",
    EmptyCard = "EmptyCard",
    EmptyEnchant = "EmptyEnchant",
    Enchant = "Enchant",
    Upgrade = "Upgrade",
    EmptyUpgrade = "EmptyUpgrade",
    Quench = "Quench",
    EmptyQuench = "EmptyQuench",
    Refine = "Refine",
    EmptyRefine = "EmptyRefine",
    EquipMemory = "EquipMemory"
}
local packageCheck = GameConfig.PackageMaterialCheck
if packageCheck then
    packageCheck = GameConfig.PackageMaterialCheck.restore
end

function EquipRecoverProxy:ctor(proxyName, data)
    self.proxyName = proxyName or EquipRecoverProxy.NAME
    if EquipRecoverProxy.Instance == nil then
        EquipRecoverProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function EquipRecoverProxy:Init()
    self.recoverList = {}
    self.recoverToggleList = {}
end

function EquipRecoverProxy:GetRecoverEquips()
    local _BagProxy = BagProxy.Instance
    TableUtility.ArrayClear(self.recoverList)
    for i = 1, #packageCheck do
        local items = ((_BagProxy:GetBagByType(packageCheck[i]))):GetItems()
        for j = 1, #items do
            local equip = items[j]
            if equip and equip.equipInfo and EquipRecoverProxy.IsEquipNeedRecover(equip) then
                TableUtility.ArrayPushBack(self.recoverList, equip)
            end
        end
    end
    return self.recoverList
end

function EquipRecoverProxy:GetMagicStoneRecover()
    TableUtility.ArrayClear(self.recoverList)
    local equipDatas = BagProxy.Instance:GetBagEquipItems()
    for i = 1, #equipDatas do
        local equip = equipDatas[i]
        if equip and EquipRecoverProxy.IsEquipNeedMagicStoneRecover(equip) then
            TableUtility.ArrayPushBack(self.recoverList, equip)
        end
    end
    return self.recoverList
end

function EquipRecoverProxy.IsEquipNeedRecover(itemData)
    local equipInfo = itemData.equipInfo
    if equipInfo and 0 < equipInfo.strengthlv then
        return true
    end
    if equipInfo and 0 < equipInfo.strengthlv2 then
        return true
    end
    if itemData:HasEquipedCard() then
        return true
    end
    if itemData.enchantInfo and 0 < #itemData.enchantInfo:GetEnchantAttrs() then
        return true
    end
    if equipInfo and 0 < equipInfo.equiplv and not ItemUtil.IsGVGSeasonEquip(itemData.staticData.id) then
        return true
    end
    if equipInfo and equipInfo.quench_per and 0 < equipInfo.quench_per then
        return true
    end
    return itemData.equipMemoryData and true or false
end

function EquipRecoverProxy.IsEquipNeedMagicStoneRecover(itemData)
    local equipInfo = itemData.equipInfo
    return 0 < itemData:GetEquipedCardNum()
end

local function HideUpgradePredicate(item)
    return not (not item or not item.equipInfo or not item.equipInfo:IsNextGen())
end

local function HideQuenchPredicate(item)
    if FunctionUnLockFunc.CheckForbiddenByFuncState("recover_shadow_equip_forbidden") then
        return true
    end
    return not item or not item.equipInfo or not item.equipInfo:CanQuench_ByStaticData()
end

local function HideRefineRecover(item)
    if not GameConfig.EquipRecover.Refine then
        return true
    end
    if not item or not item.equipInfo or not item.equipInfo.refinelv then
        return true
    end
    return item.equipInfo.refinelv == 0
end

local function HideEquipMemoryRecover(item)
    if not GameConfig.EquipRecover.Memory then
        return true
    end
    if not item or not item.equipMemoryData then
        return
    else
        return false
    end
end

function EquipRecoverProxy:GetRecoverToggle(item)
    TableUtility.ArrayClear(self.recoverToggleList)
    for i = 1, 2 do
        if not item or not item.equipedCardInfo or not item.equipedCardInfo[i] then
            TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.EmptyCard)
        else
            TableUtility.ArrayPushBack(self.recoverToggleList, item.equipedCardInfo[i])
        end
    end
    if not item or not item.enchantInfo or not (0 < #item.enchantInfo:GetEnchantAttrs()) then
        TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.EmptyEnchant)
    else
        TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.Enchant)
    end
    if not HideUpgradePredicate(item) then
        if not item or not item.equipInfo or not (0 < item.equipInfo.equiplv) then
            TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.EmptyUpgrade)
        else
            TableUtility.ArrayPushBack(self.recoverToggleList, item.equipInfo.equiplv)
        end
    end
    if not HideQuenchPredicate(item) then
        if not item
            or not item.equipInfo
            or not item.equipInfo.quench_per
            or not (0 < item.equipInfo.quench_per) then
            TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.EmptyQuench)
        else
            TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.Quench)
        end
    end
    if not HideRefineRecover(item) then
        TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.Refine)
    end
    return self.recoverToggleList
end

function EquipRecoverProxy:GetMagicStoneRecoverToggle(item)
    TableUtility.ArrayClear(self.recoverToggleList)
    for i = 1, 2 do
        if not item or not item.equipedCardInfo or not item.equipedCardInfo[i] then
            TableUtility.ArrayPushBack(self.recoverToggleList, self.RecoverType.EmptyCard)
        else
            TableUtility.ArrayPushBack(self.recoverToggleList, item.equipedCardInfo[i])
        end
    end
    return self.recoverToggleList
end

function EquipRecoverProxy:SetCurrency(currency)
    self.currency = currency
end

function EquipRecoverProxy:GetCurrency()
    return self.currency or GameConfig.MoneyId.Zeny
end
