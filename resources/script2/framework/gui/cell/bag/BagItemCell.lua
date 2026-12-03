-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BagItemCell.txt

autoImport("BaseItemCell")
autoImport("PortraitFrameCell")
BagItemCell = class("BagItemCell", BaseItemCell)
BagItemEmptyType = { Empty = "Empty", Unlock = "Unlock", Grey = "Grey" }

function BagItemCell:Init()
    local itemCell = self:FindGO("Common_ItemCell")
    if not itemCell then
        local go = self:LoadPreferb("cell/ItemCell", self.gameObject)
        go.name = "Common_ItemCell"
    end
    BagItemCell.super.Init(self)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.grey = self:FindGO("Grey")
    self.unlock = self:FindGO("Unlock")
    self.emptyTip = self:FindGO("EmptyTip")
    self.petAdvDot = self:FindGO("PetAdvDot")
    self.petUsing = self:FindGO("PetUsing")
    self.petUsingLab = self:FindComponent("UsingLab", UILabel, self.petUsing)
    if self.petUsingLab then
        self.petUsingLab.text = ZhString.FightPet_UsingByOtherChar
    end
    self.petFighting = self:FindComponent("PetFighting", UISprite)
    self.petPvp = self:FindComponent("PetPvp", UISprite)
    self.favoriteTip = self:FindGO("FavoriteTip")
    self.spMask = self:FindComponent("Mask", UISprite)
    self.gender = self:FindComponent("Gender", UISprite)
    self.get = self:FindGO("Get")
    self.checkMark = self:FindGO("CheckMark")
    self.recommend = self:FindGO("Recommend")
    if self.recommend then
        self.recommend:SetActive(false)
    end
    self.toggle = self:FindComponent("Toggle", UIToggle)
    local toggleGO = self.toggle and self.toggle.gameObject
    self.toggleGO = toggleGO
    self.showToggle = false
    if self.toggle then
        self.toggleGO:SetActive(false)
        EventDelegate.Set(self.toggle.onChange,
            function()
                if self.ignoreToggleEvent then
                    return
                end
                if self.toggleChangeCallback then
                    self.toggleChangeCallback(self, self.toggle.value)
                end
            end)
    end
    self:AddCellDoubleClickEvt()
end

function BagItemCell:SetData(data)
    if self:CheckAndUpdateUnlock(data) then
        self:_UpdateData(nil)
        self.empty:SetActive(false)
        self.data = data
    else
        self:_UpdateData(data)
    end
    self:UpdateEmptyTip(data)
    self:UpdateGrey(data)
    self:UpdateChoose()
    self:CheckPetAdventureTip()
    self:UpdatePetFighting(data)
    self:UpdateEquipUpgradeTip()
    self:UpdateFavoriteTip(data)
    self:UpdateRecommend(data)
    self:HideMask()
    self:UpdateGuideTarget()
    self:UpdateGetFlag()
    self:UpdateCheckMark()
    self:UpdateToggle()
end

function BagItemCell:UpdateGetFlag()
    if not self.get then
        return
    end
    self.get:SetActive(not not (self.data and self.data.get == true))
end

function BagItemCell:UpdateCheckMark()
    if not self.checkMark then
        return
    end
    self.checkMark:SetActive(not not (self.data and self.data.isMark == true))
end

function BagItemCell:_UpdateData(data)
    BagItemCell.super.SetData(self, data)
    self:UpdateMyselfInfo()
    local id
    if type(data) == "table" then
        id = data.id
    else
        id = false
    end
    local value = self
    local SetIconGrey = value.SetIconGrey
    local result
    if type(id) == "string" then
        result = id:find("Adventure")
    else
        result = false
    end
    SetIconGrey(value, result)
end

function BagItemCell:CheckAndUpdateUnlock(data)
    if not self.unlock or Game.GameObjectUtil:ObjectIsNULL(self.unlock) then
        return
    end
    local isUnlock = type(data) == "table" and data.id == BagItemEmptyType.Unlock
    self.unlock:SetActive(isUnlock)
    return isUnlock
end

function BagItemCell:UpdateEmptyTip(data)
    if self.emptyTip == nil then
        return
    end
    if data == BagItemEmptyType.Empty then
        if self.empty then
            self.empty:SetActive(data ~= BagItemEmptyType.Empty)
        end
        self.emptyTip:SetActive(true)
    else
        self.emptyTip:SetActive(false)
    end
end

function BagItemCell:UpdateGrey(data)
    if self.grey == nil then
        return
    end
    self.grey:SetActive(data == BagItemEmptyType.Grey)
    self:UpdateChoose()
    self:CheckRedTip()
    self:UpdateEquipUpgradeTip()
    self:UpdateFavoriteTip(data)
    self:UpdateGender()
    self:HideMask()
end

