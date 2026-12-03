-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RaidEnterWaitView.txt

autoImport("ContainerView")
RaidEnterWaitView = class("RaidEnterWaitView", ContainerView)
RaidEnterWaitView.ViewType = UIViewType.PopUpLayer
autoImport("CarrierWaitListCell")
local evts = {}

function RaidEnterWaitView.SetListenEvent(evtname, evt)
    evts[evtname] = evt
end

local startFunc = nil

function RaidEnterWaitView.SetStartFunc(func)
    startFunc = func
end

local cancelFunc = nil

function RaidEnterWaitView.SetCancelFunc(func)
    cancelFunc = func
end

local allApplyFunc, alwaysCheck = nil

function RaidEnterWaitView.SetAllApplyCall(func, _alwaysCheck)
    allApplyFunc = func
    alwaysCheck = _alwaysCheck
end

local preactive_start = nil

function RaidEnterWaitView.PreActiveButton_Start(b)
    preactive_start = b
end

local preactive_cancel = nil

function RaidEnterWaitView.PreActiveButton_Cancel(b)
    preactive_cancel = b
end

local preenable_start = nil

function RaidEnterWaitView.PreEnableButton_Start(b)
    preenable_start = b
end

local preenable_cancel = nil

function RaidEnterWaitView.PreEnableButton_Cancel(b)
    preenable_cancel = b
end

local showOfflineMembersInWaitList = nil

function RaidEnterWaitView:SetShowOfflineMembersInWaitList(b)
    showOfflineMembersInWaitList = b
end

local function ClearLocalParam()
    TableUtility.TableClear(evts)
    startFunc = nil
    cancelFunc = nil
    preactive_start = nil
    preactive_cancel = nil
    pregrey_start = nil
    pregrey_cancel = nil
    allApplyFunc = nil
    alwaysCheck = nil
    showOfflineMembersInWaitList = nil
end

function RaidEnterWaitView:Init()
    self.cache_value = {}
    self:InitView()
    self:MapEvent()
end

function RaidEnterWaitView:InitView()
    self.waitCell = self:LoadPreferb("cell/WaitCell", self.gameObject)
    self.waitCell.transform.localPosition = LuaGeometry.GetTempVector3(0, 0, 0)
    local waitGrid = self:FindGO("WaitList"):GetComponent(UIGrid)
    self.waitList = ListCtrl.new(waitGrid, CarrierWaitListCell, "CarrierWaitListCell")
    self.startBtn = self:FindGO("StartBtn")
    self.cancelBtn = self:FindGO("CancelBtn")
    self:AddClickEvent(self.startBtn,
        function(go)
            if startFunc then
                startFunc(self)
            end
            self:CloseSelf()
        end)
    self:AddClickEvent(self.cancelBtn,
        function(go)
            if cancelFunc then
                cancelFunc(self)
            end
            self:CloseSelf()
        end)
    self.buttonGrid = self:FindComponent("ButtonGrid", UIGrid)
end

function RaidEnterWaitView:PreUpdateButtons()
    if preactive_start ~= nil then
        self:ActiveButton_Start(preactive_start)
    end
    if preactive_cancel ~= nil then
        self:ActiveButton_Cancel(preactive_cancel)
    end
    if preenable_start ~= nil then
        self:EnableButton_Start(preenable_start)
    end
    if preenable_cancel ~= nil then
        self:EnableButton_Cancel(preenable_cancel)
    end
end

function RaidEnterWaitView:MapEvent()
    self:AddListenEvt(TeamEvent.MemberEnterTeam, self._HandleEnterMember)
    self:AddListenEvt(TeamEvent.MemberExitTeam, self._HandleExitMember)
    if evts == nil then
        return
    end
    for k, v in pairs(evts) do
        local function func(view_self, note)
            v(view_self, note)
        end

        self:AddListenEvt(k, func)
    end
end

function RaidEnterWaitView:_HandleEnterMember(note)
    local newMember = note.body
    if newMember then
        self:UpdateWaitList(newMember)
    end
end

function RaidEnterWaitView:_HandleExitMember()
    self:UpdateWaitList(nil)
end

