-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RecallActivityBattlePassView.txt

autoImport("ActivityBattlePassView")
autoImport("RecallActivityBattlePassBuyLevelCell")
autoImport("RecallActivityBattlePassBasicLevelRewardCell")
autoImport("RecallActivityBattlePassNextLevelRewardCell")
autoImport("RecallActivityBattlePassTaskCell")
RecallActivityBattlePassView = class("RecallActivityBattlePassView", ActivityBattlePassView)

function RecallActivityBattlePassView:Init()
    self:InitData()
    self:CheckIsBasic()
    self:LoadPrefab(Prefab_Path)
    self:FindObjs()
    self:AddEvts()
    self.tipData = {}
    self.tipData.funcConfig = {}
end

function RecallActivityBattlePassView:InitData()
    self.curIndex = RecallActivityBattlePassProxy.Instance:GetCurIndex()
    self.curConfigIndex = RecallActivityBattlePassProxy.Instance:GetCurConfigIndex()
    self.isTaskState = false
end

function RecallActivityBattlePassView:CheckIsBasic()
    self.isBasic = false
    local levelConfig = self:GetLevelConfig(1)
    if not levelConfig then
        return
    end
    self.isBasic = not levelConfig.AdvanceReward or levelConfig.AdvanceReward == _EmptyTable
end

function RecallActivityBattlePassView:FindObjs()
    local helpBtn = self:FindGO("helpBtn")
    self:RegistShowGeneralHelpByHelpID(500004, helpBtn)
    self.titleLabel = self:FindComponent("title", UILabel)
    self.levelLabel = self:FindComponent("level", UILabel)
    self.expProgressBar = self:FindComponent("progressBar", UIProgressBar)
    self.expLabel = self:FindComponent("exp", UILabel, self.expProgressBar.gameObject)
    self.remainTimeLabel = self:FindComponent("remainTime", UILabel)
    self.taskBtn = self:FindGO("taskBtn")
    self:AddClickEvent(self.taskBtn,
        function()
            self:OnTaskBtnClick()
        end)
    self.taskBtnSelect = self:FindGO("select", self.taskBtn)
    self.taskBtnIcon = self:FindGO("icon", self.taskBtn)
    self.taskBtnIcon_Back = self:FindGO("icon_back", self.taskBtn)
    local buyLevelBtn = self:FindGO("buylevelbtn")
    self:AddClickEvent(buyLevelBtn,
        function()
            self:OnBuyLevelBtnClick()
        end)
    buyLevelBtn:SetActive(not self.isBasic)
    self.rewardPanel = self:FindGO("reward")
    self.upgradeBtn = self:FindGO("upgradeBtn", self.rewardPanel)
    self:AddClickEvent(self.upgradeBtn,
        function()
            self:OnUpgradeBtnClick()
        end)
    self.cost = self:FindGO("cost")
    self.costLabel = self:FindComponent("num", UILabel, self.cost)
    local gameConfig = GameConfig.RecallActivityBattlePass[self.curConfigIndex]
    if gameConfig then
        local depositID = gameConfig.DepositId
        local depositConfig = Table_Deposit[depositID]
        if depositConfig then
            self.costLabel.text = depositConfig.priceStr
                or depositConfig.CurrencyType .. " "
                    .. FunctionNewRecharge.FormatMilComma(depositConfig.Rmb)
        end
    end
    self.receiveAllBtn = self:FindGO("onekeyBtn", self.rewardPanel)
    self:AddClickEvent(self.receiveAllBtn,
        function()
            self:OnReceiveAllBtnClick()
        end)
    self.receiveAllDisableBtn = self:FindGO("onekeyBtnGray", self.rewardPanel)
    self.rewardScrollView = self:FindComponent("LevelRewardScrollview", UIScrollView)

    function self.rewardScrollView.onDragStarted()
        self:OnScrollStart()
    end

    function self.rewardScrollView.onStoppedMoving()
        self:OnScrollStop()
    end

    local cellName = self.isBasic and "ActivityBattlePassBasicLevelRewardCell"
        or "ActivityBattlePassLevelRewardCell"
    local className = self.isBasic and RecallActivityBattlePassBasicLevelRewardCell
        or RecallActivityBattlePassLevelRewardCell
    local wrapCfg = {
        wrapObj = self:FindGO("LevelRewardGrid"),
        pfbNum = 9,
        cellName = cellName,
        control = className,
        dir = 2,
        disableDragIfFit = true
    }
    self.itemWrapHelper = WrapCellHelper.new(wrapCfg)
    self.itemWrapHelper:AddEventListener(UICellEvent.OnCellClicked, self.HandleBuyCell, self)
    self.levelRewardHolder = self:FindGO("bigLevelRewardHolder")
    local nextLevelCellName = self.isBasic and "ActivityBattlePassBasicNextLevelRewardCell"
        or "ActivityBattlePassNextLevelRewardCell"
    local nextLevelCellClass = self.isBasic and RecallActivityBattlePassBasicLevelRewardCell
        or RecallActivityBattlePassNextLevelRewardCell
    local go = self:LoadCellPfb(nextLevelCellName, self.levelRewardHolder)
    self.nextLevelRewardCell = nextLevelCellClass.new(go)
    local box = go:GetComponent(BoxCollider)
    if box then
        box.enabled = false
    end
    self.taskPanel = self:FindGO("task")
    self.taskScrollView = self:FindGO("LevelTaskScrollview")
    local taskGrid = self:FindComponent("LevelTaskGrid", UIGrid)
    self.taskListCtrl = UIGridListCtrl.new(taskGrid, RecallActivityBattlePassTaskCell,
        "RecallActivityBattlePassTaskCell")
    self.taskListCtrl:AddEventListener(MouseEvent.MouseClick, self.HandleGotoBtnClick, self)
    self.levelRewardBg = self:FindComponent("BG", UIMultiSprite)
    self.levelRewardBg.CurrentState = self.isBasic and 1 or 0
    self.activityIndexLabel = self:FindComponent("ActivityIndex", UILabel)
