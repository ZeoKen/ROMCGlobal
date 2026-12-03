-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/EnchantNewView.txt

autoImport("EquipNewChooseBord")
autoImport("EnchantNewCell")
autoImport("EnchantAttrInfoCell")
autoImport("MaterialItemNewCell")
autoImport("EnchantInfoBord")
EnchantNewView = class("EnchantNewView", BaseView)
EnchantNewView.ViewType = UIViewType.NormalLayer
autoImport("EnchantCombineView")
autoImport("EnchantNewCombineView")
autoImport("PopupGridList")
EnchantNewView.BrotherView = EnchantNewCombineView
EnchantNewView.ViewMaskAdaption = { all = 1 }
local str = "Equipmentopen_bg_bottom_16"
local arr = { 2, 20, 1 }
local enchantType = SceneItem_pb.EENCHANTTYPE_SENIOR
local bagIns, blackSmith, enchantUtil, zenyId, enchantMatPackageCheck, tickManager, arrayPushBack, tableClear = nil
local advancedCostPosOffset = -40
local num = 21
local num2 = 22
local num3 = 23
local AUTO_PREVIEW_TICK = 24
local num4 = 5000
local num5 = 1000
local AUTO_COUNT_MAX = 999
EnchantNewView.EquipChooseControl = EquipChooseBord

function EnchantNewView:Init()
    if not bagIns then
        bagIns = BagProxy.Instance
        blackSmith = BlackSmithProxy.Instance
        enchantUtil = EnchantEquipUtil.Instance
        zenyId = GameConfig.MoneyId.Zeny
        enchantMatPackageCheck = GameConfig.PackageMaterialCheck.enchant
        tickManager = TimeTickManager.Me()
        arrayPushBack = TableUtility.ArrayPushBack
        tableClear = TableUtility.TableClear
    end
    self.isFromHomeWorkbench = self.viewdata.viewdata and self.viewdata.viewdata.isFromHomeWorkbench
    self.lockedAdvanceCost = self.viewdata.viewdata and self.viewdata.viewdata.lockedAdvanceCost
    self.isCombine = self.viewdata.viewdata and self.viewdata.viewdata.isCombine
    self:FindObjs()
    self:InitView()
    self:AddListenEvts()
    self:InitData()
end

function EnchantNewView:FindObjs()
    self.mainBoardTrans = self:FindGO("MainBoard").transform
    self.closeButton = self:FindGO("CloseButton")
    self.bg3Tex = self:FindComponent("Bg3", UITexture)
    self.targetCellAddIcon = self:FindGO("TargetCellAddIcon")
    self.targetCellContent = self:FindGO("TargetCellContent")
    self.targetIcon = self:FindComponent("Icon", UISprite, self.targetCellContent)
    self.removeTargetObj = self:FindGO("DeleteIcon", self.targetCellContent)
    self:AddClickEvent(self.removeTargetObj,
        function()
            self:OnRemoveTarget()
        end)
    self.effContainer = self:FindGO("EffectContainer")
    local actionBtn = self:FindGO("ActionBtn")
    self.actionBgSp = actionBtn:GetComponent(UIMultiSprite)
    self.actionLabel = self:FindComponent("ActionLabel", UILabel, actionBtn)
    self.emptyTip = self:FindGO("EmptyTip")
    self.noneTip = self:FindGO("NoneTip")
    self.noneTip_Label = self.noneTip:GetComponent(UILabel)
    self.actionBoard = self:FindGO("ActionBoard")
    self.targetName = self:FindComponent("ItemName", UILabel, self.actionBoard)
    self.enchantNoneTip = self:FindGO("EnchantNoneTip", self.actionBoard)
    self.enchantCellParent = self:FindGO("EnchantCellParent", self.actionBoard)
    self.costBoard = self:FindGO("CostBoard")
    self.fixedCostGrid = self:FindComponent("FixedCostGrid", UIGrid, self.costBoard)
    self.advancedCostAddIcon = self:FindGO("AdvancedAddIcon")
    self.advancedCostContentGrid = self:FindComponent("AdvancedCostContent", UIGrid)
    self.advancedCostDeleteBtn = self:FindGO("DeleteIcon", self.advancedCostContentGrid.gameObject)
    self:AddClickEvent(self.advancedCostDeleteBtn,
        function()
            self:OnClickAdvancedChooseBordCancel()
        end)
    self.lockCostCellParent = self:FindGO("LockCostCellParent",
        self.advancedCostContentGrid.gameObject)
    self.enchantResult = self:FindGO("EnchantResult")
    self.enchantResultGrid = self:FindComponent("ResultGrid", UITable)
    self.resultNoneTip = self:FindGO("ResultNoneTip")
    self.giveUpBtn = self:FindGO("GiveUpBtn")
    self:Hide(self.giveUpBtn)
    self.chooseContainer = self:FindGO("ChooseContainer")
    self.enchantInfoBord = self:FindGO("EnchantInfoBoard")
    self.enchantInfoTable = self:FindComponent("EnchantInfoTable", UITable)
    self.collider = self:FindGO("Collider")
    self.tenPullsTog = self:FindGO("TenPullsTog"):GetComponent(UIToggle)
    self.tenPullsTog.value = false
    self.finishPart = self:FindGO("FinishPart")
    self.finish_Label = self:FindGO("Label", self.finishPart):GetComponent(UILabel)
    self:PlayUIEffect(EffectMap.UI.EquipEnchant_Bg, self:FindGO("TargetCell"), nil,
        function(obj, args, assetEffect)
            local effect = assetEffect
            local ps = effect.effectObj:GetComponentsInChildren(ParticleSystem, true)
            for i = 1, #ps do
                ps[i].gameObject:SetActive(false)
                ps[i].gameObject:SetActive(true)
            end
        end)
    self:RegistShowGeneralHelpByHelpID(35236, self:FindGO("HelpButton"))
    self:InitAutoEnchantObjs()
end

function EnchantNewView:InitAutoEnchantObjs()
    self.autoEnchantBtn = self:FindGO("AutoEnchantBtn")
    self.autoEnchantPanel = self:FindGO("AutoEnchantPanel")
    self.autoEnchantProcess = self:FindGO("AutoEnchantProcess")
    self.saveBtn = self:FindGO("SaveBtn")
    self.quitBtn = self:FindGO("QuitBtn")
    if self.autoEnchantPanel then
        self.autoEnchantPanel:SetActive(false)
    end
    if not self.autoEnchantProcess then
        self.autoChooseCount = 0
        self.autoDoneCount = 0
        self.autoEnchanting = false
        self.enchantWaiting = false
        return
    end
    self.autoEnchantProcessLabel = self:FindComponent("Label", UILabel, self.autoEnchantProcess)
    if not self.autoEnchantProcessLabel then
        self.autoEnchantProcessLabel = self.autoEnchantProcess:GetComponent(UILabel)
    end
    self.autoEnchantProcess:SetActive(false)
    self.autoChooseCount = 0
    self.autoDoneCount = 0
    self.autoEnchanting = false
    self.enchantWaiting = false
end

function EnchantNewView:OnClickLockThirdAttrBtn(locked)
    self.thirdAttrLocked = locked
    self:ShowLockCostItem()
end

