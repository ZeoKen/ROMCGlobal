-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PackageView.txt

PackageView = class("PackageView", ContainerView)
autoImport("PackageMainPage")
autoImport("PackageEquipPage")
autoImport("ViceEquipPage")
autoImport("EquipMemoryPage")
autoImport("PackageSetQuickPage")
autoImport("PackageBarrowBagPage")
autoImport("BaseAttributeView")
autoImport("EquipStrengthen")
autoImport("PackageFashionPage")
autoImport("DynamicSkillEffView")
autoImport("RewardEffectView")
autoImport("PackageWalletPage")
autoImport("PackageEquipMemoryPage")
PackageView.ViewType = UIViewType.NormalLayer
local SnowManualItemId = 45563
local SnowManualRedTipId = SceneTip_pb.EREDSYS_SNOWMANUAL or 10788
PackageView.LeftViewState = {
    Default = "PackageView_LeftViewState_Default",
    Fashion = "PackageView_LeftViewState_Fashion",
    RoleInfo = "PackageView_LeftViewState_RoleInfo",
    BarrowBag = "PackageView_LeftViewState_BarrowBag",
    EquipMemoryInfo = "PackageView_LeftViewState_EquipMemoryInfo"
}
PackageView.TabName = {
    [1] = ZhString.PackageView_BagTabName,
    [2] = ZhString.PackageView_StrengthTabName,
    [3] = ZhString.PackageView_WalletTabName
}

function PackageView:GetShowHideMode()
    return PanelShowHideMode.MoveOutAndMoveIn
end

function PackageView:Init()
    self.normalStick = self:FindComponent("NormalStick", UISprite)
    self.mainPage = self:AddSubView("PackageMainPage", PackageMainPage)
    self.equipPage = self:AddSubView("PackageEquipPage", PackageEquipPage)
    self.viceEquipPage = self:AddSubView("ViceEquipPage", ViceEquipPage)
    self.equipMemoryPage = self:AddSubView("EquipMemoryPage", EquipMemoryPage)
    self.equipStrengthenViewController = self:AddSubView("EquipStrengthen", EquipStrengthen)
    self.walletPage = self:AddSubView("PackageWalletPage", PackageWalletPage)
    self.BarrowBagPage = self:AddSubView("PackageBarrowBagPage", PackageBarrowBagPage)
    self.fashionPage = self:AddSubView("PackageFashionPage", PackageFashionPage)
    self.DynamicSkillEffView = self:AddSubView("DynamicSkillEffView", DynamicSkillEffView)
    self.equipMemoryInfoPage = self:AddSubView("PackageEquipMemoryPage", PackageEquipMemoryPage)
    self.rewardEffectView = self:AddSubView("RewardEffectView", RewardEffectView)
    self.shortCutIsSetting = false
    self:InitUI()
    self:MapEvent()
end

function PackageView:OnShow()
    if not self.isPreload then
        Game.Myself:UpdateEpNodeDisplay(true)
        self:UpdateCameraViewPort()
    end
    PackageView.super.OnShow(self)
end

function PackageView:AutoClickItem(id)
    local itemNormalList = self.mainPage and self.mainPage.itemlist
    if not itemNormalList then
        return
    end
    itemNormalList:SetItemPosition(id)
    do
        local cells = itemNormalList.wraplist:GetCells()
        for i = 1, #cells do
            local _cells = cells[i]:GetCells()
            for j = 1, #_cells do
                if _cells[j].data
                    and _cells[j].data.staticData
                    and _cells[j].data.staticData.id == id then
                    itemNormalList:HandleClickItem(_cells[j])
                    break
                end
            end
        end
    end
end