end

function RecallActivityBattlePassView:AddEvts()
    self:AddDispatcherEvt(ServiceEvent.RecallCCmdBattlePassQueryInfoRecallCmd, self.RefreshPanel)
    self:AddDispatcherEvt(ServiceEvent.UserEventChargeNtfUserEvent, self.OnReceivePurchaseSuccess)
end

function RecallActivityBattlePassView:OnEnter()
    ActivityBattlePassView.super.OnEnter(self)
    self:RefreshPanel()
end

function RecallActivityBattlePassView:SetExpPanel()
    RecallActivityBattlePassView.super.SetExpPanel(self)
    local activityIndex = RecallActivityBattlePassProxy.Instance:GetCurIndex()
    local totalCount = RecallInfoProxy.Instance:GetTotalBatchCount()
    self.activityIndexLabel.text = string.format(ZhString.RecallIntegration_BatchNumber,
        activityIndex, totalCount)
end

function RecallActivityBattlePassView:SetTaskTitle()
    local gameConfig = GameConfig.RecallActivityBattlePass[self.curConfigIndex]
    if not gameConfig then
        return
    end
    self.titleLabel.text = self.isTaskState and gameConfig.TaskTitle or gameConfig.Title
end

function RecallActivityBattlePassView:SetTaskPanel()
    local tasks = RecallActivityBattlePassProxy.Instance:GetTaskList()
    self.taskListCtrl:ResetDatas(tasks)
end

function RecallActivityBattlePassView:OnUpgradeBtnClick()
    local config = GameConfig.RecallActivityBattlePass[self.curConfigIndex]
    local depositID = config and config.DepositId
    if not depositID then
        return
    end
    do
        local info = NewRechargeProxy.Ins:GenerateDepositGoodsInfo(depositID)
        if not info then
            redlog("no deposit info, depositID:", depositID)
            return
        end

        local function doPurchase()
            self:PurchaseDeposit(info, 1)
        end

        if BranchMgr.IsJapan() or BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
            self:InvokeRecallBPDepositConfirmPanel(info, doPurchase)
        else
            doPurchase()
        end
    end
end

function RecallActivityBattlePassView:GetCurrentDepositId()
    local config = GameConfig.RecallActivityBattlePass[self.curConfigIndex]
    return config and config.DepositId
end

function RecallActivityBattlePassView:PurchaseDeposit(info, count)
    local productConf = info and info.productConf
    self.depositId = productConf and productConf.id
    self.productId = productConf and productConf.ProductID
    return RecallActivityBattlePassView.super.PurchaseDeposit(self, info, count)
end

function RecallActivityBattlePassView:OnReceivePurchaseSuccess(message)
    local dataId = message and message.dataid
    local depositId = self.depositId or self:GetCurrentDepositId()
    if dataId ~= depositId then
        return
    end
    do
        local productId = self.productId
        if not productId and depositId then
            local productConf = Table_Deposit[depositId]
            productId = productConf and productConf.ProductID
        end
        if productId then
            PurchaseDeltaTimeLimit.Instance():End(productId)
        end
        self:DelayRefreshBattlePassInfo()
    end
end

