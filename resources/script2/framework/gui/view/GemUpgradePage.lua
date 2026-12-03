-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GemUpgradePage.txt

autoImport("WrapListCtrl")
autoImport("GemCell")
autoImport("GemUpgradeInfoCell")
GemUpgradePage = class("GemUpgradePage", SubView)
GemUpgradePageMode = { SetTargetCell = 1, SetMaterial = 2 }
local tempArr, infoArr, bagIns = nil
local isSortOrderDescending = true

function GemUpgradePage:Init()
    self:ReLoadPerferb("view/GemUpgradePage")
    self.trans:SetParent(self.container.pageContainer.transform, false)
    self:AddEvents()
    self:InitData()
    self:InitLeft()
    self:InitRight()
    self:InitHelpButton()
end

function GemUpgradePage:AddEvents()
    self:AddDispatcherEvt(ItemEvent.GemDataUpdate, self.OnGemDataUpdate)
    self:AddDispatcherEvt(ItemEvent.GemUpdate, self.OnGemUpdate)
end

function GemUpgradePage:InitData()
    if not tempArr then
        tempArr = {}
    end
    if not infoArr then
        infoArr = {}
    end
    if not bagIns then
        bagIns = BagProxy.Instance
    end
    self.selectedMaterialData = {}
end

function GemUpgradePage:InitLeft()
    self.noneTip = self:FindGO("NoneTip")
    self.normalStick = self:FindComponent("NormalStick", UIWidget)
    self.itemContainer = self:FindGO("ItemContainer")
    self.listCtrl = WrapListCtrl.new(self.itemContainer, GemCell, "GemCell",
        WrapListCtrl_Dir.Vertical, 5, 102, true)
    self.listCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickListCell, self)
    self.listCtrl:AddEventListener(MouseEvent.LongPress, self.OnLongPressListCell, self)
    self.listCtrl:AddEventListener(ItemEvent.GemDelete, self.OnGemDelete, self)
    self.listCells = self.listCtrl:GetCells()
    for _, cell in pairs(self.listCells) do
        cell:SetShowDeleteIcon(true)
    end
    self.attributeLvSortOrderTrans = self:FindGO("SortOrder").transform
    isSortOrderDescending = true
    self:AddButtonEvent("AttributeLvSort",
        function()
            isSortOrderDescending = not isSortOrderDescending
            local tempV3 = LuaGeometry.GetTempVector3(LuaGameObject.GetLocalEulerAngles(self.attributeLvSortOrderTrans))
            tempV3.z = (tempV3.z + 180) % 360
            self.attributeLvSortOrderTrans.localEulerAngles = tempV3
            self:UpdateList()
        end)
    self:TryInitFilterPopOfView("AttributeFilterPop",
        function()
            self:UpdateList()
        end,
        GemAttributeFilter)
    GemProxy.TryAddFavoriteFilterToFilterPop(self.AttributeFilterPop)
end

local skipTipOffset = { -90, -75 }

