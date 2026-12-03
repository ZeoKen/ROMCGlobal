-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteReturnerView.txt

autoImport("ReturnInviteContainerView")
ReturnInviteReturnerView = class("ReturnInviteReturnerView", ReturnInviteContainerView)
autoImport("ReturnInviteReturnerTaskView")
autoImport("ReturnInviteShopView")
local viewPath = ResourcePathHelper.UIView("ReturnInviteReturnerView")
local TASK_TAB_DAILY = 1
local TASK_TAB_WEEKLY = 2
local TAB_SHOP = 3
local SELECTED_LABEL_COLOR = Color(0.23529411764705882, 0.47843137254901963, 0.8980392156862745)
local SELECTED_ICON_COLOR = Color(0.996078431372549, 0.8352941176470589, 0.4627450980392157)

function ReturnInviteReturnerView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
    self:InitDatas()
    self:InitShow()
end

function ReturnInviteReturnerView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container, true)
    obj.name = "ReturnInviteReturnerView"
    self.gameObject = self:FindGO("ReturnInviteReturnerView")
end

function ReturnInviteReturnerView:FindObjs()
    self.taskPageObj = self:FindGO("TaskPage")
    self.shopPageObj = self:FindGO("ShopPage")
    self.dailyPageTog = self:FindGO("dailyTaskPageTog")
    self.weeklyPageTog = self:FindGO("weeklyTaskPageTog")
    self.shopPageTog = self:FindGO("shopPageTog")
    self.dailyRedDot = self:FindGO("RedDot", self.dailyPageTog)
    self.weeklyRedDot = self:FindGO("RedDot", self.weeklyPageTog)
    self.coinProgressBar = self:FindGO("CoinProgressBar"):GetComponent(UIProgressBar)
    self.coinProgressLabel = self:FindGO("CoinProgress"):GetComponent(UILabel)
    self.remainTimeLabel = self:FindGO("RemainTime"):GetComponent(UILabel)
    self.signBtn = self:FindGO("SignBtn")
    self.signRedTip = self:FindGO("redTip", self.signBtn)
    self.signEffectContainer = self:FindGO("SignEffectContainer", self.signBtn)
    self.viewMap = self.viewMap or {}
    self.taskPage = ReturnInviteReturnerTaskView.new(self, nil, nil)
    self.viewMap.ReturnInviteReturnerTaskView = self.taskPage
    self.shopPage = ReturnInviteShopView.new(self, nil, nil)
    self.viewMap.ReturnInviteShopView = self.shopPage
end

function ReturnInviteReturnerView:AddEvts()
    self:AddClickEvent(self.dailyPageTog,
        function()
            if ReturnActivityProxy.Instance:IsInviteTaskEnded() then
                return
            end
            self:SwitchTab(TASK_TAB_DAILY)
        end)
    self:AddClickEvent(self.weeklyPageTog,
        function()
            if ReturnActivityProxy.Instance:IsInviteTaskEnded() then
                return
            end
            self:SwitchTab(TASK_TAB_WEEKLY)
        end)
    self:AddClickEvent(self.shopPageTog,
        function()
            self:SwitchTab(TAB_SHOP)
        end)
    self:AddClickEvent(self.signBtn,
        function()
            if ReturnActivityProxy.Instance:IsInviteTaskEnded() then
                return
            end
            self:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.ReturnInviteSignView })
        end)
end

function ReturnInviteReturnerView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
end

function ReturnInviteReturnerView:Refresh()
    self:RefreshBottomBar()
    self:RefreshRedDots()
    self:RefreshTaskState()
end

