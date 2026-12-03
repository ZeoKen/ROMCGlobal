-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteReturnerTaskView.txt

ReturnInviteReturnerTaskView = class("ReturnInviteReturnerTaskView", SubView)
autoImport("ReturnInviteReturnerTaskCell")
local viewPath = ResourcePathHelper.UIView("ReturnInviteReturnerTaskView")
local BG_TEXTURE = "10th_yaoyue_shilianbg"
local TASK_TYPE_DAILY = 1

function ReturnInviteReturnerTaskView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddMapEvts()
end

function ReturnInviteReturnerTaskView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container.taskPageObj, true)
    obj.name = "ReturnInviteReturnerTaskView"
    self.gameObject = self:FindGO("ReturnInviteReturnerTaskView")
end

function ReturnInviteReturnerTaskView:FindObjs()
    self.taskScrollView = self:FindGO("TaskScrollView", self.gameObject):GetComponent(UIScrollView)
    self.taskGrid = self:FindGO("TaskGrid", self.gameObject):GetComponent(UIGrid)
    self.taskGridCtrl = UIGridListCtrl.new(self.taskGrid, ReturnInviteReturnerTaskCell,
        "ReturnInviteReturnerTaskCell")
    self.taskGridCtrl:AddEventListener(ReturnActivityEvent.ClickGoBtn, self.ClickGoTo, self)
    self.taskGridCtrl:AddEventListener(ReturnActivityEvent.ClickTaskReward,
        self.HandleClickTaskReward, self)
    self.refreshTipLabel = self:FindGO("RefreshTip", self.gameObject):GetComponent(UILabel)
    local bg = self:FindGO("bgTexture", self.gameObject)
    if bg then
        self.bgTexture = bg:GetComponent(UITexture)
        PictureManager.Instance:SetReturnInviteTexture(BG_TEXTURE, self.bgTexture)
    end
    self.tipData = { funcConfig = {} }
end

function ReturnInviteReturnerTaskView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
end

function ReturnInviteReturnerTaskView:SetType(taskType)
    self.taskType = taskType
    self:Refresh()
end

function ReturnInviteReturnerTaskView:Refresh()
    if not self.taskType then
        return
    end
    local quests = ReturnActivityProxy.Instance:GetInviteTaskInfo()
    local list = {}
    for _, quest in pairs(quests) do
        if quest.type == self.taskType then
            table.insert(list, quest)
        end
    end
    table.sort(list,
        function(l, r)
            if l.awarded == r.awarded then
                if l.finish == r.finish then
                    return l.id < r.id
                else
                    return l.finish == true
                end
            else
                return l.awarded == false
            end
        end)
    self.taskGridCtrl:ResetDatas(list)
    self.taskScrollView:ResetPosition()
    self:RefreshLeftTimeTick()
end

function ReturnInviteReturnerTaskView:RefreshLeftTimeTick()
    TimeTickManager.Me():ClearTick(self)
    if ReturnActivityProxy.Instance:IsInviteTaskEnded() then
        self.refreshTipLabel.text = ""
        return
    end
    local isDaily = self.taskType == TASK_TYPE_DAILY
    local endTime = ReturnActivityProxy.Instance:GetInviteTaskEndTime()
        or ReturnActivityProxy.Instance:GetCurrentActivityEndTime()
    local nextTime = nil
    if isDaily then
        nextTime = ClientTimeUtil.GetNextDailyRefreshTime()
    else
        local inviteWeekRefreshTime = ReturnActivityProxy.Instance:GetInviteWeekRefreshTime()
        nextTime = inviteWeekRefreshTime or ClientTimeUtil.GetWeeklyRefreshTime()
    end
    if endTime and endTime <= nextTime then
        nextTime = endTime
    end
    self.endTime = endTime
    self.nextRefreshTime = nextTime
    local Me = TimeTickManager.Me()
    Me:CreateTick(0, 1000, self.UpdateLeftTime, self, isDaily and 2 or 3)
    self:UpdateLeftTime()
end

function ReturnInviteReturnerTaskView:UpdateLeftTime()
    if ReturnActivityProxy.Instance:IsInviteTaskEnded() then
        TimeTickManager.Me():ClearTick(self)
        self.refreshTipLabel.text = ""
        return
    end
    if not self.nextRefreshTime then
        return
    end
    local leftDay, leftHour, leftMin, leftSec = ClientTimeUtil.GetFormatRefreshTimeStr(self.nextRefreshTime)
    local isDaily = self.taskType == TASK_TYPE_DAILY
    local isEnd = self.nextRefreshTime == self.endTime
    local strFormat = nil
    if isDaily then
        strFormat = isEnd and ZhString.ReturnActivityPanel_DailyTaskEnd
            or ZhString.ReturnActivityPanel_DailyTaskRefresh
        self.refreshTipLabel.text = string.format(strFormat, leftHour, leftMin)
    else
        if isEnd then
            strFormat = leftDay <= 0 and ZhString.ReturnActivityPanel_WeeklyTaskEndHourMin
                or ZhString.ReturnActivityPanel_WeeklyTaskEndDayHour
        else
            strFormat = leftDay <= 0 and ZhString.ReturnActivityPanel_WeeklyTaskRefreshHourMin
                or ZhString.ReturnActivityPanel_WeeklyTaskRefreshDayHour
        end
        if 0 < leftDay then
            self.refreshTipLabel.text = string.format(strFormat, leftDay, leftHour)
        else
            self.refreshTipLabel.text = string.format(strFormat, leftHour, leftMin)
        end
    end
    if leftHour <= 0 and leftMin <= 0 and leftSec <= 0 then
        TimeTickManager.Me():ClearTick(self)
        self.taskGridCtrl:RemoveAll()
        ReturnActivityProxy.Instance:CallInviteInfo()
    end
end

function ReturnInviteReturnerTaskView:ClickGoTo(cellCtrl)
    if cellCtrl and cellCtrl.config and cellCtrl.config.Goto then
        FuncShortCutFunc.Me():CallByID(cellCtrl.config.Goto.id, cellCtrl.config.Goto.Params)
    end
end

function ReturnInviteReturnerTaskView:HandleClickTaskReward(cellCtrl)
    local itemCell = cellCtrl and cellCtrl.itemCell
    if itemCell and itemCell.data then
        self.tipData.itemdata = itemCell.data
        self:ShowItemTip(self.tipData, itemCell.icon, NGUIUtil.AnchorSide.Center, { -300, 0 })
    end
end

function ReturnInviteReturnerTaskView:OnExit()
    TimeTickManager.Me():ClearTick(self)
    if self.bgTexture then
        PictureManager.Instance:UnloadReturnInviteTexture(BG_TEXTURE, self.bgTexture)
        self.bgTexture = nil
    end
    ReturnInviteReturnerTaskView.super.OnExit(self)
end
