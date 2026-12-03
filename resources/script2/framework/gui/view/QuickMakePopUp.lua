-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/QuickMakePopUp.txt

autoImport("EquipUpgradePopUp")
QuickMakePopUp = class("QuickMakePopUp", EquipUpgradePopUp)
QuickMakePopUp.ViewType = UIViewType.PopUpLayer

function QuickMakePopUp:InitView()
    QuickMakePopUp.super.InitView(self)
    self.zenyCtrlLabel.text = ZhString.QuickMakePopUp_ZenyCtrlLabel
    self.countLabel.text = ZhString.QuickMakePopUp_CountLabel
    self.maxCount = 99
end

function QuickMakePopUp:OnEnter()
    QuickMakePopUp.super.super.OnEnter(self)
    self.targetItemId = self.viewdata.viewdata
    if not self.targetItemId then
        LogUtility.Error("Cannot get target data")
        self:CloseSelf()
    end
    if self.tipLab then
        self:Hide(self.tipLab)
    end
    local previewItemID = QuickBuyProxy.Instance.previewItemID
    if not previewItemID or self.targetItemId ~= previewItemID then
        self.countInput.value = 1
    else
        self.countInput.value = QuickBuyProxy.Instance.previewCount or 1
    end
end

function QuickMakePopUp:OnExit()
    QuickMakePopUp.super.super.OnEnter(self)
    QuickBuyProxy.Instance:SetPreviewInfo(self.targetItemId, self:GetCurCount())
end

function QuickMakePopUp:OnClickCountPlus()
    self.countInput.value = self:GetCurCount() + 1
end

function QuickMakePopUp:AddCellFunc(cell)

end

function QuickMakePopUp:DoConfirm()
    if 0 < #self.lackItems
        and QuickBuyProxy.Instance:TryOpenView(self.lackItems, QuickBuyProxy.QueryType.NoDamage) then
        return
    end
    if MyselfProxy.Instance:GetROB() < self:GetCurCostZeny() then
        MsgManager.ShowMsgByID(1)
        return
    end
    if self.targetComposeId then
        ServiceItemProxy.Instance:CallProduce(SceneItem_pb.EPRODUCETYPE_EQUIP, self.targetComposeId,
            nil, nil, self:GetCurCount(), true)
        return
    end
    LogUtility.ErrorFormat("Cannot find compose id when targetItemId={0}", self.targetItemId)
end

function QuickMakePopUp:UpdateMakeInfo()
    local lastCount = self:GetCurCount()
    local rob = 0
    local costs, element = ReusableTable.CreateArray()
    self.targetComposeId = nil
    for _, d in pairs(Table_Compose) do
        if d.Product
            and d.Product.id == self.targetItemId
            and d.Type == 2
            and d.Category == 1
            and d.BeCostItem then
            for i = 1, #d.BeCostItem do
                element = d.BeCostItem[i]
                TableUtility.ArrayPushBack(costs, { id = element.id, num = element.num * lastCount })
            end
            rob = d.ROB * lastCount
            self.targetComposeId = d.id
            break
        end
    end
    self.materialCtl:ResetDatas(costs)
    if self.lastCount and lastCount < self.lastCount then
        self.materialScrollView:ResetPosition()
    end
    self:UpdateCostZeny(rob)
    self:UpdateLackItems()
    self.lastCount = lastCount
    ReusableTable.DestroyAndClearArray(costs)
end

function QuickMakePopUp:UpdateLackItems()
    QuickMakePopUp.super.UpdateLackItems(self)
    self.confirmLabel.text = 0 < #self.lackItems and ZhString.EquipUpgradePopUp_QuickBuy
        or ZhString.QuickMakePopUp_Make
end

function QuickMakePopUp:OnInputChange()
    local count = self:GetCurCount()
    if not count then
        return
    end
    if count < 1 then
        self.countInput.value = 1
    elseif self.maxCount < count then
        self.countInput.value = self.maxCount
    end
    count = self:GetCurCount()
    if not count then
        return
    end
    if count <= 1 then
        self:SetCountPlus(1)
        self:SetCountSubtract(0.5)
    elseif self.maxCount <= count then
        self:SetCountPlus(0.5)
        self:SetCountSubtract(1)
    else
        self:SetCountPlus(1)
        self:SetCountSubtract(1)
    end
    self:UpdateMakeInfo()
end
