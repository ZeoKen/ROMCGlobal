-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteTaskView.txt

ReturnInviteTaskView = class("ReturnInviteTaskView", SubView)
autoImport("ReturnInviteTaskCell")
local viewPath = ResourcePathHelper.UIView("ReturnInviteTaskView")

function ReturnInviteTaskView:Init()
    self:LoadSubView()
    self:FindObjs()
    self:AddEvts()
    self:AddMapEvts()
    self:InitShow()
end

function ReturnInviteTaskView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container.taskPageObj, true)
    obj.name = "ReturnInviteTaskView"
    self.gameObject = self:FindGO("ReturnInviteTaskView")
end

function ReturnInviteTaskView:FindObjs()
    self.taskScrollView = self:FindGO("TaskScrollView", self.gameObject):GetComponent(UIScrollView)
    self.taskGrid = self:FindGO("TaskGrid", self.gameObject):GetComponent(UIGrid)
    self.taskGridCtrl = UIGridListCtrl.new(self.taskGrid, ReturnInviteTaskCell,
        "ReturnInviteTaskCell")
    self.taskGridCtrl:AddEventListener(ReturnActivityEvent.ClickGoBtn, self.ClickGoTo, self)
    local bg = self:FindGO("bgTexture", self.gameObject)
    if bg then
        ReturnActivityProxy.Instance:ApplyInviteBg("TaskBg", bg:GetComponent(UITexture),
            "10th_yaoyue_bg")
    end
end

function ReturnInviteTaskView:AddEvts()

end

function ReturnInviteTaskView:AddMapEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.Refresh)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnShareAwardCmd, self.Refresh)
end

function ReturnInviteTaskView:InitShow()
    self:RefreshTasks()
end

function ReturnInviteTaskView:Refresh()
    self:RefreshTasks()
end

function ReturnInviteTaskView:RefreshTasks()
    local quests = ReturnActivityProxy.Instance:GetInviteTaskInfo()
    local list = {}
    for _, v in pairs(quests) do
        if v.isInviter then
            table.insert(list, v)
        end
    end
    table.sort(list,
        function(l, r)
            return l.id < r.id
        end)
    self.taskGridCtrl:ResetDatas(list)
    self.taskScrollView:ResetPosition()
end

function ReturnInviteTaskView:ClickGoTo(cellCtrl)
    if cellCtrl and cellCtrl.config and cellCtrl.config.Goto then
        FuncShortCutFunc.Me():CallByID(cellCtrl.config.Goto.id, cellCtrl.config.Goto.Params)
    end
end
