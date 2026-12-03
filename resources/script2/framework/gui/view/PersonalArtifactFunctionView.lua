-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PersonalArtifactFunctionView.txt

autoImport("HappyShopBuyItemCell")
autoImport("ShopItemCell")
autoImport("PersonalArtifactItemCell")
autoImport("PersonalArtifactComposeView")
autoImport("PersonalArtifactRefreshView")
autoImport("PersonalArtifactDecomposeView")
autoImport("PersonalArtifactExchangeView")
autoImport("PersonalArtifactFormulaCell")
autoImport("MaterialItemCell1")
autoImport("MaterialChooseCell1")
PersonalArtifactFunctionView = class("PersonalArtifactFunctionView", BaseView)
PersonalArtifactFunctionView.ViewType = UIViewType.NormalLayer
PersonalArtifactFunctionTitle = {
    [PersonalArtifactFunctionState.Shop] = ZhString.PersonalArtifact_Shop,
    [PersonalArtifactFunctionState.Compose] = ZhString.PersonalArtifact_Title,
    [PersonalArtifactFunctionState.Decompose] = Table_NpcFunction[11003].NameZh,
    [PersonalArtifactFunctionState.Exchange] = Table_NpcFunction[11004].NameZh
}
PersonalArtifactFunctionIconName = {
    [PersonalArtifactFunctionState.Shop] = "tab_icon_117",
    [PersonalArtifactFunctionState.Compose] = "tab_icon_118",
    [PersonalArtifactFunctionState.Decompose] = "tab_icon_120",
    [PersonalArtifactFunctionState.Exchange] = "tab_icon_121"
}
PersonalArtifactFunctionHelpId = { [PersonalArtifactFunctionState.Compose] = 35043 }
PersonalArtifactFunctionAnimSkipType = {
    [PersonalArtifactFunctionState.Compose] = SKIPTYPE.PersonalArtifactCompose,
    [PersonalArtifactFunctionState.Exchange] = SKIPTYPE.PersonalArtifactExchange
}
PersonalArtifactFunctionChooseBoardTitle = {
    [PersonalArtifactFunctionState.Compose] = ZhString.PersonalArtifact_FormulaChooseTitle,
    [PersonalArtifactFunctionState.Decompose] = ZhString.EquipRefineBord_ChooseMat,
    [PersonalArtifactFunctionState.Exchange] = Table_NpcFunction[11004].NameZh
}
PersonalArtifactFunctionCtrl = {
    ShopCtrl = { [PersonalArtifactFunctionState.Shop] = true },
    ComposeCtrl = { [PersonalArtifactFunctionState.Compose] = true },
    DecomposeCtrl = { [PersonalArtifactFunctionState.Decompose] = true },
    ExchangeCtrl = { [PersonalArtifactFunctionState.Exchange] = true },
    CostCtrl1 = {
        [PersonalArtifactFunctionState.Shop] = true,
        [PersonalArtifactFunctionState.Compose] = true,
        [PersonalArtifactFunctionState.Decompose] = true,
        [PersonalArtifactFunctionState.Exchange] = true
    },
    CostCtrl2 = {
        [PersonalArtifactFunctionState.Shop] = true,
        [PersonalArtifactFunctionState.Compose] = true,
        [PersonalArtifactFunctionState.Decompose] = true,
        [PersonalArtifactFunctionState.Exchange] = true
    },
    ChooseBoard = {
        [PersonalArtifactFunctionState.Compose] = true,
        [PersonalArtifactFunctionState.Decompose] = true,
        [PersonalArtifactFunctionState.Exchange] = true
    },
    BoardCloseBtn = {
        [PersonalArtifactFunctionState.Compose] = true,
        [PersonalArtifactFunctionState.Decompose] = true,
        [PersonalArtifactFunctionState.Exchange] = true
    },
    BoardNoneTip = {},
    FormulaWrap = { [PersonalArtifactFunctionState.Compose] = true },
    DecomposeChooseContainer = { [PersonalArtifactFunctionState.Decompose] = true },
    ExchangeChooseContainer = { [PersonalArtifactFunctionState.Exchange] = true },
    MaterialsPart = { [PersonalArtifactFunctionState.Compose] = true },
    CostChooseContainer = {}
}
local buttonsTimeTickId = 9
local buttonsWatchdogTickId = 10
local buttonsWatchdogMs = 1500
local _defaultCost = "0"
PersonalArtifactCostChooseType = { Cost = 1, HCost = 2, Ticket = 3 }
local artifactIns, shopIns, bagIns, tickManager, refreshTargetPackageCheck, refreshCostPackageCheck = nil
local _ArrayPushBack = TableUtility.ArrayPushBack
local _TableClear = TableUtility.TableClear
local _ArrayRemoveByPredicate = TableUtility.ArrayRemoveByPredicate
local _ArrayShallowCopy = TableUtility.ArrayShallowCopy
local costLabelColor = LuaColor.New(0.37254901960784315, 0.37254901960784315, 0.37254901960784315)

local function comparer(l, r)
    local Type = l.staticData.Type
    local id = l.staticData.id
    local Type2 = r.staticData.Type
    local rs = r.staticData.id
    if Type == Type2 then
        if id == rs then
            return l.id < r.id
        else
            return id < rs
        end
    else
        return Type < Type2
    end
end

local function addDecomposeItems(target, chooseMap, bagType)
    local bag, item, chosen, clone = bagIns:GetBagByType(bagType)
    local source = bag and bag:GetItems()
    if not source then
        return
    end
    for i = 1, #source do
        item = source[i]
        if not bagIns:CheckIsFavorite(item, bagType) and not item:IsPersonalArtifactDebris() then
            chosen, clone = chooseMap[item.id], item:Clone()
            if chosen then
                clone.num = clone.num - chosen.num
            end
            if 0 < clone.num then
                if item.personalArtifactData then
                    if item.personalArtifactData:IsActiveArtifact() then
                        clone.personalArtifactData = item.personalArtifactData:Clone()
                        _ArrayPushBack(target, clone)
                    end
                else
                    _ArrayPushBack(target, clone)
                end
            end
        end
    end
end

local function tryAddFakeDataToItemData(item)
    if not item:IsPersonalArtifact() then
        return
    end
    item.personalArtifactData = PersonalArtifactData.new(item.staticData.id)
    if item.personalArtifactData.isInited then
        item.personalArtifactData:SetFakeData()
    end
end

local function materialSelectComparer(l, r)
    return l.staticData.id < r.staticData.id
end

local function _checkRefreshItem(itemId, cost)
    local myCount = bagIns:GetItemNumByStaticID(itemId, refreshCostPackageCheck)
    return (cost or math.huge) <= myCount, myCount
end

local function addPersonalArtifact(datas, bagType)
    local bag = bagIns:GetBagByType(bagType)
    local bagItems = bag and bag:GetItems()
    local item = nil
    if not bagItems then
        return
    end
    for i = 1, #bagItems do
        item = bagItems[i]
        if item:IsRarePersonalArtifact() and not bagIns:CheckIsFavorite(item, bagType) then
            _ArrayPushBack(datas, item)
        end
    end
end

local function equipSortFunc(l, r)
    if l.equiped == r.equiped then
        local lRefreshed = l.personalArtifactData:IsRefreshed() and 1 or 0
        local rRefreshed = r.personalArtifactData:IsRefreshed() and 1 or 0
        if lRefreshed == rRefreshed then
            local Quality = l.staticData.Quality
            local rQuality = r.staticData.Quality
            if Quality == rQuality then
                local id = l.staticData.id
                local rSId = r.staticData.id
                if id == rSId then
                    return l.id < r.id
                else
                    return id < rSId
                end
            else
                return rQuality < Quality
            end
        else
            return rRefreshed < lRefreshed
        end
    else
        return l.equiped > r.equiped
    end
end

local _limited_alpha = 0.5
local _OptionBtn = {
    Normal = LuaColor.New(0.6196078431372549, 0.33725490196078434, 0),
    Gray = LuaColor.New(0.5137254901960784, 0.5137254901960784, 0.5137254901960784),
    NormalSp = "com_btn_2",
    GraySp = "com_btn_13"
}

function PersonalArtifactFunctionView:Init()
    if not artifactIns then
        artifactIns = PersonalArtifactProxy.Instance
        shopIns = HappyShopProxy.Instance
        bagIns = BagProxy.Instance
        tickManager = TimeTickManager.Me()
        refreshTargetPackageCheck = {
            BagProxy.BagType.RoleEquip, BagProxy.BagType.PersonalArtifact
        }
        refreshCostPackageCheck = GameConfig.PackageMaterialCheck.equip_remould
            or GameConfig.PackageMaterialCheck.default
    end
    for name, _ in pairs(PersonalArtifactFunctionCtrl) do
        self[name] = self:FindGO(name)
    end
    self:_InitComposePreview()
    self:AddEvents()
    self:InitData()
    self:InitTabs()
    self:InitRight()
    self:InitLeft()
end

function PersonalArtifactFunctionView:_InitComposePreview()
    artifactIns:ResetComposePreview()
    artifactIns:SetPreviewFlag(false)
    local viewdata = self.viewdata.viewdata
    if viewdata then
        if viewdata.state then
            self.initializedState = viewdata.state
        elseif viewdata.save_type and viewdata.save_id then
            artifactIns:ProcessSaveData(viewdata.save_type, viewdata.save_id)
            self.initializedState = PersonalArtifactFunctionState.Compose
            artifactIns:SetPreviewFlag(true)
        end
    else
        self.initializedState = PersonalArtifactFunctionState.Default
    end
end

function PersonalArtifactFunctionView:AddEvents()
    self:AddListenEvt(ServiceEvent.SessionShopBuyShopItem, self.OnBuyShopItem)
    self:AddListenEvt(ServiceEvent.SessionShopQueryShopConfigCmd, self.OnQueryShopConfig)
    self:AddListenEvt(ServiceEvent.SessionShopShopDataUpdateCmd, self.OnShopDataUpdate)
    self:AddListenEvt(ServiceEvent.SessionShopServerLimitSellCountCmd, self.OnServerLimitSellCount)
    self:AddListenEvt(ServiceEvent.SessionShopUpdateShopConfigCmd, self.OnUpdateShopConfig)
    self:AddListenEvt(MyselfEvent.ZenyChange, self.OnItemUpdate)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.OnItemUpdate)
    self:AddListenEvt(ItemEvent.EquipUpdate, self.OnPersonalArtifactUpdate)
    self:AddListenEvt(ItemEvent.PersonalArtifactUpdate, self.OnPersonalArtifactUpdate)
    self:AddListenEvt(ServiceUserProxy.RecvLogin, self.CloseSelf)
    self:AddListenEvt(PersonalArtifactDecomposeEvent.PutIn, self.OnDecomposePutIn)
end

function PersonalArtifactFunctionView:InitData()
    self.tipData = { ignoreBounds = {} }
    self.cachedTargetAttrMap = {}
    self.selectedExchangeMaterialData = {}
    self.maxExchangeMaterialCount = 5
    self.decomposeItems = {}
    local cfg = GameConfig.PersonalArtifact
    self.decomposeCostItemId, self.decomposePerCost = cfg.DecomposeCostItemId, cfg.DecomposeCostItemCount
    self.decomposeProductId, self.decomposeProductCfg = cfg.DecomposeProduceItemId, cfg.DecomposeProduceItemCout
end

