-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GemComposeView.txt

autoImport("WrapListCtrl")
autoImport("GemCell")
autoImport("GemCombineCell")
GemComposeView = class("GemComposeView", BaseView)
GemComposeView.ViewType = UIViewType.NormalLayer
GemComposeViewMode = { Default = 0, SameName = 0, RandomProf = 1, CurrentProf = 2 }
GemComposeViewModeCostZeny = {
    [GemComposeViewMode.SameName] = GameConfig.Gem.SameNameCost,
    [GemComposeViewMode.RandomProf] = GameConfig.Gem.ThreeCostZeny,
    [GemComposeViewMode.CurrentProf] = GameConfig.Gem.FiveCostZeny
}
GemComposeViewModeTitle = {
    [GemComposeViewMode.SameName] = Table_NpcFunction[10028].NameZh,
    [GemComposeViewMode.RandomProf] = Table_NpcFunction[10026].NameZh,
    [GemComposeViewMode.CurrentProf] = Table_NpcFunction[10027].NameZh
}
GemComposeViewModeLeadLabel = {
    [GemComposeViewMode.SameName] = ZhString.Gem_ComposeSameNameTip,
    [GemComposeViewMode.RandomProf] = ZhString.Gem_Compose3to1Tip,
    [GemComposeViewMode.CurrentProf] = ZhString.Gem_Compose5to1Tip
}
GemComposeViewModeHelpId = {
    [GemComposeViewMode.SameName] = 1005,
    [GemComposeViewMode.RandomProf] = 1003,
    [GemComposeViewMode.CurrentProf] = 1004
}
GemComposeViewModeMixingGroupAllowed = {
    [GemComposeViewMode.SameName] = true,
    [GemComposeViewMode.RandomProf] = false,
    [GemComposeViewMode.CurrentProf] = false
}
local tbl = {}
local gemProxyIns, tickManager = nil
local costLabelColor = LuaColor.New(0.37254901960784315, 0.37254901960784315, 0.37254901960784315, 1)

function GemComposeView:Init()
    if not gemProxyIns then
        gemProxyIns = GemProxy.Instance
    end
    if not tickManager then
        tickManager = TimeTickManager.Me()
    end
    self.mode = self.viewdata.viewdata and self.viewdata.viewdata.mode
    if not self.mode then
        self.mode = GemComposeViewMode.Default
    end
    self:AddEvents()
    self:InitData()
    self:InitLeft()
    self:InitRight()
end

function GemComposeView:AddEvents()
    self:AddListenEvt(MyselfEvent.ZenyChange, self.UpdateCostLabelColor)
    self:AddListenEvt(ItemEvent.GemUpdate, self.OnGemUpdate)
    self:AddListenEvt(ServiceEvent.ItemGemDataUpdateItemCmd, self.OnGemDataUpdate)
    self:AddListenEvt(ServiceUserProxy.RecvLogin, self.CloseSelf)
end

function GemComposeView:InitData()
    self.selectedMaterialData = {}
    self.multiComposeMaterialData = {}
end

local skipAnimTipOffset = { 90, -75 }

function GemComposeView:InitRight()
    self.skipBtnSp = self:FindComponent("SkipBtn", UISprite)
    self:AddButtonEvent("SkipBtn",
        function()
            TipManager.Instance:ShowSkipAnimationTip(SKIPTYPE.GemFunction, self.skipBtnSp,
                NGUIUtil.AnchorSide.Right, skipAnimTipOffset)
        end)
    self.effectContainer = self:FindGO("EffectContainer")
    self.titleLabel = self:FindComponent("TitleLabel", UILabel)
    self.mainLabel = self:FindComponent("MainLabel", UILabel)
    self.costLabel = self:FindComponent("CostLabel", UILabel)
    self.material3GO = self:FindGO("3Material")
    self.material5GO = self:FindGO("5Material")
    self.multiCompose3GO = self:FindGO("3MultiComposePanel")
    self.multiCompose5GO = self:FindGO("5MultiComposePanel")
    local composeBtn = self:FindGO("ComposeBtn")
    self:AddClickEvent(composeBtn,
        function()
            if self.isComposeBtnActive then
                self:TryCompose()
                return
            else
                return
            end
        end)
    self.composeBtnBgSp = composeBtn:GetComponent(UISprite)
    self.composeBtnLabel = self:FindComponent("Label", UILabel, composeBtn)