function PackageView:OnEnter()
    PackageView.super.OnEnter(self)
    BagProxy.Instance:SetPackageViewOpen(true)
    self:RefreshSnowManualViceEquipRedTip()
    self:OnEquipTabChange()
    self:UpdateCameraViewPort()
    self.autoClickID = self.viewdata.viewdata and self.viewdata.viewdata.autoClickID
    self.isPreload = self.viewdata.viewdata and self.viewdata.viewdata.isPreload
    local targetViewState = self.viewdata.viewdata
        and self.viewdata.viewdata.leftState
        and PackageView.LeftViewState[self.viewdata.viewdata.leftState]
        or PackageView.LeftViewState.Default
    if self.isPreload then
        return
    end
    FunctionCameraEffect.Me():ResetFreeCameraScreenSplitPercent(1)
    self:SetLeftViewState(targetViewState)
    self:ActiveSetShortCut(false)
    self.mainPage:SetItemDragEnabled(true)
    EventManager.Me():AddEventListener(PackageEvent.ActivateSetShortCut, self.ActivateSetShortCut,
        self)
    EventManager.Me():AddEventListener(PackageEvent.EquipTypeChanged, self.OnEquipTabChange, self)
    self.tabGrid.gameObject:SetActive(true)
    if not self.viewdata.viewdata or not self.viewdata.viewdata.tab then
        if self.viewdata.view and self.viewdata.view.tab then
            self:TabChangeHandler(self.viewdata.view.tab)
        end
    else
        self:TabChangeHandler(self.viewdata.viewdata.tab)
    end
    local hideTab = self.viewdata.viewdata and self.viewdata.viewdata.hideTab
    self.tabGrid.gameObject:SetActive(not hideTab)
    self.onFashionBtn:SetActive(not hideTab)
    self.onInfoBtn:SetActive(not hideTab)
    if hideTab then
        self.equipPage:HideShareBtn()
    else
        self.equipPage:CheckShowShareBtn()
    end
    Game.PerformanceManager:LODHigh()
    local hideClose = self.viewdata.viewdata and self.viewdata.viewdata.hideClose
    local closeButton = self:FindGO("CloseButton")
    if hideClose then
        closeButton:SetActive(false)
    else
        closeButton:SetActive(true)
    end
    StrengthProxy.Instance:ResetStrengthType(SceneItem_pb.ESTRENGTHTYPE_NORMAL)
    local strengthTab = self:FindGO("StrengthTab")
    strengthTab:SetActive(false)
    self:RegisterGuideTarget(ClientGuide.TargetType.packageview_strengthtab, strengthTab)
    if self.autoClickID then
        self:AutoClickItem(self.autoClickID)
    end
    self:UpdateEquipSwitch()
end

