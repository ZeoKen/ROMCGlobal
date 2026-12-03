-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/AdventureFoodItemCell.txt

autoImport("BaseCell")
AdventureFoodItemCell = class("AdventureFoodItemCell", ItemCell)

function AdventureFoodItemCell:Init()
    self.unlockClient = self:FindGO("unlockClient"):GetComponent(UISprite)
    self.BagChooseSymbol = self:FindGO("BagChooseSymbol")
    self.effectContainer = self:FindGO("EffectContainer")
    self.canMake = self:FindGO("CanMake")
    self.itemObj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    self.itemObj.transform.localPosition = LuaGeometry.GetTempVector3()
    AdventureFoodItemCell.super.Init(self)
    self:AddCellClickEvent()
end

function AdventureFoodItemCell:setIsSelected(isSelected)
    if self.isSelected == isSelected then
        return
    end
    self.isSelected = isSelected
    if isSelected then
        self:Show(self.BagChooseSymbol)
    else
        self:Hide(self.BagChooseSymbol)
    end
end

function AdventureFoodItemCell:SetData(data)
    self.itemObj:SetActive(true)
    local itemData = nil
    if data then
        itemData = data.itemData
    end
    AdventureFoodItemCell.super.SetData(self, itemData)
    self.data = data
    if not data then
        self.canMake:SetActive(false)
        self.unlockClient.gameObject:SetActive(false)
        return
    end
    self:PassEvent(AdventureFoodPage.CheckHashSelected, self)
    if data.status == SceneFood_pb.EFOODSTATUS_ADD then
        self.unlockClient.gameObject:SetActive(true)
        self:SetIconlocked(true)
        self.foodStars[0]:SetActive(true)
    elseif data.status == SceneFood_pb.EFOODSTATUS_CLICKED then
        self.unlockClient.gameObject:SetActive(false)
        self.foodStars[0]:SetActive(true)
        self:SetIconlocked(false)
    else
        self.unlockClient.gameObject:SetActive(false)
        self:SetIconlocked(true)
    end
    self:SetCanMake(itemData)
end

function AdventureFoodItemCell:SetCanMake(itemData)
    local Me = FunctionFood.Me()
    local status = self.data and self.data.status
    local recipe = Me:GetRecipeByFoodId(itemData.staticData.id)
    self.canMake:SetActive(status ~= SceneFood_pb.EFOODSTATUS_CLICKED
        and recipe ~= nil
        and 0 < Me:Match_MakeNum(recipe.id))
end

function AdventureFoodItemCell:PlayUnlockEffect()
    self:PlayUIEffect(EffectMap.UI.Activation, self.effectContainer, true)
    self:SetIconlocked(false)
end

function AdventureFoodItemCell:SetActiveSymbol(active)

end

function AdventureFoodItemCell:SetQuestIcon(itemType)

end

function AdventureFoodItemCell:SetShopCorner(itemType)

end

function AdventureFoodItemCell:SetPetFlag(itemType)

end

function AdventureFoodItemCell:SetUseItemInvalid(data)

end

function AdventureFoodItemCell:SetInvalid(b)

end

function AdventureFoodItemCell:SetLimitTimeCorner(data)

end

function AdventureFoodItemCell:UpdateNumLabel(scount, x, y, z)

end
