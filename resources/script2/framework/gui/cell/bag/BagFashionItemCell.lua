-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BagFashionItemCell.txt

autoImport("BagItemCell")
BagFashionItemCell = class("BagFashionItemCell", BagItemCell)

function BagFashionItemCell:Init()
    local bagItemCell = self:FindGO("Common_BagItemCell")
    if not bagItemCell then
        bagItemCell = self:LoadPreferb("cell/BagItemCell", self.gameObject)
        bagItemCell.name = "Common_BagItemCell"
    end
    BagFashionItemCell.super.Init(self)
    self:FindFashionObjs()
    self:AddClickEvent(bagItemCell,
        function()
            self:HandleBrowseRedtip()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
    self.empty:GetComponent(UISprite).depth = self.grey:GetComponent(UISprite).depth - 1
end

function BagFashionItemCell:FindFashionObjs()
    self.objInUse = self:FindGO("InUse")
    self.eye = self:FindComponent("Eye", UISprite)
end

function BagFashionItemCell:SetData(data)
    self.fashionItemData = data
    local isActive = type(data) == "table" or data == BagItemEmptyType.Empty
    if self.isActive ~= isActive then
        self.isActive = isActive
        self.gameObject:SetActive(isActive)
    end
    local SetData = BagFashionItemCell.super.SetData
    SetData(self, data and data.isAdventureItemData and data:Clone() or data)
    if not data or not data.IsMountPet or not data:IsMountPet() then
        if data and data.isAdventureItemData then
            local savedItems = data.savedItemDatas
            if 0 < #savedItems and savedItems[1]:IsMountPet() then
                IconManager:SetPetMountIcon(savedItems[1], self.icon)
            end
        end
    else
        IconManager:SetPetMountIcon(data, self.icon)
    end
    self:RefreshStatus()
    self:ActiveNewTag(false)
end

function BagFashionItemCell:RefreshStatus()
    local gameObject = self.eye.gameObject
    gameObject:SetActive(self.fashionItemData == BagItemEmptyType.Empty)
    if not self.fashionItemData
        or self.fashionItemData == BagItemEmptyType.Empty
        or self.fashionItemData == BagItemEmptyType.Grey then
        if self.isEquiped ~= false then
            self.objInUse:SetActive(false)
            self.isEquiped = false
        end
        if self.fashionItemData ~= BagItemEmptyType.Empty or not self.advFashion then
            return
        end
        self.eye.spriteName = self.isFashionHide and "bag_icon_hide" or "bag_icon_show"
        self.eye:MakePixelPerfect()
        IconManager:SetUIIcon(ItemTabType_MainBag_Icon[ItemNormalList.TabType.FashionPage][self.advFashion],
            self.icon)
        self.icon:MakePixelPerfect()
        self.item:SetActive(true)
        return
    end
    self.isEquiped = false
    if self.fashionItemData.isAdventureItemData then
        local savedItems = self.fashionItemData.savedItemDatas
        for i = 1, #savedItems do
            if PackageFashionPage.IsFashionItemEquiped(savedItems[i], self.advFashion) then
                self.isEquiped = true
                break
            end
        end
    elseif self.fashionItemData then
        self.isEquiped = PackageFashionPage.IsFashionItemEquiped(self.fashionItemData,
            self.advFashion)
    end
    local inUseShow = self.isEquiped and not self.isFashionHide
    self.objInUse:SetActive(inUseShow)
    if not inUseShow or not self.fashionItemData then
        return
    end
    do
        local itemId, itemType, equipSite, fashionBagItemId = nil
        if self.fashionItemData.isAdventureItemData then
            itemId = self.fashionItemData.staticId
            local savedItems = self.fashionItemData.savedItemDatas
            for i = 1, #savedItems do
                local singleItem = savedItems[i]
                if not (not singleItem or not singleItem.equipInfo) then
                    if singleItem.staticData then
                        itemType = singleItem.staticData.Type
                    end
                    local sites = singleItem.equipInfo:GetEquipSite()
                    for j = 1, #sites do
                        local comp = BagProxy.Instance.fashionEquipBag:GetEquipBySite(sites[j])
                        if comp and comp.staticData.id == singleItem.staticData.id then
                            equipSite = sites[j]
                            fashionBagItemId = comp.staticData.id
                            break
                        end
                    end
                    if equipSite then
                        break
                    end
                end
            end
        elseif self.fashionItemData.staticData then
            itemId = self.fashionItemData.staticData.id
            itemType = self.fashionItemData.staticData.Type
            if self.fashionItemData.equipInfo then
                local sites = self.fashionItemData.equipInfo:GetEquipSite()
                for j = 1, #sites do
                    local comp = BagProxy.Instance.fashionEquipBag:GetEquipBySite(sites[j])
                    if comp and comp.staticData.id == itemId then
                        equipSite = sites[j]
                        fashionBagItemId = comp.staticData.id
                        break
                    end
                end
            end
        end
    end
end

function BagFashionItemCell:TrySetFashionHide(advFashion, isFashionHide)
    self.advFashion = advFashion
    self.isFashionHide = isFashionHide and true or false
end

function BagFashionItemCell:CheckRedTip()
    local bagItemCell = self:FindGO("Common_BagItemCell")
    local itemid = nil
    if self.isActive and self.fashionItemData then
        local staticData
        if self.fashionItemData.isAdventureItemData then
            local staticId = self.fashionItemData.staticId
            if staticId then
                itemid = staticId
            else
                staticData = self.fashionItemData.staticData
                itemid = staticData and self.fashionItemData.staticData.id
            end
        else
            staticData = self.fashionItemData.staticData
            itemid = staticData and self.fashionItemData.staticData.id
        end
    end
    if not itemid then
        RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_ASTRAL_NEW_FASHION, bagItemCell)
        self.redTipItemId = nil
        return
    end
    if self.redTipItemId ~= itemid then
        RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_ASTRAL_NEW_FASHION, bagItemCell)
        self.redTipItemId = itemid
    end
    RedTipProxy.Instance:RegisterUI(SceneTip_pb.EREDSYS_ASTRAL_NEW_FASHION, bagItemCell, 60, nil,
        nil, itemid)
end

function BagFashionItemCell:HandleBrowseRedtip()
    if not self.isActive then
        return
    end
    local itemid = self.fashionItemData.isAdventureItemData and self.fashionItemData.staticId
        or self.fashionItemData.staticData and self.fashionItemData.staticData.id
    if itemid then
        xdlog("预览红点", itemid)
        ServiceSceneTipProxy.Instance:CallBrowseRedTipCmd(SceneTip_pb.EREDSYS_ASTRAL_NEW_FASHION,
            itemid)
    end
end
