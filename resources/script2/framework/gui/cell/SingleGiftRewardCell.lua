-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SingleGiftRewardCell.txt

SingleGiftRewardCell = class("SingleGiftRewardCell", ItemCell)
SingleGiftRewardCell.CellClick = "SingleGiftRewardCell_CellClick"
local _PACKAGECHECK = { 1, 2, 4, 6, 7, 8, 9, 12, 17 }

function SingleGiftRewardCell:Init()
    self:AddClickEvent(self.gameObject,
        function()
            self:OnCellClick()
        end)
    local itemCellObjName = "Common_ItemCell"
    local itemContainer = self:FindGO("ItemContainer")
    local itemCell = self:FindGO(itemCellObjName)
    if not itemCell then
        local go = self:LoadPreferb("cell/ItemCell", itemContainer)
        go.name = itemCellObjName
    end
    self:AddClickEvent(itemContainer,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
    self.adventureStoreStateSp = self:FindComponent("AdventureStoreState", UISprite)
    self.refineLabel = self:FindComponent("refineLV", UILabel)
    self.getSymbol = self:FindGO("GetSymbol")
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.effectContainer = self:FindGO("EffectContainer")
    SingleGiftRewardCell.super.Init(self)
end

function SingleGiftRewardCell:SetData(data)
    self.gameObject:SetActive(data ~= nil)
    if not data then
        return
    end
    self.empty:SetActive(false)
    self.rewardId = data[1]
    self.rewardCount = data[2]
    self.refineLabel.text = ""
    local rewardData = Table_Item[self.rewardId]
    local ret = IconManager:SetItemIcon(rewardData and rewardData.Icon, self.icon)
    if ret then
        self.icon:MakePixelPerfect()
    end
    self:SetPic(rewardData.Type, rewardData)
    self:UpdateNumLabel(self.rewardCount)
    self:UpdateAdventureStoreState(rewardData)
    local itemData = ItemData.new("ItemData", self.rewardId)
    itemData:SetItemNum(self.rewardCount)
    self:SetCardInfo(itemData)
    if not self.starLightEff then
        self.starLightEff = self:PlayUIEffect(EffectMap.UI.OptionalGift_StarLight,
            self.effectContainer)
        self.starLightEff:SetActive(false)
    end
    if not self.scanEff then
        self.scanEff = self:PlayUIEffect(EffectMap.UI.OptionalGift_ScanLight, self.effectContainer)
    end
end

function SingleGiftRewardCell:UpdateAdventureStoreState(staticData)
    local advProxy = AdventureDataProxy.Instance
    local storeStatus = 0
    if storeStatus == 0 then
        if advProxy:IsHeadFashionStored(self.rewardId)
            or advProxy:IsFashionUnlock(self.rewardId)
            or AdventureDataProxy.Instance:CheckEquipCanStore(self.rewardId)
                and 0 < BagProxy.Instance:GetItemNumByStaticID(self.rewardId, _PACKAGECHECK) then
            storeStatus = 3
        end
    end
    if storeStatus == 0 then
        if advProxy:IsMountStored(self.rewardId)
            or advProxy:IsMountUnlock(self.rewardId)
            or Table_Mount[self.rewardId]
                and 0 < BagProxy.Instance:GetItemNumByStaticID(self.rewardId, _PACKAGECHECK) then
            storeStatus = 3
        end
    end
    local isCard = false
    local cardInfo
    if storeStatus == 0 and cardInfo then
        isCard = true
        if advProxy:IsCardStored(self.rewardId)
            or advProxy:IsCardUnlock(self.rewardId)
            or 0 < BagProxy.Instance:GetItemNumByStaticID(self.rewardId, _PACKAGECHECK) then
            storeStatus = 3
        end
    end
    if storeStatus == 0 then
        local petData = PetProxy.Instance:GetPetDataByEggID(self.rewardId)
        if petData then
            local petID = petData.id
            local inManual, manualData = advProxy:checkPetIsInManual(petID)
            if petID and inManual and manualData.status ~= SceneManual_pb.EMANUALSTATUS_DISPLAY
                or petID
                    and 0 < BagProxy.Instance:GetItemNumByStaticID(self.rewardId, _PACKAGECHECK) then
                storeStatus = 3
            end
        end
    end
    if storeStatus == 0 then
        local composeID = staticData and staticData.ComposeID
        local composeConfig = Table_Compose[composeID]
        local productID = composeConfig and composeConfig.Product and composeConfig.Product.id
        if productID then
            if advProxy:IsHeadFashionStored(productID)
                or advProxy:IsFashionStored(productID)
                or advProxy:IsFashionOrMountUnlock(productID)
                or 0 < BagProxy.Instance:GetItemNumByStaticID(productID, _PACKAGECHECK) then
                storeStatus = 3
            end
        end
    end
    local isGain
    if storeStatus == 0 and isGain then
        storeStatus = 3
    end
    self:Hide(self.adventureStoreStateSp.gameObject)
    self:Hide(self.getSymbol)
    if isCard then
        self.adventureStoreStateSp.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(22.57,
            31.3, 0)
        self.getSymbol.transform.localPosition = LuaGeometry.GetTempVector3(-13.3, 20.8, 0)
    else
        self.adventureStoreStateSp.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(-31.3,
            31.3, 0)
        self.getSymbol.transform.localPosition = LuaGeometry.GetTempVector3(-21.75, 20.8, 0)
    end
    if storeStatus == 1 or storeStatus == 2 then
        self:Show(self.adventureStoreStateSp.gameObject)
        self.adventureStoreStateSp.spriteName = "Adventure_icon_0" .. storeStatus
    elseif storeStatus == 3 then
        self:Show(self.getSymbol)
    end
end

function SingleGiftRewardCell:OnCellClick()
    self:SelectCell(true)
    self:PassEvent(SingleGiftRewardCell.CellClick, self)
end

function SingleGiftRewardCell:SelectCell(selected)
    self.chooseSymbol:SetActive(selected)
    self.starLightEff:SetActive(selected)
end

function SingleGiftRewardCell:OnCellDestroy()
    if self.starLightEff then
        self.starLightEff:Destroy()
        self.starLightEff = nil
    end
    if self.scanEff then
        self.scanEff:Destroy()
        self.scanEff = nil
    end
end
