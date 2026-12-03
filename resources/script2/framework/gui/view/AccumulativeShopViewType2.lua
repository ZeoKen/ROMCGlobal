-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/AccumulativeShopViewType2.txt

autoImport("AccumulativeShopView")
AccumulativeShopViewType2 = class("AccumulativeShopViewType2", AccumulativeShopView)
AccumulativeShopViewType2.ViewType = UIViewType.NormalLayer

function AccumulativeShopViewType2:UpdateModel()

end

function AccumulativeShopViewType2:InitObjEvents()
    AccumulativeShopViewType2.super.InitObjEvents(self)
    local basePanel = self:FindGO("BasePanel") or self.gameObject
    self.openTweenScale = basePanel:GetComponent(TweenScale)
    self.openTweenAlpha = basePanel:GetComponent(TweenAlpha)
end

function AccumulativeShopViewType2:OnEnter()
    AccumulativeShopViewType2.super.OnEnter(self)
    self:PlayOpenAnim()
end

function AccumulativeShopViewType2:PlayOpenAnim()
    local scaleTween = self.openTweenScale
    if scaleTween then
        scaleTween:ResetToBeginning()
        scaleTween:PlayForward()
    end
    local alphaTween = self.openTweenAlpha
    if alphaTween then
        alphaTween:ResetToBeginning()
        alphaTween:PlayForward()
    end
    self:PlayFullScreenEffect()
    self:PlayStarEffect()
end

function AccumulativeShopViewType2:PlayFullScreenEffect()
    self:PlayUIEffect(EffectMap.UI.AccumulativeShop_FullScreen, self.gameObject, true)
end

function AccumulativeShopViewType2:PlayStarEffect()
    if self.starEffect then
        return
    end
    self.starEffect = self:PlayUIEffect(EffectMap.UI.AccumulativeShop_Star, self.gameObject, false)
end

function AccumulativeShopViewType2:OnExit()
    AccumulativeShopViewType2.super.OnExit(self)
    self.starEffect = nil
end

function AccumulativeShopViewType2:TurnPage(delta)
    local beforePage = self.curPage or 1
    AccumulativeShopViewType2.super.TurnPage(self, delta)
    if (self.curPage or 1) ~= beforePage then
        self:PlayFullScreenEffect()
    end
end

function AccumulativeShopViewType2:GetTotalChargeLabel()
    if self.totalChargeLabel == nil then
        local totalChargeGO = self:FindGO("TotalCharge")
        self.totalChargeLabel = totalChargeGO and totalChargeGO:GetComponent(UILabel) or false
    end
    return self.totalChargeLabel or nil
end

function AccumulativeShopViewType2:UpdateDeposit()
    AccumulativeShopViewType2.super.UpdateDeposit(self)
    local label = self:GetTotalChargeLabel()
    if not label then
        return
    end
    local proxy = AccumulativeShopProxy.Instance
    local currency = proxy:GetCurrencyType()
    local accumulated = proxy:GetAccumulatedDeposit()
    if BranchMgr.IsChina() then
        label.text = string.format(ZhString.AccumulativeShop_TotalCharge, currency, accumulated)
    else
        label.text = string.format(ZhString.AccumulativeShop_TotalCharge_Oversea, currency,
            accumulated)
    end
end

function AccumulativeShopViewType2:UpdateRewardCells()
    AccumulativeShopViewType2.super.UpdateRewardCells(self)
    local page = self.curPage or 1
    local pageCount = AccumulativeShopProxy.Instance:GetPageCount()
    for i = 1, AccumulativeShopProxy.PageSize do
        local cell = self.rewardCells[i]
        if cell then
            cell:SetSkinPage(page, pageCount)
        end
    end
end

return AccumulativeShopViewType2
