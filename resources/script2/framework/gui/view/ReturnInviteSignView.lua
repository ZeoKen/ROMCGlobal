-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteSignView.txt

ReturnInviteSignView = class("ReturnInviteSignView", BaseView)
ReturnInviteSignView.ViewType = UIViewType.PopUpLayer
autoImport("ReturnInviteSignCell")
local BG_TEXTURE = "10th_qiri_bg01"
local STATE_RECEIVED = 1
local STATE_CLAIMABLE = 2
local STATE_LOCKED = 3

function ReturnInviteSignView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
end

function ReturnInviteSignView:FindObjs()
    self.mask = self:FindGO("Mask")
    self.bgTexture = self:FindGO("Bg", self.gameObject):GetComponent(UITexture)
    PictureManager.Instance:SetReturnInviteTexture(BG_TEXTURE, self.bgTexture)
    self.signGrid = self:FindGO("SignGrid", self.gameObject):GetComponent(UIGrid)
    self.signGridCtrl = UIGridListCtrl.new(self.signGrid, ReturnInviteSignCell,
        "ReturnInviteSignCell")
    self.signGridCtrl:AddEventListener(ReturnInviteEvent.ClickSign, self.OnSignClick, self)
    local lastGo = self:FindGO("LastDaySignCell", self.gameObject)
    if lastGo then
        self.lastCell = ReturnInviteSignCell.new(lastGo)
        self.lastCell:AddEventListener(ReturnInviteEvent.ClickSign, self.OnSignClick, self)
    end
end

function ReturnInviteSignView:AddEvts()
    if self.mask then
        self:AddClickEvent(self.mask,
            function()
                self:CloseSelf()
            end)
    end
end

function ReturnInviteSignView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteAwardCmd, self.Refresh)
end

function ReturnInviteSignView:OnEnter()
    ReturnInviteSignView.super.OnEnter(self)
    self:Refresh()
end

function ReturnInviteSignView:OnExit()
    if self.bgTexture then
        PictureManager.Instance:UnloadReturnInviteTexture(BG_TEXTURE, self.bgTexture)
        self.bgTexture = nil
    end
    ReturnInviteSignView.super.OnExit(self)
end

function ReturnInviteSignView:BuildDayData(day, signDays, availableSignDays)
    local proxy = ReturnActivityProxy.Instance
    local state = STATE_LOCKED
    if day <= signDays then
        state = STATE_RECEIVED
    elseif day <= availableSignDays then
        state = STATE_CLAIMABLE
    end
    local tbl = { day = day, state = state }
    tbl.rewards = proxy:GetInviteRewardItems(proxy:GetInviteSignRewardId(day)) or {}
    return tbl
end

function ReturnInviteSignView:Refresh()
    local proxy = ReturnActivityProxy.Instance
    local totalDays = proxy:GetInviteSignTotalDays()
    local signDays = proxy.signDays or 0
    local availableSignDays = proxy.availableSignDays or 0
    if totalDays <= 0 then
        self.signGridCtrl:ResetDatas({})
        if self.lastCell then
            self.lastCell.gameObject:SetActive(false)
        end
        return
    end
    local list = {}
    for day = 1, totalDays - 1 do
        table.insert(list, self:BuildDayData(day, signDays, availableSignDays))
    end
    self.signGridCtrl:ResetDatas(list)
    if self.lastCell then
        self.lastCell.gameObject:SetActive(true)
        self.lastCell:SetData(self:BuildDayData(totalDays, signDays, availableSignDays))
    end
end

function ReturnInviteSignView:OnSignClick(cellCtrl)
    if cellCtrl and cellCtrl.claimable then
        ReturnActivityProxy.Instance:CallInviteSign()
    end
end
