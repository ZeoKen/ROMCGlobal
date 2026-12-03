-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RefineTransferView.txt

autoImport("EquipChooseBord1")
autoImport("MaterialItemCell1")
autoImport("RefineCombineView")
autoImport("CostInfoCell2")
RefineTransferView = class("RefineTransferView", BaseView)
RefineTransferView.ViewType = UIViewType.NormalLayer
RefineTransferView.BrotherView = RefineCombineView
RefineTransferView.ViewMaskAdaption = { all = 1 }
RefineTransferView.PreviewPartName = "RefinePreview"
RefineTransferView.PreviewPartCellName = "RefineTransferAttributeCell"
RefineTransferView.PreviewPartLocalPosY = -153
RefineTransferView.CostItemIds = { GameConfig.MoneyId.Zeny, GameConfig.MoneyId.Lottery }
local BagTypes_RefineCheck = GameConfig.PackageMaterialCheck.refine

function RefineTransferView:Init()
    self.isCombine = self.viewdata.viewdata and self.viewdata.viewdata.isCombine
    self.isfashion = self.viewdata.viewdata and self.viewdata.viewdata.isfashion
    self.isFromBag = self.viewdata.viewdata and self.viewdata.viewdata.isFromBag
    self:InitView()
    self:AddListenEvts()
end

local mReverse_Table_RefineTransfer = nil

local function mFInitTransferCostConfig()
    if mReverse_Table_RefineTransfer then
        return
    end
    mReverse_Table_RefineTransfer = {}
    for id, data in pairs(Table_RefineTransfer) do
        if not mReverse_Table_RefineTransfer[data.Type] then
            mReverse_Table_RefineTransfer[data.Type] = {}
        end
        mReverse_Table_RefineTransfer[data.Type][data.Lv] = data
    end
end

local CostParamName = {
    [4] = { [3] = "FirstToSecond", [2] = "FirstToThird", [1] = "FirstToThird" },
    [3] = { [2] = "SecondToThird", [1] = "SecondToThird" }
}

local function mFSameRefine(dstRefine, srcRefine)
    if dstRefine == srcRefine then
        return true
    end
    local ok
    if dstRefine == 1 or dstRefine == 2 then
        ok = srcRefine == 1 or srcRefine == 2
    else
        ok = false
    end
    return ok
end

local function getTransferType(equip)
    if not equip then
        return
    end
    local equipInfo = equip.equipInfo
    if not equipInfo or not equipInfo:IsSnowEquip() then
        local cfg = GameConfig.Equip.EquipTransferType
        if not cfg or not equip.staticData then
            return
        else
            return cfg[equip.staticData.Type]
        end
    end
    local cfg = GameConfig.Equip.SnowEquipTransferType
    return cfg and cfg[equipInfo:GetEquipType()]
end

function mFGetTransferCost(srcData, dstData)
    if not srcData or not dstData then
        return nil
    end
    local retCost = nil
    local srcIsHeadType = srcData.equipInfo and srcData.equipInfo:IsHeadEquipType()
    local dstIsHeadType = dstData.equipInfo and dstData.equipInfo:IsHeadEquipType()
    local srcRefine = srcData.equipInfo and srcData.equipInfo.equipData.NewEquipRefine
    local dstRefine = dstData.equipInfo and dstData.equipInfo.equipData.NewEquipRefine
    if not srcIsHeadType or not dstIsHeadType then
        if mFSameRefine(dstRefine, srcRefine) then
            retCost = GameConfig.Equip.RefineTransferItemCost[srcRefine]
        end
    else
        local refinelv = srcData.equipInfo.refinelv
        local HeadWearRefineTransferCost = GameConfig.Equip.HeadWearRefineTransferCost
        retCost = HeadWearRefineTransferCost
            and GameConfig.Equip.HeadWearRefineTransferCost[refinelv]
    end
    if retCost then
        return retCost
    end
    local costParam = CostParamName[srcRefine] and CostParamName[srcRefine][dstRefine]
    if not costParam then
        return retCost
    end
    do
        local refinelv = srcData.equipInfo.refinelv
        local rtype = getTransferType(srcData)
        if not rtype or not refinelv then
            return retCost
        end
        if not mReverse_Table_RefineTransfer then
            mFInitTransferCostConfig()
        end
        local costConfig = mReverse_Table_RefineTransfer[rtype]
        retCost = costConfig and costConfig[refinelv] and costConfig[refinelv][costParam]
    end
    return retCost
