-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EquipConvertView.txt

autoImport("EquipConvertShopItemCell")
autoImport("EquipConvertBuyItemCell")
autoImport("HappyShop")
EquipConvertView = class("EquipConvertView", HappyShop)
local shopIns = nil

function EquipConvertView:GetShowHideMode()
    return PanelShowHideMode.CreateAndDestroy
end

function EquipConvertView:InitBuyItemCell()
    if not shopIns then
        shopIns = HappyShopProxy.Instance
    end
    local go = self:LoadCellPfb("EquipConvertBuyItemCell")
    go.transform.localPosition = LuaGeometry.GetTempVector3(-185, 2)
    self.buyCell = EquipConvertBuyItemCell.new(go)
    self.buyCell.convertView = self
    self.CloseWhenClickOtherPlace = self.buyCell.closecomp
end

function EquipConvertView:InitShopInfo()
    self.itemContainer = self:FindGO("shop_itemContainer")
    local wrapConfig = {
        wrapObj = self.itemContainer,
        pfbNum = 6,
        cellName = "ShopItemCell",
        control = EquipConvertShopItemCell,
        dir = 1,
        disableDragIfFit = true
    }
    if self.itemWrapHelper then
        return
    end
    self.itemWrapHelper = WrapCellHelper.new(wrapConfig)
    self.itemWrapHelper:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
    self.itemWrapHelper:AddEventListener(HappyShopEvent.SelectIconSprite, self.HandleClickIconSprite,
        self)
    self.CloseWhenClickOtherPlace:AddTarget(self.itemContainer.transform)
end

function EquipConvertView:InitFilter()
    local filterPopObjName = "SkillProfessionFilterPop"
    self.filterPop = self:FindComponent(filterPopObjName, UIPopupList)
    if self.filterPop then
        EventDelegate.Add(self.filterPop.onChange,
            function()
                if self.filterPop.data == nil then
                    return
                end
                if self.curFilterData ~= self.filterPop.data then
                    self.curFilterData = self.filterPop.data
                    self:UpdateShopInfo(true)
                end
            end)
        self.filterPop.gameObject:SetActive(true)
        return
    end
    self.filterPop = self:FindComponent(filterPopObjName, UIScrollablePopupList)
    if self.filterPop then
        EventDelegate.Add(self.filterPop.onChange,
            function()
                if self.filterPop.data == nil then
                    return
                end
                if self.curFilterData ~= self.filterPop.data then
                    self.curFilterData = self.filterPop.data
                    self:UpdateShopInfo(true)
                end
            end)
        self.filterPop.gameObject:SetActive(true)
        return
    end
    LogUtility.WarningFormat("Cannot find filterPop of {0} with name {1}", self.__cname,
        filterPopObjName)
end

function EquipConvertView:RecvQueryShopConfig(note)
    self.curFilterData = nil
    EquipConvertView.super.RecvQueryShopConfig(self, note)
end

function EquipConvertView:RecvBuyShopItem(note)
    if not note.body.success then
        self:UpdateShopInfo()
        return
    end
    do
        local shopItemData = shopIns:GetShopItemDataByTypeId(note.body.id)
        self.boughtId = shopItemData:GetItemData().staticData.id
        self.boughtSnapshot = self.boughtSnapshot or {}
        self:MakeSnapshotByStaticId(self.boughtSnapshot, self.boughtId)
        self:UpdateShopInfo()
    end
end

function EquipConvertView:OnEnter()
    self:InitFilter()
    EquipConvertView.super.OnEnter(self)
    local viewData = self.viewdata.viewdata
    self.useRandomPreview = viewData and viewData.useRandomPreview
end

function EquipConvertView:OnExit()
    self.filterPop.gameObject:SetActive(false)
    EquipConvertView.super.OnExit(self)
end

function EquipConvertView:OnItemUpdate()
    EquipConvertView.super.OnItemUpdate(self)
    if self.boughtId then
        self:TryShowConvertResult()
    end
end

