-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Guild/GuildAssembleRewardView.txt

autoImport("GuildAssembleRewardCell")
GuildAssembleRewardView = class("GuildAssembleRewardView", ContainerView)
GuildAssembleRewardView.ViewType = UIViewType.PopUpLayer
local timeFormat = "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)"

function GuildAssembleRewardView:Init()
    self.activityData = self.viewdata and self.viewdata.viewdata
    self:FindObjs()
    self:AddListenEvt(ServiceEvent.ActivityCmdGuildAssembleSyncCmd, self.RefreshPanel)
end

function GuildAssembleRewardView:FindObjs()
    self:AddButtonEvent("closeButton",
        function()
            self:CloseSelf()
        end)
    self:RegistShowGeneralHelpByHelpID(self.activityData.HelpID, self:FindGO("helpButton"))
    self.timeLabel = self:FindComponent("time", UILabel)
    local rewardGrid = self:FindComponent("Grid", UIGrid)
    self.rewardList = UIGridListCtrl.new(rewardGrid, GuildAssembleRewardCell,
        "GuildAssembleRewardCell")
    self.rewardList:AddEventListener(GuildEvent.GetAssembleReward, self.OnAssembleRewardReceive,
        self)
end

function GuildAssembleRewardView:OnEnter()
    self:RefreshPanel()
end

function GuildAssembleRewardView:OnExit()

end

function GuildAssembleRewardView:RefreshPanel()
    if not self.activityData then
        return
    end
    do
        local assembleId = self.activityData.AssembleId
        local config = GameConfig.Assemble and GameConfig.Assemble[assembleId]
        local _, sm, sd, sh, smin, _2, em, ed, eh, emin, timeStr
        if not config then
            _, sm, sd, sh, smin = self.activityData.AppearTime:match(timeFormat)
            _2, em, ed, eh, emin = self.activityData.FinishTime:match(timeFormat)
            timeStr = string.format(ZhString.CrowdfundingAct_ParticipateTime, sm, sd, sh, smin, em,
                ed, eh, emin)
            self.timeLabel.text = timeStr
            return
        end
        local datas = ReusableTable.CreateArray()
        for i = 1, #config.Reward do
            local data = {}
            data.id = i
            data.Amount = config.Reward[i].Amount
            data.RewardId = config.Reward[i].RewardId
            datas[#datas + 1] = data
        end
        self.rewardList:ResetDatas(datas)
        ReusableTable.DestroyAndClearArray(datas)
        _, sm, sd, sh, smin = self.activityData.AppearTime:match(timeFormat)
        _2, em, ed, eh, emin = self.activityData.FinishTime:match(timeFormat)
        timeStr = string.format(ZhString.CrowdfundingAct_ParticipateTime, sm, sd, sh, smin, em, ed,
            eh, emin)
        self.timeLabel.text = timeStr
    end
end

function GuildAssembleRewardView:OnAssembleRewardReceive(cellCtrl)
    if cellCtrl and cellCtrl.data then
        local id = cellCtrl.data.id
        ServiceActivityCmdProxy.Instance:CallGuildAssembleAwardCmd(id)
    end
end