end

function CheckIsSameType(equip1, equip2)
    local result = getTransferType(equip1)
    local t2 = getTransferType(equip2)
    return result ~= nil and result == t2
end

local function CheckSnowEquipMatch(equip1, equip2)
    if not equip1 or not equip2 then
        return true
    end
    local isSnow1 = equip1.equipInfo and equip1.equipInfo:IsSnowEquip()
    local isSnow2 = equip2.equipInfo and equip2.equipInfo:IsSnowEquip()
    local ok
    if not isSnow1 or not isSnow2 then
        if isSnow1 then
            ok = false
        else
            ok = not isSnow2
        end
    else
        ok = isSnow2
    end
    return ok
end

local newEquipRefineBan = GameConfig.BanRefineTransfer
if newEquipRefineBan then
    newEquipRefineBan = GameConfig.BanRefineTransfer.NewEquipRefine
end

local function SrcEquipPredicate(equip, dstEquip)
    local equipInfo = equip.equipInfo
    if not equipInfo:CanRefineTransfer() or not (0 < equipInfo.refinelv) or equipInfo.damage then
        return false
    end
    if newEquipRefineBan
        and TableUtility.ArrayFindIndex(newEquipRefineBan, equipInfo.equipData.NewEquipRefine) ~= 0 then
        return false
    end
    if not dstEquip then
        return true
    end
    return CheckIsSameType(equip, dstEquip) and CheckSnowEquipMatch(equip, dstEquip)
end

function RefineTransferView:GetSrcChooseDatas()
    self.srcDatas = self.srcDatas or {}
    TableUtility.ArrayClear(self.srcDatas)
    local equips = BlackSmithProxy.Instance:GetRefineEquips(BlackSmithProxy.GetRefineEquipTypeMap())
    for i = 1, #equips do
        if SrcEquipPredicate(equips[i], self.dstData) then
            TableUtility.ArrayPushBack(self.srcDatas, equips[i])
        end
    end
    return self.srcDatas
end

local function DstEquipPredicate(equip, compareTarget)
    local equipInfo = equip.equipInfo
    if not mFGetTransferCost(compareTarget, equip) then
        return false
    end
    local result = equipInfo:CanRefineTransfer()
    if not result then
        return result
    end
    if not (equipInfo.refinelv < compareTarget.equipInfo.refinelv) or equipInfo.damage then
        result = false
    else
        result = CheckIsSameType(equip, compareTarget)
        if result then
            result = CheckSnowEquipMatch(equip, compareTarget)
            if result then
                if equip.id == compareTarget.id then
                    result = false
                else
                    result = not newEquipRefineBan
                        or TableUtility.ArrayFindIndex(newEquipRefineBan,
                                equipInfo.equipData.NewEquipRefine)
                            == 0
                end
            end
        end
    end
    return result
end

function RefineTransferView:GetDstChooseDatas()
    self.dstDatas = self.dstDatas or {}
    TableUtility.ArrayClear(self.dstDatas)
    local equips = BlackSmithProxy.Instance:GetRefineEquips(BlackSmithProxy.GetRefineEquipTypeMap())
    for i = 1, #equips do
        if DstEquipPredicate(equips[i], self.srcData) then
            TableUtility.ArrayPushBack(self.dstDatas, equips[i])
        end
    end
    return self.dstDatas
end