end

function GemComposeView:InitLeft()
    self.leftGO = self:FindGO("Left")
    self.normalStick = self:FindComponent("NormalStick", UIWidget)
    self:AddButtonEvent("CloseLeftBtn",
        function()
            self.leftGO:SetActive(false)
        end)

    local function updateList()
        self:UpdateList()
    end

    self:TryInitFilterPopOfView("SkillClassFilterPop", updateList, GemSkillQualityFilter,
        GemSkillQualityFilterData)
    self:TryInitFilterPopOfView("SkillProfessionFilterPop", updateList, GemSkillProfessionFilter,
        GemSkillProfessionFilterData)
    GemProxy.TryAddFavoriteFilterToFilterPop(self.SkillClassFilterPop)
    GemProxy.TryRemoveBannedProfessionsFromFilter(self.SkillProfessionFilterPop)
    self.itemContainer = self:FindGO("ItemContainer", self.leftGO)
    self.listCtrl = WrapListCtrl.new(self.itemContainer, GemCell, "GemCell",
        WrapListCtrl_Dir.Vertical, 5, 102, true)
    self.listCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickListCell, self)
    self.listCtrl:AddEventListener(MouseEvent.LongPress, self.OnLongPressListCell, self)
    self.listCtrl:AddEventListener(ItemEvent.GemDelete, self.OnGemDelete, self)
    self.listCells = self.listCtrl:GetCells()
    for _, cell in pairs(self.listCells) do
        cell:SetShowDeleteIcon(true)
        cell:SetMultiSelectStyle(GemCell.MultiSelectStyle.HideSelectedCount)
    end
    self.leftGO:SetActive(false)
end

function GemComposeView:OnEnter()
    GemComposeView.super.OnEnter(self)
    self:UpdateMode()
end

function GemComposeView:OnExit()
    tickManager:ClearTick(self)
    GemComposeView.super.OnExit(self)
end

function GemComposeView:OnClickMaterialCell(cellCtl)
    self.leftGO:SetActive(true)
    if self.isComposing then
        return
    end
    local data = cellCtl.data
    TableUtility.ArrayRemoveByPredicate(self.selectedMaterialData,
        function(item)
            local CheckData = BagItemCell.CheckData(data)
            if not CheckData then
                return CheckData
            end
            return data.id == item.id
        end)
    self:UpdateSelectedMaterial()
    self:UpdateList(true)
end

function GemComposeView:OnClickMultiComposeCell(cellCtl)
    self.leftGO:SetActive(true)
    if self.isComposing then
        return
    end
    local index = cellCtl.indexInTable
    if index then
        self.multiComposeMaterialData[index] = nil
        self.chooseMultiComposeCellIndex = index
        self.multiComposeMaterialData[index] = nil
        self:UpdateMultiComposeMaterial()
        self:UpdateList(true)
        cellCtl.chooseSymbol:SetActive(true)
        return
    end
    LogUtility.Error("Cannot get indexInTable of GemCell")
end

function GemComposeView:OnClickListCell(cellCtl)
    if self.isComposing then
        return
    end
    if self.isClickOnListCtrlDisabled then
        self.isClickOnListCtrlDisabled = nil
        return
    end
    if cellCtl:CheckDataIsNilOrEmpty() then
        return
    end
    local data = cellCtl and cellCtl.data
    for _, cell in pairs(self.listCells) do
        cell:SetChoose(data and data.id or 0)
    end
    if not (data.num > cellCtl.selectedCount) then
        cellCtl:TryClearNewTag()
        return
    end
    do
        local cloneData = data:Clone()
        cloneData:SetItemNum(1)
        cloneData.gemSkillData = data.gemSkillData
        if not self.curMultiComposeGO.activeSelf or not self.chooseMultiComposeCellIndex then
            if #self.selectedMaterialData < self.maxMaterialCount then
                TableUtility.ArrayPushBack(self.selectedMaterialData, cloneData)
                self:UpdateSelectedMaterial()
                self:UpdateList(true)
            end
        else
            self.multiComposeMaterialData[self.chooseMultiComposeCellIndex] = cloneData
            self:UpdateMultiComposeMaterial()
            self:SetMultiComposeCellChooseToFirstEmpty()
            self:UpdateList(true)
        end
        cellCtl:TryClearNewTag()
    end