function ReturnInviteReturnerView:RefreshTaskState()
    local ended = ReturnActivityProxy.Instance:IsInviteTaskEnded()
    local wasEnded = self.taskEndApplied
    self.taskEndApplied = ended
    local component = self.signBtn:GetComponent(UISprite)
    component.color = ended and ColorUtil.NGUIShaderGray or ColorUtil.NGUIWhite
    self.signBtn:GetComponent(BoxCollider).enabled = not ended
    for i = TASK_TAB_DAILY, TASK_TAB_WEEKLY do
        local tog = self.togs[i]
        local component2 = tog:GetComponent(UISprite)
        component2.color = ended and ColorUtil.NGUIShaderGray or ColorUtil.NGUIWhite
        tog:GetComponent(BoxCollider).enabled = not ended
        local tab = self.tabViews[i]
        if ended then
            if tab.label then
                tab.label.color = ColorUtil.NGUIGray
            end
            if tab.icon then
                tab.icon.color = ColorUtil.NGUIGray
            end
            if tab.check then
                tab.check:SetActive(false)
            end
        end
    end
    if ended then
        self.signRedTip:SetActive(false)
        self:SetSignEffect(false)
        self:RefreshRedDots()
        self.taskPage:RefreshLeftTimeTick()
        if self.currentTabIndex ~= TAB_SHOP then
            self:SwitchTab(TAB_SHOP)
        end
    elseif wasEnded then
        self:SwitchTab(self.currentTabIndex)
    end
end

function ReturnInviteReturnerView:RefreshRedDots()
    local proxy = ReturnActivityProxy.Instance
    local ended = proxy:IsInviteTaskEnded()
    if self.dailyRedDot then
        local dailyRedDot = self.dailyRedDot
        local SetActive = dailyRedDot.SetActive
        local result
        if ended then
            result = false
        else
            result = proxy:HasClaimableInviteTask(false, TASK_TAB_DAILY)
        end
        SetActive(dailyRedDot, result)
    end
    if not self.weeklyRedDot then
        return
    end
    local weeklyRedDot = self.weeklyRedDot
    local SetActive = weeklyRedDot.SetActive
    local result
    if ended then
        result = false
    else
        result = proxy:HasClaimableInviteTask(false, TASK_TAB_WEEKLY)
    end
    SetActive(weeklyRedDot, result)
end

function ReturnInviteReturnerView:InitDatas()
    self.currentTabIndex = TASK_TAB_DAILY
    self.togs = { self.dailyPageTog, self.weeklyPageTog, self.shopPageTog }
    self.tabViews = {}
    for i = 1, #self.togs do
        local tog = self.togs[i]
        if tog then
            local tab = {}
            local label = self:FindGO("Label", tog)
            local icon = self:FindGO("Icon", tog)
            tab.check = self:FindGO("Check", tog)
            tab.label = label and label:GetComponent(UILabel) or nil
            tab.icon = icon and icon:GetComponent(UISprite) or nil
            if tab.label then
                local c = tab.label.color
                tab.labelColor = { c.r, c.g, c.b, c.a }
            end
            if tab.icon then
                local c = tab.icon.color
                tab.iconColor = { c.r, c.g, c.b, c.a }
            end
            self.tabViews[i] = tab
        end
    end
end

function ReturnInviteReturnerView:InitShow()
    self.currentTabIndex = ReturnActivityProxy.Instance:IsInviteTaskEnded() and TAB_SHOP
        or TASK_TAB_DAILY
    self:SwitchTab(self.currentTabIndex)
    self:Refresh()
    TimeTickManager.Me():ClearTick(self, 1)
    TimeTickManager.Me():CreateTick(0, 1000, self.UpdateRemainTime, self, 1)
end

function ReturnInviteReturnerView:SwitchTab(index)
    local ended = ReturnActivityProxy.Instance:IsInviteTaskEnded()
    if ended and index ~= TAB_SHOP then
        index = TAB_SHOP
    end
    self.currentTabIndex = index
    self.taskPageObj:SetActive(index ~= TAB_SHOP)
    self.shopPageObj:SetActive(index == TAB_SHOP)
    if index ~= TAB_SHOP then
        self.taskPage:SetType(index)
    end
    for i = 1, #self.togs do
        local tog = self.togs[i]
        if tog then
            tog:GetComponent(UIToggle).value = i == index
        end
        local tab = self.tabViews and self.tabViews[i]
        if tab then
            local disabled = ended and i ~= TAB_SHOP
            local component = tog:GetComponent(UISprite)
            component.color = disabled and ColorUtil.NGUIShaderGray or ColorUtil.NGUIWhite
            local selected
            if i == index then
                selected = not disabled
            else
                selected = false
            end
            if tab.check then
                tab.check:SetActive(selected)
            end
            if tab.label then
                local c = tab.labelColor
                tab.label.color = disabled and ColorUtil.NGUIGray
                    or selected and SELECTED_LABEL_COLOR
                    or Color(c[1], c[2], c[3], c[4])
            end
            if tab.icon then
                local c = tab.iconColor
                tab.icon.color = disabled and ColorUtil.NGUIGray
                    or selected and SELECTED_ICON_COLOR
                    or Color(c[1], c[2], c[3], c[4])
            end
        end
    end