function RefineTransferView:OnChooseDstItem(data)
    if data then
        self.dstData = data:Clone()
        self.dstData.showDelete = true
        self.dstData.num = 1
        self:HideChooseBord()
        if not self.srcData then
            self:ShowChooseSrcBord()
        end
    else
        self.dstData = nil
        self:ShowChooseDstBord()
    end
    self:UpdateMainBoard()
end

function RefineTransferView:OnChooseSrcItem(data)
    if data then
        self.srcData = data:Clone()
        self.srcData.showDelete = true
        self.srcData.num = 1
        self:HideChooseBord()
        if not self.dstData then
            self:ShowChooseDstBord()
        end
    else
        self.srcData = nil
        self:ShowChooseSrcBord()
    end
    self:UpdateMainBoard()
end

function RefineTransferView:ShowChooseDstBord()
    self.chooseBord:ResetDatas(self:GetDstChooseDatas(), true)
    self.chooseBord:Show(nil, self.OnChooseDstItem, self)
end

function RefineTransferView:ShowChooseSrcBord()
    self.chooseBord:ResetDatas(self:GetSrcChooseDatas(), true)
    self.chooseBord:Show(nil, self.OnChooseSrcItem, self)
end

function RefineTransferView:HideChooseBord()
    self.chooseBord:Hide()
end

function RefineTransferView:ClickDstItem(cell)
    if self.transferLocked then
        return
    end
    if not self.srcData and not self.dstData then
        return
    end
    self:OnChooseDstItem()
    if self.srcData then
        self:ShowChooseDstBord()
    else
        self:ShowChooseSrcBord()
    end
end

function RefineTransferView:ClickSrcItem(cell)
    if self.transferLocked then
        return
    end
    self:OnChooseSrcItem(nil)
    self:ShowChooseSrcBord()
end

function RefineTransferView:InitView()
    self.closeButton = self:FindGO("CloseButton")
    self.closeButton:SetActive(self.isCombine ~= true)
    self.title = self:FindComponent("Title", UILabel)
    self.transferIconTex = self:FindComponent("TransferIcon", UITexture)
    self.priceIndicator = self:FindGO("PriceIndicator")
    self.priceTable = self.priceIndicator:GetComponent(UITable)
    self.priceSp = self:FindComponent("PriceIcon", UISprite)
    self.priceNumLabel = self:FindComponent("PriceNum", UILabel)
    self.dstItem = MaterialItemCell1.new(self:FindGO("DstItem"))
    self.dstItem:AddEventListener(MouseEvent.MouseClick, self.ClickDstItem, self)
    self.dstItem:AddEventListener(MaterialItemCell1.Event.Delete, self.ClickDstItem, self)
    self.srcItem = MaterialItemCell1.new(self:FindGO("SrcItem"))
    self.srcItem:AddEventListener(MouseEvent.MouseClick, self.ClickSrcItem, self)
    self.srcItem:AddEventListener(MaterialItemCell1.Event.Delete, self.ClickSrcItem, self)
    self.attriDstLabel = self:FindComponent("AttrLabelDst", UILabel)
    self.attriSrcLabel = self:FindComponent("AttrLabelSrc", UILabel)
    self.effectDstLabel = self:FindComponent("EffectDstLabel", UILabel)
    self.effectDstLabel_Tween = self.effectDstLabel:GetComponent(TweenAlpha)
    self.transferSuccessGo = self:FindGO("TransferSuccessCell")
    self.chooseContainer = self:FindGO("ChooseContainer")
    self.chooseBord = EquipChooseBord1_CombineSize.new(self.chooseContainer)
    self.chooseBord:SetFilterPopData(GameConfig.EquipChooseFilter)
    self.chooseBord:Hide()
    self.costCtl = UIGridListCtrl.new(self:FindComponent("CostGrid", UIGrid), CostInfoCell2,
        "CostInfoCell2")
    self.costCtl:AddEventListener(CostInfoCell2.ClickTrace, self.ShowGetPath, self)
    self.tipGO = self:FindGO("Tip")
    self.tipLabel = self.tipGO:GetComponent(UILabel)
    self.effContainer = self:FindGO("EffectContainer")
    self.helpBtn = self:FindGO("HelpButton")
    self.actionBtn = self:FindGO("ActionBtn")
    self:AddClickEvent(self.actionBtn,
        function()
            self:ClickTransfer()
        end)
    self.confirmBtn = self:FindGO("ConfirmBtn")
    self:AddClickEvent(self.confirmBtn,
        function()
            self:Reset()
        end)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.effectContainer = self:FindGO("EffectContainer")
    self.transferBord = self:FindGO("TransferBord")
    self.previewTitleLabel = self:FindComponent("PreviewTitle", UILabel, self.transferBord)
    local lvGO = self:FindGO("RefineLv", self.transferBord)
    self.nowRefineLv = self:FindComponent("Now", UILabel, lvGO)
    self.nextRefineLv = self:FindComponent("Next", UILabel, lvGO)
    local effectGO = self:FindGO("RefineAttri", self.transferBord)
    self.refineEffect = self:FindComponent("Name", UILabel, effectGO)
    self.nowEffect = self:FindComponent("Now", UILabel, effectGO)
    self.nextEffect = self:FindComponent("Next", UILabel, effectGO)
    self.transferCost = self:FindGO("RefinePreview/TransferCost")
    self.transferCostCtl = ListCtrl.new(self:FindComponent("Grid", UIGrid, self.transferCost),
        MaterialItemCell1, "MaterialItemCell1")
    self.transferCostCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCostItem, self)
    self.helpBtn:SetActive(self:GetNextGen())
    if not self:GetNextGen() then
        ServiceItemProxy.Instance:CallQueryLotteryHeadItemCmd()
    end
    self:UpdateMainBoard()
    self:UpdateCost()
