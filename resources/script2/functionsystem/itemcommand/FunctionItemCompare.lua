-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/ItemCommand/FunctionItemCompare.txt

FunctionItemCompare = class("FunctionItemCompare")

function FunctionItemCompare.Me()
    if nil == FunctionItemCompare.me then
        FunctionItemCompare.me = FunctionItemCompare.new()
    end
    return FunctionItemCompare.me
end

function FunctionItemCompare:ctor()

end

function FunctionItemCompare:TryRemove(item)
    if not item then
        return
    end
    if item:IsFashion() then
        if QuickUseProxy.Instance:RemoveNeverEquipedFashion(item.staticData.id,
            item:IsNew() == false) then
            return true
        else
            return
        end
    end
    if item:IsEquip() then
        if not item.equipInfo:CanUseByProfess(MyselfProxy.Instance:GetMyProfession())
            or not QuickUseProxy.Instance:RemoveBetterEquip(item) then
            return
        else
            return true
        end
    end
    if item:IsHomeMatetial() then
        if QuickUseProxy.Instance:RemoveItemUse(item) then
            return true
        else
            return
        end
    end
    local useConfig = Table_UseItem[item.staticData.id]
    if not useConfig
        or not useConfig.AlertMode
        or useConfig.AlertMode ~= 1
        or not QuickUseProxy.Instance:RemoveItemUse(item) then
        return
    else
        return true
    end
end

function FunctionItemCompare:CompareItem(item, myselfLV)
    if not item or not item.staticData then
        errorLog("try to compare a nil item")
        return false
    end
    local useConfig = Table_UseItem[item.staticData.id]
    if not useConfig or not useConfig.AlertMode then
        if item:IsHomeMatetial() then
            if item.tempHint
                and not AdventureDataProxy.Instance:IsFurnitureUnlock(item.staticData.id, true) then
                return QuickUseProxy.Instance:AddItemUse(item)
            end
        elseif item:IsHint() then
            if not myselfLV then
                myselfLV = MyselfProxy.Instance:RoleLevel()
            end
            local level = item.staticData.Level or 0
            if level <= myselfLV then
                if item:IsEquip() then
                    if item:CanEquip()
                        and self:CompareEquip(item, MyselfProxy.Instance:GetMyProfession()) then
                        return true
                    end
                elseif item.staticData.UseMode ~= nil then
                    return QuickUseProxy.Instance:AddItemUse(item)
                end
            end
        end
    elseif useConfig.AlertMode == 1 then
        if not myselfLV then
            myselfLV = MyselfProxy.Instance:RoleLevel()
        end
        local level = item.staticData.Level or 0
        if (useConfig.Alert_LimitLevel == nil or myselfLV <= useConfig.Alert_LimitLevel)
            and item.tempHint
            and level <= myselfLV
            and QuickUseProxy.Instance:AddItemUse(item) then
            return true
        end
    end
    return false
end

function FunctionItemCompare:CompareEquip(item, profess, equipItems)
    if not equipItems then
        equipItems = BagProxy.Instance:GetRoleEquipBag().siteMap
    end
    if not profess then
        profess = MyselfProxy.Instance:GetMyProfession()
    end
    if not item.equipInfo:CanUseByProfess(profess) then
        return false
    end
    local sites = item.equipInfo:GetEquipSite()
    local better = false
    local site = nil
    for i = 1, #sites do
        local equipedPart = equipItems[ sites[i] ]
        if item:NewCompareTo(equipedPart) then
            better = true
            site = sites[i]
            break
        end
    end
    return not (not better or not QuickUseProxy.Instance:AddBetterEquip(item, site))
end

function FunctionItemCompare:CompareItems(items)
    self.myselfLV = MyselfProxy.Instance:RoleLevel()
    local dirty = false
    if not items or type(items) ~= "table" then
        errorLog("try to compare nil items")
        return
    end
    for i = 1, #items do
        if self:CompareItem(items[i], self.myselfLV) then
            dirty = true
        end
    end
    if dirty then
        GameFacade.Instance:sendNotification(ItemEvent.BetterEquipAdd)
    end
end

function FunctionItemCompare:SetHint(item)
    if not item or not item.staticData then
        return
    end
    do
        local staticID = item.staticData.id
        ServiceItemProxy.Instance:CallHintNtf(staticID)
        local items = BagProxy.Instance:GetItemsByStaticID(staticID)
        if not items then
            return
        end
        for i = 1, #items do
            items[i].isHint = false
        end
    end
end

function FunctionItemCompare:TryCompare()
    local bag = BagProxy.Instance:GetMainBag()
    self:CompareItems(bag:GetItems())
end