function GemUpgradePage:InitRight()
    self.effectContainer = self:FindGO("EffectContainer")
    local skipBtnSp = self:FindComponent("SkipBtn", UISprite)
    self:AddButtonEvent("SkipBtn",
        function()
            TipManager.Instance:ShowSkipAnimationTip(SKIPTYPE.GemUpgrade, skipBtnSp,
                NGUIUtil.AnchorSide.Left, skipTipOffset)
        end)
    self.targetCellChooseSymbol = self:FindGO("TargetCellIconChoose")
    local targetCellGO = self:FindGO("TargetCell")
    self:LoadPreferb_ByFullPath(ResourcePathHelper.UICell("GemCell"), targetCellGO)
    self.targetCell = GemCell.new(targetCellGO)
    self.targetCell:HideNum()
    self.targetCell:SetShowBagSlot(true)
    self.targetCell:SetShowNewTag(false)
    self.targetCell:SetShowEmbeddedTip(false)
    self.targetCell:AddEventListener(MouseEvent.MouseClick, self.OnClickTargetCell, self)
    self.isBtnsEnabled = true
    self:AddButtonEvent("AutoBtn",
        function()
            self:DelayedEnableBtnsAfterAction(self.TryAutoAddMaterial)
        end)
    self:AddButtonEvent("UpgradeBtn",
        function()
            self:DelayedEnableBtnsAfterAction(self.TryUpgrade)
        end)
    self.infoDownChooseSymbol = self:FindGO("InfoDownChoose")
    local infoTable = self:FindComponent("InfoTable", UITable)
    self.infoListCtrl = UIGridListCtrl.new(infoTable, GemUpgradeInfoCell, "GemUpgradeInfoCell")
    local expRoot = self:FindGO("Exp")
    self.gemLvLabel = self:FindComponent("LvLabel", UILabel, expRoot)
    self.maxLabelGO = self:FindGO("MaxLabel", expRoot)
    if self.maxLabelGO then
        self:Hide(self.maxLabelGO)
    end
    self.expSlider = self:FindComponent("ExpSlider", UISlider, expRoot)
    self.expExpectedSlider = self:FindComponent("ExpExpectedSlider", UISlider, expRoot)
    self.expLabel = self:FindComponent("ExpLabel", UILabel, expRoot)
    self.goBtn = self:FindGO("GoBtn", expRoot)
    if self.goBtn then
        self:Hide(self.goBtn)
    end
    local grid = self:FindComponent("Grid", UIGrid)
    self.materialScrollView = grid.transform.parent:GetComponent(UIScrollView)
    self.materialListCtrl = UIGridListCtrl.new(grid, GemCell, "GemCell")
    self.materialListCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickMaterialCell, self)
    self.materialListCtrl:AddEventListener(ItemEvent.GemDelete, self.OnClickMaterialCell, self)
    self.leadLabel = self:FindGO("LeadLabel")
end

function GemUpgradePage:InitHelpButton()
    local go = self:FindGO("HelpBtn")
    local help_id = GemProxy.Instance:CheckGemSpeedUpOpen() and 1011 or 1007
    self:TryOpenHelpViewById(help_id, nil, go)
end

function GemUpgradePage:OnEnter()
    GemUpgradePage.super.OnEnter(self)
    self.parentViewData = self.viewdata.viewdata and self.viewdata.viewdata.data
    if not self.parentViewData or type(self.parentViewData) ~= "table" then
        self:OnActivate()
    else
        self:SetTargetCell(self.parentViewData)
        self:OnClickMaterialCell()
    end
end

function GemUpgradePage:OnActivate()
    if self.backEffect then
        self.backEffect:ResetAction("shengji_1", 0, true)
    else
        self:PlayUIEffect(EffectMap.UI.GemViewUpgrade, self.effectContainer, false,
            function(obj, args, assetEffect)
                self.backEffect = assetEffect
                self.backEffect:ResetAction("shengji_1", 0, true)
            end)
    end
    if self.parentViewData then
        self.parentViewData = nil
        return
    end
    self.leadLabel:SetActive(true)
    self:SwitchMode(GemUpgradePageMode.SetTargetCell)
    self:SetTargetCell()
    self:ClearMaterialList()
    self:UpdateList()
end

function GemUpgradePage:OnDeactivate()
    TipManager.CloseTip()
end

function GemUpgradePage:OnExit()
    TimeTickManager.Me():ClearTick(self)
    GemUpgradePage.super.OnExit(self)
end

function GemUpgradePage:OnClickTargetCell()
    if self.mode == GemUpgradePageMode.SetTargetCell then
        return
    end
    self:OnActivate()
    self:UpdateList()
end

