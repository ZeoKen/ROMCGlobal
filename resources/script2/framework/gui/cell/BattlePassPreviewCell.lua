-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/BattlePassPreviewCell.txt

BattlePassPreviewCell = class("BattlePassPreviewCell", BaseCell)

function BattlePassPreviewCell:Init()
    BattlePassPreviewCell.super.Init(self)
    self:FindObjs()
end

function BattlePassPreviewCell:FindObjs()
    self.title = self:FindComponent("title", UILabel)
    self.container = self:FindComponent("container", UIGrid)
    self.itemlist = UIGridListCtrl.new(self.container, BagItemCell, "BagItemCell")
    self.itemlist:AddEventListener(MouseEvent.MouseClick,
        function(owner, cell)
            self:PassEvent(MouseEvent.MouseClick, cell)
        end,
        self)
    self.toggleBg = self:FindGO("togglebg")
    self.toggleButton = self:FindGO("toggle")
    self:AddClickEvent(self.toggleButton,
        function()
            self:ToggleShow()
        end)
end

function BattlePassPreviewCell:SetData(data)
    self.data = data
    if data == 0 then
        self.toggleLines = 1
        self.sdata = {
            Name = ZhString.ServantBattlePassView_text5,
            NormalLevel = BattlePassProxy.Instance.maxBpLevel
        }
    else
        self.toggleLines = 2
        self.sdata = BattlePassProxy.Instance.UpgradeDepositItem[data]
    end
    self.title.text = string.format(ZhString.ServantBattlePassView_text6, self.sdata.Name)
    self.toggleShow = nil
    self:ToggleShow(false)
end

function BattlePassPreviewCell:ToggleShow(show)
    if show then
        self.toggleShow = show
    end
    if self.toggleShow then
        self.toggleShow = false
        self.toggleButton.transform.localPosition = LuaGeometry.GetTempVector3(0, -63, 0)
        self.toggleButton.transform.localScale = LuaGeometry.GetTempVector3(1, 1, 1)
    else
        self.toggleShow = true
        self.toggleButton.transform.localPosition = LuaGeometry.GetTempVector3(0, -61, 0)
        self.toggleButton.transform.localScale = LuaGeometry.GetTempVector3(1, -1, 1)
    end
    if not self.rewards then
        local rewardTab = {}
        local condLevel = nil
        if self.sdata.NormalLevel and 0 < self.sdata.NormalLevel then
            if self.sdata.Condition then
                local NormalLevel = self.sdata.Condition.NormalLevel
                condLevel = NormalLevel or 0
            else
                condLevel = 0
            end
            local re1, re2 = BattlePassProxy.Instance:GetRewardInfoByLevelRange(BitUtil.setbit(0, 1),
                condLevel + 1, self.sdata.NormalLevel, false, true)
            rewardTab = BattlePassProxy.MergeRewardInfoTable(rewardTab, re2)
        end
        if self.sdata.AdvLevel and 0 < self.sdata.AdvLevel then
            if self.sdata.Condition then
                local AdvLevel = self.sdata.Condition.AdvLevel
                condLevel = AdvLevel or 0
            else
                condLevel = 0
            end
            local re1, re2 = BattlePassProxy.Instance:GetRewardInfoByLevelRange(BitUtil.setbit(0, 2),
                condLevel + 1, self.sdata.AdvLevel, false, true)
            rewardTab = BattlePassProxy.MergeRewardInfoTable(rewardTab, re2)
        end
        if self.sdata.SuLevel and 0 < self.sdata.SuLevel then
            if self.sdata.Condition then
                local SuLevel = self.sdata.Condition.SuLevel
                condLevel = SuLevel or 0
            else
                condLevel = 0
            end
            local re1, re2 = BattlePassProxy.Instance:GetRewardInfoByLevelRange(BitUtil.setbit(0, 3),
                condLevel + 1, self.sdata.SuLevel, false, true)
            rewardTab = BattlePassProxy.MergeRewardInfoTable(rewardTab, re2)
        end
        self.rewards = BattlePassProxy.GetSortedItemListByRewardInfoTable(rewardTab)
    end
    local num = self.container.maxPerLine * self.toggleLines
    local lines = self.toggleLines
    if self.toggleShow or not (num < #self.rewards) then
        self.itemlist:ResetDatas(self.rewards)
        lines = math.ceil(#self.rewards / self.container.maxPerLine)
    else
        local rewards = {}
        for i = 1, num do
            rewards[i] = self.rewards[i]
        end
        self.itemlist:ResetDatas(rewards)
    end
    self.toggleBg.transform.localPosition = LuaGeometry.GetTempVector3(0, -98 * (lines - 1), 0)
    self:PassEvent(BattlePassEvent.PreviewToggleShow, self)
end
