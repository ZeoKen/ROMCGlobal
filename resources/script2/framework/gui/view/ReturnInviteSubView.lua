-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteSubView.txt

autoImport("ReturnInviteContainerView")
ReturnInviteSubView = class("ReturnInviteSubView", ReturnInviteContainerView)
autoImport("ReturnInviteTaskView")
autoImport("ReturnInviteFellowView")
autoImport("ReturnInviteShopView")
local viewPath = ResourcePathHelper.UIView("ReturnInviteSubView")
local SELECTED_LABEL_COLOR = Color(0.23529411764705882, 0.47843137254901963, 0.8980392156862745)
local SELECTED_ICON_COLOR = Color(0.996078431372549, 0.8352941176470589, 0.4627450980392157)

function ReturnInviteSubView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
    self:InitDatas()
    self:InitShow()
end

function ReturnInviteSubView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container, true)
    obj.name = "ReturnInviteSubView"
    self.gameObject = self:FindGO("ReturnInviteSubView")
end

function ReturnInviteSubView:FindObjs()
    self.inviteCodeLabel = self:FindGO("InviteCodeLabel"):GetComponent(UILabel)
    self.inviteCountLabel = self:FindGO("InviteCountLabel"):GetComponent(UILabel)
    self.copyBtn = self:FindGO("CopyBtn")
    self.shareBtn = self:FindGO("ShareBtn")
    self.taskPageObj = self:FindGO("TaskPage")
    self.fellowPageObj = self:FindGO("FellowPage")
    self.shopPageObj = self:FindGO("ShopPage")
    self.taskPageTog = self:FindGO("taskPageTog")
    self.fellowPageTog = self:FindGO("fellowPageTog")
    self.shopPageTog = self:FindGO("shopPageTog")
    self.taskRedDot = self:FindGO("RedDot", self.taskPageTog)
    self.fellowRedDot = self:FindGO("RedDot", self.fellowPageTog)
    self.viewMap = self.viewMap or {}
    self.taskPage = ReturnInviteTaskView.new(self, nil, nil)
    self.viewMap.ReturnInviteTaskView = self.taskPage
    self.fellowPage = ReturnInviteFellowView.new(self, nil, nil)
    self.viewMap.ReturnInviteFellowView = self.fellowPage
    self.shopPage = ReturnInviteShopView.new(self, nil, nil)
    self.viewMap.ReturnInviteShopView = self.shopPage
end

function ReturnInviteSubView:AddEvts()
    self:AddClickEvent(self.taskPageTog,
        function()
            self:SwitchTab(1)
        end)
    self:AddClickEvent(self.fellowPageTog,
        function()
            self:SwitchTab(2)
        end)
    self:AddClickEvent(self.shopPageTog,
        function()
            self:SwitchTab(3)
        end)
    self:AddClickEvent(self.copyBtn,
        function()
            ApplicationInfo.CopyToSystemClipboard(self.inviteCodeLabel.text)
            MsgManager.ShowMsgByID(40580)
        end)
    self:AddClickEvent(self.shareBtn,
        function()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.ReturnInviteShareView,
                    viewdata = { InviteCode = self.inviteCodeLabel.text }
                })
        end)
end

function ReturnInviteSubView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteAwardCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnShareAwardCmd, self.RefreshInviteBar)
end

function ReturnInviteSubView:InitDatas()
    self.currentTabIndex = 1
    self.togs = { self.taskPageTog, self.fellowPageTog, self.shopPageTog }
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

function ReturnInviteSubView:InitShow()
    self:SwitchTab(self.currentTabIndex)
    self:RefreshInviteBar()
    self:RefreshRedDots()
end

function ReturnInviteSubView:SwitchTab(index)
    self.currentTabIndex = index
    self.taskPageObj:SetActive(index == 1)
    self.fellowPageObj:SetActive(index == 2)
    self.shopPageObj:SetActive(index == 3)
    for i = 1, #self.togs do
        local tog = self.togs[i]
        if tog then
            tog:GetComponent(UIToggle).value = i == index
        end
        local tab = self.tabViews and self.tabViews[i]
        if tab then
            local selected = i == index
            if tab.check then
                tab.check:SetActive(selected)
            end
            if tab.label then
                local c = tab.labelColor
                tab.label.color = selected and SELECTED_LABEL_COLOR or Color(c[1], c[2], c[3], c[4])
            end
            if tab.icon then
                local c = tab.iconColor
                tab.icon.color = selected and SELECTED_ICON_COLOR or Color(c[1], c[2], c[3], c[4])
            end
        end
    end
end

function ReturnInviteSubView:RefreshInviteBar()
    local data = ReturnActivityProxy.Instance.userReturnInviteData
    self.inviteCodeLabel.text = data and data.code or ""
    local num = data and data.invitenum or 0
    self.inviteCountLabel.text = string.format(ZhString.ReturnInvite_InviteCount, num,
        ReturnActivityProxy.INVITE_BIND_MAX)
end

function ReturnInviteSubView:Refresh()
    self:RefreshInviteBar()
    self:RefreshRedDots()
    if self.currentTabIndex ~= 1 or not self.taskPage then
        if self.currentTabIndex == 2 and self.fellowPage then
            self.fellowPage:Refresh()
        end
    else
        self.taskPage:Refresh()
    end
end

function ReturnInviteSubView:RefreshRedDots()
    local proxy = ReturnActivityProxy.Instance
    if self.taskRedDot then
        self.taskRedDot:SetActive(proxy:HasClaimableInviteTask(true))
    end
    if self.fellowRedDot then
        self.fellowRedDot:SetActive(proxy:HasClaimableCompanionAward())
    end
end

function ReturnInviteSubView:OnEnter(id)
    ReturnInviteSubView.super.OnEnter(self)
    local activityId = self.subViewData and self.subViewData.ActivityId or id
    ReturnActivityProxy.Instance:CallInviteInfo(activityId)
end