function PackageView:InitUI()
    self.objLeft = self:FindGO("Left")
    self.objRight = self:FindGO("Right")
    self.objBeforePanel = self:FindGO("BeforePanel")
    self.onFashionBtn = self:FindGO("OnFashionBtn")
    self.onInfoBtn = self:FindGO("OnInfoBtn")
    self.equipBord = self:FindGO("EquipBord", self.objLeft)
    self.fashionBord = self:FindGO("FashionEquipBord", self.objLeft)
    self.infoBord = self:FindGO("attrViewHolder", self.objLeft)
    self.barrowBagBord = self:FindGO("BarrowBagHolder", self.objLeft)
    self.topCoins = self:FindGO("TopCoins", self.objLeft)
    self.tabGrid = self:FindComponent("Grid", UIGrid)
    self.itemBord = self:FindGO("ItemNormalList", self.objRight)
    self:AddClickEvent(self.onFashionBtn,
        function(go)
            local myselfData = Game.Myself.data
            if myselfData:IsInMagicMachine() then
                MsgManager.ShowMsgByID(27008)
                return
            end
            if myselfData:IsEatBeing() then
                MsgManager.ShowMsgByID(27009)
                return
            end
            if self.markingFavoriteMode then
                return
            end
            if self.viewState == PackageView.LeftViewState.Fashion then
                self:SetLeftViewState(PackageView.LeftViewState.Default)
            else
                self:SetLeftViewState(PackageView.LeftViewState.Fashion)
            end
        end)
    self:AddClickEvent(self.onInfoBtn,
        function(go)
            if self.markingFavoriteMode then
                return
            end
            if self.viewState == PackageView.LeftViewState.RoleInfo then
                self:SetLeftViewState(PackageView.LeftViewState.Default)
            else
                self:SetLeftViewState(PackageView.LeftViewState.RoleInfo)
            end
        end)
    self.quickUseTween = self:FindComponent("QuickUseTweenButton", UIPlayTween)
    self:AddButtonEvent("QuickUseTweenButton",
        function(go)
            if self.markingFavoriteMode then
                return
            end
            self:ActiveSetShortCut(not self.shortCutIsSetting)
        end)
    self.goQuickUseTweenButton = self:FindGO("QuickUseTweenButton")
    self.objBagTab = self:FindGO("BagTab")
    self:AddTabChangeEvent(self.objBagTab, self.itemBord, PanelConfig.Bag)
    RedTipProxy.Instance:RegisterUI(SceneTip_pb.EREDSYS_PET_ADVENTURE, self.objBagTab)
    RedTipProxy.Instance:RegisterUI(SceneTip_pb.EREDSYS_ASTRAL_NEW_FASHION, self.onFashionBtn)
    local strengthTab = self:FindGO("StrengthTab")
    self:RegisterGuideTarget(ClientGuide.TargetType.packageview_strengthtab, strengthTab)
    self:AddOrRemoveGuideId(strengthTab, 35)
    self:AddTabChangeEvent(strengthTab, self.goEquipStrengthen, PanelConfig.EquipStrengthen)
    self.walletTab = self:FindGO("WalletTab")
    self:AddTabChangeEvent(self.walletTab, self.walletPage, PanelConfig.PackageWalletPage)
    RedTipProxy.Instance:RegisterUIByGroupID(21, self.walletTab, 30, { -20, -20 })
    local list = { self.objBagTab, strengthTab, self.walletTab }
    local longPress, icon = nil
    self.tabIconSpList = {}
    for i, v in ipairs(list) do
        longPress = v:GetComponent(UILongPress)

        function longPress.pressEvent(obj, state)
            self:PassEvent(TipLongPressEvent.PackageView, { state, i })
        end

        icon = Game.GameObjectUtil:DeepFindChild(v, "Icon")
        self.tabIconSpList[#self.tabIconSpList + 1] = icon:GetComponent(UISprite)
        TabNameTip.SwitchShowTabIconOrLabel(icon, Game.GameObjectUtil:DeepFindChild(v, "Label"))
    end
    self:InitViceEquipSwitch()
    self:AddEventListener(TipLongPressEvent.PackageView, self.HandleLongPress, self)
    self:AddEventListener(PackageEvent.SwitchMarkingFavoriteMode,
        self.HandleSwitchMarkingFavoriteMode, self)
end

function PackageView:InitViceEquipSwitch()
    local spriteName = "bag_page_equipment_btn_icon"
    self.switchRoot = self:FindGO("ViceEquipSwitch", self.equipBord)
    self.tog1 = self:FindGO("Tog1", self.switchRoot)
    self.tog1Bg = self:FindGO("SpriteBg", self.tog1)
    self.tog1Icon = self.tog1:GetComponent(UISprite)
    IconManager:SetUIIcon(spriteName .. 1, self.tog1Icon)
    self:AddClickEvent(self.tog1,
        function()
            BagProxy.Instance:TryResetEquipType(BagEquipType.Equip)
        end)
    self.tog2 = self:FindGO("Tog2", self.switchRoot)
    self.tog2Bg = self:FindGO("SpriteBg", self.tog2)
    self.tog2Icon = self.tog2:GetComponent(UISprite)
    IconManager:SetUIIcon(spriteName .. 2, self.tog2Icon)
    self:AddClickEvent(self.tog2,
        function()
            BagProxy.Instance:TryResetEquipType(BagEquipType.ViceEquip)
        end)
    self:RefreshSnowManualViceEquipRedTip()
    self.tog3 = self:FindGO("Tog3", self.switchRoot)
    self.tog3Bg = self:FindGO("SpriteBg", self.tog3)
    self.tog3Icon = self.tog3:GetComponent(UISprite)
    IconManager:SetUIIcon("tab_icon_pinzhiup", self.tog3Icon)
    self:AddClickEvent(self.tog3,
        function()
            BagProxy.Instance:TryResetEquipType(BagEquipType.EquipMemory)
        end)
    self.switchBG = self:FindGO("SwitchBG"):GetComponent(UISprite)
    self:UpdateEquipSwitch()
    self:AddOrRemoveGuideId(self.tog1, 536)
    self:AddOrRemoveGuideId(self.tog2, 539)
end

function PackageView:RefreshSnowManualViceEquipRedTip()
    if not self.tog2Icon then
        return
    end
    local widgetGO = self.tog2Icon.gameObject
    self:UnRegisterSingleRedTipCheck(SnowManualRedTipId, widgetGO)
    local snowCrown = BagProxy.Instance:GetItemByStaticID(SnowManualItemId,
        BagProxy.BagType.RoleEquip)
    if snowCrown then
        self:RegisterRedTipCheck(SnowManualRedTipId, widgetGO, self.tog2Icon.depth + 10, { 0, 0 })
    end
end

function PackageView:UpdateEquipSwitch()
    local equipMemoryUnlock = FunctionUnLockFunc.Me():CheckCanOpen(6211)
    self.tog3:SetActive(equipMemoryUnlock == true)
    self.switchBG.width = equipMemoryUnlock and 150 or 110
end

function PackageView:OnEquipTabChange()
    local isViceEquipType = BagProxy.Instance:IsViceEquipType()
    self.isViceEquip = isViceEquipType
    local equipType = BagProxy.Instance.curEquipType
    if self.preEquipType == equipType then
        return
    end
    self.curEquipType = equipType
    if self.curEquipType == BagEquipType.Equip then
        self:Show(self.tog1Bg)
        self:Hide(self.tog2Bg)
        self:Hide(self.tog3Bg)
        self.equipPage:ShowHide(true)
        self.viceEquipPage:ShowHide(false)
        self.equipMemoryPage:ShowHide(false)
    elseif self.curEquipType == BagEquipType.ViceEquip then
        self:Hide(self.tog1Bg)
        self:Show(self.tog2Bg)
        self:Hide(self.tog3Bg)
        self.equipPage:ShowHide(false)
        self.viceEquipPage:ShowHide(true)
        self.equipMemoryPage:ShowHide(false)
    elseif self.curEquipType == BagEquipType.EquipMemory then
        self:Hide(self.tog1Bg)
        self:Hide(self.tog2Bg)
        self:Show(self.tog3Bg)
        self.equipPage:ShowHide(false)
        self.viceEquipPage:ShowHide(false)
        self.equipMemoryPage:ShowHide(true)
    end
end

function PackageView:TabChangeHandler(key)
    if self.markingFavoriteMode then
        return
    end
    if not PackageView.super.TabChangeHandler(self, key) then
        return
    end
    StrengthProxy.Instance:SetPackageStrengthenShow(key == PanelConfig.EquipStrengthen.tab)
    if key == PanelConfig.Bag.tab then
        self.itemBord:SetActive(true)
        self:Show(self.switchRoot)
        self.goQuickUseTweenButton:SetActive(true)
        self.walletPage:Hide()
        self.equipPage:RemoveMaskOnItems()
        self.equipPage:ShowPureSite(false)
        self.equipStrengthenViewController:Hide()
        self.equipStrengthenIsShow = false
    elseif key == PanelConfig.EquipStrengthen.tab then
        BagProxy.Instance:TryResetEquipType(BagEquipType.Equip)
        self:Hide(self.switchRoot)
        self.itemBord:SetActive(false)
        self.walletPage:Hide()
        self.equipPage:AddMaskOnItems()
        self.equipPage:ShowPureSite(true)
        self.goQuickUseTweenButton:SetActive(false)
        self:ActiveSetShortCut(false)
        self.equipStrengthenViewController:Show()
        local chooseSite = self.equipPage.chooseSite
        if chooseSite then
            local isCouldStrengthen = StrengthProxy.Instance:IsCouldStrengthen(chooseSite)
            if isCouldStrengthen then
                self.equipStrengthenViewController:Refresh(chooseSite)
            else
                self.equipPage:SetChoosenSite()
                self.equipStrengthenViewController:SetNormalOrEmpty(false)
            end
        else
            self.equipPage:SetChoosenSite()
            self.equipStrengthenViewController:SetNormalOrEmpty(false)
        end
        self.equipStrengthenIsShow = true
        self.equipStrengthenViewController:AfterContainerTabChangeHandler()
    elseif key == PanelConfig.PackageWalletPage.tab then
        self:Show(self.switchRoot)
        self.itemBord:SetActive(false)
        self.goQuickUseTweenButton:SetActive(true)
        self.equipPage:RemoveMaskOnItems()
        self.equipPage:ShowPureSite(false)
        self.equipStrengthenViewController:Hide()
        self.walletPage:Show()
        self.equipStrengthenIsShow = false
        local dont
        if not BranchMgr.IsJapan() and nil == dont then
            MsgManager.DontAgainConfirmMsgByID(41138)
        end
    end
    self:SetCurrentTabIconColor(self.coreTabMap[key].go)
end

function PackageView:GetBaseAttriView()
    if not self.baseAttributeView then
        self.baseAttributeView = self:AddSubView("BaseAttributeView", BaseAttributeView)
        self.baseAttributeView:OnEnter()
        self.baseAttributeView:HideHelpBtn()
    end
    return self.baseAttributeView
end

function PackageView:ActiveSetShortCut(active)
    xdlog("ActiveSetShortCut", active)
    if self.shortCutIsSetting == active then
        return
    end
    if active and not self.packageSetQuickPage then
        self.packageSetQuickPage = self:AddSubView("PackageSetQuickPage", PackageSetQuickPage)
        self.packageSetQuickPage:OnEnter()
    end
    self.quickUseTween:Play(active)
    self.equipPage:SetItemDragEnabled(active)
    self.shortCutIsSetting = active
end

function PackageView:SetLeftViewState(viewState)
    if self.viewState == viewState then
        return
    end
    local Euler = Quaternion.Euler(0, 180, 0)
    local offRotation = Quaternion.identity
    if self.viewState == PackageView.LeftViewState.BarrowBag then
        self.BarrowBagPage:Close()
    end
    self.barrowBagBord:SetActive(viewState == PackageView.LeftViewState.BarrowBag)
    self.objLeft:SetActive(viewState ~= PackageView.LeftViewState.Fashion)
    self.objRight:SetActive(viewState ~= PackageView.LeftViewState.Fashion)
    self.objBeforePanel:SetActive(viewState ~= PackageView.LeftViewState.Fashion)
    local gameObject = self.tabGrid.gameObject
    gameObject:SetActive(viewState ~= PackageView.LeftViewState.Fashion)
    self.fashionPage:Switch(false)
    self.DynamicSkillEffView:Switch(false)
    self.rewardEffectView:Switch(false)
    local rotation1 = offRotation
    local rotation2 = offRotation
    if viewState ~= PackageView.LeftViewState.Default then
        if viewState == PackageView.LeftViewState.Fashion then
            self.fashionPage:Switch(true)
            rotation1 = Euler
        elseif viewState == PackageView.LeftViewState.RoleInfo then
            rotation2 = Euler
            if self.mainPage then
                self.mainPage:HideAllPackageBords()
            end
            ((self:GetBaseAttriView())):showMySelf()
        elseif viewState ~= PackageView.LeftViewState.Strength
            and viewState == PackageView.LeftViewState.BarrowBag then
            self.BarrowBagPage:Open()
        end
    end
    self.onFashionBtn.transform.localRotation = rotation1
    self.onInfoBtn.transform.localRotation = rotation2
    self.equipBord:SetActive(viewState == PackageView.LeftViewState.Default)
    self.fashionBord:SetActive(viewState == PackageView.LeftViewState.Fashion)
    self.infoBord:SetActive(viewState == PackageView.LeftViewState.RoleInfo)
    self.equipMemoryInfoPage:Switch(viewState == PackageView.LeftViewState.EquipMemoryInfo)
    self.topCoins:SetActive(viewState ~= PackageView.LeftViewState.RoleInfo
        and viewState ~= PackageView.LeftViewState.BarrowBag)
    self.viewState = viewState
    self.mainPage:UpdateSwtichStatus()
end

function PackageView:GetDataFuncs(data, source)
    local result = {}
    if not data then
        return result
    end
    if data:IsExtraction() then
        result = GameConfig.ExtractionItemFuncIds
    else
        result = self.viewState == PackageView.LeftViewState.BarrowBag and { 37 }
            or FunctionItemFunc.GetItemFuncIds(data.staticData.id, source,
                self.viewState == PackageView.LeftViewState.Fashion)
    end
    return result
end

function PackageView:GetItemDefaultFunc(data, source)
    if not source then
        source = FunctionItemFunc_Source.MainBag
    end
    local Me = FunctionItemFunc.Me()
    return Me:GetItemDefaultFunc(data, source, self.viewState == PackageView.LeftViewState.Fashion)
end

function PackageView:MapEvent()
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.HandleMapChange)
    self:AddListenEvt(LoadSceneEvent.SceneAnimEnd, self.HandleSceneAnimEnd)
    self:AddListenEvt(PackageEvent.OpenBarrowBag, self.HandleOpenBarrowBag)
    self:AddListenEvt(MyselfEvent.ChangeDress, self.EventUpdateCameraViewPort)
    self:AddListenEvt(ItemEvent.EquipUpdate, self.RefreshSnowManualViceEquipRedTip)