function GemUpgradePage:OnClickListCell(cellCtl)
    if not self.isMax or self.mode ~= GemUpgradePageMode.SetMaterial then
        if self.isClickOnListCtrlDisabled then
            self.isClickOnListCtrlDisabled = nil
            return
        end
        if cellCtl:CheckDataIsNilOrEmpty() then
            return
        end
        local data = cellCtl and cellCtl.data
        local isExpStone = GemProxy.CheckIsAttrExpStone(data)
        if isExpStone and self.mode == GemUpgradePageMode.SetTargetCell then
            return
        end
        for _, cell in pairs(self.listCells) do
            cell:SetChoose(data and data.id or 0)
        end
        if self.mode == GemUpgradePageMode.SetTargetCell then
            self:SetTargetCell(data)
            self:ClearMaterialList()
            self:SwitchMode(GemUpgradePageMode.SetMaterial)
        elseif self.mode == GemUpgradePageMode.SetMaterial then
            if isExpStone then
                self:TryAddExpStoneMaterial(cellCtl, data)
            elseif #self.selectedMaterialData < 20 then
                if cellCtl.selectedCount < data.num then
                    TableUtility.ArrayPushBack(self.selectedMaterialData,
                        self:GetAttributeGemCloneData(data, 1))
                end
                self:UpdateSelectedMaterial()
            end
        end
        self:UpdateList(true)
        cellCtl:TryClearNewTag()
        return
    end
    local msgid = 0 < #self.selectedMaterialData and 36017 or 36018
    MsgManager.ShowMsgByID(msgid)
end

function GemUpgradePage:CheckExpStoneSelected()
    for i = 1, #self.selectedMaterialData do
        if GemProxy.CheckIsAttrExpStone(self.selectedMaterialData[i]) then
            return true
        end
    end
    return false
end

function GemUpgradePage:TryAddExpStoneMaterial(cellCtl, data)
    if self:CheckExpStoneSelected() then
        MsgManager.FloatMsg(nil, ZhString.Gem_UpgradeExpStoneAlreadyAddedTip)
        return
    end
    if cellCtl and cellCtl.selectedCount and data.num and cellCtl.selectedCount >= data.num then
        return
    end

    local function addExpStone()
        TableUtility.ArrayClear(self.selectedMaterialData)
        TableUtility.ArrayPushBack(self.selectedMaterialData, self:GetAttributeGemCloneData(data, 1))
        self:UpdateSelectedMaterial()
        self:UpdateList(true)
    end

    if 0 < #self.selectedMaterialData then
        MsgManager.ConfirmMsgWithCustomText("", ZhString.Gem_UpgradeExpStoneClearMaterialTip,
            addExpStone, nil, nil, ZhString.UniqueConfirmView_Confirm,
            ZhString.UniqueConfirmView_CanCel)
        return
    end
    addExpStone()
end

function GemUpgradePage:OnClickMaterialCell(cellCtl)
    if self.targetCell.data then
        self:SwitchMode(GemUpgradePageMode.SetMaterial)
        TableUtility.ArrayRemoveByPredicate(self.selectedMaterialData,
            function(item)
                local data = cellCtl and cellCtl.data
                local CheckData = BagItemCell.CheckData(data)
                if not CheckData then
                    return CheckData
                end
                return data.id == item.id
            end)
        self:UpdateSelectedMaterial()
        self:UpdateList(true)
        return
    else
        return
    end
end

function GemUpgradePage:OnGemDelete(cellCtl)
    self:OnClickMaterialCell(cellCtl)
end

function GemUpgradePage:OnLongPressListCell(param)
    local item = param[1]
    local cellCtl = param[2]
    if item and cellCtl then
        self:ShowGemTip(cellCtl.gameObject, cellCtl.data)
        self.isClickOnListCtrlDisabled = true
    end
end

function GemUpgradePage:OnGemDataUpdate(server_items)
    if not self.gameObject.activeInHierarchy then
        return
    end
    TipManager.CloseTip()
    self:ClearMaterialList()
    local items = server_items
    if not items or not items[1] then
        local targetData = self.targetCell.data
        if targetData.gemAttrData:IsMax() then
            self.targetItemIdToRefresh = nil
        else
            self.targetItemIdToRefresh = targetData.id
        end
    else
        GemProxy.Instance:ShowNewGemResults(items)
        self.targetItemIdToRefresh = items[1].base.guid
    end
end

function GemUpgradePage:OnGemUpdate()
    self:SetTargetCellByGuid(self.targetItemIdToRefresh)
    self:UpdateList(true)
