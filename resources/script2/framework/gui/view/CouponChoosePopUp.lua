-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/CouponChoosePopUp.txt

CouponChoosePopUp = class("CouponChoosePopUp", BaseView)
CouponChoosePopUp.ViewType = UIViewType.ConfirmLayer
autoImport("CouponChooseCell")

function CouponChoosePopUp:Init()
    self.openTween = self:FindComponent("PopUpRoot", TweenScale)
    self.effectContainer = self:FindGO("EffectContainer")
    local grid = self:FindComponent("CouponGrid", UIGrid)
    self.couponCtl = UIGridListCtrl.new(grid, CouponChooseCell, "CouponChooseCell")
    self.couponCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCoupon, self)
    self:FindComponent("Title", UILabel).text = ZhString.CouponChoosePopUp_Title
    self.originPriceLabel = self:FindComponent("OriginPrice", UILabel)
    self.delLine = self:FindGO("DelLine")
    self.confirmButton = self:FindGO("ConfirmButton")
    self.priceLabel = self:FindComponent("Price", UILabel, self.confirmButton)
    self.goldSprite = self:FindComponent("Gold", UISprite, self.confirmButton)
    if self.goldSprite ~= nil then
        IconManager:SetItemIconById(GameConfig.MoneyId.Lottery, self.goldSprite)
    end
    self:AddClickEvent(self.confirmButton,
        function()
            self:DoConfirm()
        end)
    self.closeButton = self:FindGO("CloseBtn")
    self:AddClickEvent(self.closeButton,
        function()
            self:DoCancel()
        end)
    self.helpBtn = self:FindGO("HelpBtn")
    self:TryOpenHelpViewById(35292, 20, self.helpBtn)
end

function CouponChoosePopUp:OnEnter()
    CouponChoosePopUp.super.OnEnter(self)
    self:PlayOpenAnim()
    if self.effectContainer ~= nil then
        self:PlayUIEffect(EffectMap.UI.CouponChoosePopUp, self.effectContainer, true)
    end
    self.cost = tonumber(self.viewdata and self.viewdata.cost) or 0
    self.confirmHandler = self.viewdata and self.viewdata.confirmHandler
    if self.originPriceLabel ~= nil then
        self.originPriceLabel.text = string.format(ZhString.CouponChoosePopUp_OriginPrice, self.cost)
    end
    self:RefreshList()
    self:RefreshPrice()
    self.tick = TimeTickManager.Me():CreateTick(0, 1000, self.RefreshLeftTime, self, 1)
end

function CouponChoosePopUp:OnExit()
    TimeTickManager.Me():ClearTick(self, 1)
    self:FireCancel()
    CouponChoosePopUp.super.OnExit(self)
end

function CouponChoosePopUp:PlayOpenAnim()
    local tween = self.openTween
    if tween == nil then
        return
    end
    tween:ResetToBeginning()
    tween:PlayForward()
end

function CouponChoosePopUp:RefreshList()
    self.datas = CouponProxy.Instance:GetItems(self.cost)
    self.couponCtl:ResetDatas(self.datas)
    local cells = self.couponCtl:GetCells()
    if cells == nil then
        return
    end
    for i = 1, #cells do
        cells[i]:SetCost(self.cost)
    end
end

function CouponChoosePopUp:RefreshLeftTime()
    local cells = self.couponCtl:GetCells()
    if cells == nil then
        return
    end
    for i = 1, #cells do
        cells[i]:UpdateLeftTime()
    end
end

function CouponChoosePopUp:RefreshPrice()
    local reduce = 0
    if self.chooseCell ~= nil and self.chooseCell.data ~= nil then
        reduce = CouponProxy.Instance:GetReduceMoney(self.chooseCell.data.staticData.id)
    end
    if self.priceLabel ~= nil then
        self.priceLabel.text = StringUtil.NumThousandFormat(math.max(0, self.cost - reduce))
    end
    if self.delLine == nil then
        return
    end
    self.delLine:SetActive(0 < reduce)
end

function CouponChoosePopUp:ClickCoupon(cellCtl)
    if cellCtl == nil or not cellCtl.usable then
        return
    end
    if self.chooseCell == cellCtl then
        cellCtl:SetChoose(false)
        self.chooseCell = nil
        self.chooseGuid = nil
        self:RefreshPrice()
        return
    end
    if self.chooseCell ~= nil then
        self.chooseCell:SetChoose(false)
    end
    cellCtl:SetChoose(true)
    self.chooseCell = cellCtl
    self.chooseGuid = cellCtl.data.id
    self:RefreshPrice()
end

function CouponChoosePopUp:DoConfirm()
    self:FireConfirm(self.chooseGuid)
    self:CloseSelf()
end

function CouponChoosePopUp:DoCancel()
    self:FireCancel()
    self:CloseSelf()
end

function CouponChoosePopUp:ConsumeHandler()
    if self.fired then
        return nil
    end
    self.fired = true
    local cb = self.confirmHandler
    self.confirmHandler = nil
    return cb
end

function CouponChoosePopUp:FireConfirm(guid)
    local cb = self:ConsumeHandler()
    if cb then
        cb(guid)
    end
end

function CouponChoosePopUp:FireCancel()
    self:ConsumeHandler()
end