function BagItemCell:SetChooseId(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function BagItemCell:UpdateChoose()
    if not self.chooseSymbol then
        return
    end
    if not self.chooseId or not self.data or self.data.id ~= self.chooseId then
        self.chooseSymbol:SetActive(false)
    else
        self.chooseSymbol:SetActive(true)
    end
end

local petItemId = 5682

function BagItemCell:CheckPetAdventureTip()
    if self.petAdvDot == nil then
        return
    end
    local d = self.data
    if d and d.staticData and d.staticData.id == petItemId then
        local isInRed = RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_PET_ADVENTURE)
        return isInRed
    end
    return not (not d or not d.CanIntervalUse or not d:CanIntervalUse())
end

function BagItemCell:UpdatePetFighting(data)
    if not self.petFighting then
        return
    end
    if not BagItemCell.CheckData(data) then
        self:Hide(self.petFighting)
        self:Hide(self.petPvp)
        self:Hide(self.petUsing)
        return
    end
    local eggInfo = data.petEggInfo
    if not eggInfo or not eggInfo:IsPvpPet() then
        self:Hide(self.petPvp)
    else
        self:Show(self.petPvp)
    end
    if not eggInfo or not eggInfo:IsFighting() then
        self:Hide(self.petFighting)
    else
        self:Show(self.petFighting)
    end
    if self.cdCtrl and eggInfo then
        if 0 < self:GetCD() then
            self.cdCtrl:Add(self)
        else
            self.cdCtrl:Remove(self)
        end
    end
    if not eggInfo or not eggInfo:IsFightingByOther() then
        self:Hide(self.petUsing)
    else
        self:Show(self.petUsing)
    end
end

function BagItemCell:UpdateFavoriteTip(data)
    if not self.favoriteTip then
        return
    end
    self.favoriteTip:SetActive(false)
    if not BagItemCell.CheckData(data) then
        return
    end
    if type(data) == "table" and data.id == BagItemEmptyType.Unlock then
        return
    end
    if not BagProxy.Instance:CheckIsFavorite(data) then
        return
    end
    local favoriteValid
    if data:IsNew() then
        favoriteValid = data:IsCard()
    else
        favoriteValid = true
    end
    if favoriteValid then
        self.favoriteTip:SetActive(true)
    end
end

function BagItemCell:UpdateRecommend(data)
    if not self.recommend then
        return
    end
    local recommend = self.recommend
    local SetActive = recommend.SetActive
    local CheckData = BagItemCell.CheckData(data)
    if not CheckData then
        SetActive(recommend, CheckData)
        return
    end
    SetActive(recommend, type(data) == "table" and data.isRecommend == true)
end

function BagItemCell:SetFavoriteTipActive(isActive)
    if not self.favoriteTip then
        return
    end
    isActive = isActive and true or false
    self.favoriteTip:SetActive(isActive)
end

function BagItemCell:GetFavoriteTipActive()
    if self.favoriteTip then
        return self.favoriteTip.activeSelf
    else
        return nil
    end
end

function BagItemCell:NegateFavoriteTip()
    if self.favoriteTip then
        self:SetFavoriteTipActive(not self:GetFavoriteTipActive())
        return
    else
        return
    end
end

local questManualItemId = 5400

function BagItemCell:CheckQuestManualTip()
    if self.petAdvDot == nil then
        return
    end
    local d = self.data
    if not d or not d.staticData or d.staticData.id ~= questManualItemId then
        return false
    end
    local isInRed = RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_QUESTPUZZLE_CANLOCK)
    if isInRed then
        return true
    end
    if FunctionUnLockFunc.Me():CheckCanOpen(6300) then
        isInRed = RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_FUNCTION_OPENING)
        return isInRed
    else
        return false
    end
end

local signIn21ItemId = 6732

function BagItemCell:CheckSignIn21Tip()

end

local manorBookId = 6836

function BagItemCell:CheckManorBookTip()
    if not self.petAdvDot then
        return
    end
    local d = self.data
    if not d or not d.staticData or d.staticData.id ~= manorBookId then
        return false
    else
        return RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_MANOR_PARTNER_STORY)
    end
end

local evidenceBook = 5683

function BagItemCell:CheckEvidenceBookTip()
    if not self.petAdvDot then
        return
    end
    local d = self.data
    if not d or not d.staticData or d.staticData.id ~= evidenceBook then
        return false
    else
        return RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_SECRET_ENLIGHT)
    end
end

local noviceTechTree = 6950

function BagItemCell:CheckNoviceTechTreeTip()
    if not self.petAdvDot then
        return
    end
    local d = self.data
    if not d or not d.staticData or d.staticData.id ~= noviceTechTree then
        return false
    else
        return RedTipProxy.Instance:InRedTip(SceneTip_pb.EREDSYS_NEWBIETECHTREE_LEVEL_AWARD)
    end