end

function ReturnInviteReturnerView:RefreshBottomBar()
    local proxy = ReturnActivityProxy.Instance
    local total = proxy:GetReturnCoinTotal()
    local limit = proxy:GetReturnCoinLimit()
    self.coinProgressLabel.text = StringUtil.NumThousandFormat(total)
    self.coinProgressBar.value = 0 < limit and math.min(total, limit) / limit or 0
    local canClaimSign
    if proxy:IsInviteTaskEnded() then
        canClaimSign = false
    else
        canClaimSign = proxy:HasClaimableInviteSign()
    end
    if self.signRedTip then
        self.signRedTip:SetActive(canClaimSign)
    end
    self:SetSignEffect(canClaimSign)
    self:UpdateRemainTime()
end

function ReturnInviteReturnerView:SetSignEffect(show)
    if show then
        if not self.signEffect then
            self.signEffect = self:PlayUIEffect(EffectMap.UI.ReturnInvite_CanSign,
                self.signEffectContainer)
        end
    elseif self.signEffect then
        self.signEffect:Destroy()
        self.signEffect = nil
    end
end

function ReturnInviteReturnerView:UpdateRemainTime()
    local proxy = ReturnActivityProxy.Instance
    local taskEnd = proxy:GetInviteTaskEndTime()
    local activityEnd = proxy:GetInviteActivityEndTime()
    if activityEnd and activityEnd <= 0 then
        activityEnd = nil
    end
    if proxy:IsInviteTaskEnded() then
        local now = ServerTime.CurServerTime() / 1000
        if not activityEnd or not (now < activityEnd) then
            self.remainTimeLabel.text = ZhString.Activity_End
        else
            local day, hour, min = ClientTimeUtil.GetFormatRefreshTimeStr(activityEnd)
            if not day or not (0 < day) then
                self.remainTimeLabel.text = ZhString.Activity_End .. "\n"
                    .. string.format(ZhString.ReturnInvite_ShopRemainHourMin, hour or 0, min or 0)
            else
                self.remainTimeLabel.text = ZhString.Activity_End .. "\n"
                    .. string.format(ZhString.ReturnInvite_ShopRemainDay, day)
            end
        end
        if not self.taskEndApplied then
            self:RefreshTaskState()
        end
        return
    end
    local day, hour, min = nil
    if taskEnd then
        day, hour, min = ClientTimeUtil.GetFormatRefreshTimeStr(taskEnd)
    else
        day, hour, min = proxy:GetActivityEndTime()
    end
    if day then
        if 0 < day then
            self.remainTimeLabel.text = string.format(ZhString.ReturnInvite_RemainDay, day)
        else
            self.remainTimeLabel.text = string.format(ZhString.ReturnInvite_RemainHourMin, hour, min)
        end
    else
        self.remainTimeLabel.text = ""
    end
end

function ReturnInviteReturnerView:OnEnter(id)
    ReturnInviteReturnerView.super.OnEnter(self)
    self:RefreshTaskState()
    local activityId = self.subViewData and self.subViewData.ActivityId or id
    ReturnActivityProxy.Instance:CallInviteInfo(activityId)
end

function ReturnInviteReturnerView:OnExit()
    ReturnInviteReturnerView.super.OnExit(self)
    TimeTickManager.Me():ClearTick(self, 1)
end