end

function RefineTransferView:ClickCostItem(cell)
    if self.ShowTip then
        self:ShowItemTip()
    else
        if not self.tipdata then
            self.tipdata = {
                callback = function()
                    self.ShowTip = false
                end
            }
        end
        self.tipdata.itemdata = cell.data
        self.tipdata.ignoreBounds = cell.gameObject
        self:ShowItemTip(self.tipdata, self.tipStick, NGUIUtil.AnchorSide.Left, { -370, 0 })
    end
end

function RefineTransferView:ShowGetPath()
    FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TDeposit,
        FunctionNewRecharge.InnerTab.Deposit_Zeny)
end

function RefineTransferView:GetNextGen()
    return self.viewdata.viewdata and self.viewdata.viewdata.isnew or false
end

local CostDatas = { 100 }

function RefineTransferView:UpdateCost()
    if not self.isCombine then
        self.costCtl:ResetDatas(CostDatas)
    end
end

function RefineTransferView:AddListenEvts()
    self:AddListenEvt(MyselfEvent.ZenyChange, self.UpdateCost)
    self:AddListenEvt(ServiceEvent.ItemEquipRefineTransferItemCmd, self.OnRefineTransfer)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateTransferCost)
end

function RefineTransferView:OnRefineTransfer(note)
    if note.body.success then
        self:SetTransferSuccess()
    end
end

function RefineTransferView:SetTransferSuccess()
    self.transferLocked = true
    self.srcItem:SetIconAlpha(0.5)
    self.dstData.equipInfo.refinelv = self.srcData.equipInfo.refinelv
    self.dstData.showDelete = false
    self.srcData.showDelete = false
    self:UpdateMainBoard()
    self:SetAttriLabel(nil, "+" .. self.srcData.equipInfo.refinelv, nil,
        ZhString.RefineTransferView_RedColor)
    self.effectDstLabel.text = string.format(ZhString.RefineTransferView_TransferLabel,
        self.srcData.equipInfo.refinelv)
    self.effectDstLabel_Tween:ResetToBeginning()
    self.effectDstLabel_Tween:PlayForward()
    self.priceIndicator:SetActive(false)
    self.chooseSymbol:SetActive(false)
    self.actionBtn:SetActive(false)
    self.confirmBtn:SetActive(true)
end

