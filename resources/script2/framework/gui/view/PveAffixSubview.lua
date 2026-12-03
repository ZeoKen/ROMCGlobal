-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PveAffixSubview.txt

autoImport("PveAffixDetailCell")
PveAffixSubview = class("PveAffixSubview", SubView)

function PveAffixSubview:Init(root)
    self.affixRoot = root
    self:LoadPreferb("view/PveAffixSubview", self.affixRoot, true)
    self:FindObjs()
    self:UpdateView()
end

function PveAffixSubview:UpdateAffixData(affixData, detailAffixData)
    self.affixData = affixData
    self.detailAffixData = detailAffixData
    self:RefreshShowAllBtn()
    self:UpdateView()
end

function PveAffixSubview:FindObjs()
    self.bg = self:FindGO("Bg", self.affixRoot):GetComponent(UISprite)
    local midGO = self:FindGO("Mid", self.affixRoot)
    self.affixScrollView = self:FindComponent("AffixScroll", UIScrollView, midGO)
    self.affixContainer = self:FindComponent("AffixContainer", UIGrid, midGO)
    self.affixListCtrl = ListCtrl.new(self.affixContainer, PveAffixDetailCell, "PveAffixDetailCell")
    local leftBtnGO = self:FindGO("LeftBottom", self.affixRoot)
    self.showAllBtnGO = self:FindGO("ShowAllBtn", leftBtnGO, self.affixRoot)
    self:AddClickEvent(self.showAllBtnGO,
        function()
            self:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.WildMvpAllAffixPopup,
                    viewdata = { AffixData = self.detailAffixData }
                })
        end)
    self:RefreshShowAllBtn()
    self.hideBtn = self:FindGO("HideBtn", self.affixRoot)
    self:AddClickEvent(self.hideBtn,
        function()
            self:OnHide()
        end)
    self.emptyGO = self:FindGO("EmptyLab", self.affixRoot)
    self.emptyLab = self.emptyGO:GetComponent(UILabel)
    self.emptyLab.text = ZhString.WildMvpLoading
    local topGO = self:FindGO("Top", self.affixRoot)
    self.titleLab = self:FindComponent("Title", UILabel, topGO)
    local title = GameConfig.StarArk and GameConfig.StarArk.AffixViewTitle or ""
    self.titleLab.text = title
end

function PveAffixSubview:OnShow()
    self:Show(self.affixRoot)
    self:UpdateView()
end

function PveAffixSubview:OnHide()
    self:Hide(self.affixRoot)
end

function PveAffixSubview:RefreshShowAllBtn()
    if not self.showAllBtnGO then
        return
    end
    do
        local showAllBtn = nil ~= self.detailAffixData and 0 < #self.detailAffixData
        self.showAllBtnGO:SetActive(showAllBtn)
    end
end

function PveAffixSubview:UpdateView()
    if not self.affixRoot.activeInHierarchy then
        return
    end
    local datas = self.affixData
    if not datas or not (0 < #datas) then
        self.emptyGO:SetActive(true)
    else
        self.emptyGO:SetActive(false)
    end
    local isMoreThan3 = datas and 3 <= #datas
    self.bg.width = isMoreThan3 and 1106 or 846
    if self.affixScrollView then
        self.affixScrollView.contentPivot = isMoreThan3 and UIWidget.Pivot.Left
            or UIWidget.Pivot.Center
    end
    if datas then
        self.affixListCtrl:ResetDatas(datas)
    end
    self:Hide(self.affixContainer)
    self.timeTick = TimeTickManager.Me():CreateOnceDelayTick(300,
        function()
            self:Show(self.affixContainer)
            self.affixListCtrl:ResetPosition()
        end,
        self)
end

function PveAffixSubview:OnDestroy()
    if self.timeTick then
        TimeTickManager.Me():ClearTick(self, 1)
        self.timeTick = nil
    end
    if self.affixListCtrl then
        self.affixListCtrl:Destroy()
    end
end