end

function GemComposeView:OnLongPressListCell(param)
    local item = param[1]
    local cellCtl = param[2]
    if item and cellCtl then
        self:ShowGemTip(cellCtl.gameObject, cellCtl.data)
        self.isClickOnListCtrlDisabled = true
    end
end

function GemComposeView:OnGemDelete(cellCtl)
    if self.curMultiComposeGO.activeSelf then
        TableUtility.TableRemoveByPredicate(self.multiComposeMaterialData,
            function(index, item)
                return not cellCtl:CheckDataIsNilOrEmpty() and cellCtl.data.id == item.id
            end)
        self:UpdateMultiComposeMaterial()
        if self.chooseMultiComposeCellIndex then
            self:SetMultiComposeCellChoose(self.chooseMultiComposeCellIndex)
        else
            self:SetMultiComposeCellChooseToFirstEmpty()
        end
        self:UpdateList(true)
    else
        self:OnClickMaterialCell(cellCtl)
    end
end

function GemComposeView:UpdateMode()
    self.helpId = GemComposeViewModeHelpId[self.mode]
    local helpID = helpId or 1005
    self:RegistShowGeneralHelpByHelpID(helpID, self:FindGO("HelpButton"))
    self.material5GO:SetActive(false)
    self.material3GO:SetActive(false)
    self.multiCompose3GO:SetActive(false)
    self.multiCompose5GO:SetActive(false)
    local isCurrentProf = self.mode == GemComposeViewMode.CurrentProf
    local curMaterialGO = isCurrentProf and self.material5GO or self.material3GO
    self.curMaterialGO = curMaterialGO
    local curMaterialPanel = self:FindGO("MaterialPanel", self.curMaterialGO)
    local curMaterialCellName = isCurrentProf and "GemCombine5Cell" or "GemCombine3Cell"
    local curMaterialCellObj = self:LoadPreferb("cell/" .. curMaterialCellName, curMaterialPanel)
    self.curMaterialCombineCell = _G[curMaterialCellName].new(curMaterialCellObj)
    self.curMaterialCombineCell:AddEventListener(MouseEvent.MouseClick, self.OnClickMaterialCell,
        self)
    self.curMaterialCombineCell:AddEventListener(ItemEvent.GemDelete, self.OnClickMaterialCell, self)
    local curMultiComposeGO = isCurrentProf and self.multiCompose5GO or self.multiCompose3GO
    self.curMultiComposeGO = curMultiComposeGO
    local expandBtn = self:FindGO("ExpandBtn", self.curMaterialGO)
    self:AddClickEvent(expandBtn,
        function()
            self:SwitchMultiCompose(true)
        end)
    local shrinkBtn = self:FindGO("ShrinkBtn", self.curMultiComposeGO)
    self:AddClickEvent(shrinkBtn,
        function()
            self:SwitchMultiCompose(false)
        end)
    local multiComposeTable = self:FindComponent("Table", UITable, self.curMultiComposeGO)
    self.multiComposeScrollView = multiComposeTable.transform.parent:GetComponent(UIScrollView)
    self.curMultiComposeListCtrl = UIGridListCtrl.new(multiComposeTable, _G[curMaterialCellName],
        curMaterialCellName)
    self.curMultiComposeListCtrl:AddEventListener(MouseEvent.MouseClick,
        self.OnClickMultiComposeCell, self)
    self.curMultiComposeListCtrl:AddEventListener(ItemEvent.GemDelete, self.OnClickMultiComposeCell,
        self)
    self.maxMaterialCount = isCurrentProf and 5 or 3
    self:SwitchMultiCompose(false)
    self.mainLabel.text = GemComposeViewModeLeadLabel[self.mode]
    self.titleLabel.text = GemComposeViewModeTitle[self.mode]
    local exEffectName = self.effectName
    local effectName = self.mode ~= GemComposeViewMode.SameName and EffectMap.UI.GemViewSynthetic
        or EffectMap.UI.GemViewReset
    self.effectName = effectName
    if exEffectName == self.effectName then
        return
    end
    if self.backEffect then
        self.backEffect:Stop()
    end
    if self.foreEffect then
        self.foreEffect:Stop()
    end
    self:PlayUIEffectAction("ronghe_1", false,
        function(obj, args, assetEffect)
            self.backEffect = assetEffect
        end)