function EnchantNewView:InitView()
    self.closeButton:SetActive(not self.isCombine)
    self.targetChooseBord = self.EquipChooseControl.new(self.chooseContainer)
    self.targetChooseBord:SetFilterPopData(GameConfig.EquipChooseFilter)
    self.targetChooseBord:AddEventListener(EquipChooseBord.ChooseItem, self.OnClickChooseBordCell,
        self)
    self.fixedCostCtl = ListCtrl.new(self.fixedCostGrid, MaterialItemCell, "MaterialItemCell")
    self.fixedCostCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickFixed, self)
    self.enchantResultCtl = ListCtrl.new(self.enchantResultGrid, EnchantNewCell, "EnchantCell")
    self.enchantResultCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickResult, self)
    self.enchantScrollView = self:FindGO("EnchantCellScrollView"):GetComponent(UIScrollView)
    self.enchantCell = EnchantNewCell.new(self:LoadPreferb("cell/EnchantCell",
        self.enchantScrollView.gameObject))
    self.enchantCell:HideBG()
    self.enchantCell:AddEventListener(EnchantNewCell.EnchantNewCell_LockEvent,
        self.OnClickLockThirdAttrBtn, self)
    local lockCostCellObj = self:LoadPreferb("cell/MaterialItemCell", self.lockCostCellParent)
    lockCostCellObj.transform.localPosition = LuaGeometry.GetTempVector3(advancedCostPosOffset,
        advancedCostPosOffset)
    self.lockCostCell = MaterialItemCell.new(lockCostCellObj)
    local advancedCostCellObj = self:LoadPreferb("cell/MaterialItemCell", self.advancedCostDeleteBtn)
    advancedCostCellObj.transform.localPosition = LuaGeometry.GetTempVector3(advancedCostPosOffset,
        advancedCostPosOffset)
    self.advancedCostCell = MaterialItemCell.new(advancedCostCellObj)
    self.enchantInfoCtl = ListCtrl.new(self.enchantInfoTable, EnchantAttrInfoNewCell,
        "EnchantAttrInfoNewCell")
    self.enchantInfoBord = EnchantInfoBord.new(self.chooseContainer)
    self.enchantInfoBord:Hide()
    self:AddButtonEvent("TargetCell",
        function()
            self.enchantInfoBord:Hide()
            self:OnClickTargetCell()
        end)
    self:AddButtonEvent("ActionBtn",
        function()
            if self.autoEnchanting then
                self:StopAutoEnchant()
                return
            end
            if self.enchantWaiting then
                return
            end
            if not self.actionBtnActive then
                return
            end
            if not self:HasTarget() then
                return
            end
            if self:HasCacheRefreshAttr() then
                MsgManager.ConfirmMsgByID(4305,
                    function()
                        EventManager.Me():PassEvent(EnchantEvent.ReturnToReset)
                    end)
                return
            end
            if not self:CheckFixedCost() then
                MsgManager.ShowMsgByID(8)
                return
            end
            if self:CheckAdvancedCost() then
                if self:CheckLockCostLimited() then
                    MsgManager.ConfirmMsgByID(4304,
                        function()
                            self.enchantCell:ReverseLock()
                            self:Enchant()
                        end)
                else
                    self:Enchant()
                end
            else
                MsgManager.ConfirmMsgByID(43140,
                    function()
                        tableClear(self.selectedAdvancedCosts)
                        self.thirdAttrLockedShow = false
                        self:UpdateAdvancedCost()
                        self:Enchant()
                    end)
            end
        end)
    self:AddButtonEvent("SaveBtn",
        function()
            if self:HasCacheRefreshAttr() then
                MsgManager.ConfirmMsgByID(4305,
                    function()
                        EventManager.Me():PassEvent(EnchantEvent.ReturnToReset)
                    end)
                return
            end
            if self:TryCompareEnchantAttr() then
                MsgManager.ConfirmMsgByID(43440,
                    function()
                        ServiceItemProxy.Instance:CallProcessEnchantItemCmd(true, self.targetData.id,
                            self.curChooseResultID)
                    end)
            else
                ServiceItemProxy.Instance:CallProcessEnchantItemCmd(true, self.targetData.id,
                    self.curChooseResultID)
            end
        end)
    self:AddButtonEvent("QuitBtn",
        function()
            if self.targetData:HasGoodCacheEnchantAttri() then
                MsgManager.ConfirmMsgByID(3060,
                    function()
                        ServiceItemProxy.Instance:CallProcessEnchantItemCmd(false,
                            self.targetData.id)
                    end)
                return
            end
            ServiceItemProxy.Instance:CallProcessEnchantItemCmd(false, self.targetData.id)
        end)
    self.enchantInfoBtn = self:FindGO("EnchantInfoBtn")
    self:AddButtonEvent("EnchantInfoBtn",
        function()
            local curType = self.targetData and self.targetData.staticData.Type or nil
            local _data = { equipType = curType }
            self.enchantInfoBord:Show()
            self.enchantInfoBord:UpdateView(_data)
        end)
    self:AddClickEvent(self.advancedCostAddIcon,
        function()
            self:OnClickAdvancedCost()
        end)
    self:AddTabEvent(self.tenPullsTog.gameObject,
        function()
            if self._suppressTenPullEvent then
                return
            end
            if not self.autoEnchanting then
                self:UpdateFixedCost()
                self:UpdateAdvancedCost()
                self:SetActionBtnActive(self:CheckFixedCost())
                self:RefreshAutoEnchantEntry()
                return
            end
            if self.tenPullsTog.value then
                self._suppressTenPullEvent = true
                self.tenPullsTog.value = false
                self._suppressTenPullEvent = false
            end
        end)
    self:InitAutoEnchantEvents()
end

function EnchantNewView:AddListenEvts()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.OnItemUpdate)
    self:AddListenEvt(ItemEvent.EquipUpdate, self.OnItemUpdate)
    self:AddListenEvt(MyselfEvent.MyDataChange, self.OnItemUpdate)
    self:AddListenEvt(ServiceEvent.ItemEnchantEquip, self.OnEnchant)
    self:AddListenEvt(ServiceEvent.ItemEnchantHighestBuffNotify, self.OnShowShare)
    self:AddListenEvt(ItemEvent.EquipIntegrate_TrySelectEquip, self.OnClickTargetCell)
end

function EnchantNewView:InitData()
    self.tipData = { funcConfig = _EmptyTable, ignoreBounds = { self.fixedCostGrid.gameObject } }
    self.selectedAdvancedCosts = {}
    if self.lockedAdvanceCost then
        xdlog("选定高级消耗道具", self.lockedAdvanceCost.staticData.id, self.lockedAdvanceCost.num)
        self.selectedAdvancedCosts[1] = self.lockedAdvanceCost
    end
    self.enchantInfoDatas = {}
    self.fixedCostItemDatas = {}
    self.thirdAttrLocked = false
    self:ShowLockCostItem()
end

function EnchantNewView:OnEnter()
    EnchantNewView.super.OnEnter(self)
    PictureManager.Instance:SetUI(str, self.bg3Tex)
    self.npcData = self.viewdata.viewdata and self.viewdata.viewdata.npcdata
    if self.npcData then
        self:CameraFocusOnNpc(self.npcData.assetRole.completeTransform)
    else
        self:CameraRotateToMe()
    end
    if self.selectedAdvancedCosts[1] then
        self:OnRemoveTarget(true)
        return
    end
    if self.viewdata.viewdata.OnClickChooseBordCell_data then
        self:OnClickChooseBordCell(self.viewdata.viewdata.OnClickChooseBordCell_data)
        return
    end
    local curEnchantId = EnchantEquipUtil.Instance:GetCurEnchantId()
    if not curEnchantId then
        self:OnRemoveTarget(true)
        return
    end
    local item = bagIns:GetItemByGuid(curEnchantId, arr)
    if not item then
        self:OnRemoveTarget(true)
        return
    end
    if not self.lockedAdvanceCost then
        self:OnClickChooseBordCell(item)
        return
    end
    local costID = self.lockedAdvanceCost.staticData.id
    local config = Table_EnchantMustBuff[costID]
    local positions = config and config.Position
    if not positions
        or not (0 < TableUtility.ArrayFindIndex(positions, item.equipInfo.equipData.Type)) then
        self:OnRemoveTarget(true)
        return
    end
    self:OnClickChooseBordCell(item)
end

function EnchantNewView:OnShowShare(data)
    self:sendNotification(UIEvent.JumpPanel,
        {
            view = PanelConfig.EnchantNewShareView,
            viewdata = {
                enchantAttrList = self.targetData.enchantInfo.enchantAttrs,
                combineEffectList = self.targetData.enchantInfo.combineEffectlist,
                itemdata = self.targetData
            }
        })
end

function EnchantNewView:_DestroyReusableAttr()
    if nil == self.arr then
        return
    end
    for i = 1, #self.arr do
        ReusableTable.DestroyAndClearTable(self.arr[i])
    end
    ReusableTable.DestroyAndClearArray(self.arr)
    self.arr = nil
end

function EnchantNewView:OnExit()
    self.autoEnchanting = false
    self.enchantWaiting = false
    self:_DestroyReusableAttr()
    PictureManager.Instance:UnLoadUI(str, self.bg3Tex)
    self:CameraReset()
    tickManager:ClearTick(self)
    EnchantNewView.super.OnExit(self)
    if self.viewdata.viewdata and self.viewdata.viewdata.lockedAdvanceCost then
        EventManager.Me():PassEvent(EnchantEvent.ResetLockedAdvCost)
        tableClear(self.selectedAdvancedCosts)
        self.viewdata.viewdata.lockedAdvanceCost = nil
    end
end

function EnchantNewView:OnItemUpdate()
    if self.enchantComplete then
        self.enchantComplete = nil
        tickManager:CreateOnceDelayTick(33,
            function(self)
                self:UpdateTargetCell()
                self:TryContinueAutoAfterPreview()
            end,
            self, AUTO_PREVIEW_TICK)
    else
        self:UpdateTargetCell()
        self:TryContinueAutoAfterPreview()
    end
    self.enchantInfoBord:Hide()
end

function EnchantNewView:OnEnchant(data)
    self.enchantComplete = true
    self.curChooseResultID = nil
    self:FinishEnchantRequest(true)
end

function EnchantNewView:OnClickTargetCell()
    if self:HasTarget() then
        self:OnRemoveTarget()
        return
    end
    self:OnRemoveTarget()
end

function EnchantNewView:OnRemoveTarget(init)
    self.curChooseResultID = nil
    self:OnClickEnchantInfoCloseBtn()
    self.enchantResult:SetActive(false)
    if self.lockedAdvanceCost then
        self.targetChooseBord:ResetDatas(self:GetValidEquipByAdvancedCost(), init)
        self.targetChooseBord:ActiveFilterPop(false)
    else
        self.targetChooseBord:ResetDatas(self:GetTargetChooseBordDatas(), init)
        self.targetChooseBord:ActiveFilterPop(true)
    end
    self.targetChooseBord:Show()
    self.targetChooseBord:SetChoose()
    if self.advancedChooseBord then
        self.advancedChooseBord:Hide()
    end
    if not self.lockedAdvanceCost then
        tableClear(self.selectedAdvancedCosts)
    end
    self:ResetThirdAttrLock()
    self:SetTargetCell()