function RecallActivityBattlePassView:DelayRefreshBattlePassInfo()
    if not TimeTickManager or not TimeTickManager.Me then
        ServiceRecallCCmdProxy.Instance:CallBattlePassQueryInfoRecallCmd({})
        return
    end
    TimeTickManager.Me():ClearTick(self, 991235)
    TimeTickManager.Me():CreateOnceDelayTick(500,
        function()
            ServiceRecallCCmdProxy.Instance:CallBattlePassQueryInfoRecallCmd({})
        end,
        self, 991235)
end

function RecallActivityBattlePassView:InvokeRecallBPDepositConfirmPanel(depositInfo, cb)
    local productConf = depositInfo and depositInfo.productConf
    local productID = productConf and productConf.ProductID
    if not productID then
        return
    end
    do
        local productName = OverSea.LangManager.Instance():GetLangByKey(Table_Item[productConf.ItemId].NameZh)
        local productPrice = productConf.Rmb
        local productCount = productConf.Count
        local currencyType = productConf.CurrencyType
        local productDesc = OverSea.LangManager.Instance():GetLangByKey(Table_Deposit[productConf.id].Desc)
        local productD = " [0075BCFF]" .. productCount .. "[-] " .. productName
        if BranchMgr.IsKorea() or BranchMgr.IsNOKR() then
            productD = " [0075BCFF]" .. productDesc .. "[-] "
        end
        OverseaHostHelper:FeedXDConfirm(string.format("[262626FF]" .. ZhString.ShopConfirmTitle
                    .. "[-]",
                productD, currencyType, FunctionNewRecharge.FormatMilComma(productPrice)),
            ZhString.ShopConfirmDes, productName, productPrice,
            function()
                if cb then
                    cb()
                end
            end)
    end
end

function RecallActivityBattlePassView:OnReceiveAllBtnClick()
    self:CallBPTargetRewardCmd()
end

function RecallActivityBattlePassView:OnBuyLevelBtnClick()
    if self:GetCurBPLevel() >= self:GetMaxBPLevel() then
        MsgManager.FloatMsg("", ZhString.RecallActivityBattlePass_ReachMax)
        return
    end
    if not self.buylevelCell then
        local go = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell("ActivityBattlePassBuyLevelCell"))
        go.transform:SetParent(self.gameObject.transform, false)
        self.buylevelCell = RecallActivityBattlePassBuyLevelCell.new(go)
    end
    self.buylevelCell.gameObject:SetActive(true)
    self.buylevelCell:SetData()
end

function RecallActivityBattlePassView:HandleGotoBtnClick(cellCtrl)
    local staticData = Table_UserRecall_BattlePassTask[cellCtrl.data.id]
    if not staticData then
        return
    end
    local go = staticData.Goto
    if not go or not (0 < #go) then
        return
    end
    if 1 < #go then
        self:sendNotification(UIEvent.JumpPanel,
            {
                view = PanelConfig.ShortCutOptionPopUp,
                viewdata = { data = go, gotomode = go, functiontype = 1, alignIndex = true }
            })
    else
        FuncShortCutFunc.Me():CallByID(go[1])
    end
    if self.container then
        self.container:CloseSelf()
    end
end

function RecallActivityBattlePassView:CallBPTargetRewardCmd()
    ServiceRecallCCmdProxy.Instance:CallGetAllBattlePassRewardRecallCmd()
end

function RecallActivityBattlePassView:GetLevelConfig(level)
    return RecallActivityBattlePassProxy.Instance:LevelConfig(self.curConfigIndex, level)
end

function RecallActivityBattlePassView:GetCurBPLevel()
    return RecallActivityBattlePassProxy.Instance:GetCurBPLevel()
end

function RecallActivityBattlePassView:GetMaxBPLevel()
    return RecallActivityBattlePassProxy.Instance:GetMaxBPLevel()
end

function RecallActivityBattlePassView:GetCurExp()
    return RecallActivityBattlePassProxy.Instance:GetCurExp()
end

function RecallActivityBattlePassView:GetEndTime()
    return RecallActivityBattlePassProxy.Instance:GetEndTime()
end

function RecallActivityBattlePassView:GetIsPro()
    return RecallActivityBattlePassProxy.Instance:GetIsPro()
end

function RecallActivityBattlePassView:GetIsHaveAvailableReward()
    return RecallActivityBattlePassProxy.Instance:IsHaveAvailableReward()
end

function RecallActivityBattlePassView:GetNextImportantLv(maxShowLv)
    return RecallActivityBattlePassProxy.Instance:GetNextImportantLv(maxShowLv)
end
