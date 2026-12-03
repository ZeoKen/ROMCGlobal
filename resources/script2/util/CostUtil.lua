-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/CostUtil.txt

CostUtil = {}

function CostUtil.CheckComposeItems(id, page)
    local compose = Table_Compose[id]
    if compose then
        return CostUtil.CheckItems(compose.BeCostItem, page)
    else
        return false
    end
end

function CostUtil.CheckComposeItemsInEquip(id)
    return CostUtil.CheckComposeItems(id, GameConfig.ItemPage[2])
end

function CostUtil.CheckComposeItemsInUse(id)
    return CostUtil.CheckComposeItems(id, GameConfig.ItemPage[1])
end

function CostUtil.CheckItems(items, page)
    local itemIDs = {}
    for i = 1, #items do
        itemIDs[#itemIDs + 1] = items[i].id
    end
    local numMap = BagProxy.Instance:GetItemNumByStaticIDs(itemIDs, page)
    local enough = true
    for k, v in pairs(items) do
        if numMap[v.id] < v.num then
            enough = false
        end
    end
    return enough, numMap
end

function CostUtil.CheckROB(num, checkValue)
    if not checkValue then
        checkValue = MyselfProxy.Instance:GetROB()
    end
    return num <= checkValue, num, checkValue
end

function CostUtil.CheckComposeROB(id, checkValue)
    local num = Table_Compose[id].ROB
    return CostUtil.CheckROB(num, checkValue)
end

function CostUtil.CheckGold(num, checkValue)
    if not checkValue then
        checkValue = MyselfProxy.Instance:GetGold()
    end
    return num <= checkValue, num, checkValue
end

function CostUtil.CheckComposeGold(id, checkValue)
    local num = Table_Compose[id].Gold
    return CostUtil.CheckGold(num, checkValue)
end

function CostUtil.CheckDiamond(num, checkValue)
    if not checkValue then
        checkValue = MyselfProxy.Instance:GetDiamond()
    end
    return num <= checkValue, num, checkValue
end

local miyinConfID = 5030

function CostUtil.CheckMiyin(num, checkValue)
    if not checkValue then
        checkValue = BagProxy.Instance:GetItemNumByStaticID(miyinConfID)
    end
    return num <= checkValue, num, checkValue
end

function CostUtil.CheckComposeDiamond(id, checkValue)
    local num = Table_Compose[id].Diamond
    return CostUtil.CheckDiamond(num, checkValue)
end

function CostUtil.CheckStrengthCost(site, level, checkValue)
    return CostUtil.CheckROB(CommonFun.calcEquipStrengthCost(site, level), checkValue)
end

function CostUtil.CheckMiyinStrengthCost_Zeny(site, level, checkValue)
    local need = ItemFun.calcStrengthCost(site, level)[100]
    return CostUtil.CheckROB(need, checkValue)
end

function CostUtil.CheckMiyinStrengthCost_Miyin(site, level, checkValue)
    local need = ItemFun.calcStrengthCost(site, level)[miyinConfID]
    return CostUtil.CheckMiyin(need, checkValue)
end