end

function EnchantNewView:OnClickChooseBordCell(data)
    self:SetTargetCell(data)
end

function EnchantNewView:OnClickAdvancedChooseBordChoose(data)
    xdlog("添加高级消耗")
    self.selectedAdvancedCosts[1] = data
    self:UpdateAdvancedCost()
    self.advancedChooseBord:Hide()
    self:TryShowEnchantResult()
    if self.autoEnchanting and self:IsMustBuffItemData(data) then
        self:StopAutoEnchant()
    end
    self:RefreshAutoEnchantEntry()
end

function EnchantNewView:OnClickAdvancedChooseBordCancel(data)
    xdlog("OnClickAdvancedChooseBordCancel移除高级消耗")
    self.selectedAdvancedCosts[1] = nil
    if self.lockedAdvanceCost then
        self.lockedAdvanceCost = nil
        self.targetChooseBord:ResetDatas(self:GetTargetChooseBordDatas(), init)
        self.targetChooseBord:ActiveFilterPop(true)
    end
    self:ResetThirdAttrLock()
    self:UpdateAdvancedCost()
    self:RefreshAutoEnchantEntry()
end

function EnchantNewView:ResetThirdAttrLock()
    self.thirdAttrLockedShow = false
    self.thirdAttrLocked = false
    self.enchantCell:ResetAttrLocked()
end

function EnchantNewView:OnClickFixed(cell)
    self:ShowItemTip(cell)
end

function EnchantNewView:OnClickResult(cell)
    self.curChooseResultID = cell.index
    local cells = self.enchantResultCtl:GetCells()
    for i = 1, #cells do
        cells[i]:SetChooseId(cell.index)
    end
end

function EnchantNewView:OnClickEnchantInfoCloseBtn()
    self.enchantInfoBord:SetActive(false)
end

local function advancedChooseBordTypeLabelTextGetter(data)
    return data and data.staticData and data.staticData.Desc
end

function EnchantNewView:OnClickAdvancedCost()
    if self.autoEnchanting then
        return
    end
    self.enchantResult:SetActive(false)
    self:OnClickEnchantInfoCloseBtn()
    if not self.advancedChooseBord then
        self.advancedChooseBord = EquipMultiChooseBord_CombineSize.new(self.chooseContainer)
        self.advancedChooseBord:SetBordTitle(ZhString.EnchantView_AdvancedChooseBordTitle)
        self.advancedChooseBord:SetNoneTip(ZhString.EnchantView_AdvancedChooseBordNoneTip)
        self.advancedChooseBord:SetTypeLabelTextGetter(advancedChooseBordTypeLabelTextGetter)
        self.advancedChooseBord:AddEventListener(EquipChooseBord.ChooseItem,
            self.OnClickAdvancedChooseBordChoose, self)
        self.advancedChooseBord:SetChooseReference(self.selectedAdvancedCosts)
    end
    if self.advancedChooseBord.gameObject.activeSelf then
        self.advancedChooseBord:ResetDatas(self:GetAdvancedChooseBordDatas())
    else
        self.advancedChooseBord:ResetDatas(self:GetAdvancedChooseBordDatas(), true)
        self.advancedChooseBord:Show()
    end
end

function EnchantNewView:SetTargetCell(data)
    if not BagItemCell.CheckData(data) or data.staticData == nil then
        data = nil
    end
    local newId = data and data.id or nil
    if self.autoEnchantTargetId ~= newId then
        self.autoEnchantTargetId = newId
        self.autoCombineName = nil
        self.autoCombineAny = false
        self.autoCombineFamily = nil
        self.autoCombineLevel = nil
        self.useServerEnchantOrder = false
        if self.autoEnchanting then
            self:StopAutoEnchant()
        end
        self:ResetAutoCombinePopupLabel()
        self:RefreshAutoCombinePopup()
    end
    self:ResetThirdAttrLock()
    local curEnchantItemId = data and data.id or nil
    enchantUtil:SetCurrentEnchantId(curEnchantItemId)
    self.targetData = data
    self:UpdateTargetCell()
    if data then
        self:sendNotification(ItemEvent.EquipChooseSuccess, data)
    end
end

local iconScale = 1

function EnchantNewView:UpdateTargetCell()
    local hasData = self:HasTarget()
    local canEnchant = self.targetData
        and self.targetData.equipInfo
        and self.targetData.equipInfo:CanEnchant()
        or false
    if not hasData or canEnchant then
        self.enchantInfoBtn:SetActive(true)
        self.finishPart:SetActive(false)
        self.targetCellContent:SetActive(hasData)
        self.targetCellAddIcon:SetActive(not hasData)
        self.emptyTip:SetActive(not hasData)
        self.noneTip:SetActive(not hasData)
        self.actionBoard:SetActive(hasData)
        self.costBoard:SetActive(hasData)
        self.hasUnsavedAttri = false
        if hasData then
            self.actionBgSp.gameObject:SetActive(true)
            self.tenPullsTog.gameObject:SetActive(not self.autoEnchanting)
            IconManager:SetItemIcon(self.targetData.staticData.Icon, self.targetIcon)
            self.targetIcon:MakePixelPerfect()
            self.targetIcon.transform.localScale = LuaGeometry.GetTempVector3(iconScale, iconScale,
                iconScale)
            self.targetName.text = self.targetData:GetName()
            self.targetChooseBord:Hide()
            self:UpdateEnchantResult()
            self:UpdateCurrentEnchant()
            self:UpdateFixedCost()
            self:UpdateAdvancedCost()
            self:UpdateEnchantInfo()
        else
            self.actionBgSp.gameObject:SetActive(false)
            self.tenPullsTog.gameObject:SetActive(false)
            if self.lockedAdvanceCost then
                xdlog("有高级消耗")
                self.actionBoard:SetActive(true)
                self.emptyTip:SetActive(false)
                self.costBoard:SetActive(true)
                self:UpdateEmptyFixedCost()
                self:UpdateCurrentEnchant()
                self:UpdateFixedCost()
                self:UpdateAdvancedCost()
                self:UpdateEnchantInfo()
            end
        end
        if self.autoEnchanting then
            self:SetActionBtnActive(true)
        elseif self.enchantWaiting then
            self:SetActionBtnActive(false)
        else
            self:SetActionBtnActive(hasData and self:CheckFixedCost())
        end
        self:RefreshActionLabel()
        self:RefreshAutoEnchantProcess()
        self:TryShowEnchantResult()
        if not self.enchantWaiting or self.autoEnchanting then
            self:Hide(self.collider)
        end
        self:RefreshAutoEnchantEntry()
        return
    end
    if self.autoEnchanting then
        self:StopAutoEnchant()
    end
    redlog("无法附魔的装备")
    self.finishPart:SetActive(true)
    self.finish_Label.text = ZhString.EnchantView_EnchantInvalid
    self.enchantInfoBtn:SetActive(false)
    self.targetCellContent:SetActive(true)
    self.targetCellAddIcon:SetActive(false)
    self.emptyTip:SetActive(false)
    self.noneTip:SetActive(false)
    self.actionBoard:SetActive(false)
    self.costBoard:SetActive(false)
    self.actionBgSp.gameObject:SetActive(false)
    self.tenPullsTog.gameObject:SetActive(false)
    IconManager:SetItemIcon(self.targetData.staticData.Icon, self.targetIcon)
    self.targetIcon:MakePixelPerfect()
    self.targetIcon.transform.localScale = LuaGeometry.GetTempVector3(iconScale, iconScale,
        iconScale)
    self.targetName.text = self.targetData:GetName()
    self.targetChooseBord:Hide()
    self.enchantResult:SetActive(false)
    self:Hide(self.collider)
    self:RefreshAutoEnchantEntry()
end

function EnchantNewView:GetTargetChooseBordDatas()
    self.targetChooseDatas = self.targetChooseDatas or {}
    tableClear(self.targetChooseDatas)
    local items, equipInfo = nil
    for i = 1, #arr do
        items = bagIns.bagMap[ arr[i] ]:GetItems()
        if items then
            for j = 1, #items do
                equipInfo = items[j] and items[j].equipInfo
                if equipInfo and equipInfo:CanEnchant() then
                    arrayPushBack(self.targetChooseDatas, items[j])
                end
            end
        end
    end
    return self.targetChooseDatas
end