end

function PackageView:SetRefineEquip(equip)
    if self.tabType == PackageView.TabType.Refine then
        return
    else
        return
    end
end

function PackageView:IsRefinePage()
    return self.tabType == PackageView.TabType.Refine
end

function PackageView:SetChooseEquip(cell)
    self.equipPage:SetChoose(cell)
end

function PackageView:GetChooseEquip()
    return self.equipPage.chooseEquip
end

function PackageView:HandleMapChange(note)
    self:CloseSelf()
end

function PackageView:HandleSceneAnimEnd(note)
    self:CloseSelf()
end

function PackageView:HandleOpenBarrowBag(note)
    self:SetLeftViewState(PackageView.LeftViewState.BarrowBag)
end

function PackageView:ActivateSetShortCut()
    if self.markingFavoriteMode then
        return
    end
    self:ActiveSetShortCut(true)
end

function PackageView:HandleSwitchMarkingFavoriteMode(on)
    self.markingFavoriteMode = on
    if on then
        self:ActiveSetShortCut(false)
    end
end

function PackageView:OnExit()
    BagProxy.Instance:SetPackageViewOpen(false)
    BagProxy.Instance:SetPackageViewTab(nil)
    BagProxy.Instance:SetBarrowOpen(false)
    EventManager.Me():RemoveEventListener(PackageEvent.ActivateSetShortCut, self.ActivateSetShortCut,
        self)
    EventManager.Me():RemoveEventListener(PackageEvent.EquipTypeChanged, self.OnEquipTabChange, self)
    UIUtil.StopEightTypeMsg()
    ServiceItemProxy.Instance:CallBrowsePackage(SceneItem_pb.EPACKTYPE_MAIN)
    Game.PerformanceManager:ResetLOD();
    ((FunctionCameraEffect.Me())):ResetFreeCameraScreenSplitPercent()
    self:_ResetBagEquipType()
    RedTipProxy.Instance:UnRegisterUIByGroupID(21, self.walletTab)
    PackageView.super.OnExit(self)
    self:CameraReset()
