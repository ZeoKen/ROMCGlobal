-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Team/TeamInfoOptionGoalPage.txt

TeamInfoOptionGoalPage = class("TeamInfoOptionGoalPage", SubView)
autoImport("TeamOptionGComCell")
TeamInfoOptionGoalPage.ChangeGoal = "TeamInfoOptionGoal_ChangeGoal"

function TeamInfoOptionGoalPage:Init()
    self.page = self:FindGO("TeamOptionGoalPage")
    self:InitUI()
end

function TeamInfoOptionGoalPage:InitUI()
    self.goalName = self:FindComponent("Target", UILabel)
    local table = self:FindComponent("TargetGrid", UITable)
    self.targetCtl = UIGridListCtrl.new(table, TeamOptionGComCell, "TeamOptionGComCell")
    self.targetCtl:AddEventListener(MouseEvent.MouseClick, self.ClickGoal, self)
    self:AddButtonEvent("CloseSelectTargetPage",
        function()
            self.page:SetActive(false)
        end)
end

function TeamInfoOptionGoalPage:ClickGoal(parama)
    local type = parama.type
    local nowCell = parama.ctl
    local data = parama.data
    if type ~= "father" or self.nowCell == nowCell then
        self.goalId = data.id
        self:PassEvent(TeamInfoOptionGoalPage.ChangeGoal, self.goalId)
        return
    end
    if not self.nowCell then
        self.nowCell = nowCell
        self.goalId = data.id
        self:PassEvent(TeamInfoOptionGoalPage.ChangeGoal, self.goalId)
        return
    end
    self.nowCell:SetChoose(false)
    if self.nowCell.tweenDir then
        self.nowCell:PlayTween(false)
    end
    self.nowCell = nowCell
    self.goalId = data.id
    self:PassEvent(TeamInfoOptionGoalPage.ChangeGoal, self.goalId)
end

function TeamInfoOptionGoalPage:Show()
    self.page:SetActive(true)
    self:UpdataGoalInfo()
    self:InitChoose()
end

function TeamInfoOptionGoalPage:Hide()
    if self.page.activeSelf then
        self.page:SetActive(false)
        self.nowCell = nil
        local goalId = self.goalId
        self:PassEvent(TeamInfoOptionGoalPage.ChangeGoal, goalId)
        self.goalId = nil
        self.targetCtl:RemoveAll()
        return
    else
        return
    end
end

function TeamInfoOptionGoalPage:InitChoose()
    local nowId = TeamProxy.Instance.myTeam.type
    local cells = self.targetCtl:GetCells()
    for k, v in pairs(cells) do
        if v:InitChoose(nowId) then
            break
        end
    end
end

function TeamInfoOptionGoalPage:UpdataGoalInfo()
    local goals = TeamProxy.Instance:GetTeamGoals()
    self.targetCtl:ResetDatas(goals)
end