end

local function comparer(l, r)
    local comp1 = GemProxy.PredicateComparer(l, r, GemProxy.CheckIsFavorite)
    if comp1 == nil then
        return GemProxy.BasicComparer(l, r)
    else
        return comp1
    end
end

function GemComposeView:UpdateList(noResetPos)
    if self.leftGO.activeInHierarchy then
        local gems = GemProxy.GetSkillItemDataByFilterDatasOfView(self)
        GemProxy.RemoveEmbedded(gems)
        table.sort(gems, comparer)
        self.listCtrl:ResetDatas(gems, not noResetPos)
        return
    else
        return
    end
end

function GemComposeView:UpdateSelectedMaterial()
    TipManager.CloseTip()
    TableUtility.TableClear(tbl)
    TableUtility.ArrayShallowCopy(tbl, self.selectedMaterialData)
    for i = #self.selectedMaterialData + 1, self.maxMaterialCount do
        TableUtility.ArrayPushBack(tbl, BagItemEmptyType.Empty)
    end
    self.curMaterialCombineCell:SetData(tbl)
    local cells = self.curMaterialCombineCell:GetCells()
    for _, cell in pairs(cells) do
        cell:SetShowNewTag(false)
        if not cell:CheckDataIsNilOrEmpty() then
            cell:ForceShowDeleteIcon()
        end
    end
    self:CheckComposeReady()
end

function GemComposeView:UpdateMultiComposeMaterial()
    TipManager.CloseTip()
    self.curMultiComposeListCtrl:ResetDatas(self:ReUnitMultiComposeData())
    local combineCells = self.curMultiComposeListCtrl:GetCells()
    for _, combineCell in pairs(combineCells) do
        combineCell:SetShowNewTag(false)
        combineCell:SetCheckTipEnablePredicate(self:GetCheckTipEnablePredicate())
        combineCell:ForceShowDeleteIcon()
    end
    self:CheckComposeReady()
end

function GemComposeView:SetCost(cost)
    if type(cost) == "number" then
        self.cost = cost
        self.costLabel.text = StringUtil.NumThousandFormat(cost)
        self:UpdateCostLabelColor()
        return
    end
    LogUtility.Error("Invalid argument while calling SetCostLabel!")
end

function GemComposeView:UpdateCostLabelColor()
    self.costLabel.color = not self:CheckZeny() and ColorUtil.Red or costLabelColor
end

local function multiComposeClickDisablePredicate(gemCell, self)
    if GemProxy.CheckIsFavorite(gemCell.data) then
        return true
    end
    if 0 < gemCell.selectedCount then
        return false
    end
    local flag = nil
    if self.mode == GemComposeViewMode.SameName then
        return flag
    end
    do
        local _, compareData = next(self.multiComposeMaterialData)
        flag = gemCell.data
            and compareData
            and gemProxyIns:GetSkillQualityGroupFromItemData(gemCell.data)
                ~= gemProxyIns:GetSkillQualityGroupFromItemData(compareData)
    end
    return flag
end

local function singleComposeClickDisablePredicate(gemCell, self)
    if GemProxy.CheckIsFavorite(gemCell.data) then
        return true
    end
    if 0 < gemCell.selectedCount then
        return false
    end
    local flag = nil
    if self.mode == GemComposeViewMode.SameName then
        flag = gemCell.data
            and gemCell.selectedCount == 0
            and 0 < #self.selectedMaterialData
            and gemCell.data.staticData.id ~= self.selectedMaterialData[1].staticData.id
    else
        flag = gemCell.data
            and 0 < #self.selectedMaterialData
            and gemProxyIns:GetSkillQualityGroupFromItemData(gemCell.data)
                ~= gemProxyIns:GetSkillQualityGroupFromItemData(self.selectedMaterialData[1])
    end
    return flag
end