end

function PackageView:_ResetBagEquipType()
    self.isViceEquip = nil
    BagProxy.Instance.curEquipType = BagEquipType.Equip
end

function PackageView:AddCloseButtonEvent()
    self:AddButtonEvent("CloseButton",
        function()
            self.mainPage:HideAllPackageBords()
            self.mainPage:CheckFavoriteModeOnExit(function()
                self:CloseSelf()
            end)
            self.mainPage:CheckMarkingModeOnExit()
        end)
end

function PackageView:HandleLongPress(param)
    local item = param[1]
    local index = param[2]
    TabNameTip.OnLongPress(item, PackageView.TabName[index], false,
        self.coreTabMap[index].go:GetComponent(UISprite))
end

function PackageView:SetCurrentTabIconColor(currentTabGo)
    TabNameTip.ResetColorOfTabIconList(self.tabIconSpList)
    TabNameTip.SetupIconColorOfCurrentTabObj(currentTabGo)
end

function PackageView:EventUpdateCameraViewPort(note)
    self:UpdateCameraViewPort()
end

function PackageView:UpdateCameraViewPort(duration)
    self:CameraFocusToMe(duration)
end

function PackageView:OnDestroy()
    RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_PET_ADVENTURE, self.objBagTab)
    PackageView.super.OnDestroy(self)
end

function PackageView:OnBagItemDragStart(itemData)
    if not itemData or itemData == BagItemEmptyType.Empty or itemData == BagItemEmptyType.Grey then
        return
    end
    local isMemory = itemData:HasMemoryInfo()
    if not isMemory then
        return
    end
    if self.curEquipType ~= BagEquipType.EquipMemory then
        BagProxy.Instance:TryResetEquipType(BagEquipType.EquipMemory)
    end
    self.equipMemoryPage:SetValidPosShow(itemData)
end

function PackageView:OnBagItemDragEnd(itemData)
    if self.curEquipType == BagEquipType.EquipMemory then
        self.equipMemoryPage:SetValidPosShow()
    end
end
