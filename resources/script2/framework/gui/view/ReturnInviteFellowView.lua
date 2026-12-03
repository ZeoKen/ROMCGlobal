-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteFellowView.txt

ReturnInviteFellowView = class("ReturnInviteFellowView", SubView)
autoImport("ReturnInviteFellowCell")
local viewPath = ResourcePathHelper.UIView("ReturnInviteFellowView")

function ReturnInviteFellowView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
    self:InitShow()
end

function ReturnInviteFellowView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container.fellowPageObj, true)
    obj.name = "ReturnInviteFellowView"
    self.gameObject = self:FindGO("ReturnInviteFellowView")
end

function ReturnInviteFellowView:FindObjs()
    self.headerTiers = {}
    for i = 1, 4 do
        local go = self:FindGO("HeaderTier" .. i)
        self.headerTiers[i] = go and go:GetComponent(UILabel) or nil
    end
    self.listScrollView = self:FindGO("FellowScrollView", self.gameObject):GetComponent(UIScrollView)
    self.listGrid = self:FindGO("FellowGrid", self.gameObject):GetComponent(UIGrid)
    self.listCtrl = UIGridListCtrl.new(self.listGrid, ReturnInviteFellowCell,
        "ReturnInviteFellowCell")
    self.listCtrl:AddEventListener(ReturnInviteEvent.ClickFellowAward, self.HandleClickAward, self)
    local bg = self:FindGO("bgTexture", self.gameObject)
    if bg then
        ReturnActivityProxy.Instance:ApplyInviteBg("FellowBg", bg:GetComponent(UITexture),
            "10th_yaoyue_tongxingbg")
    end
end

function ReturnInviteFellowView:AddEvts()

end

function ReturnInviteFellowView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteAwardCmd, self.OnAwardRet)
end

function ReturnInviteFellowView:OnAwardRet(note)
    local data = note and note.body
    if not data or not data.success then
        MsgManager.FloatMsg(nil, ZhString.ReturnInvite_Fellow_ClaimFailed)
    end
    ReturnActivityProxy.Instance:CallInviteInfo()
end

function ReturnInviteFellowView:InitShow()
    self:Refresh()
end

function ReturnInviteFellowView:Refresh()
    local proxy = ReturnActivityProxy.Instance
    local bound = proxy:GetInviteBindList()
    local list = {}
    for i = 1, ReturnActivityProxy.INVITE_BIND_MAX do
        local info = bound[i]
        if info then
            info.invited = true
            list[i] = info
        else
            list[i] = { invited = false }
        end
    end
    self.listCtrl:ResetDatas(list)
    self.listScrollView:ResetPosition()
    local tiers = proxy:GetCompanionRewardTiers()
    for i = 1, 4 do
        if self.headerTiers[i] then
            local headerTier = self.headerTiers[i]
            headerTier.text = tiers[i] and tostring(tiers[i]) or ""
        end
    end
end

function ReturnInviteFellowView:HandleClickAward(cellCtrl)
    if cellCtrl and cellCtrl.data then
        ReturnActivityProxy.Instance:CallInviteCompanionAward(cellCtrl.data.accid)
    end
end