function GemComposeView:SwitchMultiCompose(isActive)
    if not isActive then
        isActive = false
    end
    self.curMultiComposeGO:SetActive(isActive)
    self.curMaterialGO:SetActive(not isActive)
    if isActive then
        for _, cell in pairs(self.listCells) do
            cell:SetMultiSelectModel(self.multiComposeMaterialData)
            cell:SetClickDisablePredicate(multiComposeClickDisablePredicate, self)
        end
        TableUtility.TableClear(self.multiComposeMaterialData)
        for i = 1, self.maxMaterialCount do
            self.multiComposeMaterialData[i] = self.selectedMaterialData[i]
        end
        self:UpdateMultiComposeMaterial()
        self:SetMultiComposeCellChooseToFirstEmpty()
        TableUtility.ArrayClear(self.selectedMaterialData)
    else
        self:SetCost(GemComposeViewModeCostZeny[self.mode])
        for _, cell in pairs(self.listCells) do
            cell:SetMultiSelectModel(self.selectedMaterialData)
            cell:SetClickDisablePredicate(singleComposeClickDisablePredicate, self)
        end
        TableUtility.ArrayClear(self.selectedMaterialData)
        for i = 1, self.maxMaterialCount do
            if self.multiComposeMaterialData[i] then
                TableUtility.ArrayPushBack(self.selectedMaterialData,
                    self.multiComposeMaterialData[i])
            end
        end
        self:UpdateSelectedMaterial()
        TableUtility.TableClear(self.multiComposeMaterialData)
    end
    self:UpdateList()
end

function GemComposeView:OnGemUpdate()
    if self.curMultiComposeGO.activeSelf then
        local data, realData, index, isArranged = nil
        for i = 1, self:GetMaxMultiComposeCellCount() do
            data = self.multiComposeMaterialData[i]
            if data then
                realData = BagProxy.Instance:GetItemByGuid(data.id, SceneItem_pb.EPACKTYPE_GEM_SKILL)
                if not realData or GemProxy.CheckIsFavorite(realData) then
                    self.multiComposeMaterialData[i] = nil
                end
            end
        end
        TableUtility.TableClear(tbl)
        for i = 1, self:GetMaxMultiComposeCellCount() do
            data = self.multiComposeMaterialData[i]
            if data then
                TableUtility.ArrayPushBack(tbl, data)
            end
        end
        TableUtility.TableClear(self.multiComposeMaterialData)
        if self.mode == GemComposeViewMode.SameName then
            local arrangedRowCount = 0
            for i = 1, #tbl do
                data = tbl[i]
                isArranged = false
                for j = 1, arrangedRowCount do
                    if GemProxy.CheckIsSameName(data,
                        self.multiComposeMaterialData[self.maxMaterialCount * (j - 1) + 1]) then
                        for k = 2, self.maxMaterialCount do
                            index = self.maxMaterialCount * (j - 1) + k
                            if not self.multiComposeMaterialData[index] then
                                self.multiComposeMaterialData[index] = data
                                isArranged = true
                                break
                            end
                        end
                    end
                    if isArranged then
                        break
                    end
                end
                if not isArranged then
                    if not (arrangedRowCount < GemProxy.MultiComposeRowCount) then
                        break
                    end
                    self.multiComposeMaterialData[self.maxMaterialCount * arrangedRowCount + 1] = data
                    arrangedRowCount = arrangedRowCount + 1
                end
            end
        else
            TableUtility.ArrayShallowCopy(self.multiComposeMaterialData, tbl)
        end
        self:UpdateMultiComposeMaterial()
        self:SetMultiComposeCellChooseToFirstEmpty()
    else
        TableUtility.ArrayClear(self.selectedMaterialData)
        self:UpdateSelectedMaterial()
    end
    self:UpdateList()
end

function GemComposeView:OnGemDataUpdate(note)
    TipManager.CloseTip()
    gemProxyIns:ShowNewGemResults(note.body and note.body.items)
end