end

local function comparer(l, r)
    local compExpStone = GemProxy.PredicateComparer(l, r, GemProxy.CheckIsAttrExpStone)
    if compExpStone ~= nil then
        return compExpStone
    end
    if GemProxy.CheckIsAttrExpStone(l) then
        return GemProxy.BasicComparer(l, r)
    end
    local comp1 = GemProxy.PredicateComparer(l, r, GemProxy.CheckIsEmbedded)
    if comp1 ~= nil then
        return comp1
    end
    local comp2 = GemProxy.PredicateComparer(l, r, GemProxy.CheckIsFavorite)
    if comp2 == nil then
        return GemProxy.GetAttributeItemDataLevelComparer(isSortOrderDescending)(l, r)
    else
        return comp2
    end
end

local function clickDisablePredicate(gemCell, self)
    if GemProxy.CheckIsAttrExpStone(gemCell.data) then
        return self.mode ~= GemUpgradePageMode.SetMaterial
    end
    if self.mode == GemUpgradePageMode.SetMaterial and self:CheckExpStoneSelected() then
        return true
    end
    local ok
    if self.mode == GemUpgradePageMode.SetMaterial then
        ok = GemProxy.CheckIsFavorite(gemCell.data)
            or GemProxy.CheckContainsGemAttrData(gemCell.data)
                and GemProxy.CheckContainsGemAttrData(self.targetCell.data)
                and gemCell.data.gemAttrData.type ~= self.targetCell.data.gemAttrData.type
    else
        ok = false
    end
    return ok
end