function EnchantNewView:GetAdvancedChooseBordDatas()
    self.advancedChooseDatas = self.advancedChooseDatas or {}
    tableClear(self.advancedChooseDatas)
    if not self:HasTarget() then
        return self.advancedChooseDatas
    end
    do
        local targetIsGvgEquip = self:CheckTargetIsGvgEquip()
        local costCfg, itemId, item = self:GetTargetAdvancedEnchantCostConfig()
        for i = 1, #costCfg do
            itemId = costCfg[i].itemid
            if targetIsGvgEquip or not BlackSmithProxy.Instance:IsGvgSeasonItem(itemId) then
                for j = 1, #enchantMatPackageCheck do
                    item = bagIns:GetItemByStaticID(itemId, enchantMatPackageCheck[j])
                    if item then
                        arrayPushBack(self.advancedChooseDatas, item)
                        break
                    end
                end
            end
        end
        table.sort(self.advancedChooseDatas,
            function(l, r)
                return l.staticData.id < r.staticData.id
            end)
    end
    return self.advancedChooseDatas
end

function EnchantNewView:GetTargetAdvancedEnchantCostConfig()
    return self:HasTarget()
        and blackSmith:GetAdvancedEnchantCostConfig(self.targetData.equipInfo.equipData.Type)
        or _EmptyTable
end

function EnchantNewView:GetValidEquipByAdvancedCost()
    self.advCostValidEquips = self.advCostValidEquips or {}
    tableClear(self.advCostValidEquips)
    self.selectedAdvancedCosts = self.selectedAdvancedCosts or {}
    if #self.selectedAdvancedCosts == 0 then
        return
    end
    local advCostID = self.selectedAdvancedCosts[1].staticData.id
    if not advCostID then
        return
    end
    xdlog("高级消耗ID", advCostID)
    for k, v in pairs(Table_EnchantMustBuff) do
        if v.ItemID == advCostID then
            local positions = v.Position
            for i = 1, #arr do
                local items = bagIns.bagMap[ arr[i] ]:GetItems()
                for j = 1, #items do
                    local equipInfo = items[j] and items[j].equipInfo
                    if equipInfo and equipInfo:CanEnchant() then
                        if v.UseType ~= "gvg" or ItemUtil.IsGVGSeasonEquip(equipInfo.equipData.id) then
                            local Type = equipInfo.equipData.Type
                            if Type and 0 < TableUtility.ArrayFindIndex(positions, Type) then
                                arrayPushBack(self.advCostValidEquips, items[j])
                            end
                        end
                    end
                end
            end
            break
        end
    end
    return self.advCostValidEquips
end

function EnchantNewView:GetTargetAdvancedEnchantCostNeedNum(itemId)
    local neednum = 0
    for _, d in pairs(self:GetTargetAdvancedEnchantCostConfig()) do
        if d.itemid == itemId then
            neednum = d.num
            break
        end
    end
    return neednum
end

function EnchantNewView:GetEnchantInfoDatas()
    tableClear(self.enchantInfoDatas)
    if not self:HasTarget() then
        return self.enchantInfoDatas
    end
    do
        local type = self.targetData.staticData.Type
        local enchantDatas = enchantUtil:GetEnchantDatasByEnchantType(enchantType)
        local attriMenuType, pos, infoData, cbdata = nil
        for attriType, data in pairs(enchantDatas) do
            attriMenuType, pos = enchantUtil:GetMenuType(attriType)
            infoData = self.enchantInfoDatas[attriMenuType]
            if not infoData then
                infoData = {}
                infoData.attriMenuType = attriMenuType
                infoData.attris = {}
                self.enchantInfoDatas[attriMenuType] = infoData
            end
            cbdata = {}
            cbdata.attriMenuType = attriMenuType
            cbdata.equipType = type
            local enchantData, canGet = data:Get(type)
            cbdata.canGet = canGet
            cbdata.enchantData = enchantData
            cbdata.pos = pos
            arrayPushBack(infoData.attris, cbdata)
        end
        local combineEffects = enchantUtil:GetCombineEffects(enchantType)
        if not next(combineEffects) then
            return self.enchantInfoDatas
        end
        infoData = {}
        infoData.attriMenuType = EnchantMenuType.CombineAttri
        infoData.attris = {}
        arrayPushBack(self.enchantInfoDatas, infoData)
        local tbl = {}
        local canGet = nil
        for _, data in pairs(combineEffects) do
            if tbl[data.Name] == nil then
                cbdata = {}
                cbdata.attriMenuType = EnchantMenuType.CombineAttri
                cbdata.equipType = type
                cbdata.enchantData = data
                cbdata.pos = data.id
                cbdata.canGet = enchantUtil:CanGetCombineEffect(data, type)
                arrayPushBack(infoData.attris, cbdata)
                tbl[data.Name] = #infoData.attris
            else
                canGet = enchantUtil:CanGetCombineEffect(data, type)
                if canGet then
                    cbdata = infoData.attris[ tbl[data.Name] ]
                    cbdata.enchantData = data
                    cbdata.pos = data.id
                    cbdata.canGet = true
                end
            end
        end
    end
    return self.enchantInfoDatas
end