function GemComposeView:TryCompose()
    if not self:CheckZeny() then
        MsgManager.ShowMsgByID(1)
        return
    end
    if self.mode == GemComposeViewMode.CurrentProf
        and not gemProxyIns:CheckIsMyProfessionAvailable() then
        MsgManager.ShowMsgByID(36007)
        return
    end
    local myProf = MyselfProxy.Instance:GetMyProfession()
    local _, certainMaterial = next(self.curMultiComposeGO.activeSelf
        and self.multiComposeMaterialData
        or self.selectedMaterialData)
    local isMaterial4S = certainMaterial
        and gemProxyIns:GetSkillQualityGroupByStaticId(certainMaterial.staticData.id) == 2
    if not isMaterial4S then
        FunctionSecurity.Me():NormalOperation(self.Compose, self)
        return
    end
    if ProfessionProxy.GetJobDepth(myProf) == 5 then
        if self.mode ~= GemComposeViewMode.CurrentProf
            or gemProxyIns:GetAllGemIdsBySkillQualityGroupAndProfession(2, myProf) then
            FunctionSecurity.Me():NormalOperation(self.Compose, self)
            return
        end
        MsgManager.ShowMsgByID(36014)
        return
    end
    if self.mode == GemComposeViewMode.SameName then
        FunctionSecurity.Me():NormalOperation(self.Compose, self)
        return
    end
    MsgManager.ShowMsgByID(36013)
end

function GemComposeView:Compose()
    self.isComposing = true
    local delayedTime = 1000
    if LocalSaveProxy.Instance:GetSkipAnimation(SKIPTYPE.GemFunction) then
        self:SendComposeMessage()
    else
        if self.foreEffect then
            self.foreEffect:Stop()
        end
        local actionName = "ronghe_2"
        self:PlayUIEffectAction(actionName, true,
            function(obj, args, assetEffect)
                self.foreEffect = assetEffect
            end)
        if self.backEffect then
            self.backEffect:ResetAction(actionName, 0, true)
        end
        delayedTime = 4000
        tickManager:CreateOnceDelayTick(delayedTime, self.SendComposeMessage, self, 1)
    end
    self:SetComposeBtnActive(false)
    tickManager:CreateOnceDelayTick(delayedTime + 800, self.CheckComposeReady, self, 2)
end

function GemComposeView:SendComposeMessage()
    local data = self.curMultiComposeGO.activeSelf and self.multiComposeMaterialData
        or self.selectedMaterialData
    if self.mode == GemComposeViewMode.SameName then
        GemProxy.CallSkillSameNameCompose(data)
    elseif self.mode == GemComposeViewMode.RandomProf then
        GemProxy.CallSkill3to1Compose(data)
    elseif self.mode == GemComposeViewMode.CurrentProf then
        GemProxy.CallSkill5to1Compose(data)
    end
    self.isComposing = nil
end

function GemComposeView:CheckZeny()
    local rob = MyselfProxy.Instance:GetROB()
    return (self.cost or math.huge) <= rob
end

function GemComposeView:CheckComposeReady()
    local isReady = false
    local rowCount = nil
    if self.curMultiComposeGO.activeSelf then
        local multiComposeListCells = self.curMultiComposeListCtrl:GetCells()
        for _, cell in pairs(multiComposeListCells) do
            if not rowCount then
                rowCount = 0
            end
            if cell:GetCheckTipEnabled() then
                rowCount = rowCount + 1
            end
        end
        if rowCount and 0 < rowCount then
            isReady = true
        end
    else
        isReady = #self.selectedMaterialData == self.maxMaterialCount
        if isReady and self.mode == GemComposeViewMode.SameName then
            for i = 2, #self.selectedMaterialData do
                if isReady then
                    isReady = GemProxy.CheckIsSameName(self.selectedMaterialData[i],
                        self.selectedMaterialData[1])
                end
            end
        end
    end
    self:UpdateMainLabel(isReady)
    self:SetComposeBtnActive(isReady)
    if rowCount then
        self:SetCost(GemComposeViewModeCostZeny[self.mode] * rowCount)
        return
    end
    rowCount = isReady and 1 or 0
    self:SetCost(GemComposeViewModeCostZeny[self.mode] * rowCount)
end