function RefineTransferView:Reset()
    self.transferLocked = false
    self.dstData = nil
    self.srcData = nil
    self.srcItem:SetIconAlpha(1)
    self.priceIndicator:SetActive(true)
    self.actionBtn:SetActive(true)
    self.confirmBtn:SetActive(false)
    self:UpdateMainBoard()
end

function RefineTransferView:UpdateMainBoard()
    self.dstItem:SetData(self.dstData)
    self.srcItem:SetData(self.srcData)
    self.dstToLv = nil
    if not self.dstData or not self.srcData then
        if self.srcData then
            self:SetAttriLabel("+" .. self.srcData.equipInfo.refinelv)
            self.chooseSymbol.transform:SetParent(self.dstItem.gameObject.transform)
            self.chooseSymbol:SetActive(true)
            self.chooseSymbol.transform.localPosition = LuaVector3.Zero()
            self.tipGO:SetActive(true)
            self.transferBord:SetActive(false)
            self.tipLabel.text = ZhString.RefineTransferView_ChooseTargetOutFirst
        else
            self:SetAttriLabel()
            self.chooseSymbol.transform:SetParent(self.srcItem.gameObject.transform)
            self.chooseSymbol:SetActive(true)
            self.chooseSymbol.transform.localPosition = LuaVector3.Zero()
            self.tipGO:SetActive(true)
            self.transferBord:SetActive(false)
            self.tipLabel.text = ZhString.RefineTransferView_ChooseTargetInFirst
            self:sendNotification(ItemEvent.EquipChooseSuccess)
        end
    else
        self.dstToLv = self.srcData.equipInfo.refinelv
        self:SetAttriLabel("+" .. self.srcData.equipInfo.refinelv)
        self.chooseSymbol:SetActive(false)
        local proName, now, next = ItemUtil.GetRefineAttrPreview(self.dstData.equipInfo,
            self.srcData.equipInfo.refinelv)
        if proName then
            self.refineEffect.text = proName
            self.nowRefineLv.text = "+" .. self.dstData.equipInfo.refinelv
            self.nextRefineLv.text = "+" .. self.srcData.equipInfo.refinelv
            self.nowEffect.text = now
            self.nextEffect.text = next
        end
        self.tipGO:SetActive(false)
        self.transferBord:SetActive(true)
        self:UpdateTransferCost()
        self.previewTitleLabel.text = self.dstData.staticData.NameZh
        self:sendNotification(ItemEvent.EquipChooseSuccess, self.dstData)
    end
end

function RefineTransferView:SetAttriLabel(src, dst, srcCOlor, dstColor)
    if src then
        self.attriSrcLabel.alpha = 1
        if not srcCOlor then
            srcCOlor = ZhString.RefineTransferView_RedColor
        end
        self.attriSrcLabel.text = string.format(srcCOlor, src)
    else
        self.attriSrcLabel.alpha = 0
    end
    if dst then
        self.attriDstLabel.alpha = 1
        if not dstColor then
            dstColor = ZhString.RefineTransferView_GreenColor
        end
        self.attriDstLabel.text = string.format(dstColor, dst)
    else
        self.attriDstLabel.alpha = 0
    end
end

function RefineTransferView:DoTransfer()
    ServiceItemProxy.Instance:CallEquipRefineTransferItemCmd(self.srcData.id, self.dstData.id)
    self.clickDisabled = false
end

local function _checkCost(itemid, num)
    return num <= BagProxy.Instance:GetItemNumByStaticID(itemid, BagTypes_RefineCheck)
end

function RefineTransferView:CheckCost()
    local costs = self:GetTransferCost()
    if not costs then
        return true
    end
    for i = 1, #costs do
        if not _checkCost(costs[i][1], costs[i][2]) then
            return false
        end
    end
    return true
end