function EnchantNewView:GetCellDataFromEnchantInfo(enchantInfo, index, isCache)
    if not enchantInfo or not self:HasTarget() then
        return
    end
    local attrs = enchantInfo.enchantAttrs
    if not attrs or not (0 < #attrs) then
        return
    end
    local cellData = self:_GetCellData(index)
    cellData.enchantAttrList = attrs
    cellData.combineEffectList = enchantInfo.combineEffectlist
    if not isCache then
        cellData.thirdAttrType = enchantInfo:GetThirdAttrType()
    end
    return cellData
end

function EnchantNewView:_GetCellData(index)
    local cellData = ReusableTable.CreateTable()
    cellData.index = index
    return cellData
end

function EnchantNewView:UpdateEnchantResult()
    self:_DestroyReusableAttr()
    self.arr = ReusableTable.CreateArray()
    if self.targetData:HasUnSaveAttri() then
        local cacheEnchants = self.targetData:GetCacheEnchants()
        for i = 1, #cacheEnchants do
            arrayPushBack(self.arr,
                self:GetCellDataFromEnchantInfo(cacheEnchants[i], cacheEnchants[i].serverIndex, true,
                    true))
        end
        if self.useServerEnchantOrder then
            table.sort(self.arr,
                function(l, r)
                    local value = l and l.index or 0
                    return (r and r.index or 0) < value
                end)
        end
    end
    local hasElement = 0 < #self.arr
    if hasElement then
        local openBefore = self.enchantResult.activeSelf
        self.enchantResult:SetActive(hasElement)
        self.enchantResultCtl:ResetDatas(self.arr)
        local cells = self.enchantResultCtl:GetCells()
        local targetCell = nil
        for i = 1, #cells do
            if self.curChooseResultID and cells[i].index == self.curChooseResultID then
                targetCell = cells[i]
                break
            end
        end
        if targetCell then
            self:OnClickResult(targetCell)
        elseif cells and cells[1] then
            self:OnClickResult(cells[1])
        end
        self.enchantResultGrid:Reposition()
        if not openBefore then
            self.enchantResultCtl:ResetPosition()
        end
        if self.enchantInfoBord.activeSelf then
            self:OnClickEnchantInfoCloseBtn()
        end
        if self.advancedChooseBord then
            self.advancedChooseBord:Hide()
        end
        self.resultNoneTip:SetActive(false)
    else
        self.resultNoneTip:SetActive(true)
    end
end

function EnchantNewView:UpdateCurrentEnchant()
    local flag = self.targetData and self.targetData:HasEnchant()
    if self.targetData then
        self.enchantNoneTip:SetActive(not self.targetData:HasEnchant())
    else
        self.enchantNoneTip:SetActive(false)
    end
    if flag then
        local data = self:GetCellDataFromEnchantInfo(self.targetData.enchantInfo, nil, false)
        self.enchantCell:SetData(data)
        ReusableTable.DestroyAndClearTable(data)
        self.hasUnsavedAttri = self.targetData:HasUnSaveAttri()
        self:RefreshActionLabel()
        local combineAttr = self.targetData.enchantInfo:GetCombineAttrMap()
        if combineAttr then
            self.enchantScrollView.contentPivot = UIWidget.Pivot.TopLeft
        else
            self.enchantScrollView.contentPivot = UIWidget.Pivot.Center
        end
    else
        self.enchantCell:SetData(nil)
    end
    self.enchantScrollView:ResetPosition()
    self.thirdAttrLockedShow = self.enchantCell:CheckLockActiveValid()
    self:ShowLockCostItem()
end

function EnchantNewView:UpdateFixedCost()
    if not self:HasTarget() then
        self:UpdateEmptyFixedCost()
        return
    end
    tableClear(self.fixedCostItemDatas)
    local itemCost, zenyCost, actDiscount, homeDiscount = blackSmith:GetEnchantCost(enchantType,
        self.targetData.staticData.Type)
    if itemCost then
        itemCost = itemCost[1]
    end
    local isTenPulls = self.tenPullsTog.value
    if itemCost and itemCost.num and 0 < itemCost.num then
        local itemCostData = ItemData.new(MaterialItemCell.MaterialType.Material, itemCost.itemid)
        itemCostData.num = bagIns:GetItemNumByStaticID(itemCost.itemid, enchantMatPackageCheck)
        itemCostData.discount = actDiscount or 100
        itemCostData.neednum = math.floor(itemCost.num * (isTenPulls and 10 or 1)
            * itemCostData.discount / 100 + 0.01)
        arrayPushBack(self.fixedCostItemDatas, itemCostData)
    end
    if not zenyCost or not (0 < zenyCost) then
        self.fixedCostCtl:ResetDatas(self.fixedCostItemDatas)
        return
    end
    do
        local zenyData = ItemData.new(MaterialItemCell.MaterialType.Material, zenyId)
        zenyData.num = MyselfProxy.Instance:GetROB()
        zenyData.discount = actDiscount or homeDiscount or 100
        zenyData.neednum = math.floor(zenyCost * (isTenPulls and 10 or 1) * zenyData.discount / 100
            + 0.01)
        arrayPushBack(self.fixedCostItemDatas, zenyData)
        self.fixedCostCtl:ResetDatas(self.fixedCostItemDatas)
    end
end

function EnchantNewView:UpdateEmptyFixedCost()
    self.fixedCostCtl:SetEmptyDatas(2)
    local cells = self.fixedCostCtl:GetCells()
    for i = 1, #cells do
        cells[i]:HideIcon()
    end
    self.fixedCostGrid:Reposition()
end

function EnchantNewView:UpdateAdvancedCost()
    local hasAdvanced = self:HasAdvancedCostSelected()
    self.advancedCostAddIcon:SetActive(not hasAdvanced)
    self.advancedCostContentGrid.gameObject:SetActive(hasAdvanced)
    if hasAdvanced then
        local isTenPulls = self.tenPullsTog.value
        local sId = self.selectedAdvancedCosts[1].staticData.id
        self.enchantCell:UpdateLockTog(nil ~= Game.EnchantMustBuff[sId])
        self.selectedAdvancedItemData = self.selectedAdvancedItemData or ItemData.new()
        self.selectedAdvancedItemData:ResetData(MaterialItemCell.MaterialType.Material, sId)
        self.selectedAdvancedItemData.num = bagIns:GetItemNumByStaticID(sId, enchantMatPackageCheck)
        local selectedAdvancedItemData = self.selectedAdvancedItemData
        local targetAdvancedEnchantCostNeedNum = self:GetTargetAdvancedEnchantCostNeedNum(sId)
        selectedAdvancedItemData.neednum = targetAdvancedEnchantCostNeedNum
            * (isTenPulls and 10 or 1)
        self.advancedCostCell:SetData(self.selectedAdvancedItemData)
    else
        self.enchantCell:UpdateLockTog(false)
    end
    self:UpdateLockCostCell()
    self.thirdAttrLockedShow = self.enchantCell:CheckLockActiveValid()
    self:ShowLockCostItem()
    self:RefreshAutoEnchantEntry()
end

function EnchantNewView:UpdateEnchantInfo()
    if self:HasTarget() then
        self.enchantInfoCtl:ResetDatas(self:GetEnchantInfoDatas())
        return
    else
        return
    end
end

function EnchantNewView:CheckFixedCost()
    if not self:HasTarget() then
        return false
    end
    local costEnough = true
    for _, item in pairs(self.fixedCostItemDatas) do
        if item.num < item.neednum then
            costEnough = false
            break
        end
    end
    return costEnough
end

function EnchantNewView:CheckAdvancedCost()
    if not self:HasTarget() then
        return false
    end
    if not self:HasAdvancedCostSelected() then
        return true
    end
    local item = self.selectedAdvancedItemData
    return item.num >= item.neednum
end

function EnchantNewView:CheckLockCostLimited()
    local value = self.thirdAttrLockedShow
    if not value then
        return value
    end
    value = self.thirdAttrLocked
    if not value then
        return value
    end
    return self.lockCostItemData.num < self.lockCostItemData.neednum
end

EnchantNewView.MaxCouponItemIdRange = { 7522, 7555 }
EnchantNewView.MaxCouponForbidMsgID = 43751

function EnchantNewView.IsMaxCouponItemId(itemId)
    if not itemId then
        return false
    end
    local cfg = Table_EnchantMustBuff and Table_EnchantMustBuff[itemId]
    if cfg and rawget(cfg, "MaxAttr") == 1 then
        return true
    end
    local range = EnchantNewView.MaxCouponItemIdRange
    return range[1] <= itemId and itemId <= range[2]
end

function EnchantNewView:IsMaxCouponSelected()
    if not self:HasAdvancedCostSelected() then
        return false
    end
    local itemData = self.selectedAdvancedCosts[1]
    local staticData = itemData and itemData.staticData
    local IsMaxCouponItemId
    if staticData == nil then
        IsMaxCouponItemId = false
    else
        IsMaxCouponItemId = EnchantNewView.IsMaxCouponItemId(staticData.id)
    end
    return IsMaxCouponItemId
end

function EnchantNewView:PopUpMaxCouponForbidTips(confirmHandler)
    local msgID = EnchantNewView.MaxCouponForbidMsgID
    local msgData = msgID and Table_Sysmsg and Table_Sysmsg[msgID]
    local title = nil
    local content = ZhString.EnchantView_MaxCouponForbidTip
    local confirmText = ZhString.EnchantView_MaxCouponForbidConfirm
    local cancelText = ZhString.EnchantView_MaxCouponForbidCancel
    if not msgData then
        UIUtil.PopUpAutoConfirmView(title, content, confirmText, cancelText, confirmHandler)
        return
    end
    title = msgData.Title
    if msgData.Text and msgData.Text ~= "" then
        content = MsgParserProxy.Instance:TryParse(msgData.Text)
        content = MsgParserProxy.Instance:ParseIlItemInfo(content)
    end
    if msgData.button and msgData.button ~= "" then
        confirmText = msgData.button
    end
    if msgData.buttonF and msgData.buttonF ~= "" then
        cancelText = msgData.buttonF
    end
    UIUtil.PopUpAutoConfirmView(title, content, confirmText, cancelText, confirmHandler)
end

function EnchantNewView:Enchant()
    if self:IsMaxCouponSelected() then
        self:PopUpMaxCouponForbidTips(function()
            self:_CheckGoodEnchantAttriThenEnchant()
        end)
        return
    end
    self:_CheckGoodEnchantAttriThenEnchant()
end

function EnchantNewView:_CheckGoodEnchantAttriThenEnchant()
    if self.targetData:HasGoodCacheEnchantAttri() then
        MsgManager.ConfirmMsgByID(3060,
            function()
                self:_Enchant()
            end)
        return
    end
    self:_Enchant()
end

function EnchantNewView:_Enchant()
    if self.enchantWaiting or self.autoEnchanting then
        return
    end
    FunctionSecurity.Me():EnchantingEquip(function(self)
            if self.enchantWaiting or self.autoEnchanting then
                return
            end
            self.pendingAutoSend = false
            self.enchantWaiting = true
            self:Show(self.collider)
            self:SetActionBtnActive(false)
            self:PlayUIEffect(EffectMap.UI.EquipReplaceNew, self.effContainer, true)
            self:PlayUISound(AudioMap.UI.EnchantSuc)
            self.curChooseResultID = nil
            tickManager:CreateOnceDelayTick(800, self.CallEnchant, self, num)
        end,
        self)
end

function EnchantNewView:TryShowEnchantResult()
    self.enchantResult:SetActive(self.hasUnsavedAttri or false)
    self:OnClickEnchantInfoCloseBtn()
end

function EnchantNewView:CallEnchant()
    if not self:HasTarget() then
        self:FinishEnchantRequest(false)
        return
    end
    local isAuto = self.pendingAutoSend and true or false
    local isImprove = false
    local mustBuffItem = nil
    if self:HasAdvancedCostSelected() then
        for _, d in pairs(self:GetTargetAdvancedEnchantCostConfig()) do
            if d.itemid == self.selectedAdvancedCosts[1].staticData.id then
                if not d.isMustBuff then
                    isImprove = true
                    break
                end
                if isAuto then
                    self:FinishEnchantRequest(false)
                    return
                end
                mustBuffItem = d.itemid
                break
            end
        end
    end
    local realLock = self.thirdAttrLocked
        and self.thirdAttrLockedShow
        and self.lockCostItemData
        and self.lockCostItemData.num >= self.lockCostItemData.neednum
    local count = isAuto and 1 or self.tenPullsTog.value and 10 or 1
    if isAuto then
        self.useServerEnchantOrder = true
        self:CaptureAutoEnchantSnapshot()
    else
        self.useServerEnchantOrder = false
    end
    ServiceItemProxy.Instance:CallEnchantEquip(enchantType, self.targetData.id, isImprove,
        mustBuffItem, count, realLock, isAuto)
    self.lastEnchantSendTime = ServerTime.CurServerTime()
    self:StartEnchantTimeout()
    if self.enchantResult.activeSelf then
        self.enchantResultCtl:ResetPosition()
    end
end

function EnchantNewView:SetActionBtnActive(isActive)
    self.actionBtnActive = isActive and true or false
    self:UpdateActionBtnActive()
end

local New = LuaColor.New(0.9372549019607843, 0.9372549019607843, 0.9372549019607843)
local New2 = LuaColor.New(0.6862745098039216, 0.3764705882352941, 0.10588235294117647)
local inactiveLabelEffectColor = LuaColor.New(0.5019607843137255, 0.5019607843137255,
    0.5019607843137255)

function EnchantNewView:UpdateActionBtnActive()
    local isActive = self.actionBtnActive
    self.actionBgSp.CurrentState = isActive and 1 or 0
    self.actionLabel.color = isActive and ColorUtil.NGUIWhite or New
    self.actionLabel.effectColor = isActive and New2 or inactiveLabelEffectColor
end

function EnchantNewView:HasTarget()
    return self.targetData ~= nil and self.targetData.staticData ~= nil
end

function EnchantNewView:CheckTargetIsGvgEquip()
    if self:HasTarget() then
        return ItemUtil.IsGVGSeasonEquip(self.targetData.staticData.id)
    else
        return
    end
end

function EnchantNewView:HasCacheRefreshAttr()
    if self:HasTarget() then
        return self.targetData:HasCacheEnchantRefreshAttr()
    else
        return
    end
end

function EnchantNewView:TryCompareEnchantAttr()
    if not self.targetData or not self.curChooseResultID then
        return
    end
    local curChooseEnchantInfo = nil
    local cacheEnchants = self.targetData:GetCacheEnchants()
    for i = 1, #cacheEnchants do
        if cacheEnchants[i].serverIndex == self.curChooseResultID then
            curChooseEnchantInfo = cacheEnchants[i]
        end
    end
    if not curChooseEnchantInfo then
        return
    end
    local curCombineSortValue = self.targetData.enchantInfo
        and self.targetData.enchantInfo:GetCombineEffectSortValue()
    local chooseCombineSortValue = curChooseEnchantInfo:GetCombineEffectSortValue()
    return chooseCombineSortValue < curCombineSortValue
end

function EnchantNewView:HasAdvancedCostSelected()
    return 0 < #self.selectedAdvancedCosts
end

local tipOffset = { -210, 180 }

function EnchantNewView:ShowItemTip(cell)
    local data = cell.data
    if BagItemCell.CheckData(data) then
        self.tipData.itemdata = data
        EnchantNewView.super.ShowItemTip(self, self.tipData, cell.icon, NGUIUtil.AnchorSide.Left,
            tipOffset)
        return
    else
        return
    end
end

function EnchantNewView:UpdateLockCostCell()
    self.staticLockCostId = self.staticLockCostId or GameConfig.EnchantFunc.lockItem[1]
    self.staticLockCostNum = self.staticLockCostNum or GameConfig.EnchantFunc.lockItem[2]
    self.lockCostItemData = self.lockCostItemData or ItemData.new()
    self.lockCostItemData:ResetData(MaterialItemCell.MaterialType.Material, self.staticLockCostId)
    self.lockCostItemData.num = bagIns:GetItemNumByStaticID(self.staticLockCostId,
        enchantMatPackageCheck)
    self.lockCostItemData.neednum = self.staticLockCostNum * (self.tenPullsTog.value and 10 or 1)
    self.lockCostCell:SetData(self.lockCostItemData)
end

function EnchantNewView:ShowLockCostItem()
    self.lockCostCellParent:SetActive(self.thirdAttrLockedShow == true
        and self.thirdAttrLocked == true)
    self.advancedCostContentGrid:Reposition()
end

function EnchantNewView:InitAutoEnchantEvents()
    if not self.autoEnchantBtn or not self.autoEnchantPanel then
        return
    end
    self.autoEnchantBtnCollider = self.autoEnchantBtn:GetComponent(BoxCollider)
    self.autoEnchantBtnSp = self.autoEnchantBtn:GetComponent(UISprite)
    self:AddClickEvent(self.autoEnchantBtn,
        function()
            if self:CanOpenAutoEnchant() then
                self:RefreshAutoCombinePopup()
                self.autoEnchantPanel:SetActive(true)
                return
            else
                return
            end
        end)
    local panelClose = self:FindGO("CloseButton", self.autoEnchantPanel)
    if panelClose then
        self:AddClickEvent(panelClose,
            function()
                self.autoEnchantPanel:SetActive(false)
            end)
    end
    local startBtn = self:FindGO("StartBtn", self.autoEnchantPanel)
    if startBtn then
        self:AddClickEvent(startBtn,
            function()
                self:OnClickAutoEnchantStart()
            end)
    end
    local autoEnchantHelpBtn = self:FindGO("AutoEnchantHelpBtn", self.autoEnchantPanel)
    if autoEnchantHelpBtn then
        self:AddClickEvent(autoEnchantHelpBtn,
            function()
                TipsView.Me():ShowGeneralHelpByHelpId(32663)
            end)
    end
    self:InitAutoCountChoose()
    self:InitAutoCombinePopup()
    self:RefreshAutoEnchantEntry()
end

function EnchantNewView:InitAutoCountChoose()
    local bord = self:FindGO("CountChooseBord", self.autoEnchantPanel)
    if not bord then
        return
    end
    self.autoCountInput = self:FindComponent("CountInput", UIInput, bord)
    self.autoCountLabel = self:FindComponent("Count", UILabel, bord)
    local addBtn = self:FindGO("AddButton", bord)
    local minusBtn = self:FindGO("MinusButton", bord)
    if addBtn then
        self:AddClickEvent(addBtn,
            function()
                self:SetAutoChooseCount((self.autoChooseCount or 0) + 1)
            end)
    end
    if minusBtn then
        self:AddClickEvent(minusBtn,
            function()
                self:SetAutoChooseCount((self.autoChooseCount or 0) - 1)
            end)
    end
    if self.autoCountInput then
        UIUtil.LimitInputCharacter(self.autoCountInput, 3)
        EventDelegate.Set(self.autoCountInput.onChange,
            function()
                if self._settingAutoCount then
                    return
                end
                self:SetAutoChooseCount(tonumber(self.autoCountInput.value) or 0, true)
            end)
        self:SetAutoChooseCount(0)
    end
end

function EnchantNewView:SetAutoChooseCount(count, fromInput)
    count = math.floor(tonumber(count) or 0)
    if count < 0 then
        count = 0
    end
    if AUTO_COUNT_MAX < count then
        count = AUTO_COUNT_MAX
    end
    self.autoChooseCount = count
    local text = tostring(count)
    if self.autoCountLabel then
        self.autoCountLabel.text = text
    end
    if self.autoCountInput and self.autoCountInput.value ~= text then
        self._settingAutoCount = true
        self.autoCountInput.value = text
        self._settingAutoCount = false
    end
    self:RefreshAutoCountLabelAlpha()
end

function EnchantNewView:RefreshAutoCountLabelAlpha()
    local alpha = (self.autoChooseCount or 0) == 0 and 0.5 or 1
    if self.autoCountInput and self.autoCountInput.label then
        self.autoCountInput.label.alpha = alpha
    end
    if self.autoCountLabel then
        self.autoCountLabel.alpha = alpha
    end
end

function EnchantNewView:InitAutoCombinePopup()
    local popupGo = self:FindGO("SelectCombineEffectPopup", self.autoEnchantPanel)
    if not popupGo or not Game.GameObjectUtil:DeepFind(popupGo, "labCurrent") then
        return
    end
    self.combinePopup = PopupGridList.new(popupGo, self.OnSelectAutoCombine, self, 30)
    self:ResetAutoCombinePopupLabel()
end

function EnchantNewView:OnSelectAutoCombine(data)
    self.autoCombineAny = data and data.anyCombine and true or false
    self.autoCombineFamily = nil
    self.autoCombineLevel = nil
    if self.autoCombineAny then
        self.autoCombineName = ZhString.EnchantView_AutoEnchantAnyCombine
    elseif not data or not data.name or not data.level then
        self.autoCombineName = nil
    else
        self.autoCombineFamily = data.name
        self.autoCombineLevel = data.level
        self.autoCombineName = data.text
    end
end

function EnchantNewView:ResetAutoCombinePopupLabel()
    if self.combinePopup then
        self.combinePopup.labCurrent.text = ZhString.EnchantView_AutoEnchantCombineNone
        self.combinePopup.value = nil
        self.combinePopup.data = nil
        return
    else
        return
    end
end

function EnchantNewView:RefreshAutoCombinePopup()
    if not self.combinePopup then
        return
    end
    local list = { { text = ZhString.EnchantView_AutoEnchantAnyCombine, anyCombine = true } }
    if not self:HasTarget() then
        self.combinePopup:SetData(list, true, true)
        return
    end
    do
        local equipType = self.targetData.staticData.Type
        local combineEffects = enchantUtil:GetCombineEffects(enchantType)
        local list2 = {}
        local seen = {}
        if combineEffects then
            for i = 1, #combineEffects do
                local data = combineEffects[i]
                if data.Name
                    and data.Name ~= ""
                    and data.AddAttr
                    and enchantUtil:CanGetCombineEffect(data, equipType) then
                    for j = 1, #data.AddAttr do
                        local buffId = data.AddAttr[j][1]
                        local level = buffId and buffId % 10 or nil
                        local key = data.Name .. ":" .. tostring(level)
                        if buffId and level and 0 < level and not seen[key] then
                            seen[key] = true
                            local buffData = Table_Buffer and Table_Buffer[buffId]
                            local num = #list2 + 1
                            local tbl = {}
                            tbl.text = buffData and buffData.BuffName or data.Name .. level
                            tbl.name = data.Name
                            tbl.level = level
                            list2[num] = tbl
                        end
                    end
                end
            end
        end
        table.sort(list2,
            function(a, b)
                if a.name == b.name then
                    return a.level < b.level
                else
                    return tostring(a.text) < tostring(b.text)
                end
            end)
        for i = 1, #list2 do
            list[#list + 1] = list2[i]
        end
        self.combinePopup:SetData(list, true, true)
    end
end

function EnchantNewView:IsMustBuffItemData(data)
    local staticData = data and data.staticData
    local sId = staticData and staticData.id
    return sId ~= nil and Game.EnchantMustBuff ~= nil and Game.EnchantMustBuff[sId] ~= nil
end

function EnchantNewView:HasMustBuffSelected()
    return self:HasAdvancedCostSelected() and self:IsMustBuffItemData(self.selectedAdvancedCosts[1])
end

function EnchantNewView:HasAutoEnchantConfig()
    local config = GameConfig and GameConfig.EnchantFunc
    local timeout = config and tonumber(config.auto_timeout) or 0
    local maxNum = config and tonumber(config.auto_max_num) or 0
    return 0 < timeout and 0 < maxNum
end

function EnchantNewView:CanOpenAutoEnchant()
    local result = self:HasAutoEnchantConfig()
    if not result then
        return result
    end
    if self.autoEnchanting then
        result = false
    else
        result = not self.enchantWaiting
    end
    return result
end

function EnchantNewView:ShouldKeepAdvancedCostForAuto(data)
    if self:IsMustBuffItemData(data) then
        return false
    end
    local staticData = data and data.staticData
    local sId = staticData and staticData.id
    if not sId then
        return false
    end
    for _, d in pairs(self:GetTargetAdvancedEnchantCostConfig()) do
        if d.itemid == sId then
            return not d.isMustBuff
        end
    end
    return false
end

function EnchantNewView:ClearAdvancedCostAndTenPull()
    local selected = self.selectedAdvancedCosts and self.selectedAdvancedCosts[1]
    local keepMoraCoin = self:ShouldKeepAdvancedCostForAuto(selected)
    if not keepMoraCoin then
        if self:HasAdvancedCostSelected() or self.lockedAdvanceCost then
            self.selectedAdvancedCosts[1] = nil
            tableClear(self.selectedAdvancedCosts)
            if self.lockedAdvanceCost then
                self.lockedAdvanceCost = nil
                if self.targetChooseBord then
                    self.targetChooseBord:ResetDatas(self:GetTargetChooseBordDatas())
                    self.targetChooseBord:ActiveFilterPop(true)
                end
            end
            if self.advancedChooseBord then
                self.advancedChooseBord:Hide()
            end
        end
    end
    self:ResetThirdAttrLock()
    if self.tenPullsTog and self.tenPullsTog.value then
        self._suppressTenPullEvent = true
        self.tenPullsTog.value = false
        self._suppressTenPullEvent = false
    end
    self:UpdateFixedCost()
    self:UpdateAdvancedCost()
    if self.autoEnchanting or self.enchantWaiting then
        return
    end
    self:SetActionBtnActive(self:HasTarget() and self:CheckFixedCost())
end

function EnchantNewView:CanShowAutoEnchantBtn()
    if not self:HasAutoEnchantConfig() or not self:HasTarget() then
        return false
    end
    local equipInfo = self.targetData.equipInfo
    return equipInfo and equipInfo:CanEnchant() or false
end

function EnchantNewView:RefreshAutoEnchantEntry()
    if not self.autoEnchantBtn then
        return
    end
    local show = self:CanShowAutoEnchantBtn()
    self.autoEnchantBtn:SetActive(show)
    if show then
        local canOpen = self:CanOpenAutoEnchant()
        if self.autoEnchantBtnCollider then
            self.autoEnchantBtnCollider.enabled = canOpen
        end
        if not self.autoEnchantBtnSp then
            return
        end
        self.autoEnchantBtnSp.alpha = canOpen and 1 or 0.5
        return
    end
    if self.autoEnchantPanel and not self.autoEnchanting then
        self.autoEnchantPanel:SetActive(false)
    end
end

function EnchantNewView:RefreshActionLabel()
    if not self.actionLabel then
        return
    end
    if self.autoEnchanting then
        self.actionLabel.text = ZhString.EnchantView_AutoEnchantStop
        return
    end
    if not self:HasTarget() or not self.targetData:HasEnchant() then
        self.actionLabel.text = ZhString.EnchantView_Enchant
    else
        self.actionLabel.text = self.hasUnsavedAttri and ZhString.EnchantView_Re_Enchant
            or ZhString.EnchantView_Enchant
    end
end

function EnchantNewView:RefreshAutoEnchantProcess()
    local show = self.autoEnchanting and true or false
    if self.autoEnchantProcess then
        self.autoEnchantProcess:SetActive(show)
    end
    if self.saveBtn then
        self.saveBtn:SetActive(not show)
    end
    if self.quitBtn then
        self.quitBtn:SetActive(not show)
    end
    if not show or not self.autoEnchantProcessLabel then
        return
    end
    if not self.autoTargetCount or not (0 < self.autoTargetCount) then
        self.autoEnchantProcessLabel.text = string.format(ZhString.EnchantView_AutoEnchantProcessNoMax,
            self.autoDoneCount or 0)
    else
        self.autoEnchantProcessLabel.text = string.format(ZhString.EnchantView_AutoEnchantProcess,
            self.autoDoneCount or 0, self.autoTargetCount)
    end
end

function EnchantNewView:HasAutoCombineSelected()
    local autoCombineAny = self.autoCombineAny
    if autoCombineAny then
        return autoCombineAny
    end
    return self.autoCombineFamily ~= nil and self.autoCombineLevel ~= nil
end

function EnchantNewView:OnClickAutoEnchantStart()
    if not self:HasAutoEnchantConfig()
        or self.autoEnchanting
        or self.enchantWaiting
        or not self:HasTarget() then
        return
    end
    if not self:HasAutoCombineSelected() then
        MsgManager.ConfirmMsgWithCustomText(ZhString.EnchantView_AutoEnchantTitle,
            ZhString.EnchantView_AutoEnchantNoCombine,
            function()

            end,
            function()

            end,
            nil, ZhString.UniqueConfirmView_Confirm, ZhString.UniqueConfirmView_CanCel)
        return
    end
    local chooseCount = tonumber(self.autoChooseCount) or 0
    local limitText = 0 < chooseCount and tostring(chooseCount)
        or ZhString.EnchantView_AutoEnchantNoLimit
    MsgManager.ConfirmMsgWithCustomText(ZhString.EnchantView_AutoEnchantTitle,
        ZhString.EnchantView_AutoEnchantStartConfirm,
        function()
            self:ContinueAutoEnchantStart()
        end,
        function()

        end,
        nil, ZhString.UniqueConfirmView_Confirm, ZhString.UniqueConfirmView_CanCel, nil,
        self.targetData:GetName(), self.autoCombineName, limitText)
end

function EnchantNewView:ContinueAutoEnchantStart()
    if self.autoEnchanting
        or self.enchantWaiting
        or not self:HasTarget()
        or not self:HasAutoCombineSelected() then
        return
    end
    self:ClearAdvancedCostAndTenPull()
    if self:HasCacheRefreshAttr() then
        MsgManager.ConfirmMsgByID(4305,
            function()
                EventManager.Me():PassEvent(EnchantEvent.ReturnToReset)
            end)
        return
    end
    if not self:CheckFixedCost() then
        MsgManager.ShowMsgByID(8)
        return
    end

    local function go()
        if not self:HasTarget() or not self.targetData:HasGoodCacheEnchantAttri() then
            self:RequestStartAutoEnchant()
        else
            MsgManager.ConfirmMsgByID(3060,
                function()
                    self:RequestStartAutoEnchant()
                end)
        end
    end

    if self:CheckAdvancedCost() then
        if self:CheckLockCostLimited() then
            MsgManager.ConfirmMsgByID(4304,
                function()
                    self.enchantCell:ReverseLock()
                    go()
                end)
        else
            go()
        end
    else
        MsgManager.ConfirmMsgByID(43140,
            function()
                tableClear(self.selectedAdvancedCosts)
                self.thirdAttrLockedShow = false
                self:UpdateAdvancedCost()
                go()
            end)
    end
end

function EnchantNewView:RequestStartAutoEnchant()
    if self.autoEnchanting or self.enchantWaiting or not self:HasTarget() then
        return
    end
    self:ClearAdvancedCostAndTenPull()
    local chooseCount = tonumber(self.autoChooseCount) or 0
    self.autoTargetCount = 0 < chooseCount and chooseCount or nil
    self.autoDoneCount = 0
    if self.autoEnchantPanel then
        self.autoEnchantPanel:SetActive(false)
    end
    FunctionSecurity.Me():EnchantingEquip(function(self)
            if not self:HasTarget() or self.enchantWaiting or self.autoEnchanting then
                return
            end
            self:ClearAdvancedCostAndTenPull()
            self.autoEnchanting = true
            self.useServerEnchantOrder = true
            self.pendingAutoSend = true
            self.enchantWaiting = true
            self:RefreshAutoEnchantProcess()
            self:RefreshActionLabel()
            self:RefreshAutoEnchantEntry()
            self:SetActionBtnActive(true)
            self.tenPullsTog.gameObject:SetActive(false)
            self:PlayUIEffect(EffectMap.UI.EquipReplaceNew, self.effContainer, true)
            self:PlayUISound(AudioMap.UI.EnchantSuc)
            self.curChooseResultID = nil
            self:CallEnchant()
        end,
        self)
end

function EnchantNewView:StopAutoEnchant()
    self.autoEnchanting = false
    self.autoWaitPreviewCheck = false
    tickManager:ClearTick(self, num3)
    tickManager:ClearTick(self, AUTO_PREVIEW_TICK)
    if self:HasTarget() and self.tenPullsTog then
        self.tenPullsTog.gameObject:SetActive(true)
    end
    self:RefreshAutoEnchantProcess()
    self:RefreshActionLabel()
    self:RefreshAutoEnchantEntry()
    if self.enchantWaiting then
        self:SetActionBtnActive(false)
    else
        self:Hide(self.collider)
        self:SetActionBtnActive(self:HasTarget() and self:CheckFixedCost())
    end
end

function EnchantNewView:ShouldStopAutoEnchant()
    if not self:HasTarget() then
        return true
    end
    if self.autoTargetCount and 0 < self.autoTargetCount then
        local value = self.autoDoneCount or 0
        if self.autoTargetCount <= value then
            return true
        end
    end
    if self:HasCacheRefreshAttr() then
        return true
    end
    if not self:CheckFixedCost() then
        return true
    end
    if not self:CheckAdvancedCost() then
        return true
    end
    return self:CheckLockCostLimited() and true or false
end

function EnchantNewView:RefreshAutoEnchantCost()
    self:UpdateFixedCost()
    self:UpdateAdvancedCost()
end

function EnchantNewView:StopAutoEnchantByLimit()
    self:RefreshAutoEnchantCost()
    if not self:ShouldStopAutoEnchant() then
        return false
    end
    if not self:CheckFixedCost() or not self:CheckAdvancedCost() or self:CheckLockCostLimited() then
        MsgManager.ShowMsgByID(8)
    end
    self:StopAutoEnchant()
    return true
end

function EnchantNewView:GetEnchantSnapshotKey(enchantInfo)
    local parts = {}
    local attrs = enchantInfo and enchantInfo.enchantAttrs
    if attrs then
        for i = 1, #attrs do
            parts[#parts + 1] = tostring(attrs[i].type) .. ":" .. tostring(attrs[i].value)
        end
    end
    local effects = enchantInfo and enchantInfo:GetCombineEffects()
    if not effects then
        return table.concat(parts, "|")
    end
    for i = 1, #effects do
        local num = #parts + 1
        parts[num] = "c:" .. tostring(effects[i].configid or effects[i].buffid)
    end
    return table.concat(parts, "|")
end

function EnchantNewView:CaptureAutoEnchantSnapshot()
    self.autoEnchantSnapshot = {}
    if not self:HasTarget() or not self.targetData:HasUnSaveAttri() then
        return
    end
    local caches = self.targetData:GetCacheEnchants()
    if not caches then
        return
    end
    for i = 1, #caches do
        local key = self:GetEnchantSnapshotKey(caches[i])
        self.autoEnchantSnapshot[key] = (self.autoEnchantSnapshot[key] or 0) + 1
    end
end

function EnchantNewView:CollectCurrentEnchantSnapshot()
    local current = {}
    if not self:HasTarget() or not self.targetData:HasUnSaveAttri() then
        return current
    end
    do
        local caches = self.targetData:GetCacheEnchants()
        if not caches then
            return current
        end
        for i = 1, #caches do
            local key = self:GetEnchantSnapshotKey(caches[i])
            current[key] = (current[key] or 0) + 1
        end
    end
    return current
end

function EnchantNewView:IsAutoPreviewUpdated()
    local current = self:CollectCurrentEnchantSnapshot()
    local snapshot = self.autoEnchantSnapshot or {}
    for key, count in pairs(snapshot) do
        if current[key] ~= count then
            return true
        end
    end
    for key, count in pairs(current) do
        if snapshot[key] ~= count then
            return true
        end
    end
    return false
end

function EnchantNewView:IsAutoCombineHit(enchantInfo)
    local effects = enchantInfo and enchantInfo:GetCombineEffects()
    if not effects or #effects == 0 then
        return false
    end
    if self.autoCombineAny then
        return true
    end
    for i = 1, #effects do
        local cfg = effects[i].enchantData
            or effects[i].configid and enchantUtil:GetCombineEffect(effects[i].configid)
        local level = effects[i].buffLv or effects[i].buffid and effects[i].buffid % 10
        if cfg
            and cfg.Name == self.autoCombineFamily
            and level
            and self.autoCombineLevel
            and self.autoCombineLevel <= level then
            return true
        end
    end
    return false
end

function EnchantNewView:HasNewAutoCombineHit()
    if not self:HasTarget() or not self.targetData:HasUnSaveAttri() then
        return false
    end
    local caches = self.targetData:GetCacheEnchants()
    if not caches then
        return false
    end
    local remain = {}
    local snapshot = self.autoEnchantSnapshot or {}
    for key, count in pairs(snapshot) do
        remain[key] = count
    end
    for i = 1, #caches do
        local key = self:GetEnchantSnapshotKey(caches[i])
        if not remain[key] or not (0 < remain[key]) then
            if self:IsAutoCombineHit(caches[i]) then
                return true
            end
        else
            remain[key] = remain[key] - 1
        end
    end
    return false
end

function EnchantNewView:TryContinueAutoAfterPreview()
    if not self.autoEnchanting or not self.autoWaitPreviewCheck or self.enchantWaiting then
        return
    end
    if not self:IsAutoPreviewUpdated() then
        return
    end
    self.autoWaitPreviewCheck = false
    tickManager:ClearTick(self, AUTO_PREVIEW_TICK)
    if self:StopAutoEnchantByLimit() then
        return
    end
    if self:HasNewAutoCombineHit() then
        self:StopAutoEnchant()
        return
    end
    self:ScheduleNextAutoEnchant()
end

function EnchantNewView:ScheduleNextAutoEnchant()
    if not self.autoEnchanting or self.enchantWaiting then
        return
    end
    local elapsed = ServerTime.CurServerTime()
    elapsed = elapsed - (self.lastEnchantSendTime or 0)
    local wait = num5 - elapsed
    if wait < 0 then
        wait = 0
    end
    tickManager:CreateOnceDelayTick(wait, self.TrySendNextAutoEnchant, self, num3)
end

function EnchantNewView:TrySendNextAutoEnchant()
    if not self.autoEnchanting or self.enchantWaiting then
        return
    end
    if self:StopAutoEnchantByLimit() then
        return
    end
    self.enchantWaiting = true
    self.pendingAutoSend = true
    self:SetActionBtnActive(true)
    self:RefreshActionLabel()
    self:PlayUIEffect(EffectMap.UI.EquipReplaceNew, self.effContainer, true)
    self:CallEnchant()
end

function EnchantNewView:StartEnchantTimeout()
    tickManager:CreateOnceDelayTick(num4, self.OnEnchantTimeout, self, num2)
end

function EnchantNewView:OnEnchantTimeout()
    if self.enchantWaiting then
        redlog("附魔请求超时，解除操作锁定")
        self:FinishEnchantRequest(false)
        return
    else
        return
    end
end

function EnchantNewView:FinishEnchantRequest(success)
    if not self.enchantWaiting then
        return
    end
    tickManager:ClearTick(self, num2)
    tickManager:ClearTick(self, num)
    self.enchantWaiting = false
    self.pendingAutoSend = false
    if not self.autoEnchanting or not success then
        if self.autoEnchanting then
            self:StopAutoEnchant()
            return
        end
        self:Hide(self.collider)
        self:SetActionBtnActive(self:HasTarget() and self:CheckFixedCost())
        self:RefreshActionLabel()
        return
    end
    self.autoDoneCount = (self.autoDoneCount or 0) + 1
    self:RefreshAutoEnchantProcess()
    self.autoWaitPreviewCheck = false
    if self:StopAutoEnchantByLimit() then
        return
    end
    if self:HasAutoCombineSelected() and not self:IsAutoPreviewUpdated() then
        self.autoWaitPreviewCheck = true
        return
    end
    if self:HasNewAutoCombineHit() then
        self:StopAutoEnchant()
        return
    end
    self:ScheduleNextAutoEnchant()
end