function PersonalArtifactFunctionView:InitTabs()
    self.tabGrid = self:FindComponent("TabGrid", UIGrid)
    self.tabCollider = self:FindGO("TabCollider")
    local tabGOs = {}
    local tabIconSps = {}
    self.tabToggles = {}
    self.tabIconSps = tabIconSps
    self.tabGOs = tabGOs
    local tabGO, longPress, checkmarkIcon = nil
    for name, state in pairs(PersonalArtifactFunctionState) do
        tabGO = self:FindGO(name .. "Tab")
        if tabGO then
            self:AddClickEvent(tabGO,
                function()
                    self:UpdatePageState(state)
                end)
            self.tabGOs[state] = tabGO
            self.tabIconSps[state] = self:FindComponent("Icon", UISprite, tabGO)
            self.tabToggles[state] = tabGO:GetComponent(UIToggle)
            longPress = tabGO:GetComponent(UILongPress)

            function longPress.pressEvent(obj, pressState)
                self:PassEvent(TipLongPressEvent.PersonalArtifactFunctionView, { pressState, state })
            end

            local iconName = PersonalArtifactFunctionIconName[state]
            IconManager:SetUIIcon(iconName, self.tabIconSps[state])
            checkmarkIcon = self:FindComponent("CheckmarkIcon", UISprite, tabGO)
            IconManager:SetUIIcon(iconName, checkmarkIcon)
        end
    end
    self:AddEventListener(TipLongPressEvent.PersonalArtifactFunctionView, self.OnTabLongPress, self)
end

local skipAnimTipOffset = { 90, 45 }

function PersonalArtifactFunctionView:InitRight()
    self.helpBtn = self:FindGO("HelpBtn")
    self.skipBtnSp = self:FindComponent("SkipBtn", UISprite)
    if self.skipBtnSp then
        self:Hide(self.skipBtnSp)
    end
    self.normalStick = self:FindComponent("NormalStick", UIWidget)
    self:InitShop()
    self:InitCompose()
    self:InitRefresh()
    self:InitDecompose()
    self:InitExchange()
end

function PersonalArtifactFunctionView:InitShop()
    self.shopItemContainer = self:FindGO("ShopItemContainer")
    self.shopItemCtrl = WrapListCtrl.new(self.shopItemContainer, ShopItemCell, "ShopItemCell")
    self.shopItemCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickShopItem, self)
    self.shopItemCtrl:AddEventListener(HappyShopEvent.SelectIconSprite, self.OnClickShopIcon, self)

    function self.shopItemCtrl.scrollView.onDragStarted()
        self.selectGo = nil
        self.buyCell.gameObject:SetActive(false)
        TipManager.CloseTip()
    end

    shopIns:InitShop(nil, 1, GameConfig.PersonalArtifact.ShopID)
end

function PersonalArtifactFunctionView:InitCompose()
    self.composeTitle = self:FindComponent("TitleLab", UILabel, self.ComposeCtrl)
    self.composeTitle.text = ZhString.PersonalArtifact_Title
    self.unavailableComposeBtn = self:FindGO("UnavailableComposeBtn")
    if self.unavailableComposeBtn then
        self:Hide(self.unavailableComposeBtn)
    end
    self.formulaGrid = self.FormulaWrap:GetComponent(UIGrid)
    self.formulaListCtl = ListCtrl.new(self.formulaGrid, PersonalArtifactFormulaCell,
        "PersonalArtifactFormulaCell")
    self.formulaListCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickFormula, self)
    self.formulaListCtl:AddEventListener(EquipChooseCellEvent.ClickItemIcon, self.OnClickFormulaIcon,
        self)
    self.formulaListCells = self.formulaListCtl:GetCells()
    local targetCellParent = self:FindGO("TargetCell", self.ComposeCtrl)
    self.targetCell = PersonalArtifactItemCell.new(targetCellParent)
    self.targetCell:SetData(BagItemEmptyType.Empty)
    self.targetCell:HideIndex()
    self:AddClickEvent(targetCellParent,
        function()
            self.ChooseBoard:SetActive(true)
            self:SetCostChooseBoardVisible(false)
            TipManager.CloseTip()
        end)
    self.materialCells = {}
    local go = nil
    for i = 1, 5 do
        go = self:FindGO("MaterialCell" .. i, self.ComposeCtrl)
        self.materialCells[i] = PersonalArtifactItemCell.new(go)
        self.materialCells[i]:SetIndex(i)
        self.materialCells[i]:SetData(BagItemEmptyType.Empty)
        self.materialCells[i]:HideNum()
        self:AddClickEvent(go,
            function()
                self:OnClickComposeMaterialCell(i)
            end)
    end

    function self.composeCheckFunc(withTip)
        if FunctionUnLockFunc.Me():CheckCanOpen(GameConfig.SystemOpen_MenuId.PersonalArtifactAttr) then
            if BagItemCell.CheckData(self.composeTargetItemData) then
                if self:CheckComposeMaterials() then
                    if self:CheckComposeCostItem() then
                        if not bagIns:CheckBagIsFull(BagProxy.BagType.PersonalArtifact) then
                            return true
                        end
                        if withTip then
                            MsgManager.ShowMsgByID(41339)
                        end
                        return false
                    end
                    if not withTip then
                        return false
                    end
                    MsgManager.ShowMsgByIDTable(25418,
                        self.composeCostItemId and Table_Item[self.composeCostItemId].NameZh)
                    return false
                end
                if withTip then
                    MsgManager.ShowMsgByID(41338)
                end
                return false
            end
            if withTip then
                MsgManager.FloatMsg("", ZhString.PersonalArtifact_NoFormulaTip)
            end
            return false
        end
        if withTip then
            MsgManager.ShowMsgByID(41404)
        end
        return false
    end
end

function PersonalArtifactFunctionView:CheckSafeToggleEnabled()
    local activeSelf = self.safeCheckTog.gameObject.activeSelf
    if not activeSelf then
        return activeSelf
    end
    return self.safeCheckTog.value == true
end

function PersonalArtifactFunctionView:UpdateSafelyBtn()
    local safeOpen = self:CheckSafeToggleEnabled()
    if self.extremeOnly then
        self.refreshBtnLab.text = self:HasAnyTicket() and ZhString.PersonalArtifact_ExtremeRefresh
            or ZhString.PersonalArtifact_ItemNotEnough
        self.HRefreshBtnLab.text = self.refreshBtnLab.text
        return
    end
    if self.costChooseType == PersonalArtifactCostChooseType.HCost then
        self.refreshBtnLab.text = safeOpen and ZhString.PersonalArtifact_HRefresh_Safe
            or ZhString.PersonalArtifact_HRefresh
    else
        self.refreshBtnLab.text = safeOpen and ZhString.PersonalArtifact_Refresh_Safe
            or ZhString.PersonalArtifact_Refresh
    end
    self.HRefreshBtnLab.text = safeOpen and ZhString.PersonalArtifact_HRefresh_Safe
        or ZhString.PersonalArtifact_HRefresh
end

function PersonalArtifactFunctionView:InitRefresh()
    local refreshAttrGrid = self:FindComponent("AttrGrid", UITable, self.ComposeCtrl)
        or self:FindComponent("AttrGrid", UIGrid, self.ComposeCtrl)
    self.refreshAttrGrid = refreshAttrGrid
    if not self.refreshAttrGrid then
        LogUtility.Error("PersonalArtifactFunctionView: AttrGrid 缺少 UITable/UIGrid 布局组件，属性列表将不可用")
    end
    self.refreshAttrListCtl = ListCtrl.new(self.refreshAttrGrid,
        PersonalArtifactRefreshAttributeCell, "PersonalArtifactRefreshAttributeCell")
    self.attrScrollView = Game.GameObjectUtil:FindCompInParents(self.refreshAttrGrid.gameObject,
        UIScrollView)
    self.refreshAttrListCells = self.refreshAttrListCtl:GetCells()
    self.refreshMainCtrlParent = self:FindGO("MainCtrls", self.ComposeCtrl)
    self.safeCheckTog = self:FindComponent("SafeCheckTog", UIToggle, self.refreshMainCtrlParent)
    self.safeCheckLab = self:FindComponent("Label", UILabel, self.safeCheckTog.gameObject)
    self.safeCheckLab.text = ZhString.PersonalArtifact_SafelyCheck
    EventDelegate.Add(self.safeCheckTog.onChange,
        function()
            self:UpdateSafelyBtn()
            self:UpdateRefreshCost()
        end)
    self.costRoot = self:FindComponent("Cost", UISprite, self.refreshMainCtrlParent)
    self.refreshCostItemSp = self:FindComponent("CostItem", UISprite, self.costRoot.gameObject)
    self.refreshCostLabel = self:FindComponent("CostLabel", UILabel, self.costRoot.gameObject)
    self.refreshCostAddBtn = self:FindGO("CostAddBtn", self.costRoot.gameObject)
    self.hCostRoot = self:FindComponent("HCost", UISprite, self.refreshMainCtrlParent)
    self.refreshHCostItemSp = self:FindComponent("HCostItem", UISprite, self.hCostRoot.gameObject)
    self.refreshHCostLabel = self:FindComponent("HCostLabel", UILabel, self.hCostRoot.gameObject)
    self.refreshHCostAddBtn = self:FindGO("HCostAddBtn", self.hCostRoot.gameObject)
    self.refreshBtnParent = self:FindGO("RefreshBtns", self.refreshMainCtrlParent)
    self.saveBtnParent = self:FindGO("SaveBtns", self.refreshMainCtrlParent)
    self.refreshBtnSp = self:FindComponent("RefreshBtn", UISprite, self.refreshBtnParent)
    self.refreshBtnLab = self:FindComponent("Label", UILabel, self.refreshBtnSp.gameObject)
    self.refreshBtnLab.text = ZhString.PersonalArtifact_Refresh
    self.HRefreshBtnSp = self:FindComponent("HRefreshBtn", UISprite, self.refreshBtnParent)
    self.HRefreshBtnLab = self:FindComponent("Label", UILabel, self.HRefreshBtnSp.gameObject)
    self.HRefreshBtnLab.text = ZhString.PersonalArtifact_HRefresh
    self.HRefreshBtnSp.gameObject:SetActive(false)

    local function tryRefreshFunc()
        if artifactIns:IsInPreview() then
            return
        end
        if not self.clickButtonEnabled then
            return
        end
        local costType = self.costChooseType
        if costType then
            if costType == PersonalArtifactCostChooseType.Ticket then
                self:TryExtremeRefresh()
                return
            end
            if self.fragmentLimited then
                return
            end
            if not self:CheckRefresh() then
                return
            end
            if self:CheckRefreshAttrsAllMax() then
                MsgManager.ShowMsgByID(41399)
                return
            end
            self:SetButtonsEnabled(false)
            tickManager:CreateOnceDelayTick(500,
                function(self)
                    self:SetButtonsEnabled(true)
                end,
                self, buttonsTimeTickId)
            ServiceItemProxy.Instance:CallPersonalArtifactRemouldItemCmd(self.composeTargetItemData.id,
                self:GetRemouldType())
            return
        end
        if self.extremeOnly then
            MsgManager.FloatMsgTableParam(nil,
                self:HasAnyTicket() and ZhString.PersonalArtifact_JumpProgressExceed
                    or ZhString.PersonalArtifact_ItemNotEnough)
        else
            MsgManager.FloatMsgTableParam(nil, ZhString.PersonalArtifact_NoCostChooseTip)
        end
    end

    self:AddButtonEvent("RefreshBtn",
        function()
            tryRefreshFunc()
        end)
    self:AddButtonEvent("HRefreshBtn",
        function()
            tryRefreshFunc()
        end)
    local saveBtn = self:FindGO("SaveBtn", self.saveBtnParent)
    local saveBtnLab = self:FindComponent("Label", UILabel, saveBtn)
    saveBtnLab.text = ZhString.PersonalArtifact_Save
    self:AddClickEvent(saveBtn,
        function()
            if not self.clickButtonEnabled then
                return
            end
            if self.composeTargetItemData then
                ServiceItemProxy.Instance:CallPersonalArtifactAttrSaveItemCmd(self.composeTargetItemData.id,
                    true)
                return
            end
            LogUtility.Error("Cannot get target item while saving!")
        end)
    local cancelBtn = self:FindGO("CancelBtn", self.saveBtnParent)
    local cancelBtnLab = self:FindComponent("Label", UILabel, cancelBtn)
    cancelBtnLab.text = ZhString.PersonalArtifact_Quit

    function self.cancelSavingFunc()
        ServiceItemProxy.Instance:CallPersonalArtifactAttrSaveItemCmd(self.composeTargetItemData.id,
            false)
    end

    self:AddClickEvent(cancelBtn,
        function()
            if not self.clickButtonEnabled then
                return
            end
            if not self.composeTargetItemData then
                LogUtility.Error("Cannot get target item while cancelling save!")
                return
            end
            if self:CheckHasBetterRefreshAttrToSave() then
                MsgManager.ConfirmMsgByID(41342, self.cancelSavingFunc)
            else
                self.cancelSavingFunc()
            end
        end)
    self:AddClickEvent(self.refreshCostAddBtn,
        function()
            if not self.clickButtonEnabled then
                return
            end
            if self.fragmentLimited then
                return
            end
            if artifactIns:IsInPreview() then
                return
            end
            self:UpdatePageState(PersonalArtifactFunctionState.Shop)
        end)
    self:AddClickEvent(self.refreshHCostAddBtn,
        function()
            if self.fragmentLimited then
                return
            end
            if artifactIns:IsInPreview() then
                return
            end
            if self.clickButtonEnabled then
                FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TShop,
                    FunctionNewRecharge.InnerTab.Shop_Recommend)
                return
            else
                return
            end
        end)