function EquipConvertView:TryShowConvertResult()
    local nowSnapshot = ReusableTable.CreateTable()
    self:MakeSnapshotByStaticId(nowSnapshot, self.boughtId)
    local item = nil
    for id, num in pairs(nowSnapshot) do
        if self.boughtSnapshot[id] ~= num then
            item = BagProxy.Instance:GetItemByGuid(id)
            break
        end
    end
    ReusableTable.DestroyAndClearTable(nowSnapshot)
    if not item then
        return
    end
    local equipInfo = item.equipInfo
    local attriMap = equipInfo and equipInfo:GetRandomEffectMap()
    if attriMap then
        local isMax = false
        if item and item.equipInfo and item.equipInfo.randomEffect then
            for k, v in pairs(item.equipInfo.randomEffect) do
                local equipeffectData = Table_EquipEffect[k]
                if equipeffectData and v == equipeffectData.AttrRate[#equipeffectData.AttrRate][1] then
                    isMax = true
                    break
                end
            end
        end
        if isMax then
            self:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.EquipConvertResultShareView, viewdata = item })
        else
            self:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.EquipConvertResultView, viewdata = item })
        end
        self.boughtId = nil
        return
    end
    LogUtility.WarningFormat("Cannot get random effect map of item by static id = {0}",
        item and item.staticData.id)
end

function EquipConvertView:ShowHappyItemTip(data)
    if not data.goodsID then
        return
    end
    local item = ((data:GetItemData())):Clone()
    if self.useRandomPreview then
        item.equipInfo.isFromShopButRandomPreview = true
    else
        item.equipInfo.isFromShop = true
    end
    self.tipData.itemdata = item
    self.tipData.ignoreBounds = { self.itemContainer }
    self:ShowItemTip(self.tipData, self.LeftStick)
end

function EquipConvertView:MakeSnapshotByStaticId(tab, sId)
    TableUtility.TableClear(tab)
    if not sId then
        return
    end
    local Exist = GameConfig.PackageMaterialCheck.Exist
    local items, id, num = nil
    for i = 1, #Exist do
        items = BagProxy.Instance:GetItemsByStaticID(sId, Exist[i])
        if items then
            for j = 1, #items do
                id, num = items[j].id, items[j].num
                tab[id] = (tab[id] or 0) + num
            end
        end
    end
end

function EquipConvertView:UpdateFilter(datas)
    self.filterPop:Clear()
    self.filterPop:AddItem(ShopInfoType.All, 0)
    local array = ReusableTable.CreateArray()
    local adventureLogGroupList, goodsId, itemType, group = ReusableTable.CreateArray()
    for i = 1, #datas do
        goodsId = self:GetGoodsIdByTypeId(datas[i])
        itemType = goodsId and Table_Item[goodsId] and Table_Item[goodsId].Type
        group = itemType and Table_ItemType[itemType].AdventureLogGroup
        if TableUtility.ArrayFindIndex(array, itemType) == 0 then
            TableUtility.ArrayPushBack(array, itemType)
            TableUtility.ArrayPushBack(adventureLogGroupList, group or false)
        end
    end
    local groupAddedMap = ReusableTable.CreateTable()
    for i = 1, #array do
        group = adventureLogGroupList[i]
        if not group or groupAddedMap[group] then
            if not group then
                self.filterPop:AddItem(Table_ItemType[ array[i] ].Name, array[i])
            end
        else
            self.filterPop:AddItem(Table_ItemTypeAdventureLog[group].Name, group)
            groupAddedMap[group] = true
        end
    end
    self.filterPop.value = ShopInfoType.All
    ReusableTable.DestroyAndClearTable(groupAddedMap)
    ReusableTable.DestroyAndClearArray(array)
    ReusableTable.DestroyAndClearArray(adventureLogGroupList)
end

function EquipConvertView:UpdateShopInfo(isReset)
    local datas = shopIns:GetShopItems()
    local wrap = self:GetWrapHelper()
    if datas then
        self:NeedUpdateSold(datas)
        if not self.curFilterData or not (0 < self.curFilterData) then
            self:UpdateFilter(datas)
        else
            local tbl = {}
            local item = nil
            for i = 1, #datas do
                item = self:GetGoodsIdByTypeId(datas[i])
                if item and Table_Item[item] then
                    local itemType = Table_Item[item].Type
                    local group = Table_ItemType[itemType].AdventureLogGroup
                    if group and group == self.curFilterData
                        or not group and itemType == self.curFilterData then
                        TableUtility.ArrayPushBack(tbl, datas[i])
                    end
                end
            end
            datas = tbl
        end
        wrap:UpdateInfo(datas)
        shopIns:SetSelectId(nil)
    end
    if isReset == true then
        wrap:ResetPosition()
    end
end

function EquipConvertView:GetGoodsIdByTypeId(id)
    local item = shopIns:GetShopItemDataByTypeId(id)
    return item and item.goodsID
end
