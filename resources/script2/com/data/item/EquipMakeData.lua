-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Item/EquipMakeData.txt

EquipMakeData = class("EquipMakeData")

function EquipMakeData:ctor(composeId)
    self:Init()
    self:SetData(composeId)
end

function EquipMakeData:Init()
    self.isChoose = false
end

function EquipMakeData:SetData(composeId)
    self.composeId = composeId
    local table_compose = EquipMakeProxy.Instance:GetComposeTable()
    local composeData = table_compose[composeId]
    if not composeData then
        self:_SetSortId()
        return
    end
    do
        local id = composeData.Product.id
        self.itemData = ItemData.new(id, id)
        self.itemData:SetItemNum(composeData.Product.num or 1)
        self.itemData.composeId = composeId
        self.composeStaticData = composeData
        self:_SetSortId()
    end
end

function EquipMakeData:_SetSortId()
    if self:IsLock() then
        self.sortId = 3
    elseif self.itemData:CanEquip() then
        self.sortId = 1
    else
        self.sortId = 2
    end
end

function EquipMakeData:SetChoose(isChoose)
    self.isChoose = isChoose
end

function EquipMakeData:IsLock()
    local composeData = self.composeStaticData
    return not (not composeData.MenuID or FunctionUnLockFunc.Me():CheckCanOpen(composeData.MenuID))
end

function EquipMakeData:GetMenuSysId()
    local menuId = self.composeStaticData and self.composeStaticData.MenuID or nil
    if not menuId or not Table_Menu[menuId] then
        return nil
    end
    local menuData2 = menuData
    if not menuData2 then
        return menuData2
    end
    return menuData.sysMsg and menuData.sysMsg.id
end

function EquipMakeData:IsChoose()
    return self.isChoose
end