end

function PersonalArtifactFunctionView:InitDecompose()
    self.decomposeTipLabelGO = self:FindGO("TipLabel", self.DecomposeCtrl)
    self.decomposeNoneTip = self:FindGO("NoneTip", self.DecomposeCtrl)
    local noneTipLabel = self:FindComponent("Label", UILabel, self.decomposeNoneTip)
    noneTipLabel.text = Table_Sysmsg[41334].Text
    self.decomposeListContainer = self:FindGO("ItemContainer", self.DecomposeCtrl)
    self.decomposeListCtl = WrapListCtrl.new(self.decomposeListContainer, BagItemCell, "BagItemCell",
        nil, 5, 100)
    self.decomposeListCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickDecomposeListCell,
        self)
    self.decomposeResultGrid = self:FindComponent("ResultGrid", UIGrid, self.DecomposeCtrl)
    self.decomposeResultCtl = UIGridListCtrl.new(self.decomposeResultGrid, DecomposeItemCell,
        "DecomposeItemCell")
    self.decomposeResultCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickDecomposeResultCell,
        self)
    self.decomposeCostLabel = self:FindComponent("Cost", UILabel, self.DecomposeCtrl)
    self.decomposeCostSp = self:FindComponent("Sprite", UISprite, self.decomposeCostLabel.gameObject)
    IconManager:SetItemIcon(Table_Item[self.decomposeCostItemId].Icon, self.decomposeCostSp)
    self.decomposeChooseCtl = WrapListCtrl.new(self.DecomposeChooseContainer, EquipChooseCell,
        "EquipChooseCell")
    self.decomposeChooseCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickDecomposeChooseCell,
        self)
    self.decomposeChooseCtl:AddEventListener(EquipChooseCellEvent.ClickItemIcon,
        self.OnClickDecomposeChooseCellIcon, self)
    self.unavailableDecomposeBtn = self:FindGO("UnavailableDecomposeBtn")
    self.decomposeBtn = self:FindGO("DecomposeBtn")
    self:AddClickEvent(self.decomposeBtn,
        function()
            if not self:CheckDecomposeCost(true) then
                return
            end
            if bagIns:CheckBagIsFull(BagProxy.BagType.MainBag) then
                MsgManager.ShowMsgByID(989)
                return
            end
            MsgManager.ConfirmMsgByID(41335,
                function()
                    PersonalArtifactProxy.CallDecompose(self.decomposeItems)
                end)
        end)
end

function PersonalArtifactFunctionView:InitExchange()
    self.exchangeEffContainer = self:FindGO("EffectContainer", self.ExchangeCtrl)
    self.exchangeMainLabel = self:FindComponent("MainLabel", UILabel, self.ExchangeCtrl)
    local itemCell = self:LoadPreferb("cell/BagItemCell",
        self:FindGO("TargetCell", self.ExchangeCtrl))
    self.exchangeTargetCell = BagItemCell.new(itemCell)
    self:AddClickEvent(itemCell,
        function()
            self:OnClickExchangeTargetCell()
        end)
    local longPress = itemCell:GetComponent(UILongPress)
    longPress.pressTime = 0.5

    function longPress.pressEvent(obj, isPressing)
        if isPressing then
            self:ShowItemTip(self.exchangeTargetCell.data, nil, NGUIUtil.AnchorSide.Right, 30)
            self.isClickOnTargetCellDisabled = true
            return
        else
            return
        end
    end

    self.exchangeTargetCellItemPart = self:FindGO("Common_ItemCell", itemCell)
    self.exchangeCostSp = self:FindComponent("CostSprite", UISprite, self.ExchangeCtrl)
    self.exchangeCostLabel = self:FindComponent("CostLabel", UILabel, self.ExchangeCtrl)
    local exchangeBtn = self:FindGO("ExchangeBtn")
    self:AddClickEvent(exchangeBtn,
        function()
            if self.clickButtonEnabled then
                self:TryExchange()
                return
            else
                return
            end
        end)
    self.exchangeBtnBgSp = exchangeBtn:GetComponent(UISprite)
    self.exchangeBtnLabel = self:FindComponent("Label", UILabel, exchangeBtn)
    self.exchangeMaterialGO = self:FindGO("5Material")
    self.exchangeMaterialListCtrl = ListCtrl.new(self:FindComponent("Grid", UIGrid,
            self.exchangeMaterialGO),
        MaterialSelectItemCell, "MaterialSelectItemCell")
    self.exchangeMaterialListCtrl:AddEventListener(MouseEvent.MouseClick,
        self.OnClickExchangeMaterialCell, self)
    self.exchangeMaterialListCtrl:AddEventListener(ItemEvent.ItemDeselect,
        self.OnClickExchangeMaterialCell, self)
    self.exchangeMaterialSelectCtrl = WrapListCtrl.new(self.ExchangeChooseContainer,
        PersonalArtifactExchangeItemCell, "BagItemCell", nil, 5, 100, true)
    self.exchangeMaterialSelectCtrl:AddEventListener(MouseEvent.MouseClick,
        self.OnClickExchangeMaterialSelectCell, self)
    self.exchangeMaterialSelectCtrl:AddEventListener(MouseEvent.LongPress,
        self.OnLongPressExchangeMaterialSelectCell, self)
    self.exchangeMaterialSelectCells = self.exchangeMaterialSelectCtrl:GetCells()
end

function PersonalArtifactFunctionView:InitLeft()
    self:InitBuyItemCell()
    self:InitCostCtrls()
    self.chooseBoardTitle = self:FindComponent("BoardTitle", UILabel)
    self.boardPanel = self:FindComponent("BoardScrollView", UIPanel)
    self:AddButtonEvent("BoardCloseBtn",
        function()
            local inCostChoose = self.CostChooseContainer and self.CostChooseContainer.activeSelf
            if not inCostChoose then
                self.ChooseBoard:SetActive(false)
            end
            self:SetCostChooseBoardVisible(false)
        end)
    self:InitCostChoose()
end

function PersonalArtifactFunctionView:InitBuyItemCell()
    local go = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell("HappyShopBuyItemCell"))
    if go then
        go.transform:SetParent(self.gameObject.transform, false)
        self.buyCell = HappyShopBuyItemCell.new(go)
        self.buyCell:AddCloseWhenClickOtherPlaceCallBack(self)
        self.buyCell.closeWhenClickOtherPlace:AddTarget(self.shopItemContainer.transform)
        go:SetActive(false)
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:InitCostCtrls()
    self.costSps, self.costLabels = {}, {}
    local go = nil
    for i = 1, 2 do
        go = self:FindGO("CostCtrl" .. i)
        self.costSps[i] = go:GetComponent(UISprite)
        self.costLabels[i] = self:FindComponent("Label", UILabel, go)
    end
end

function PersonalArtifactFunctionView:OnEnter()
    self:UpdateExtremeMode()
    SaveInfoProxy.Instance:CheckHasInfo(SaveInfoEnum.Branch)
    PersonalArtifactFunctionView.super.OnEnter(self)
    self:SetButtonsEnabled(true)
    if not artifactIns:IsInPreview() then
        self:CameraRotateToMe()
    end
    if self.extremeOnly then
        self.initializedState = PersonalArtifactFunctionState.Compose
    end
    self:UpdatePageState(self.initializedState)
    self:HideOtherTab()
end

function PersonalArtifactFunctionView:UpdateExtremeMode()
    local viewdata = self.viewdata and self.viewdata.viewdata
    local panel = self.viewdata and self.viewdata.view
    local extremeOnly
    if panel == nil or panel ~= PanelConfig.PersonalArtifactExtremeView then
        extremeOnly = viewdata ~= nil and viewdata.extremeOnly == true
    else
        extremeOnly = true
    end
    self.extremeOnly = extremeOnly
    if not self.composeTitle then
        return
    end
    self.composeTitle.text = self.extremeOnly and ZhString.PersonalArtifact_ExtremeTitle
        or ZhString.PersonalArtifact_Title
end

function PersonalArtifactFunctionView:HideOtherTab()
    if not artifactIns:IsInPreview() and not self.extremeOnly then
        return
    end
    local keepState = self.extremeOnly and PersonalArtifactFunctionState.Compose
        or self.initializedState
    for state, obj in pairs(self.tabGOs) do
        obj:SetActive(state == keepState)
    end
    self.tabGrid:Reposition()
end

function PersonalArtifactFunctionView:OnExit()
    tickManager:ClearTick(self)
    if not artifactIns:IsInPreview() then
        self:CameraReset()
    end
    PersonalArtifactFunctionView.super.OnExit(self)
    TimeLimitShopProxy.Instance:viewPopUp()
end

function PersonalArtifactFunctionView:OnTabLongPress(param)
    local item = param[1]
    local state = param[2]
    TabNameTip.OnLongPress(item, PersonalArtifactFunctionTitle[state], nil, self.tabIconSps[state])
end

function PersonalArtifactFunctionView:OnBuyShopItem(note)
    self:UpdateShopInfo()
end

function PersonalArtifactFunctionView:OnQueryShopConfig(note)
    self:UpdateShopInfo(true)
end

function PersonalArtifactFunctionView:OnShopDataUpdate(note)
    self:UpdateShopInfo()
end

function PersonalArtifactFunctionView:OnServerLimitSellCount(note)
    self:UpdateShopInfo()
end

function PersonalArtifactFunctionView:OnUpdateShopConfig(note)
    self:UpdateShopInfo(true)
end

function PersonalArtifactFunctionView:UpdateFormulaChoose()
    local chooseid = self.composeTargetItemData and self.composeTargetItemData.id
    local cells = self.formulaListCells
    for i = 1, #cells do
        cells[i]:SetChoose(chooseid)
    end
end

function PersonalArtifactFunctionView:OnPersonalArtifactUpdate()
    if self.state == PersonalArtifactFunctionState.Compose then
        if self.composeTargetItemData then
            local staticId = self.composeTargetItemData.staticData.id
            self.composeTargetItemData = artifactIns:TryGetPersonalArtifactItem(self.composeTargetItemData.id)
            if not self.composeTargetItemData then
                self.composeTargetItemData = artifactIns:TryGetPersonalArtifactItems(staticId, true)
            end
        end
        self:UpdateComposeTargetCell(self.composeTargetItemData)
        self:UpdateFormulaList()
        self:UpdateFormulaChoose()
    elseif self.state == PersonalArtifactFunctionState.Decompose then
        _TableClear(self.decomposeItems)
        self:UpdateDecompose()
    elseif self.state == PersonalArtifactFunctionState.Exchange then
        _TableClear(self.selectedExchangeMaterialData)
        self:UpdateSelectedExchangeMaterial()
        self:UpdateExchangeMaterialSelectList(true)
    end
end

function PersonalArtifactFunctionView:OnItemUpdate()
    self:UpdateCostCtrls()
    self:UpdateCostChooseSlot()
    self:UpdateRefreshCost()
end

function PersonalArtifactFunctionView:OnDecomposePutIn(note)
    return PersonalArtifactDecomposeView.OnPutIn(self, note)
end