function GemComposeView:UpdateMainLabel(isReady)
    if not isReady then
        self.mainLabel.text = ""
        return
    end
    if self.curMultiComposeGO.activeSelf then
        return
    end
    if self.mode == GemComposeViewMode.SameName then
        self.mainLabel.text = self.selectedMaterialData[1]
            and self.selectedMaterialData[1]:GetName()
    elseif self.mode == GemComposeViewMode.RandomProf then
        local quality, weight = GemProxy.GetMaxQualityWeightOf3to1Compose(self.selectedMaterialData)
        self.mainLabel.text = quality
            and weight
            and string.format(ZhString.Gem_QualityComposeTip, quality, weight)
            or ""
    elseif self.mode == GemComposeViewMode.CurrentProf then
        local quality, weight = GemProxy.GetMaxQualityWeightOf5to1Compose(self.selectedMaterialData)
        self.mainLabel.text = quality
            and weight
            and string.format(ZhString.Gem_QualityComposeTip, quality, weight)
            or ""
    end
end

function GemComposeView:PlayUIEffectAction(actionName, once, callback, callbackArgs)
    self:PlayUIEffect(self.effectName, self.effectContainer, once,
        function(obj, args, assetEffect)
            if obj == nil or not actionName then
                return
            end
            assetEffect:ResetAction(actionName, 0, true)
            if callback then
                callback(obj, args, assetEffect)
            end
        end,
        callbackArgs)
end

function GemComposeView:ShowGemTip(cellGO, data)
    local tip = GemCell.ShowGemTip(cellGO, data, self.normalStick)
    if tip then
        tip:AddIgnoreBounds(self.itemContainer)
        return
    else
        return
    end
end

function GemComposeView:ReUnitMultiComposeData()
    TableUtility.TableClear(tbl)
    for i = 1, GemProxy.MultiComposeRowCount do
        for j = 1, self.maxMaterialCount do
            local value = tbl[i] or {}
            tbl[i] = value
            tbl[i][j] = self.multiComposeMaterialData[self.maxMaterialCount * (i - 1) + j]
                or BagItemEmptyType.Empty
        end
    end
    return tbl
end

function GemComposeView:SetComposeBtnActive(isActive)
    isActive = isActive and true or false
    self.isComposeBtnActive = isActive
    self.composeBtnBgSp.spriteName = isActive and "com_btn_1" or "com_btn_13"
    self.composeBtnLabel.effectColor = isActive and ColorUtil.ButtonLabelBlue or ColorUtil.NGUIGray
end

function GemComposeView:GetMultiComposeCell(index)
    if not index then
        index = 0
    end
    local row, col = GemProxy.GetRowAndColFromIndexAndColumnCount(index, self.maxMaterialCount)
    local combineCells = self.curMultiComposeListCtrl:GetCells()
    if not combineCells or not combineCells[row] then
        return
    else
        return combineCells[row]:GetCell(col)
    end
end

function GemComposeView:SetMultiComposeCellChoose(newIndex)
    if not self.curMultiComposeGO.activeSelf then
        return
    end
    self.chooseMultiComposeCellIndex = newIndex
    local newChooseCell = self:GetMultiComposeCell(self.chooseMultiComposeCellIndex)
    if newChooseCell then
        newChooseCell.chooseSymbol:SetActive(true)
    else
        self.chooseMultiComposeCellIndex = nil
    end
end

function GemComposeView:SetMultiComposeCellChooseToFirstEmpty()
    if not self.curMultiComposeGO.activeSelf then
        return
    end
    local newIndex = nil
    for i = 1, self:GetMaxMultiComposeCellCount() do
        if not self.multiComposeMaterialData[i] then
            newIndex = i
            break
        end
    end
    if newIndex then
        local row, col = GemProxy.GetRowAndColFromIndexAndColumnCount(newIndex,
            self.maxMaterialCount)
        self.multiComposeScrollView:SetDragAmount(0,
            math.clamp((row - 3) / (GemProxy.MultiComposeRowCount - 3), 0, 1), false)
    end
    self:SetMultiComposeCellChoose(newIndex)
end

function GemComposeView:GetCheckTipEnablePredicate()
    return self.mode == GemComposeViewMode.SameName and GemProxy.CheckComposeDataGroupIsSameName
        or GemProxy.CheckComposeDataGroup
end

function GemComposeView:GetMaxMultiComposeCellCount()
    return GemProxy.GetMaxMultiFunctionCellCount(self.maxMaterialCount)
end