function RaidEnterWaitView:UpdateWaitList(newMember)
    if self.__destroyed then
        redlog("error")
        return
    end
    local myTeam = TeamProxy.Instance.myTeam
    if myTeam == nil then
        return
    end
    local members = myTeam:GetPlayerMemberList(true, true)
    self.datas = {}
    local myid = Game.Myself.data.id
    local m = nil
    for i = 1, #members do
        m = members[i]
        local tdata = {}
        tdata.name = m.name
        if self.summoned_map and self.summoned_map[m.id] then
            tdata.summon = 1
        end
        if not m:IsOffline() or showOfflineMembersInWaitList then
            if m:IsOffline() then
                tdata.name = m.name .. "(" .. ZhString.TeamMemberCell_Offline .. ")"
                tdata.agree = false
            elseif self.cache_value[m.id] == nil then
                if myid == m.id then
                    tdata.agree = true
                elseif not newMember or newMember.id ~= m.id then
                    tdata.agree = nil
                else
                    tdata.agree = false
                    self:UpdateMemberEnterState(m.id, false)
                end
            else
                tdata.agree = self.cache_value[m.id]
            end
            table.insert(self.datas, tdata)
        end
    end
    self.waitList:ResetDatas(self.datas)
    self:CheckCallAllApplyFunc()
end

function RaidEnterWaitView:UpdateMemberEnterState(memberid, state)
    self.cache_value[memberid] = state
    self:CheckCallAllApplyFunc()
end

function RaidEnterWaitView:ActiveSummonedInfo(memberid)
    if self.summoned_map == nil then
        self.summoned_map = {}
    end
    self.summoned_map[memberid] = true
end

function RaidEnterWaitView:CheckCallAllApplyFunc()
    if allApplyFunc == nil then
        return
    end
    local myTeam = TeamProxy.Instance.myTeam
    if myTeam == nil then
        return
    end
    local members = myTeam:GetPlayerMemberList(true, true)
    local allApply = true
    local m = nil
    local myid = Game.Myself.data.id
    for i = 1, #members do
        m = members[i]
        if (not m:IsOffline() or showOfflineMembersInWaitList)
            and m.id ~= myid
            and self.cache_value[m.id] == nil then
            allApply = false
            break
        end
    end
    if not allApply then
        return
    end
    allApplyFunc(self)
    if not alwaysCheck then
        allApplyFunc = nil
    end
end

function RaidEnterWaitView:IsAllMembersAgreed()
    local myTeam = TeamProxy.Instance.myTeam
    if myTeam == nil then
        return
    end
    local members = myTeam:GetPlayerMemberList(true, true)
    local m = nil
    local myid = Game.Myself.data.id
    for i = 1, #members do
        m = members[i]
        if m.id == myid or (self.cache_value[m.id] == nil or self.cache_value[m.id]) ~= false then
            if not m:IsOffline() or not showOfflineMembersInWaitList then
                goto L0
            end
        end
        do
            return false
        end
        ::L0::
    end
    return true
end

function RaidEnterWaitView:OnEnter()
    RaidEnterWaitView.super.OnEnter(self)
    self:PreUpdateButtons()
    self:UpdateWaitList()
end

function RaidEnterWaitView:ActiveButton_Start(b)
    self.startBtn:SetActive(b)
    self.buttonGrid.repositionNow = true
end

function RaidEnterWaitView:ActiveButton_Cancel(b)
    self.cancelBtn:SetActive(b)
    self.buttonGrid.repositionNow = true
end

function RaidEnterWaitView:EnableButton_Start(b)
    if b then
        self:SetTextureWhite(self.startBtn, ColorUtil.ButtonLabelGreen)
    else
        self:SetTextureGrey(self.startBtn)
    end
    self.startBtn:GetComponent(BoxCollider).enabled = b
end

function RaidEnterWaitView:EnableButton_Cancel(b)
    if b then
        self:SetTextureWhite(self.cancelBtn, ColorUtil.NGUILabelBlueBlack)
    else
        self:SetTextureGrey(self.cancelBtn)
    end
    self.cancelBtn:GetComponent(BoxCollider).enabled = b
end

function RaidEnterWaitView:OnExit()
    RaidEnterWaitView.super.OnExit(self)
    TableUtility.TableClear(self.cache_value)
    ClearLocalParam()
end