function PersonalArtifactFunctionView:OnClickShopItem(cellCtl)
    if self.currentShopItem ~= cellCtl then
        if self.currentShopItem then
            self.currentShopItem:SetChoose(false)
        end
        cellCtl:SetChoose(true)
        self.currentShopItem = cellCtl
    end
    local id = cellCtl.data
    local data = shopIns:GetShopItemDataByTypeId(id)
    local go = cellCtl.gameObject
    if self.selectGo == go then
        self.selectGo = nil
        return
    end
    self.selectGo = go
    if not data then
        return
    end
    if data:GetLock() then
        FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID, true)
        self.buyCell.gameObject:SetActive(false)
        return
    end
    shopIns:SetSelectId(id)
    self:UpdateBuyItemInfo(data)
end

function PersonalArtifactFunctionView:OnClickShopIcon(cellCtl)
    local data = shopIns:GetShopItemDataByTypeId(cellCtl.data)
    if not data or not data.goodsID then
        self.buyCell.gameObject:SetActive(false)
        self.selectGo = nil
        return
    end
    if #self.tipData.ignoreBounds == 0 then
        _ArrayPushBack(self.tipData.ignoreBounds, self.shopItemContainer)
    end
    self:ShowItemTip(data:GetItemData(), nil, nil, -180)
    self.buyCell.gameObject:SetActive(false)
    self.selectGo = nil
end

function PersonalArtifactFunctionView:OnClickFormula(cell)
    local itemid = cell and cell.data and cell.data.staticData and cell.data.staticData.id
    if itemid then
        self:UpdateComposeTargetCell(cell.data)
        self:UpdateFormulaChoose()
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:OnClickFormulaIcon(data)
    self:ShowItemTip(data, nil, NGUIUtil.AnchorSide.Right, -100)
end