end

local snowManualItemId = 45563
local snowManualRedTipId = SceneTip_pb.EREDSYS_SNOWMANUAL or 10788

function BagItemCell:CheckSnowManualTip()
    if not self.petAdvDot then
        return
    end
    local d = self.data
    if not d or not d.staticData or d.staticData.id ~= snowManualItemId then
        return false
    else
        return RedTipProxy.Instance:InRedTip(snowManualRedTipId)
    end
end

function BagItemCell:CheckRedTip()
    if not self.petAdvDot then
        return
    end
    if self:CheckSignIn21Tip()
        or self:CheckPetAdventureTip()
        or self:CheckManorBookTip()
        or self:CheckEvidenceBookTip()
        or self:CheckNoviceTechTreeTip()
        or self:CheckSnowManualTip() then
        self.petAdvDot:SetActive(true)
    else
        self.petAdvDot:SetActive(false)
    end
end

function BagItemCell:UpdateGender()
    if not self.gender then
        return
    end
    local gameObject = self.gender.gameObject
    gameObject:SetActive(self.isShowGender == true
        and self.data ~= nil
        and self.data.homeOwnerId ~= nil)
    if not self.gender.gameObject.activeSelf then
        return
    end
    local lData = ((FunctionLogin.Me())):getLoginData()
    if lData.accid == self.data.homeOwnerId then
        self:SetGender(ProfessionProxy.Instance:GetCurSex() == 1)
    else
        local partnerData = WeddingProxy.Instance:GetPartnerData()
        if partnerData and partnerData.charid == self.data.homeOwnerId and partnerData.gender then
            self:SetGender(partnerData.gender == 1)
        end
    end
end

function BagItemCell:SetShowGender(isShow)
    isShow = isShow and true or false
    self.isShowGender = isShow
    self:UpdateGender()
end

function BagItemCell:SetGender(isMale)
    if not self.gender then
        return
    end
    self.gender.spriteName = isMale and "friend_icon_man" or "friend_icon_woman"
end

function BagItemCell.CheckData(data)
    if data == nil then
        return false
    end
    if data == BagItemEmptyType.Empty then
        return false
    end
    return data ~= BagItemEmptyType.Grey
end

function BagItemCell:SwitchDragScrollView(scrollView)
    local dragScrollView = self.gameObject:GetComponent(UIDragScrollView)
    if dragScrollView and scrollView then
        dragScrollView.scrollView = scrollView
    end
end

function BagItemCell:ActiveGuide(b)
    self.activeGuide = b
    if b then
        self:UpdateGuideTarget()
    end
end

local GuideTargetMap = {
    [5501] = ClientGuide.TargetType.packageview_astrolabeitem,
    [5670] = ClientGuide.TargetType.packageview_gemitem,
    [42691] = ClientGuide.TargetType.packageview_commonequip,
    [42692] = ClientGuide.TargetType.packageview_shadowequip
}

function BagItemCell:UpdateGuideTarget()
    if not self.activeGuide then
        return
    end
    if self.registedTarget and self.registedTarget[self.gameObject] then
        self:UnRegisterGuideTarget(self.registedTarget[self.gameObject])
        self.registedTarget[self.gameObject] = nil
    end
    if type(self.data) ~= "table" then
        return
    end
    do
        local sId = self.data.staticData and self.data.staticData.id
        if not sId or not GuideTargetMap[sId] then
            return
        end
        self:RegisterGuideTarget(GuideTargetMap[sId], self.gameObject)
        if not self.registedTarget then
            self.registedTarget = {}
        end
        self.registedTarget[self.gameObject] = GuideTargetMap[sId]
    end
end

function BagItemCell:SetCheckMarkActive(Active)
    if self.checkMark then
        self.checkMark:SetActive(Active)
    end
end

function BagItemCell:GetCheckMarkActive()
    if self.checkMark then
        return self.checkMark.activeSelf
    else
        return false
    end
end

function BagItemCell:SetToggleActive(active)
    self.showToggle = active == true
    self:UpdateToggle()
end

function BagItemCell:SetToggleChangeEvent(callback)
    self.toggleChangeCallback = callback
end

function BagItemCell:SetToggleValue(value, silence)
    if not self.toggle then
        return
    end
    if silence then
        self.ignoreToggleEvent = true
    end
    self.toggle.value = value == true
    if silence then
        self.ignoreToggleEvent = false
    end
end

function BagItemCell:UpdateToggle()
    if not self.toggleGO then
        return
    end
    local active
    if self.showToggle == true then
        active = BagItemCell.CheckData(self.data)
    else
        active = false
    end
    self.toggleGO:SetActive(active)
    self:SetToggleValue(active and self.data and self.data.isQuickBuffSelected == true, true)
end