function RefineTransferView:ClickTransfer()
    if not self.dstData then
        return
    end
    if not self.srcData then
        return
    end
    if self.clickDisabled then
        return
    end
    local isValidHeadWearType = self.srcData.equipInfo:IsHeadWearTypeTransferValid()
    if isValidHeadWearType then
        local zenyNotEnough = false
        local lackItems = {}
        local costs = self:GetTransferCost()
        for i = 1, #costs do
            local ownCount = BagProxy.Instance:GetItemNumByStaticID(costs[i][1],
                BagTypes_RefineCheck)
            if ownCount < costs[i][2] then
                if costs[i][1] == 100 then
                    zenyNotEnough = true
                else
                    table.insert(lackItems, { id = costs[i][1], count = costs[i][2] - ownCount })
                end
            end
        end
        if zenyNotEnough then
            MsgManager.ShowMsgByIDTable(1)
            return
        end
        if 0 < #lackItems then
            QuickBuyProxy.Instance:TryOpenView(lackItems)
            return
        end
    elseif not self:CheckCost() then
        MsgManager.ShowMsgByIDTable(8)
        return
    end

    local function callFunc()
        self.clickDisabled = true
        self:PlayUIEffect(EffectMap.UI.RefineTransfer, self.effectContainer, true)
        TimeTickManager.Me():CreateOnceDelayTick(800, self.DoTransfer, self)
    end

    if isValidHeadWearType then
        MsgManager.ConfirmMsgByID(43587,
            function()
                callFunc()
            end)
    else
        callFunc()
    end
end

function RefineTransferView:UpdateTransferCost()
    local costs = self:GetTransferCost()
    if costs then
        local matDatas = {}
        for i = 1, #costs do
            local cost = costs[i]
            if cost[1] == 100 then
                self.needZenyType = cost[1]
                self.needZeny = cost[2]
            else
                local matItem = nil
                for i2 = 1, #BagTypes_RefineCheck do
                    matItem = BagProxy.Instance:GetItemByStaticID(cost[1], BagTypes_RefineCheck[i2])
                    if matItem then
                        break
                    end
                end
                if matItem then
                    matItem = matItem:Clone()
                else
                    matItem = ItemData.new("RefineTransferCost", cost[1])
                    matItem.num = 0
                end
                matItem.neednum = cost[2]
                table.insert(matDatas, matItem)
            end
        end
        if 0 < #matDatas then
            self.transferCost:SetActive(true)
            self.transferCostCtl:ResetDatas(matDatas)
        else
            self.transferCost:SetActive(false)
        end
        if self.needZenyType then
            self.priceIndicator:SetActive(true)
            local iconName = Table_Item[self.needZenyType] and Table_Item[self.needZenyType].Icon
                or ""
            IconManager:SetItemIcon(iconName, self.priceSp)
            self.priceNum = self.needZeny or 0
            if _checkCost(self.needZenyType, self.needZeny) then
                self.priceNumLabel.text = self.priceNum
            else
                self.priceNumLabel.text = string.format("[c][fb725f]%s[-][/c]", self.priceNum)
            end
        else
            self.priceIndicator:SetActive(false)
        end
    else
        self.priceIndicator:SetActive(false)
    end
end

function RefineTransferView:GetTransferCost()
    return mFGetTransferCost(self.srcData, self.dstData)
end

function RefineTransferView:OnEnter()
    RefineTransferView.super.OnEnter(self)
    self:ShowChooseSrcBord()
    self.npcInfo = self.viewdata.viewdata and self.viewdata.viewdata.npcdata
    if self.npcInfo then
        local rootTrans = self.npcInfo.assetRole.completeTransform
        if self.isfashion then
            self:CameraFocusAndRotateTo(rootTrans, CameraConfig.SwingMachine_ViewPort,
                CameraConfig.SwingMachine_Rotation)
        else
            self:CameraFocusAndRotateTo(rootTrans, CameraConfig.SwingMachine_ViewPort,
                CameraConfig.SwingMachine_Rotation)
        end
    else
        self:CameraFocusToMe()
    end
end

function RefineTransferView:OnExit()
    self:CameraReset()
    RefineTransferView.super.OnExit(self)
end