function GemUpgradePage:UpdateList(noResetPos)
    local gems = GemProxy.GetAttributeItemDataByFilterDatasOfView(self, true)
    table.sort(gems, comparer)
    local multiSelectStyle = nil
    if self.mode == GemUpgradePageMode.SetTargetCell then
        multiSelectStyle = GemCell.MultiSelectStyle.None
    elseif self.mode == GemUpgradePageMode.SetMaterial then
        GemProxy.RemoveEmbedded(gems)
        self:RemoveOneTargetCellItemFromItemDatas(gems)
        multiSelectStyle = GemCell.MultiSelectStyle.ShowSelectedCount
    end
    for _, gCell in pairs(self.listCells) do
        gCell:SetMultiSelectStyle(multiSelectStyle)
        gCell:SetMultiSelectModel(self.mode == GemUpgradePageMode.SetMaterial
            and self.selectedMaterialData
            or nil)
        gCell:SetClickDisablePredicate(self.mode == GemUpgradePageMode.SetMaterial
                and clickDisablePredicate
                or nil,
            self)
    end
    self.noneTip:SetActive(#gems <= 0)
    self.itemContainer:SetActive(0 < #gems)
    self.listCtrl:ResetDatas(gems, not noResetPos)
end

function GemUpgradePage:SetTargetCell(data)
    TipManager.CloseTip()
    if not GemProxy.CheckContainsGemAttrData(data) then
        data = nil
    end
    self.targetCell:SetData(data)
    self:UpdateGemExpInfo()
    self.leadLabel:SetActive(data == nil)
end

function GemUpgradePage:SetTargetCellByGuid(guid)
    local item = guid and bagIns:GetItemByGuid(guid, SceneItem_pb.EPACKTYPE_GEM_ATTR)
    self:SetTargetCell(item)
    return item ~= nil
end

function GemUpgradePage:UpdateGemExpInfo()
    local targetData = self.targetCell.data
    local beforeAttrData = targetData and targetData.gemAttrData
    local afterAttrData, infoElement = nil
    TableUtility.ArrayClear(infoArr)
    local speedUpMaterialCount = 0
    for i = 1, #self.selectedMaterialData do
        if not GemProxy.CheckIsAttrExpStone(self.selectedMaterialData[i]) then
            speedUpMaterialCount = speedUpMaterialCount + (self.selectedMaterialData[i].num or 1)
        end
    end
    self.extra_exp = GemProxy.Instance:GetExtraExp(speedUpMaterialCount) or 0
    if not GemProxy.CheckIsGemAttrData(beforeAttrData) then
        self.infoListCtrl:ResetDatas(infoArr)
        self:UpdateExpSlider(beforeAttrData, afterAttrData)
        return
    end
    afterAttrData = self:GetGemAttrDataOfAfterUpdate(beforeAttrData, self.extra_exp)
    infoArr[1] = {
        key = ZhString.Gem_UpgradeInfoLvLabel,
        beforeData = string.format(ZhString.Gem_UpgradeLvLabelFormat, beforeAttrData.lv),
        afterData = string.format(ZhString.Gem_UpgradeLvLabelFormat, afterAttrData.lv)
    }
    for i = 1, #beforeAttrData.propDescs do
        infoElement = {}
        infoElement.key = beforeAttrData.propDescs[i]
        infoElement.beforeData = beforeAttrData.valueDescs[i]
        infoElement.afterData = afterAttrData.valueDescs[i]
        if infoElement.afterData then
            TableUtility.ArrayPushBack(infoArr, infoElement)
        end
    end
    self.infoListCtrl:ResetDatas(infoArr)
    self:UpdateExpSlider(beforeAttrData, afterAttrData)
end

function GemUpgradePage:UpdateExpSlider(beforeAttrData, afterAttrData)
    self.gemLvLabel.text = beforeAttrData
        and string.format(ZhString.Gem_UpgradeLvLabelFormat, beforeAttrData.lv)
        or ""
    local isMax
    if beforeAttrData == nil or afterAttrData == nil then
        isMax = false
    else
        isMax = afterAttrData:IsMax()
    end
    self.isMax = isMax
    if not beforeAttrData or not afterAttrData then
        self.expLabel.text = ""
        self.expSlider.value = 0
        self.expExpectedSlider.value = 0
        return
    end
    local expToNextLv = beforeAttrData:GetExpForNextLevel()
    self.expSlider.value = expToNextLv ~= 0 and math.clamp(beforeAttrData.exp / expToNextLv, 0, 1)
        or 1
    local expDelta = afterAttrData:GetTotalExp() - beforeAttrData:GetTotalExp()
    local expDeltaFromCurLv = beforeAttrData.exp + expDelta - self.extra_exp
    local expLabelStr = nil
    if 0 < expDelta then
        if 0 < self.extra_exp then
            expLabelStr = string.format(ZhString.Gem_UpgradeExpLabelUpgradeFormat_Extra,
                self.extra_exp, expDeltaFromCurLv, expToNextLv)
        else
            expLabelStr = string.format(ZhString.Gem_UpgradeExpLabelUpgradeFormat, expDeltaFromCurLv,
                expToNextLv)
        end
    else
        expLabelStr = string.format(ZhString.Gem_UpgradeExpLabelCommonFormat, beforeAttrData.exp,
            expToNextLv)
    end
    if self.isMax then
        local expAll = beforeAttrData:GetExpAll()
        expLabelStr = string.format(ZhString.Gem_UpgradeExpLabelCommonFormat, expAll, expAll)
        self.expLabel.text = expLabelStr .. ZhString.Gem_UpgradeMaxLv
    else
        self.expLabel.text = expLabelStr
    end
    self.expExpectedSlider.value = expToNextLv ~= 0
        and math.clamp((expDeltaFromCurLv + self.extra_exp) / expToNextLv, 0, 1)
        or 1
end

function GemUpgradePage:UpdateSelectedMaterial()
    TipManager.CloseTip()
    TableUtility.ArrayClear(tempArr)
    TableUtility.ArrayShallowCopy(tempArr, self.selectedMaterialData)
    for i = #self.selectedMaterialData + 1, 20 do
        TableUtility.ArrayPushBack(tempArr, BagItemEmptyType.Empty)
    end
    self.materialListCtrl:ResetDatas(tempArr)
    local cells = self.materialListCtrl:GetCells()
    for _, cell in pairs(cells) do
        cell:SetShowNewTag(false)
        if not cell:CheckDataIsNilOrEmpty() then
            cell:ForceShowDeleteIcon()
        end
    end
    self.materialScrollView:ResetPosition()
    self:UpdateGemExpInfo()
end

function GemUpgradePage:ClearMaterialList()
    TableUtility.ArrayClear(self.selectedMaterialData)
    self:UpdateSelectedMaterial()
end

local tempAfterAttrData = nil

function GemUpgradePage:GetGemAttrDataOfAfterUpdate(beforeAttrData, extra_exp)
    if not GemProxy.CheckIsGemAttrData(beforeAttrData) then
        LogUtility.Error("You're trying to get after update gemAttrData from a non-GemAttrData!")
        return
    end
    tempAfterAttrData = tempAfterAttrData or GemAttrData.new("fake", beforeAttrData)
    tempAfterAttrData:SetData(beforeAttrData)
    if not extra_exp then
        extra_exp = 0
    end
    tempAfterAttrData:SetTotalExp(extra_exp + beforeAttrData:GetTotalExp()
        + GemProxy.GetExpSumFromAttributeItemDatas(self.selectedMaterialData))
    return tempAfterAttrData
end

function GemUpgradePage:ShowGemTip(cellGO, data)
    local tip = GemCell.ShowGemTip(cellGO, data, self.normalStick)
    if tip then
        tip:AddIgnoreBounds(self.itemContainer)
        return
    else
        return
    end
end

function GemUpgradePage:RemoveOneTargetCellItemFromItemDatas(gems)
    if not self.targetCell or not self.targetCell.data then
        return
    end
    local id = self.targetCell.data.id
    local gem = nil
    for i = 1, #gems do
        gem = gems[i]
        if id == gem.id then
            local realData = bagIns:GetItemByGuid(id)
            if not realData or not (1 < realData.num) then
                table.remove(gems, i)
                break
            end
            gems[i] = self:GetAttributeGemCloneData(gem, realData.num - 1)
            break
        end
    end
end

function GemUpgradePage:TryAutoAddMaterial()
    local targetData = self.targetCell.data
    if not GemProxy.CheckContainsGemAttrData(targetData) then
        MsgManager.FloatMsg(nil, ZhString.Gem_UpgradeNoTargetCellTip)
        return
    end
    self:SwitchMode(GemUpgradePageMode.SetMaterial)
    local beforeAttrData = targetData.gemAttrData
    if not self.isMax or self.mode ~= GemUpgradePageMode.SetMaterial then
        local expStoneData = GemProxy.GetAttrExpStoneItemData()
        if expStoneData then
            TableUtility.ArrayClear(self.selectedMaterialData)
            TableUtility.ArrayPushBack(self.selectedMaterialData,
                self:GetAttributeGemCloneData(expStoneData, 1))
            self:UpdateSelectedMaterial()
            self:UpdateList()
            return
        end
        local gems = GemProxy.GetAttributeItemDataByType(targetData.gemAttrData.type) or {}
        GemProxy.RemoveEmbedded(gems)
        GemProxy.RemoveFavorite(gems)
        self:RemoveOneTargetCellItemFromItemDatas(gems)
        table.sort(gems,
            function(l, r)
                local lSameName = l.staticData.id == targetData.staticData.id and 1 or 0
                local rSameName = r.staticData.id == targetData.staticData.id and 1 or 0
                if lSameName == rSameName then
                    return GemProxy.AttributeLevelDescendingComparer(l, r)
                end
                return lSameName < rSameName
            end)
        TableUtility.ArrayClear(self.selectedMaterialData)
        local afterAttrData, data = nil
        for i = #gems, 1, -1 do
            data = gems[i]
            if data then
                for j = 1, data.num do
                    if 20 <= #self.selectedMaterialData or afterAttrData:IsMax() then
                        break
                    end
                    TableUtility.ArrayPushBack(self.selectedMaterialData,
                        self:GetAttributeGemCloneData(data, 1))
                end
            end
        end
        self:UpdateSelectedMaterial()
        self:UpdateList()
        return
    end
    local msgid = 0 < #self.selectedMaterialData and 36017 or 36018
    MsgManager.ShowMsgByID(msgid)
end

function GemUpgradePage:TryUpgrade()
    if not self.targetCell.data or not GemProxy.CheckContainsGemAttrData(self.targetCell.data) then
        MsgManager.FloatMsg(nil, ZhString.Gem_UpgradeNoTargetCellTip)
        return
    end
    if self.isMax
        and self.mode == GemUpgradePageMode.SetMaterial
        and self.selectedMaterialData
        and #self.selectedMaterialData == 0 then
        MsgManager.ShowMsgByID(36018)
        return
    end
    if not self.selectedMaterialData or #self.selectedMaterialData <= 0 then
        MsgManager.FloatMsg(nil, ZhString.Gem_UpgradeNoMaterialTip)
        return
    end
    if self.targetCell.data.gemAttrData:IsMax() then
        MsgManager.FloatMsg(nil, ZhString.Gem_UpgradeMaxLevelTip)
        return
    end
    local afterAttrData = self:GetGemAttrDataOfAfterUpdate(self.targetCell.data.gemAttrData)
    if not afterAttrData or not afterAttrData:IsOverflow() then
        self:_Upgrade()
        return
    end
    MsgManager.ConfirmMsgByID(25952,
        function()
            self:_Upgrade()
        end)
end

function GemUpgradePage:_Upgrade()
    local gemToUpgradeGuid = self.targetCell.data.id
    if LocalSaveProxy.Instance:GetSkipAnimation(SKIPTYPE.GemUpgrade) then
        GemProxy.CallAttributeUpgrade(gemToUpgradeGuid, self.selectedMaterialData)
    else
        self:PlayUISound(AudioMap.UI.Gem)
        if self.foreEffect then
            self.foreEffect:Stop()
        end
        local actionName = "shengji_2"
        self:PlayUIEffect(EffectMap.UI.GemViewUpgrade, self.effectContainer, true,
            function(obj, args, assetEffect)
                self.foreEffect = assetEffect
                self.foreEffect:ResetAction(actionName, 0, true)
            end)
        if self.backEffect then
            self.backEffect:ResetAction(actionName, 0, true)
        end
        self.delayedEnableButtonTime = 4200
        TimeTickManager.Me():CreateOnceDelayTick(self.delayedEnableButtonTime,
            function(self)
                GemProxy.CallAttributeUpgrade(gemToUpgradeGuid, self.selectedMaterialData)
            end,
            self, 1)
    end
end

function GemUpgradePage:SwitchMode(mode)
    if not mode then
        return
    end
    if self.mode == mode then
        self.mode = mode
        self:UpdateMode()
        return
    end
    for _, cell in pairs(self.listCells) do
        cell:SetChoose()
    end
    self.mode = mode
    self:UpdateMode()
end

function GemUpgradePage:UpdateMode()
    self.targetCellChooseSymbol:SetActive(self.mode == GemUpgradePageMode.SetTargetCell)
    self.infoDownChooseSymbol:SetActive(self.mode == GemUpgradePageMode.SetMaterial)
end

function GemUpgradePage:GetAttributeGemCloneData(itemData, num)
    if not itemData then
        return
    end
    if not GemProxy.CheckContainsGemAttrData(itemData)
        and not GemProxy.CheckIsAttrExpStone(itemData) then
        return
    end
    local cloneData = itemData:Clone()
    cloneData.gemAttrData = itemData.gemAttrData
    if num then
        cloneData:SetItemNum(num)
    end
    cloneData.isNew = false
    return cloneData
end

function GemUpgradePage:DelayedEnableBtnsAfterAction(action)
    if not self.isBtnsEnabled then
        return
    end
    self.isBtnsEnabled = false
    action(self)
    local delayTime = self.delayedEnableButtonTime or 400
    TimeTickManager.Me():CreateOnceDelayTick(delayTime,
        function(self)
            self.isBtnsEnabled = true
            self.delayedEnableButtonTime = 400
        end,
        self, 0)
end

function GemUpgradePage:AddButtonEvent(name, event)
    GemUpgradePage.super.super.AddButtonEvent(self, name, event)
end