function PersonalArtifactFunctionView:OnClickComposeMaterialCell(index)
    if not BagItemCell.CheckData(self.composeTargetItemData) then
        return
    end
    local cell = self.materialCells[index]
    if not cell or not BagItemCell.CheckData(cell.data) then
        return
    end
    self.chooseMaterialCellIndex = index
    local data = self.materialCells[index].data
    if not BagItemCell.CheckData(data) then
        return
    end
    do
        local mats = self:_GetMaterialsByIndexOfTargetFormulaData(index)
        self:ShowComposeItemTip(0 < #mats and mats[1] or data.staticData.id)
    end
end

function PersonalArtifactFunctionView:OnClickDecomposeResultCell(cellCtl)
    if not cellCtl or not cellCtl.data then
        return
    end
    local tip = self:ShowItemTip(cellCtl.data, nil, nil, -180)
    if tip then
        tip:AddIgnoreBounds(self.decomposeResultGrid)
    end
end

function PersonalArtifactFunctionView:OnClickDecomposeListCell(cellCtl)
    local data = cellCtl and cellCtl.data
    if not data then
        return
    end
    if self.decomposeItems[data.id] then
        self.decomposeItems[data.id] = nil
        self:UpdateDecompose()
    end
end

local decomposeFuncConfig = { 72 }

function PersonalArtifactFunctionView:OnClickDecomposeChooseCell(cellCtl)
    self.ChooseBoard:SetActive(true)
    local itemData = cellCtl and cellCtl.data
    if not itemData then
        return
    end
    local chooseData = self:GetDecomposeItems()
    if #chooseData >= self:GetMaxDecomposeCount() then
        MsgManager.ShowMsgByID(244)
        return
    end
    if 1 < itemData.num then
        self:ShowItemTip(itemData, nil, nil, 200, nil, decomposeFuncConfig)
    elseif itemData.num == 1 then
        self:_PutIn(itemData, 1)
    else
        LogUtility.WarningFormat("Num of the item is 0. There must be sth wrong.")
    end
end

function PersonalArtifactFunctionView:OnClickDecomposeChooseCellIcon(cellCtl)
    local data = cellCtl and cellCtl.data
    if not data then
        return
    end
    local tip = self:ShowItemTip(data, nil, NGUIUtil.AnchorSide.Right, -100)
    if not tip then
        return
    end
    for _, cell in pairs(self.decomposeChooseCtl:GetCells()) do
        tip:AddIgnoreBounds(cell.itemCell.icon.gameObject)
    end
end

function PersonalArtifactFunctionView:OnClickExchangeTargetCell()
    if self.isClickOnTargetCellDisabled then
        self.isClickOnTargetCellDisabled = nil
        return
    end
    self.ChooseBoard:SetActive(false)
    self.exchangeCandidates = self.exchangeCandidates or {}
    if not next(self.exchangeCandidates) then
        for id, data in pairs(GameConfig.PersonalArtifact.ExchangeItem) do
            if 0 < data.quality then
                _ArrayPushBack(self.exchangeCandidates, ItemData.new("TargetSelect" .. id, id))
            end
        end
    end
    table.sort(self.exchangeCandidates,
        function(l, r)
            return l.id < r.id
        end)
    if 1 < #self.exchangeCandidates then
        self:OnClickExchangeTargetSelectCell(self.exchangeCandidates[1])
    elseif #self.exchangeCandidates == 1 then
        self:OnClickExchangeTargetSelectCell(self.exchangeCandidates[1])
    else
        LogUtility.Warning("There is no candidates for exchanging")
    end
end

function PersonalArtifactFunctionView:OnClickExchangeTargetSelectCell(data)
    self.ChooseBoard:SetActive(true)
    self:SetItemToExchange(data)
end

function PersonalArtifactFunctionView:OnClickExchangeMaterialCell(cellCtl)
    if not self.exchangeTargetFragmentStaticId then
        MsgManager.ShowMsgByID(41332)
        return
    end
    if self.clickButtonEnabled then
        self.ChooseBoard:SetActive(true)
        local data = cellCtl.data
        _ArrayRemoveByPredicate(self.selectedExchangeMaterialData,
            function(item)
                local CheckData = BagItemCell.CheckData(data)
                if not CheckData then
                    return CheckData
                end
                return data.id == item.id
            end)
        self:UpdateSelectedExchangeMaterial()
        self:UpdateExchangeMaterialSelectList()
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:OnClickExchangeMaterialSelectCell(cellCtl)
    if not self.clickButtonEnabled then
        return
    end
    if self.isClickOnListCtrlDisabled then
        self.isClickOnListCtrlDisabled = nil
        return
    end
    local data = cellCtl and cellCtl.data
    if not data then
        return
    end
    for _, cell in pairs(self.exchangeMaterialSelectCells) do
        cell:SetChooseId(data and data.id or 0)
    end
    if not (#self.selectedExchangeMaterialData < self.maxExchangeMaterialCount) then
        return
    end
    if 0 < self:GetUnselectedExchangeCountByStaticId(data.id) then
        local cloneData = data:Clone()
        cloneData:SetItemNum(1)
        _ArrayPushBack(self.selectedExchangeMaterialData, cloneData)
    end
    self:UpdateSelectedExchangeMaterial()
    self:UpdateExchangeMaterialSelectList()
end

function PersonalArtifactFunctionView:OnLongPressExchangeMaterialSelectCell(param)
    local item = param[1]
    local cellCtl = param[2]
    if item and cellCtl and cellCtl.data then
        self:ShowItemTip(bagIns:GetItemByGuid(cellCtl.data.id), nil, NGUIUtil.AnchorSide.Right, 180)
        self.isClickOnListCtrlDisabled = true
    end
end

function PersonalArtifactFunctionView:UpdatePageState(state)
    if not state then
        return
    end
    if self.state and self.state == state then
        return
    end
    self.state = state
    self.tabToggles[self.state].value = true
    for name, cfg in pairs(PersonalArtifactFunctionCtrl) do
        if cfg[self.state] then
            self[name]:SetActive(true)
        else
            self[name]:SetActive(false)
        end
    end
    self.helpId = PersonalArtifactFunctionHelpId[self.state]
    self:TryOpenHelpViewById(self.helpId, nil, self.helpBtn)
    self.chooseBoardTitle.text = PersonalArtifactFunctionChooseBoardTitle[self.state] or ""
    self.skipAutoChooseCost = true
    self:ResetCostChoose()
    self.skipAutoChooseCost = nil
    self:UpdateCostCtrls()
    if state == PersonalArtifactFunctionState.Shop then
        self:UpdateShopInfo(true)
    elseif state == PersonalArtifactFunctionState.Compose then
        self:UpdateFormulaList(true)
        self:TryAutoPickFormula()
    elseif state == PersonalArtifactFunctionState.Decompose then
        self:OnPersonalArtifactUpdate()
    elseif state == PersonalArtifactFunctionState.Exchange then
        self:SetItemToExchange()
        self:UpdateSelectedExchangeMaterial()
        self:OnClickExchangeTargetCell()
        if self.exchangeBackEffect then
            self.exchangeBackEffect:ResetAction("ronghe_1", 0, true)
        else
            self:PlayUIEffect(EffectMap.UI.GemViewSynthetic, self.exchangeEffContainer, false,
                function(obj, args, assetEffect)
                    self.exchangeBackEffect = assetEffect
                    self.exchangeBackEffect:ResetAction("ronghe_1", 0, true)
                end)
        end
        self:SetExchangeBtnActive(false)
    end
end

function PersonalArtifactFunctionView:UpdateCostCtrls(state)
    if not state then
        state = self.state
    end
    if state == PersonalArtifactFunctionState.Shop then
        local moneyTypes = shopIns:GetMoneyType() or _EmptyTable
        for i = 1, #self.costSps do
            self:_UpdateCostCtrl(i, moneyTypes[i])
        end
    elseif state == PersonalArtifactFunctionState.Compose
        or state == PersonalArtifactFunctionState.Exchange then
        self:_UpdateCostCtrl(1, GameConfig.MoneyId.Zeny)
        self:_UpdateCostCtrl(2)
    elseif state == PersonalArtifactFunctionState.Decompose then
        self:_UpdateCostCtrl(1, GameConfig.MoneyId.Zeny)
        self:_UpdateCostCtrl(2, self.decomposeProductId)
    end
end

function PersonalArtifactFunctionView:_UpdateCostCtrl(index, moneyId)
    if not index or not self.costSps[index] then
        return
    end
    if not moneyId or not Table_Item[moneyId] then
        self.costSps[index].gameObject:SetActive(false)
    else
        IconManager:SetItemIcon(Table_Item[moneyId].Icon, self.costSps[index])
        self.costSps[index].gameObject:SetActive(true)
        self.costLabels[index].text = StringUtil.NumThousandFormat(shopIns:GetItemNum(moneyId))
    end
end

function PersonalArtifactFunctionView:UpdateShopInfo(isReset)
    if self.state ~= PersonalArtifactFunctionState.Shop then
        return
    end
    local datas = shopIns:GetShopItems()
    if datas then
        self.shopItemCtrl:ResetDatas(datas)
        shopIns:SetSelectId(nil)
    end
    if isReset == true then
        self:UpdateCostCtrls()
        self.shopItemCtrl:ResetPosition()
        self.buyCell.gameObject:SetActive(false)
    end
    self.currentShopItem = nil
    self.selectGo = nil
end

function PersonalArtifactFunctionView:UpdateBuyItemInfo(data)
    if not data then
        return
    end
    local itemType = data.itemtype
    if not itemType or itemType == 2 then
        self.buyCell.gameObject:SetActive(false)
    else
        self.buyCell:SetData(data)
        self.buyCell:UpdateConfirmBtn(shopIns:GetCanBuyCount(data) ~= 0)
        self.buyCell.gameObject:SetActive(true)
        TipManager.CloseTip()
    end
end

function PersonalArtifactFunctionView:InitCostChoose()
    self.CostChooseCell = self:FindGO("CostChooseCell", self.MaterialsPart)
    self.costChooseCell = MaterialItemCell1.new(self.CostChooseCell)
    self.stepTip = self:FindComponent("StepTip", UILabel, self.ComposeCtrl)
    if self.stepTip then
        self.stepTipGO = self.stepTip.gameObject
        self.stepTip.text = ZhString.PersonalArtifact_ExtremeStepTip
    end
    self:EnsureCostChooseCellDepth()
    self:AddClickEvent(self.CostChooseCell,
        function()
            self:OnClickCostChooseCell()
        end)
    self.costChooseCell:AddEventListener(MaterialItemCell1.Event.Delete,
        self.OnClickCostChooseDelete, self)
    local costChooseLayout = self.CostChooseContainer:GetComponent(UITable)
        or self.CostChooseContainer:GetComponent(UIGrid)
    if costChooseLayout then
        self.costChooseCtl = ListCtrl.new(costChooseLayout, MaterialChooseCell1,
            "MaterialChooseCell1")
        self.costChooseCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickCostChooseData, self)
        self.costChooseCtl:SetAddCellHandler(self.OnAddCostChooseCell, self)
        local costChooseType = nil
        local selectedTicketId = nil
        self.selectedTicketPct = nil
        self.selectedTicketId = selectedTicketId
        self.costChooseType = costChooseType
        self.ticketPreviewPct = nil
        return
    end
    LogUtility.Error("PersonalArtifactFunctionView: CostChooseContainer 缺少 UITable/UIGrid 布局组件，材料选择列表不可用")
end

function PersonalArtifactFunctionView:EnsureCostChooseCellDepth()
    local cellWidget = self.CostChooseCell and self.CostChooseCell:GetComponent(UIWidget)
    if not cellWidget then
        return
    end
    local partSprite = self.MaterialsPart and self.MaterialsPart:GetComponent(UISprite)
    local baseDepth = partSprite and partSprite.depth or 0
    if cellWidget.depth <= baseDepth then
        cellWidget.depth = baseDepth + 1
    end
end

function PersonalArtifactFunctionView:OnAddCostChooseCell(cellCtrl)
    cellCtrl:SetValidEvent(PersonalArtifactFunctionView.CheckCostChooseValid, self)
    self:AddClickEvent(cellCtrl.gameObject,
        function()
            local data = cellCtrl.data
            if data and not self:IsCostChooseValid(data) then
                MsgManager.FloatMsgTableParam(nil, ZhString.PersonalArtifact_JumpProgressExceed)
            end
        end)
end

function PersonalArtifactFunctionView.CheckCostChooseValid(param, data)
    return param:IsCostChooseValid(data)
end

function PersonalArtifactFunctionView:IsCostChooseValid(data)
    if not data then
        return false
    end
    if artifactIns:IsInPreview() then
        return false
    end
    if data.costChooseType == PersonalArtifactCostChooseType.Ticket then
        return self:IsCostChooseTicketValid(data.ticketPct)
    else
        return not self.fragmentLimited
    end
end

function PersonalArtifactFunctionView:IsCostChooseTicketValid(pct)
    if not pct then
        pct = self.selectedTicketPct
    end
    local paData = self.composeTargetItemData and self.composeTargetItemData.personalArtifactData
    if not pct or not paData or not paData:CheckValid() then
        return false
    else
        return self:HasAttrBelowTicket(paData, pct)
    end
end

function PersonalArtifactFunctionView:HasAttrBelowTicket(paData, pct)
    local attrs = paData and paData.attrs
    if not attrs then
        return false
    end
    for i = 1, #attrs do
        local attr = attrs[i]
        local sData = artifactIns:GetStaticAttrDataByIdAndValue(attr.id, attr.value or 0)
        if sData then
            if PersonalArtifactProxy.GetRealValue(attr.value or 0) < sData.AttrMax * pct / 100 then
                return true
            end
        elseif attr.fake then
            return true
        end
    end
    return false
end

function PersonalArtifactFunctionView:ResetCostChoose()
    self.costChooseType, self.selectedTicketId, self.selectedTicketPct = nil, nil, nil
    self:SetCostChooseBoardVisible(false)
    self:UpdateCostChooseState()
end

function PersonalArtifactFunctionView:GetCostChooseDatas()
    local datas = {}
    local sData = self.targetFormulaStaticData
    if not sData then
        return datas
    end
    if self.extremeOnly then
        local ticketCfg = GameConfig.PersonalArtifact.AttrTicket or _EmptyTable
        local ticketIds = {}
        for ticketId, pct in pairs(ticketCfg) do
            if 0 < (bagIns:GetItemNumByStaticID(ticketId, refreshCostPackageCheck) or 0) then
                ticketIds[#ticketIds + 1] = ticketId
            end
        end
        table.sort(ticketIds,
            function(l, r)
                local item = ticketCfg[l]
                local rp = ticketCfg[r]
                if item == rp then
                    return l < r
                else
                    return item < rp
                end
            end)
        for i = 1, #ticketIds do
            local ticketId = ticketIds[i]
            local data = self:_CreateCostChooseData(ticketId, PersonalArtifactCostChooseType.Ticket,
                string.format(ZhString.PersonalArtifact_CostTicketName,
                    tostring(ticketCfg[ticketId])))
            data.ticketPct = ticketCfg[ticketId]
            _ArrayPushBack(datas, data)
        end
        return datas
    end
    local costData = sData.RefreshCost and sData.RefreshCost[1]
    local hCostData = sData.RefreshCostAdvance and sData.RefreshCostAdvance[1]
    if costData then
        _ArrayPushBack(datas,
            self:_CreateCostChooseData(costData[1], PersonalArtifactCostChooseType.Cost,
                ZhString.PersonalArtifact_CostUseNormal))
    end
    if hCostData then
        _ArrayPushBack(datas,
            self:_CreateCostChooseData(hCostData[1], PersonalArtifactCostChooseType.HCost,
                ZhString.PersonalArtifact_CostUseAdvance))
    end
    return datas
end

function PersonalArtifactFunctionView:_CreateCostChooseData(itemId, costChooseType, effectName)
    local data = ItemData.new("CostChoose" .. tostring(costChooseType), itemId)
    data.num = bagIns:GetItemNumByStaticID(itemId, refreshCostPackageCheck)
    data.costChooseType = costChooseType
    if effectName then
        data:SetSpecialName(string.format(ZhString.PersonalArtifact_CostChooseNameFormat,
            data:GetName(), effectName))
    end
    return data
end

function PersonalArtifactFunctionView:ShowCostChooseBoard()
    if artifactIns:IsInPreview() then
        return
    end
    if self.extremeOnly then
        return
    end
    if self.costChooseCtl then
        self.ChooseBoard:SetActive(true)
        self:SetCostChooseBoardVisible(true)
        self.chooseBoardTitle.text = ZhString.PersonalArtifact_CostChooseTitle
        self.costChooseCtl:ResetDatas(self:GetCostChooseDatas())
        self.costChooseCtl:ResetPosition()
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:SetCostChooseBoardVisible(visible)
    if self.CostChooseContainer then
        self.CostChooseContainer:SetActive(visible and true or false)
    end
    if self.FormulaWrap and self.state == PersonalArtifactFunctionState.Compose then
        self.FormulaWrap:SetActive(not visible)
    end
    if visible then
        return
    end
    self.chooseBoardTitle.text = PersonalArtifactFunctionChooseBoardTitle[self.state] or ""
end

function PersonalArtifactFunctionView:OnClickCostChooseData(cellCtl)
    local data = cellCtl and cellCtl.data
    if not data then
        return
    end
    if self:IsCostChooseValid(data) then
        self:_ApplyCostChooseData(data)
        self:SetCostChooseBoardVisible(false)
        self:UpdateCostChooseState()
        return
    end
    MsgManager.FloatMsgTableParam(nil, ZhString.PersonalArtifact_JumpProgressExceed)
end

function PersonalArtifactFunctionView:_ApplyCostChooseData(data)
    local isTicket = data.costChooseType == PersonalArtifactCostChooseType.Ticket
    self.costChooseType = data.costChooseType
    self.selectedTicketId = isTicket and data.staticData.id or nil
    self.selectedTicketPct = isTicket and data.ticketPct or nil
end

function PersonalArtifactFunctionView:TryAutoChooseCost()
    local datas = self:GetCostChooseDatas()
    for i = 1, #datas do
        local data = datas[i]
        local valid = nil
        if data.costChooseType == PersonalArtifactCostChooseType.Ticket then
            valid = self:IsCostChooseValid(data)
        else
            valid = 0 < (data.num or 0)
        end
        if valid then
            self:_ApplyCostChooseData(data)
            return true
        end
    end
    return false
end

function PersonalArtifactFunctionView:UpdateCostChooseState()
    local paData = self.composeTargetItemData and self.composeTargetItemData.personalArtifactData
    local canRemould
    if paData == nil then
        canRemould = false
    else
        canRemould = paData:CheckValid() and not artifactIns:IsInPreview()
    end
    if canRemould then
        if self.costChooseType == nil and not self.skipAutoChooseCost and not self.isRefreshSaveMode then
            self:TryAutoChooseCost()
        end
        if self.costChooseType
            and self.costChooseType ~= PersonalArtifactCostChooseType.Ticket
            and self.fragmentLimited then
            self.costChooseType, self.selectedTicketId, self.selectedTicketPct = nil, nil, nil
        end
        local costType = self.costChooseType
        if costType == PersonalArtifactCostChooseType.Ticket then
            if (bagIns:GetItemNumByStaticID(self.selectedTicketId, refreshCostPackageCheck) or 0)
                <= 0
                or not self:IsCostChooseTicketValid() then
                self.costChooseType, self.selectedTicketId, self.selectedTicketPct = nil, nil, nil
                costType = nil
            end
        end
        local isTicket = costType == PersonalArtifactCostChooseType.Ticket
        if not isTicket and self.ticketPreviewPct and not self.isRefreshSaveMode then
            self:ClearTicketAttrsPreview()
        end
        local signature = tostring(costType) .. "_" .. tostring(self.selectedTicketPct)
        if signature ~= self.lastCostChooseSignature then
            self.lastCostChooseSignature = signature
            self:UpdateFormulaListState()
        end
        local hasChoose = costType ~= nil
        if self.isRefreshSaveMode
            and self.CostChooseContainer
            and self.CostChooseContainer.activeSelf then
            self:SetCostChooseBoardVisible(false)
        end
        local inCompose
        if self.state == PersonalArtifactFunctionState.Compose then
            inCompose = not self.isRefreshSaveMode
        else
            inCompose = false
        end
        self.MaterialsPart:SetActive(inCompose and not self.extremeOnly)
        self.CostChooseCell:SetActive(true)
        if self.stepTipGO then
            self.stepTipGO:SetActive(inCompose and self.extremeOnly)
        end
        self.costRoot.gameObject:SetActive(false)
        self.hCostRoot.gameObject:SetActive(false)
        self:UpdateCostChooseSlot()
        self.refreshMainCtrlParent:SetActive(true)
        if not hasChoose then
            self.safeCheckTog.gameObject:SetActive(false)
            self:UpdateSafelyBtn()
            self:UpdateMainCtrl()
            return
        end
        self:UpdateMainCtrl()
        local gameObject = self.safeCheckTog.gameObject
        gameObject:SetActive(not isTicket
            and not self.isRefreshSaveMode
            and not artifactIns:IsInPreview()
            and paData ~= nil
            and 1 <= paData:GetAdvancedAttrCount(GameConfig.PersonalArtifact.RemouldTenCondition))
        self:UpdateSafelyBtn()
        self:UpdateRefreshCost()
        if isTicket and not self.isRefreshSaveMode then
            self:PreviewTicketAttrs(self.selectedTicketPct)
        end
        return
    end
    self.MaterialsPart:SetActive(false)
    if self.stepTipGO then
        self.stepTipGO:SetActive(false)
    end
    self.refreshMainCtrlParent:SetActive(false)
    self.costRoot.gameObject:SetActive(false)
    self.hCostRoot.gameObject:SetActive(false)
end

function PersonalArtifactFunctionView:OnClickCostChooseCell()
    if self.extremeOnly then
        return
    end
    self:ShowCostChooseBoard()
end

function PersonalArtifactFunctionView:OnClickCostChooseDelete()
    if self.extremeOnly then
        return
    end
    TipManager.CloseTip()
    self.skipAutoChooseCost = true
    self:ResetCostChoose()
end

function PersonalArtifactFunctionView:GetSelectedCostData()
    if not self.costChooseType or not self.refreshCostItemId then
        return nil
    end
    local data = ItemData.new("CostChooseSlot", self.refreshCostItemId)
    data.num = bagIns:GetItemNumByStaticID(self.refreshCostItemId, refreshCostPackageCheck)
    data.neednum = self.refreshCost or 1
    data.costChooseType = self.costChooseType
    data.showDelete = not self.extremeOnly
    return data
end

function PersonalArtifactFunctionView:UpdateCostChooseSlot()
    if not self.costChooseCell then
        return
    end
    if self.costChooseType then
        self.costChooseCell:SetData(self:GetSelectedCostData())
        return
    end
    self.costChooseCell:SetData(MaterialItemCell1.EmptyData.Add2)
end

function PersonalArtifactFunctionView:HasAnyTicket()
    local ticketCfg = GameConfig.PersonalArtifact.AttrTicket or _EmptyTable
    for ticketId in pairs(ticketCfg) do
        if 0 < (bagIns:GetItemNumByStaticID(ticketId, refreshCostPackageCheck) or 0) then
            return true
        end
    end
    return false
end

function PersonalArtifactFunctionView:PreviewTicketAttrs(pct)
    if not pct then
        pct = self.selectedTicketPct
    end
    if not pct then
        return
    end
    self.ticketPreviewPct = pct
    local cells = self.refreshAttrListCells
    for i = 1, #cells do
        local cell = cells[i]
        local data = cell.data
        if data and not data.isUniqueEffect then
            local sData = artifactIns:GetStaticAttrDataByIdAndValue(data.id, data.value or 0)
            if sData then
                local target = sData.AttrMax * pct / 100 * 1000
                if target < (data.value or 0) then
                    target = data.value or 0
                end
                cell:UpdateCompareResult(data.value, target)
            end
        end
    end
end

function PersonalArtifactFunctionView:ClearTicketAttrsPreview()
    self.ticketPreviewPct = nil
    local cells = self.refreshAttrListCells
    for i = 1, #cells do
        local cell = cells[i]
        local data = cell.data
        if data and not data.isUniqueEffect then
            cell:UpdateCompareResult(data.value)
        end
    end
end

function PersonalArtifactFunctionView:TryExtremeRefresh()
    if not self.composeTargetItemData then
        MsgManager.FloatMsg("", ZhString.PersonalArtifact_NoRefreshTargetTip)
        return
    end
    local selectedTicketId = self.selectedTicketId
    local pct = self.selectedTicketPct
    if not selectedTicketId or not pct then
        MsgManager.FloatMsgTableParam(nil,
            self:HasAnyTicket() and ZhString.PersonalArtifact_JumpProgressExceed
                or ZhString.PersonalArtifact_ItemNotEnough)
        return
    end
    if not self:IsCostChooseTicketValid(pct) then
        MsgManager.FloatMsgTableParam(nil, ZhString.PersonalArtifact_JumpProgressExceed)
        return
    end
    if not ((bagIns:GetItemNumByStaticID(selectedTicketId, refreshCostPackageCheck) or 0) <= 0) then
        local guid = self.composeTargetItemData.id
        local itemName = self.composeTargetItemData.staticData.NameZh
        FunctionSecurity.Me():NormalOperation(function()
            MsgManager.ConfirmMsgWithCustomText(ZhString.PersonalArtifact_CostChooseTitle,
                ZhString.PersonalArtifact_TicketConfirm,
                function()
                    ServiceItemProxy.Instance:CallPersonalArtifactRemouldItemCmd(guid,
                        SceneItem_pb.PERSONALARTIFACT_REMOULD_TYPE_EXTREME, nil, selectedTicketId)
                end,
                nil, nil, ZhString.UniqueConfirmView_Confirm, ZhString.UniqueConfirmView_CanCel, nil,
                itemName, tostring(pct))
        end)
        return
    end
    MsgManager.ShowMsgByIDTable(25418,
        Table_Item[selectedTicketId] and Table_Item[selectedTicketId].NameZh)
end

function PersonalArtifactFunctionView:GetRemouldType()
    local safe = self:CheckSafeToggleEnabled()
    if self.costChooseType == PersonalArtifactCostChooseType.HCost then
        return safe and SceneItem_pb.PERSONALARTIFACT_REMOULD_TYPE_PAY_TEN
            or SceneItem_pb.PERSONALARTIFACT_REMOULD_TYPE_PAY
    end
    return safe and SceneItem_pb.PERSONALARTIFACT_REMOULD_TYPE_FREE_TEN
        or SceneItem_pb.PERSONALARTIFACT_REMOULD_TYPE_FREE
end

function PersonalArtifactFunctionView:UpdateComposeTargetCell(itemData)
    TipManager.Instance:CloseItemTip()
    if itemData == nil or nil == itemData.staticData then
        LogUtility.Warning("Cannot get item id when updating targetcell!")
        return
    end
    local isSameTarget = self.composeTargetItemData ~= nil
        and self.composeTargetItemData.id == itemData.id
    if not isSameTarget then
        self.skipAutoChooseCost = nil
    end
    self.composeTargetItemData = itemData
    self.targetCell:SetData(self.composeTargetItemData)
    local itemId = self.composeTargetItemData.staticData.id
    self.targetFormulaStaticData = Table_PersonalArtifactCompose[itemId]
    artifactIns:SetTargetArtifact(self.composeTargetItemData)
    self:UpdateComposeMaterialCells()
    self:UpdateRefreshAttrList(self.composeTargetItemData.personalArtifactData, isSameTarget)
    self:UpdateCostChooseState()
end

function PersonalArtifactFunctionView:UpdateComposeMaterialCells()
    self.fragmentLimited = true
    local materialData, cell = self:_GetMaterialDataFromTargetFormulaData()
    for i = 1, #materialData do
        cell = self.materialCells[i]
        local staticId = materialData[i][1]
        if type(cell.data) == "table" then
            cell.data:ResetData("material", staticId)
            cell:SetData(cell.data)
        else
            cell:SetData(ItemData.new("material", staticId))
        end
        local fragmentActive = self.composeTargetItemData:CheckFragmentActive(staticId)
        self.materialCells[i]:SetIconGrey(not fragmentActive)
        if fragmentActive then
            self.fragmentLimited = false
        end
    end
    for i = #materialData + 1, 5 do
        self.materialCells[i]:SetData(BagItemEmptyType.Empty)
    end
    self:UpdateMainCtrl()
end

function PersonalArtifactFunctionView:UpdateMainCtrl()
    local inPreview = artifactIns:IsInPreview()
    local costType = self.costChooseType
    local limited = inPreview
        or costType == nil
        or self.fragmentLimited and costType ~= PersonalArtifactCostChooseType.Ticket
    if limited then
        self.costRoot.alpha, self.hCostRoot.alpha = _limited_alpha, _limited_alpha
        self.refreshBtnSp.spriteName, self.HRefreshBtnSp.spriteName = _OptionBtn.GraySp, _OptionBtn.GraySp
        self.refreshBtnLab.effectColor, self.HRefreshBtnLab.effectColor = _OptionBtn.Gray, _OptionBtn.Gray
    else
        local costRoot = self.costRoot
        local alpha = 1
        self.hCostRoot.alpha = 1
        costRoot.alpha = alpha
        self.refreshBtnSp.spriteName, self.HRefreshBtnSp.spriteName = _OptionBtn.NormalSp, _OptionBtn.NormalSp
        self.refreshBtnLab.effectColor, self.HRefreshBtnLab.effectColor = _OptionBtn.Normal, _OptionBtn.Normal
    end
end

function PersonalArtifactFunctionView:GetFormulaCheckTicketPct()
    if not self.extremeOnly and self.costChooseType ~= PersonalArtifactCostChooseType.Ticket then
        return nil
    end
    if self.selectedTicketPct then
        return self.selectedTicketPct
    end
    local ticketCfg = GameConfig.PersonalArtifact.AttrTicket or _EmptyTable
    local pct = nil
    for ticketId, cfgPct in pairs(ticketCfg) do
        if 0 < (bagIns:GetItemNumByStaticID(ticketId, refreshCostPackageCheck) or 0) then
            if not pct or cfgPct < pct then
                pct = cfgPct
            end
        end
    end
    return pct
end

function PersonalArtifactFunctionView:IsFormulaUsable(itemData, pct)
    if not itemData or not pct then
        return false
    end
    local paData = itemData.personalArtifactData
    if not paData or not paData:CheckValid() then
        return false
    else
        return self:HasAttrBelowTicket(paData, pct)
    end
end

function PersonalArtifactFunctionView:GetFormulaListDatas()
    local datas = artifactIns:GetAllFormulaItems()
    local pct = self:GetFormulaCheckTicketPct()
    if pct then
        table.sort(datas,
            function(l, r)
                local lu = self:IsFormulaUsable(l, pct) and 1 or 0
                local ru = self:IsFormulaUsable(r, pct) and 1 or 0
                if lu == ru then
                    local id = l.staticData.id
                    local rs = r.staticData.id
                    if id == rs then
                        return l.id < r.id
                    else
                        return id < rs
                    end
                else
                    return ru < lu
                end
            end)
        return datas
    else
        return datas
    end
end

function PersonalArtifactFunctionView:UpdateFormulaListUsable()
    local pct = self:GetFormulaCheckTicketPct()
    local cells = self.formulaListCells
    for i = 1, #cells do
        local cell = cells[i]
        if pct then
            cell:SetUsable(self:IsFormulaUsable(cell.data, pct))
        else
            cell:SetUsable(nil)
        end
    end
end

function PersonalArtifactFunctionView:UpdateFormulaListState()
    if self.formulaListCtl then
        self.formulaListCtl:ResetDatas(self:GetFormulaListDatas())
        self:UpdateFormulaListUsable()
        self:UpdateFormulaChoose()
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:TryAutoPickFormula()
    local pct = self:GetFormulaCheckTicketPct()
    if not pct then
        return
    end
    if self.composeTargetItemData and self:IsFormulaUsable(self.composeTargetItemData, pct) then
        return
    end
    local cells = self.formulaListCells
    for i = 1, #cells do
        local cell = cells[i]
        if cell.data and self:IsFormulaUsable(cell.data, pct) then
            self:OnClickFormula(cell)
            return
        end
    end
end

function PersonalArtifactFunctionView:UpdateFormulaList(first)
    self.formulaListCtl:ResetDatas(self:GetFormulaListDatas())
    self.formulaListCtl:ResetPosition()
    self:UpdateFormulaListUsable()
    if not first then
        return
    end
    local targetCell = nil
    local cells = self.formulaListCells
    local isPreview = PersonalArtifactProxy.Instance:IsInPreview()
    for i = 1, #cells do
        if isPreview then
            if cells[i]:IsEquipSavedFormularCell() then
                targetCell = cells[i]
                break
            end
        elseif cells[i]:IsEquipedFormularCell() then
            targetCell = cells[i]
            break
        end
    end
    if targetCell then
        if not self.extremeOnly then
            local bound = NGUIMath.CalculateRelativeWidgetBounds(self.boardPanel.cachedTransform,
                targetCell.gameObject.transform)
            local offset = self.boardPanel:CalculateConstrainOffset(bound.min, bound.max)
            offset = Vector3(0, offset.y, 0)
            self.formulaListCtl.scrollView:MoveRelative(offset)
        end
        self:OnClickFormula(targetCell)
    elseif self.initializeItemid then
        local cells2 = self.formulaListCells
        for i = 1, #cells2 do
            if cells2[i].data.staticData.id == self.initializeItemid then
                if not self.extremeOnly then
                    self.formulaListCtl:ScrollToIndex(i)
                end
                self:OnClickFormula(cells2[i])
                break
            end
        end
    elseif 0 < #self.formulaListCells then
        self:OnClickFormula(self.formulaListCells[1])
    end
end

function PersonalArtifactFunctionView:CheckComposeMaterials()
    local result = self:_GetMaterialDataFromTargetFormulaData()
    local rslt = true
    for i = 1, #result do
        if rslt then
            rslt = self:_CheckComposeMaterial(i)
        end
    end
    return rslt
end

function PersonalArtifactFunctionView:_CheckComposeMaterial(index)
    return PersonalArtifactComposeView._CheckMaterial(self, index)
end

function PersonalArtifactFunctionView:CheckComposeCostItem()
    if not self.composeCostItemId then
        LogUtility.Warning("Cannot get id of cost item while checking")
        return false
    end
    local itemNum = shopIns:GetItemNum(self.composeCostItemId)
    return (self.composeCost or math.huge) <= itemNum
end

function PersonalArtifactFunctionView:TryPlayComposeEffectThenCall(func)
    if self.state ~= PersonalArtifactFunctionState.Compose then
        return
    end
    self:SetButtonsEnabled(false)
    if LocalSaveProxy.Instance:GetSkipAnimation(SKIPTYPE.PersonalArtifactCompose) then
        func(self)
    else
        tickManager:CreateOnceDelayTick(4000, func, self)
    end
end

function PersonalArtifactFunctionView:_GetMaterialDataFromTargetFormulaData()
    return self.targetFormulaStaticData and self.targetFormulaStaticData.CostFlagments
end

function PersonalArtifactFunctionView:_GetCostDataFromTargetFormulaData()
    return PersonalArtifactComposeView._GetCostDataFromTargetFormulaData(self)
end

function PersonalArtifactFunctionView:_GetMaterialsByIndexOfTargetFormulaData(index)
    return PersonalArtifactComposeView._GetMaterialsByIndexOfTargetFormulaData(self, index)
end

function PersonalArtifactFunctionView:ShowComposeItemTip(data)
    if not self.fakeItemData then
        self.fakeItemData = ItemData.new()
    end
    if type(data) == "number" then
        self.fakeItemData:ResetData("TipData", data)
    else
        if type(data) ~= "table" then
            TipManager.Instance:CloseItemTip()
            return
        end
        self.fakeItemData:ResetData("TipData", data.staticData.id)
    end
    tryAddFakeDataToItemData(self.fakeItemData)
    local tip = self:ShowItemTip(self.fakeItemData, nil, NGUIUtil.AnchorSide.Right, -100)
    for i = 1, #self.materialCells do
        tip:AddIgnoreBounds(self.materialCells[i].gameObject)
    end
    tip:AddIgnoreBounds(self.targetCell.gameObject)
    return tip
end

function PersonalArtifactFunctionView:UpdateRefreshCostWidgets()
    if self.state ~= PersonalArtifactFunctionState.Compose then
        return
    end
    local inPreview = artifactIns:IsInPreview()
    local isTicket = self.costChooseType == PersonalArtifactCostChooseType.Ticket
    local lackCost = not self:CheckRefreshCostItem()
    self.refreshCostLabel.color = lackCost and ColorUtil.Red or costLabelColor
    local refreshCostAddBtn = self.refreshCostAddBtn
    local SetActive = refreshCostAddBtn.SetActive
    local ok
    if isTicket then
        ok = false
    else
        ok = not inPreview
    end
    SetActive(refreshCostAddBtn, ok)
    self.refreshHCostLabel.color = costLabelColor
    self.refreshHCostAddBtn:SetActive(false)
    self:UpdateCostChooseSlot()
end

function PersonalArtifactFunctionView:UpdateRefreshCost()
    self.refreshCostLabel.text = _defaultCost
    self.refreshHCostLabel.text = _defaultCost
    self.refreshCostAddBtn:SetActive(false)
    self.refreshHCostAddBtn:SetActive(false)
    local sData = self.targetFormulaStaticData
    if not sData then
        return
    end
    if self.costChooseType == PersonalArtifactCostChooseType.Ticket then
        self.refreshCostItemId, self.refreshCost = self.selectedTicketId, 1
        self.refreshHCostItemId, self.refreshHCost = nil, nil
        if self.refreshCostItemId then
            IconManager:SetItemIcon(Table_Item[self.refreshCostItemId].Icon, self.refreshCostItemSp)
            self.refreshCostItemSp:MakePixelPerfect()
        end
        local _, myTicketCount = self:CheckRefreshCostItem()
        self.refreshCostLabel.text = string.format("%s/%s", myTicketCount, self.refreshCost)
        self:UpdateRefreshCostWidgets()
        return
    end
    local safe = self:CheckSafeToggleEnabled()
    local data, HData = nil
    if self.costChooseType == PersonalArtifactCostChooseType.HCost then
        if not safe or not sData.RefreshCostAdvanceTen then
            data = sData.RefreshCostAdvance[1]
        else
            local RefreshCostAdvanceTen = sData.RefreshCostAdvanceTen[1]
            data = RefreshCostAdvanceTen or sData.RefreshCostAdvance[1]
        end
    elseif not safe or not sData.RefreshSafeCost then
        data = sData.RefreshCost[1]
    else
        local RefreshSafeCost = sData.RefreshSafeCost[1]
        data = RefreshSafeCost or sData.RefreshCost[1]
    end
    HData = sData.RefreshCostAdvance[1]
    self.refreshCostItemId, self.refreshCost = data[1], data[2]
    self.refreshHCostItemId, self.refreshHCost = HData[1], HData[2]
    if self.refreshCostItemId then
        IconManager:SetItemIcon(Table_Item[self.refreshCostItemId].Icon, self.refreshCostItemSp)
        self.refreshCostItemSp:MakePixelPerfect()
    end
    local _, myCostCount = self:CheckRefreshCostItem()
    self.refreshCostLabel.text = string.format("%s/%s", myCostCount, self.refreshCost)
    if self.refreshHCostItemId then
        IconManager:SetItemIcon(Table_Item[self.refreshHCostItemId].Icon, self.refreshHCostItemSp)
        self.refreshHCostItemSp:MakePixelPerfect()
    end
    local _, myHCostCount = self:CheckRefreshHCostItem()
    self.refreshHCostLabel.text = string.format("%s/%s", myHCostCount, self.refreshHCost)
    self:UpdateRefreshCostWidgets()
end

local tempAttrData = { isUniqueEffect = true }

function PersonalArtifactFunctionView:RefreshAttrScrollView()
    if not self.attrScrollView and self.refreshAttrGrid then
        self.attrScrollView = Game.GameObjectUtil:FindCompInParents(self.refreshAttrGrid.gameObject,
            UIScrollView)
    end
    if self.attrScrollView then
        self.attrScrollView:InvalidateBounds()
        self.attrScrollView:ResetPosition()
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:UpdateRefreshAttrList(paData, isSameTarget)
    local datas, isShowRefreshAnim = ReusableTable.CreateArray()
    if paData then
        local attrs = paData.attrs
        local isToSave = next(paData.candidateAttrs) ~= nil
        if isToSave then
            if not paData:HasBetterAttrToSave() then
                helplog("There is no better attr for this personal artifact. Cancel saving.")
                MsgManager.ShowMsgByID(43107)
                self.cancelSavingFunc()
                self:SetButtonsEnabled(false)
                self.buttonsDisabledWithoutBetterRefreshAttr = true
                self:CacheAttrs(paData, true)
                isSameTarget = false
            end
        elseif self.buttonsDisabledWithoutBetterRefreshAttr then
            self:SetButtonsEnabled(true)
            self.buttonsDisabledWithoutBetterRefreshAttr = nil
        end
        self:SetRefreshSaveMode(isToSave)
        if paData.percentage then
            tempAttrData.personalArtifactData = paData
            _ArrayPushBack(datas, tempAttrData)
        end
        for i = 1, #attrs do
            _ArrayPushBack(datas, attrs[i])
        end
        if isSameTarget then
            isShowRefreshAnim = not self:CheckRefreshAttrsSameFromCache(attrs)
                and self.nameOfLastEventButton ~= "CancelBtn"
        else
            self:CacheAttrs(paData)
        end
    else
        self:SetRefreshSaveMode(false)
        LogUtility.Warning("You're trying to refresh a personal artifact without personalArtifactData!!!")
        _TableClear(self.cachedTargetAttrMap)
    end
    self.refreshAttrListCtl:ResetDatas(datas)
    self:RefreshAttrScrollView()
    ReusableTable.DestroyAndClearArray(datas)
    for _, cell in pairs(self.refreshAttrListCells) do
        if self.isRefreshSaveMode then
            cell:TryCompareAttributes(paData.candidateAttrs)
        elseif isShowRefreshAnim and cell.data and not cell.data.isUniqueEffect then
            self:SetButtonsEnabled(false)
            tickManager:ClearTick(self, buttonsTimeTickId)
            cell:TryShowRefreshAnim(self.cachedTargetAttrMap,
                function(self)
                    self:CacheAttrs(self.composeTargetItemData.personalArtifactData)
                    tickManager:CreateOnceDelayTick(100,
                        function(owner)
                            owner:SetButtonsEnabled(true)
                        end,
                        self, buttonsTimeTickId)
                end,
                self)
        end
    end
end

function PersonalArtifactFunctionView:CheckRefreshCostItem()
    if self.refreshCostItemId then
        return _checkRefreshItem(self.refreshCostItemId, self.refreshCost)
    end
    LogUtility.Warning("Cannot get id of cost item while checking")
    return false
end

function PersonalArtifactFunctionView:CheckRefreshHCostItem()
    if self.refreshHCostItemId then
        return _checkRefreshItem(self.refreshHCostItemId, self.refreshHCost)
    end
    LogUtility.Warning("Cannot get id of Hcost item while checking")
    return false
end

function PersonalArtifactFunctionView:CheckRefresh()
    if not self.composeTargetItemData then
        MsgManager.FloatMsg("", ZhString.PersonalArtifact_NoRefreshTargetTip)
        return false
    end
    if self.costChooseType == PersonalArtifactCostChooseType.Ticket then
        return true
    end
    local costItemId = self.refreshCostItemId
    if self:CheckRefreshCostItem() then
        return true
    end
    MsgManager.ShowMsgByIDTable(25418, costItemId and Table_Item[costItemId].NameZh)
    return false
end

function PersonalArtifactFunctionView:CheckHasBetterRefreshAttrToSave()
    if not self.isRefreshSaveMode or not self.composeTargetItemData then
        return
    end
    local paData = self.composeTargetItemData.personalArtifactData
    if paData then
        return paData:HasBetterAttrToSave()
    else
        return
    end
end

function PersonalArtifactFunctionView:CheckRefreshAttrsAllMax()
    local paData = self.composeTargetItemData and self.composeTargetItemData.personalArtifactData
    if paData then
        return paData:AreAttrsAllMax()
    else
        return
    end
end

function PersonalArtifactFunctionView:SetRefreshSaveMode(isSave)
    isSave = isSave and true or false
    self.isRefreshSaveMode = isSave
    self.refreshBtnParent:SetActive(not isSave)
    self.saveBtnParent:SetActive(isSave)
end

function PersonalArtifactFunctionView:CheckRefreshAttrsSameFromCache(attrs)
    return PersonalArtifactRefreshView.CheckAttrsSameFromCache(self, attrs)
end

function PersonalArtifactFunctionView:CacheAttrs(personalArtifactData, isCandidate)
    return PersonalArtifactRefreshView.CacheAttrs(self, personalArtifactData, isCandidate)
end

function PersonalArtifactFunctionView:_PutIn(item, count)
    local guid = item.id
    if self.decomposeItems[guid] then
        self.decomposeItems[guid].num = self.decomposeItems[guid].num + count
    else
        self.decomposeItems[guid] = item:Clone()
        self.decomposeItems[guid].num = count
    end
    self:UpdateDecompose()
end

function PersonalArtifactFunctionView:UpdateDecompose()
    if not self.decomposeResultData then
        self.decomposeResultData = { ItemData.new("DecomposeProduct", self.decomposeProductId) }
    end
    local totalCount = 0
    local t, quality, count = nil
    for _, item in pairs(self.decomposeItems) do
        t, quality = item.staticData.Type, item.staticData.Quality
        if self.decomposeProductCfg[t] then
            local decomposeProductCfg = self.decomposeProductCfg[t][quality]
            count = decomposeProductCfg or 0
        else
            count = 0
        end
        totalCount = totalCount + count * item.num
    end
    self.decomposeResultData[1]:SetItemNum(totalCount)
    local chooseData, totalCost = self:GetDecomposeItems()
    local hasChooseData = 0 < #chooseData
    self.unavailableDecomposeBtn:SetActive(not hasChooseData)
    self.decomposeBtn:SetActive(hasChooseData)
    self.decomposeListContainer:SetActive(hasChooseData)
    self.decomposeTipLabelGO:SetActive(not hasChooseData)
    self.decomposeResultCtl:ResetDatas(self.decomposeResultData)
    self.decomposeListCtl:ResetDatas(chooseData)
    self:UpdateDecomposeChooseBoard()
    self.decomposeCostLabel.text = self:CheckDecomposeCost() and tostring(totalCost)
        or string.format("[c]%s%s[-][/c]", CustomStrColor.BanRed, totalCost)
end

function PersonalArtifactFunctionView:GetCurrentDecomposeItems()
    local result = {}
    addDecomposeItems(result, self.decomposeItems, BagProxy.BagType.PersonalArtifact)
    addDecomposeItems(result, self.decomposeItems, BagProxy.BagType.PersonalArtifactFragment)
    table.sort(result, comparer)
    return result
end

function PersonalArtifactFunctionView:UpdateDecomposeChooseBoard()
    function self.boardPanel.onClipMove(panel)
        self.decomposeChooseCtl.wrap:WrapContent()
    end

    local items = self:GetCurrentDecomposeItems()
    self.decomposeChooseCtl:ResetDatas(items, true)
    self.decomposeNoneTip:SetActive(#items == 0)
end

local tempDecomposeItems = {}

function PersonalArtifactFunctionView:GetDecomposeItems()
    _TableClear(tempDecomposeItems)
    local cost = 0
    for _, item in pairs(self.decomposeItems) do
        _ArrayPushBack(tempDecomposeItems, item)
        cost = cost + self:GetDecomposeCost(item)
    end
    return tempDecomposeItems, cost
end

function PersonalArtifactFunctionView:GetDecomposeCost(item)
    if item then
        return self.decomposePerCost * item.num
    else
        return 0
    end
end

function PersonalArtifactFunctionView:CheckDecomposeCost(showTip)
    local _, totalCost = self:GetDecomposeItems()
    if not totalCost or not (shopIns:GetItemNum(self.decomposeCostItemId) < totalCost) then
        return true
    end
    if not showTip then
        return false
    end
    if self.decomposeCostItemId == GameConfig.MoneyId.Zeny then
        MsgManager.ShowMsgByID(1)
    else
        MsgManager.ShowMsgByIDTable(25418, Table_Item[self.decomposeCostItemId].NameZh)
    end
    return false
end

function PersonalArtifactFunctionView:GetMaxDecomposeCount()
    return PersonalArtifactDecomposeView.GetMaxDeComposeCount()
end

function PersonalArtifactFunctionView:SetItemToExchange(data)
    self.exchangeMainLabel.text = data == nil and ZhString.PersonalArtifact_ExchangeTipWithoutTarget
        or ZhString.PersonalArtifact_ExchangeTipWithTarget
    local oldTargetFragmentStaticId = self.exchangeTargetFragmentStaticId
    self:SetExchangeTargetCellData(data)
    if not data then
        return
    end
    if self.exchangeTargetFragmentStaticId ~= oldTargetFragmentStaticId then
        self:OnPersonalArtifactUpdate()
    end
end

function PersonalArtifactFunctionView:SetExchangeTargetCellData(data)
    self.exchangeTargetCellItemPart:SetActive(data ~= nil)
    self.exchangeTargetFragmentStaticId = data and data.staticData.id
    if self.exchangeTargetFragmentStaticId then
        self.exchangeTargetCell:SetData(data)
        self.targetQualityFragmentIds = artifactIns:GetFragmentItemIdsByQuality(data.staticData.Quality)
        return
    else
        return
    end
end

function PersonalArtifactFunctionView:UpdateExchangeMaterialSelectList(resetAll)
    if not self.ChooseBoard.activeInHierarchy then
        return
    end
    if not self.exchangeTargetFragmentStaticId then
        LogUtility.Error("Cannot get materials when target fragment is nil")
        self.ChooseBoard:SetActive(false)
        return
    end

    function self.boardPanel.onClipMove(panel)
        self.exchangeMaterialSelectCtrl.wrap:WrapContent()
    end

    if resetAll or not self.exchangeMaterialSelectDatas then
        self.exchangeMaterialSelectDatas = {}
        local sId, fakeItem = nil
        for i = 1, #self.targetQualityFragmentIds do
            sId = self.targetQualityFragmentIds[i]
            fakeItem = ItemData.new(sId, sId)
            fakeItem:SetItemNum(PersonalArtifactProxy.GetFragmentItemNumByStaticId(sId))
            _ArrayPushBack(self.exchangeMaterialSelectDatas, fakeItem)
        end
        table.sort(self.exchangeMaterialSelectDatas, materialSelectComparer)
    end
    for _, item in pairs(self.exchangeMaterialSelectDatas) do
        item:SetItemNum(self:GetUnselectedExchangeCountByStaticId(item.id))
    end
    self.exchangeMaterialSelectCtrl:ResetDatas(self.exchangeMaterialSelectDatas, resetAll)
end

function PersonalArtifactFunctionView:UpdateSelectedExchangeMaterial()
    TipManager.Instance:CloseItemTip()
    local tempArr = ReusableTable.CreateArray()
    _ArrayShallowCopy(tempArr, self.selectedExchangeMaterialData)
    for i = #self.selectedExchangeMaterialData + 1, self.maxExchangeMaterialCount do
        _ArrayPushBack(tempArr, BagItemEmptyType.Empty)
    end
    self.exchangeMaterialListCtrl:ResetDatas(tempArr)
    for _, cell in pairs(self.exchangeMaterialListCtrl:GetCells()) do
        if cell.data ~= BagItemEmptyType.Empty then
            cell:TrySetShowDeselect(true)
        end
    end
    ReusableTable.DestroyAndClearArray(tempArr)
    self:CheckExchangeReady()
end

function PersonalArtifactFunctionView:CheckExchangeReady()
    local isReady = #self.selectedExchangeMaterialData == self.maxExchangeMaterialCount
    self:SetExchangeBtnActive(isReady)
    local value = self
    local SetExchangeCost = value.SetExchangeCost
    local ExchangeCostItemId = GameConfig.PersonalArtifact.ExchangeCostItemId
    SetExchangeCost(value, ExchangeCostItemId,
        isReady and GameConfig.PersonalArtifact.ExchangeCostItemCount or 0)
end

function PersonalArtifactFunctionView:TryExchange()
    if not self.clickButtonEnabled then
        return
    end
    if not self.isExchangeBtnActive then
        return
    end
    if not self.exchangeTargetFragmentStaticId then
        MsgManager.ShowMsgByID(41332)
        return
    end
    if not self:CheckExchangeCostItem() then
        MsgManager.ShowMsgByIDTable(25418, Table_Item[self.exchangeCostItemId].NameZh)
        return
    end
    if bagIns:CheckBagIsFull(BagProxy.BagType.MainBag) then
        MsgManager.ShowMsgByID(989)
        return
    end
    self:TryPlayExchangeEffectThenCall(self._Exchange)
end

function PersonalArtifactFunctionView:_Exchange()
    PersonalArtifactProxy.CallExchange(self.exchangeTargetFragmentStaticId,
        self.selectedExchangeMaterialData)
    self:SetButtonsEnabled(true)
end

function PersonalArtifactFunctionView:TryPlayExchangeEffectThenCall(func)
    self:SetButtonsEnabled(false)
    local delayedTime = 1000
    if self.exchangeForeEffect then
        self.exchangeForeEffect:Stop()
    end
    if LocalSaveProxy.Instance:GetSkipAnimation(SKIPTYPE.PersonalArtifactExchange) then
        func(self)
    else
        local actionName = "ronghe_2"
        self:PlayUIEffect(EffectMap.UI.GemViewSynthetic, self.exchangeEffContainer, true,
            function(obj, args, assetEffect)
                self.exchangeForeEffect = assetEffect
                self.exchangeForeEffect:ResetAction(actionName, 0, true)
            end)
        if self.exchangeBackEffect then
            self.exchangeBackEffect:ResetAction(actionName, 0, true)
        end
        delayedTime = 4000
        tickManager:CreateOnceDelayTick(delayedTime, func, self, 1)
    end
    self:SetExchangeBtnActive(false)
    tickManager:CreateOnceDelayTick(delayedTime + 800, self.CheckExchangeReady, self, 2)
end

function PersonalArtifactFunctionView:SetExchangeCost(itemId, cost)
    if type(itemId) ~= "number" or type(cost) ~= "number" then
        LogUtility.Error("Invalid argument while calling SetCost!")
        return
    end
    self.exchangeCostItemId = itemId
    self.exchangeCost = cost
    IconManager:SetItemIcon(Table_Item[itemId].Icon, self.exchangeCostSp)
    self.exchangeCostLabel.text = StringUtil.NumThousandFormat(cost)
    self:UpdateExchangeCostLabelColor()
end

function PersonalArtifactFunctionView:UpdateExchangeCostLabelColor()
    self.exchangeCostLabel.color = not self:CheckExchangeCostItem() and ColorUtil.Red
        or costLabelColor
end

function PersonalArtifactFunctionView:CheckExchangeCostItem()
    if not self.exchangeCostItemId then
        LogUtility.Warning("Cannot get id of cost item while checking")
        return
    end
    local itemNum = shopIns:GetItemNum(self.exchangeCostItemId)
    return (self.exchangeCost or math.huge) <= itemNum
end

function PersonalArtifactFunctionView:GetSelectedExchangeCountByStaticId(sId)
    local count = 0
    for _, selected in pairs(self.selectedExchangeMaterialData) do
        if selected.staticData.id == sId then
            count = count + 1
        end
    end
    return count
end

function PersonalArtifactFunctionView:GetUnselectedExchangeCountByStaticId(sId)
    return PersonalArtifactProxy.GetFragmentItemNumByStaticId(sId)
        - self:GetSelectedExchangeCountByStaticId(sId)
end

function PersonalArtifactFunctionView:SetExchangeBtnActive(isActive)
    return PersonalArtifactExchangeView.SetExchangeBtnActive(self, isActive)
end

local tipOffset = { 0, 0 }

function PersonalArtifactFunctionView:ShowItemTip(itemData, stick, side, offsetX, offsetY,
    funcConfig)
    self.tipData.itemdata = itemData
    self.tipData.funcConfig = funcConfig or _EmptyTable
    if not stick then
        stick = self.normalStick
    end
    if not side then
        side = NGUIUtil.AnchorSide.Left
    end
    tipOffset[1] = offsetX or 0
    tipOffset[2] = offsetY or 0
    return PersonalArtifactFunctionView.super.ShowItemTip(self, self.tipData, stick, side, tipOffset)
end

function PersonalArtifactFunctionView:SetButtonsEnabled(enabled)
    self.clickButtonEnabled = enabled and true or false
    self.tabCollider:SetActive(not self.clickButtonEnabled)
    if self.clickButtonEnabled then
        tickManager:ClearTick(self, buttonsWatchdogTickId)
    else
        tickManager:ClearTick(self, buttonsWatchdogTickId)
        tickManager:CreateOnceDelayTick(buttonsWatchdogMs,
            function(self)
                self:SetButtonsEnabled(true)
            end,
            self, buttonsWatchdogTickId)
    end
end

function PersonalArtifactFunctionView:AddCloseButtonEvent()
    self:AddButtonEvent("CloseButton",
        function()
            if self.clickButtonEnabled then
                self:CloseSelf()
                return
            else
                return
            end
        end)
end

function PersonalArtifactFunctionView:AddButtonEvent(name, event, hideType)
    PersonalArtifactFunctionView.super.AddButtonEvent(self, name,
        function()
            self.nameOfLastEventButton = name
            event()
        end,
        hideType)
end
