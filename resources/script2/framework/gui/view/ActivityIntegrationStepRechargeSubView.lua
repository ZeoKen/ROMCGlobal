-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivityIntegrationStepRechargeSubView.txt

autoImport("StepRechargeCell")
autoImport("ColliderItemCell")
autoImport("ActivityPaySignView")
ActivityIntegrationStepRechargeSubView = class("ActivityIntegrationStepRechargeSubView", SubView)
local Prefab_Path = ResourcePathHelper.UIView("ActivityIntegrationStepRechargeSubView")
local StageExpandTick = 1062
local StageExpandDuration = 300
local StageFadeDuration = 200
local BaseStageCount = 9
local StageItemsPerRow = 3
local StageRowHeight = 210
local StagePanelPadding = 10
local StageHiddenAlpha = 0.01
local StageGroupYStart = -314
local StageGroupYStep = 200

function ActivityIntegrationStepRechargeSubView:Init()
    if self.inited then
        return
    end
    local activityId = self.subViewData
    if not activityId then
        self.activityId = activityId
        self:LoadPrefab()
        self:FindObjs()
        self:AddEvents()
        self.inited = true
        return
    end
    self.activityId = self.subViewData.ActivityId or self.subViewData.activityId
    self:LoadPrefab()
    self:FindObjs()
    self:AddEvents()
    self.inited = true
end

function ActivityIntegrationStepRechargeSubView:LoadPrefab()
    local obj = self:LoadPreferb_ByFullPath(Prefab_Path, self.container, true)
    obj.name = "ActivityIntegrationStepRechargeSubView"
    self.gameObject = obj
end

function ActivityIntegrationStepRechargeSubView:FindObjs()
    self.titleLabel = self:FindComponent("TitleLabel", UILabel, self.gameObject)
    self.timeLabel = self:FindComponent("TimeLabel", UILabel, self.gameObject)
    self.descLabel = self:FindComponent("Desc", UILabel, self.gameObject)
    self.bgTex = self:FindComponent("BgTexture", UITexture, self.gameObject)
    self.panelGO = self:FindGO("Panel", self.gameObject)
    if self.panelGO then
        self.panelWidget = self.panelGO:GetComponent(UIWidget)
    end
    self.mainScrollView = self:FindComponent("MainScrollView", UIScrollView, self.gameObject)
    self.freePart = self:FindGO("FreePart", self.gameObject)
    self.getFreeBtn = self:FindGO("GetFreeBtn", self.gameObject)
    self.geted = self:FindGO("Geted", self.gameObject)
    local dayRewardIcon = self.freePart and self:FindComponent("Icon", UISprite, self.freePart)
    self.dayRewardIcon = dayRewardIcon
    local dayRewardLabel = self.freePart and self:FindComponent("ItemLabel", UILabel, self.freePart)
    self.dayRewardLabel = dayRewardLabel
    local dayRewardScrollView = self.freePart
        and self:FindComponent("Scroll View", UIScrollView, self.freePart)
    self.dayRewardScrollView = dayRewardScrollView
    local dayRewardGrid = self.freePart and self:FindComponent("Grid", UIGrid, self.freePart)
    if dayRewardGrid then
        self.dayRewardList = UIGridListCtrl.new(dayRewardGrid, ColliderItemCell, "ColliderItemCell")
        self.dayRewardList:AddEventListener(MouseEvent.MouseClick, self.HandleClickDayRewardCell,
            self)
        if self.dayRewardIcon then
            self.dayRewardIcon.gameObject:SetActive(false)
        end
        if self.dayRewardLabel then
            self.dayRewardLabel.gameObject:SetActive(false)
        end
    elseif self.dayRewardIcon then
        self:AddClickEvent(self.dayRewardIcon.gameObject,
            function()
                self:HandleClickDayRewardIcon()
            end)
    end
    if self.getFreeBtn then
        self:AddClickEvent(self.getFreeBtn,
            function()
                self:OnClickDayReward()
            end)
    end
    self.stageCells = {}
    self.stageGOs = {}
    self.stageWidgets = {}
    local holderCount = 0
    for i = 1, BaseStageCount do
        local go = self:FindGO(tostring(i), self.gameObject)
        if go then
            holderCount = holderCount + 1
            local cell = StepRechargeCell.new(go)
            cell:AddEventListener(StepRechargeEvent.Buy, self.HandleClickBuy, self)
            cell:AddEventListener(StepRechargeEvent.Receive, self.HandleClickReceive, self)
            self.stageCells[i] = cell
            self.stageGOs[i] = go
            self.stageWidgets[i] = go:GetComponent(UIWidget)
            if self.stageWidgets[i] then
                self.stageWidgets[i].alpha = StageHiddenAlpha
            end
            go:SetActive(false)
        end
    end
    self.stageNodeCount = holderCount
    if holderCount == 0 then
        local grid = nil
        if self.panelGO then
            grid = self:FindComponent("Grid", UIGrid, self.panelGO)
        else
            grid = self:FindComponent("Grid", UIGrid, self.gameObject)
        end
        if grid then
            self.stageList = UIGridListCtrl.new(grid, StepRechargeCell, "StepRechargeCell")
            self.stageList:AddEventListener(StepRechargeEvent.Buy, self.HandleClickBuy, self)
            self.stageList:AddEventListener(StepRechargeEvent.Receive, self.HandleClickReceive, self)
        end
    end
    self.helpBtn = self:FindGO("HelpBtn", self.gameObject)
    if self.helpBtn then
        self:AddClickEvent(self.helpBtn,
            function()
                local helpConfig = self.helpID and Table_Help[self.helpID]
                if helpConfig then
                    self:OpenHelpView(helpConfig)
                end
            end)
    end
end

function ActivityIntegrationStepRechargeSubView:HandleClickDayRewardCell(cell)
    if not cell or not cell.data then
        return
    end
    self:ShowDayRewardItemTip(cell.data, cell.icon or cell.gameObject)
end

function ActivityIntegrationStepRechargeSubView:HandleClickDayRewardIcon()
    if self.dayRewardItemData then
        self:ShowDayRewardItemTip(self.dayRewardItemData, self.dayRewardIcon)
    end
end

function ActivityIntegrationStepRechargeSubView:ShowDayRewardItemTip(itemData, stick)
    if not itemData or not stick then
        return
    end
    self.dayRewardTipData = self.dayRewardTipData or { funcConfig = {} }
    self.dayRewardTipData.itemdata = itemData
    local go = stick.gameObject or stick
    local x = go and NGUIUtil.GetUIPositionXYZ(go) or 0
    if 0 < x then
        self:ShowItemTip(self.dayRewardTipData, stick, NGUIUtil.AnchorSide.Left, { -220, 0 })
    else
        self:ShowItemTip(self.dayRewardTipData, stick, NGUIUtil.AnchorSide.Right, { 220, 0 })
    end
end

function ActivityIntegrationStepRechargeSubView:AddEvents()
    self:AddListenEvt(ServiceEvent.ActivityCmdTieredBundleSyncActCmd, self.HandleTieredBundleUpdate)
    self:AddListenEvt(ServiceEvent.ActivityCmdTieredBundleDayRewardActCmd,
        self.HandleTieredBundleUpdate)
    self:AddListenEvt(ServiceEvent.ActivityCmdTieredBundleRewardActCmd,
        self.HandleTieredBundleUpdate)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleTieredBundleUpdate)
end

function ActivityIntegrationStepRechargeSubView:ResolveActivityId(id)
    if self.subViewData then
        if self.subViewData.ActivityId or self.subViewData.activityId then
            return self.subViewData.ActivityId or self.subViewData.activityId
        end
    end
    local newData = id and Table_ActivityNew and Table_ActivityNew[id]
    if newData and tonumber(newData.Type) == ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE then
        return id
    end
    local integrationData = id and Table_ActivityIntegration and Table_ActivityIntegration[id]
    return integrationData and integrationData.Params and integrationData.Params.ActivityId
        or self.activityId
        or id
end

function ActivityIntegrationStepRechargeSubView:OnEnter(id)
    self:UnRegisterRedTips()
    self:StopStageExpandAnimation()
    self.activityId = self:ResolveActivityId(id)
    self.visibleStageCount = nil
    self.staticData = Table_ActivityNew and Table_ActivityNew[self.activityId]
    if not self.staticData and id and Table_ActivityIntegration then
        self.staticData = Table_ActivityIntegration[id]
    end
    local newData = id and Table_ActivityNew and Table_ActivityNew[id]
    local integrationData = id and Table_ActivityIntegration and Table_ActivityIntegration[id]
    if not newData or tonumber(newData.Type) ~= ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE then
        self.helpID = integrationData and integrationData.HelpID
            or self.staticData and self.staticData.HelpID
    else
        self.helpID = newData.HelpID
    end
    self:RefreshBaseInfo()
    self:RefreshView()
    TimeTickManager.Me():ClearTick(self, 1061)
    TimeTickManager.Me():CreateTick(0, 10000, self.UpdateLeftTime, self, 1061)
    ActivityIntegrationStepRechargeSubView.super.OnEnter(self)
end

function ActivityIntegrationStepRechargeSubView:OnShow()
    self:RefreshView()
end

function ActivityIntegrationStepRechargeSubView:OnHide()
    self:UnRegisterRedTips()
    self:StopStageExpandAnimation()
    self:HideAllStages()
    TimeTickManager.Me():ClearTick(self, 1061)
end

function ActivityIntegrationStepRechargeSubView:OnExit()
    self:UnRegisterRedTips()
    self:StopStageExpandAnimation()
    self:HideAllStages()
    if self.bgTexName and self.bgTex then
        PictureManager.Instance:UnloadActivityTexture(self.bgTexName, self.bgTex)
        self.bgTexName = nil
    end
    TimeTickManager.Me():ClearTick(self, 1061)
    ActivityIntegrationStepRechargeSubView.super.OnExit(self)
end

function ActivityIntegrationStepRechargeSubView:HandleTieredBundleUpdate()
    self:RefreshView()
end

function ActivityIntegrationStepRechargeSubView:RefreshBaseInfo()
    if self.helpBtn then
        self:Preprocess_HelpColiderObj(self.helpID, self.helpBtn)
    end
    if not self.staticData then
        return
    end
    if self.titleLabel then
        self.titleLabel.text = self.staticData.TitleName or ""
    end
    if self.descLabel then
        local params = self.staticData.Params_Inte or self.staticData.Params
        local desc = params and params.Desc or self.staticData.Desc
        self.descLabel.text = desc
            and desc ~= ""
            and OverSea.LangManager.Instance():GetLangByKey(desc)
            or ""
        local gameObject = self.descLabel.gameObject
        gameObject:SetActive(desc ~= nil and desc ~= "")
    end
    if not self.bgTex then
        return
    end
    if not self.staticData.Params_Inte then
        local params = self.staticData.Params
    end
    do
        local texName = "TieredBundle_bg"
        if not texName or texName == "" or texName == self.bgTexName then
            return
        end
        if self.bgTexName then
            PictureManager.Instance:UnLoadUI(self.bgTexName, self.bgTex)
        end
        self.bgTexName = texName
        PictureManager.Instance:SetUI(texName, self.bgTex)
    end
end

function ActivityIntegrationStepRechargeSubView:RefreshView()
    if self.activityId then
        self:RefreshDayReward()
        self:RefreshStages()
        self:UpdateLeftTime()
        self:RefreshRedTips()
        return
    end
    self:UnRegisterRedTips()
end

function ActivityIntegrationStepRechargeSubView:RefreshRedTips()
    if not self.gameObject or not self.gameObject.activeSelf then
        self:UnRegisterRedTips()
        return
    end
    self:RefreshDayRewardRedTip()
    self:RefreshStageReceiveRedTips()
end

function ActivityIntegrationStepRechargeSubView:RefreshDayRewardRedTip()
    if not self.getFreeBtn then
        return
    end
    RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE_DAY_REWARD, self.getFreeBtn)
    if self.activityId and ActivityTieredBundleProxy.Instance:CanReceiveDayReward(self.activityId) then
        RedTipProxy.Instance:RegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE_DAY_REWARD,
            self.getFreeBtn, 42, nil, nil, self.activityId)
    end
end

function ActivityIntegrationStepRechargeSubView:RefreshStageReceiveRedTips()
    self:UnRegisterStageReceiveRedTips()
    if not self.activityId then
        return
    end
    if self.stageList then
        local cells = self.stageList:GetCells()
        for i = 1, #cells do
            self:RegisterStageReceiveRedTip(cells[i])
        end
        return
    end
    if not self.stageCells then
        return
    end
    for i = 1, self.stageNodeCount do
        self:RegisterStageReceiveRedTip(self.stageCells[i])
    end
end

function ActivityIntegrationStepRechargeSubView:RegisterStageReceiveRedTip(cell)
    if not cell or not cell.receiveBtn or not cell.gameObject or not cell.gameObject.activeSelf then
        return
    end
    local cfg = cell.staticData
    if cfg and ActivityTieredBundleProxy.Instance:CanReceive(self.activityId, cfg) then
        RedTipProxy.Instance:RegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE, cell.receiveBtn, 42, nil,
            nil, self.activityId)
    end
end

function ActivityIntegrationStepRechargeSubView:UnRegisterStageReceiveRedTips()
    if self.stageList then
        local cells = self.stageList:GetCells()
        for i = 1, #cells do
            if cells[i].receiveBtn then
                RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE,
                    cells[i].receiveBtn)
            end
        end
    end
    if not self.stageCells then
        return
    end
    for i = 1, self.stageNodeCount do
        local cell = self.stageCells[i]
        if cell and cell.receiveBtn then
            RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE, cell.receiveBtn)
        end
    end
end

function ActivityIntegrationStepRechargeSubView:UnRegisterRedTips()
    if self.getFreeBtn then
        RedTipProxy.Instance:UnRegisterUI(SceneTip_pb.EREDSYS_TIERED_BUNDLE_DAY_REWARD,
            self.getFreeBtn)
    end
    self:UnRegisterStageReceiveRedTips()
end

function ActivityIntegrationStepRechargeSubView:GetDayReward()
    local staticData = Table_ActivityNew and Table_ActivityNew[self.activityId]
    local misc = staticData and staticData.Misc
    return misc and misc.DayRewardItems
end

function ActivityIntegrationStepRechargeSubView:GetDayRewardItems()
    local reward = self:GetDayReward()
    if not reward then
        return
    end
    if reward[1] and type(reward[1]) == "table" then
        return reward
    end
    if reward[1] then
        return { reward }
    else
        return
    end
end

function ActivityIntegrationStepRechargeSubView:RefreshDayReward()
    local rewards = self:GetDayRewardItems()
    local hasReward = rewards and rewards[1]
    if self.freePart then
        self.freePart:SetActive(hasReward ~= nil)
    end
    if hasReward then
        local canReceive = ActivityTieredBundleProxy.Instance:CanReceiveDayReward(self.activityId)
        if self.getFreeBtn then
            self.getFreeBtn:SetActive(canReceive)
        end
        if self.geted then
            self.geted:SetActive(not canReceive)
        end
        local reward = rewards[1]
        self.dayRewardItemData = nil
        if reward then
            self.dayRewardItemData = ItemData.new("Reward", reward[1])
            if self.dayRewardItemData then
                self.dayRewardItemData:SetItemNum(reward[2] or 1)
            end
        end
        if self.dayRewardList then
            local datas = {}
            for i = 1, #rewards do
                local reward2 = rewards[i]
                local itemData = reward2 and ItemData.new("Reward", reward2[1])
                if itemData then
                    itemData:SetItemNum(reward2[2] or 1)
                    datas[#datas + 1] = itemData
                end
            end
            self.dayRewardList:ResetDatas(datas)
            local cells = self.dayRewardList:GetCells()
            for i = 1, #cells do
                LuaGameObject.SetLocalScaleGO(cells[i].gameObject, 0.78, 0.78, 1)
            end
            if self.dayRewardScrollView then
                self.dayRewardScrollView:ResetPosition()
            end
        end
        if not self.dayRewardList and self.dayRewardIcon then
            local itemStatic = Table_Item[ reward[1] ]
            if itemStatic and itemStatic.Icon then
                IconManager:SetItemIcon(itemStatic.Icon, self.dayRewardIcon)
            end
        end
        if self.dayRewardList or not self.dayRewardLabel then
            return
        end
        self.dayRewardLabel.text = "x" .. tostring(reward[2] or 1)
        return
    end
    if self.dayRewardList then
        self.dayRewardList:ResetDatas(_EmptyTable)
    end
    self.dayRewardItemData = nil
end

function ActivityIntegrationStepRechargeSubView:RefreshStages()
    local list = ActivityTieredBundleProxy.Instance:GetBundleList(self.activityId)
    if self.stageList then
        local datas = {}
        for i = 1, #list do
            datas[#datas + 1] = { activityId = self.activityId, staticData = list[i] }
        end
        self.stageList:ResetDatas(datas)
        return
    end
    self:EnsureStageNodes(#list)
    local visibleStageCount = self:GetVisibleStageCount(list)
    self:RefreshStageDisplay(visibleStageCount)
    for i = 1, self.stageNodeCount do
        local cell = self.stageCells[i]
        if cell then
            local cfg = i <= visibleStageCount and list[i] or nil
            cell:SetData(cfg and { activityId = self.activityId, staticData = cfg } or nil)
        end
    end
    self:MoveMainScrollToOperableStage()
end

function ActivityIntegrationStepRechargeSubView:EnsureStageNodes(count)
    if count <= self.stageNodeCount then
        return
    end
    for i = self.stageNodeCount + 1, count do
        local groupIndex = math.ceil(i / StageItemsPerRow)
        local templateIndex = groupIndex % 2 == 0 and 4 + (i - 1) % StageItemsPerRow
            or 7 + (i - 1) % StageItemsPerRow
        local templateGO = self.stageGOs[templateIndex]
        if not templateGO then
            redlog("ActivityIntegrationStepRechargeSubView missing stage template", templateIndex)
            return
        end
        local go = self:CopyGameObject(templateGO)
        go.name = tostring(i)
        local x, _, z = LuaGameObject.GetLocalPositionGO(templateGO)
        local y = StageGroupYStart - (groupIndex - 2) * StageGroupYStep
        LuaGameObject.SetLocalPositionGO(go, x, y, z)
        local cell = StepRechargeCell.new(go)
        cell:AddEventListener(StepRechargeEvent.Buy, self.HandleClickBuy, self)
        cell:AddEventListener(StepRechargeEvent.Receive, self.HandleClickReceive, self)
        self.stageCells[i] = cell
        self.stageGOs[i] = go
        self.stageWidgets[i] = go:GetComponent(UIWidget)
        if self.stageWidgets[i] then
            self.stageWidgets[i].alpha = StageHiddenAlpha
        end
        go:SetActive(false)
        self.stageNodeCount = i
    end
end

function ActivityIntegrationStepRechargeSubView:MoveMainScrollToOperableStage()
    local targetGO = nil
    local num = 1
    local min = math.min
    local value = self.visibleStageCount or 0
    for i = num, min(value, self.stageNodeCount) do
        local cell = self.stageCells[i]
        local cfg = cell and cell.staticData
        if cfg then
            if ActivityTieredBundleProxy.Instance:CanReceive(self.activityId, cfg)
                or ActivityTieredBundleProxy.Instance:CanBuy(self.activityId, cfg) then
                targetGO = cell.gameObject
                break
            end
        end
    end
    local panel = self.mainScrollView and self.mainScrollView.panel
    if not targetGO or not panel then
        return
    end
    local bound = NGUIMath.CalculateRelativeWidgetBounds(panel.cachedTransform, targetGO.transform)
    local offset = panel:CalculateConstrainOffset(bound.min, bound.max)
    self.mainScrollView:MoveRelative(Vector3(0, offset.y, 0))
end

function ActivityIntegrationStepRechargeSubView:GetVisibleStageCount(list)
    local count = list and #list or 0
    local allPreviousFinished = true
    for i = 1, count do
        local cfg = list[i]
        if tonumber(cfg.Step) == 1 and not allPreviousFinished then
            return i - 1
        end
        if not ActivityTieredBundleProxy.Instance:IsStageFinished(self.activityId, cfg) then
            allPreviousFinished = false
        end
    end
    return count
end

function ActivityIntegrationStepRechargeSubView:RefreshStageDisplay(visibleStageCount)
    local previousStageCount = self.visibleStageCount
    self.visibleStageCount = visibleStageCount
    local activatedFrom = nil
    for i = 1, self.stageNodeCount do
        local shouldShow = i <= visibleStageCount
        if self.stageGOs[i] then
            if not shouldShow or self.stageGOs[i].activeSelf then
                if not shouldShow then
                    self.stageGOs[i]:SetActive(false)
                end
            else
                if activatedFrom then
                    local min = math.min(activatedFrom, i)
                    activatedFrom = min or i
                else
                    activatedFrom = i
                end
                if self.stageWidgets[i] then
                    self.stageWidgets[i].alpha = StageHiddenAlpha
                end
                self.stageGOs[i]:SetActive(true)
            end
        end
    end
    local rowCount = math.ceil(visibleStageCount / StageItemsPerRow)
    local targetHeight = StagePanelPadding + rowCount * StageRowHeight
    if self.stageAnimatingVisibleCount == visibleStageCount then
        return
    end
    if previousStageCount ~= nil or not (0 < visibleStageCount) then
        if previousStageCount and previousStageCount < visibleStageCount then
            self:StartStageExpandAnimation(targetHeight, previousStageCount + 1, visibleStageCount)
            return
        end
        if not activatedFrom or not (0 < visibleStageCount) then
            self:StopStageExpandAnimation()
            if self.panelWidget then
                self.panelWidget.height = targetHeight
            end
            self:RefreshStageAlphas()
            return
        end
        if self.panelWidget then
            self.panelWidget.height = targetHeight
        end
        self:StartStageExpandAnimation(targetHeight, activatedFrom, visibleStageCount, true)
        return
    end
    if self.panelWidget then
        self.panelWidget.height = targetHeight
    end
    self:StartStageExpandAnimation(targetHeight, 1, visibleStageCount, true)
end

function ActivityIntegrationStepRechargeSubView:RefreshStageAlphas()
    for i = 1, self.stageNodeCount do
        if self.stageWidgets[i] then
            local stageWidget = self.stageWidgets[i]
            stageWidget.alpha = i <= (self.visibleStageCount or 0) and 1 or StageHiddenAlpha
        end
    end
end

function ActivityIntegrationStepRechargeSubView:HideAllStages()
    if not self.stageGOs then
        return
    end
    for i = 1, self.stageNodeCount do
        if self.stageWidgets[i] then
            self.stageWidgets[i].alpha = StageHiddenAlpha
        end
        if self.stageGOs[i] then
            self.stageGOs[i]:SetActive(false)
        end
    end
end

function ActivityIntegrationStepRechargeSubView:StartStageExpandAnimation(targetHeight, fadeFrom,
    fadeTo, skipExpand)
    self:StopStageExpandAnimation()
    self.stageAnimatingVisibleCount = fadeTo
    for i = fadeFrom, fadeTo do
        if self.stageWidgets[i] then
            self.stageWidgets[i].alpha = StageHiddenAlpha
        end
    end
    self.stageExpandStartHeight = self.panelWidget and self.panelWidget.height or targetHeight
    self.stageExpandTargetHeight = targetHeight
    self.stageExpandElapsed = 0
    self.stageFadeFrom = fadeFrom
    self.stageFadeTo = fadeTo
    self.stageAnimationPhase = self.panelWidget and not skipExpand and "expand" or "fade"
    TimeTickManager.Me():CreateTick(0, 16, self.UpdateStageExpandAnimation, self, StageExpandTick)
end

function ActivityIntegrationStepRechargeSubView:UpdateStageExpandAnimation(deltaTime)
    self.stageExpandElapsed = self.stageExpandElapsed + deltaTime
    if self.stageAnimationPhase == "expand" then
        local progress = math.min(self.stageExpandElapsed / StageExpandDuration, 1)
        self.panelWidget.height = math.floor(self.stageExpandStartHeight
            + (self.stageExpandTargetHeight - self.stageExpandStartHeight) * progress + 0.5)
        self:MoveMainScrollToOperableStage()
        if 1 <= progress then
            self.stageAnimationPhase = "fade"
            self.stageExpandElapsed = 0
        end
        return
    end
    do
        local progress = math.min(self.stageExpandElapsed / StageFadeDuration, 1)
        for i = self.stageFadeFrom, self.stageFadeTo do
            if self.stageWidgets[i] then
                self.stageWidgets[i].alpha = math.max(progress, StageHiddenAlpha)
            end
        end
        if 1 <= progress then
            self:StopStageExpandAnimation()
        end
    end
end

function ActivityIntegrationStepRechargeSubView:ClearStageExpandTick()
    TimeTickManager.Me():ClearTick(self, StageExpandTick)
    self.stageExpandStartHeight = nil
    self.stageExpandTargetHeight = nil
    self.stageExpandElapsed = nil
    self.stageFadeFrom = nil
    self.stageFadeTo = nil
    self.stageAnimationPhase = nil
end

function ActivityIntegrationStepRechargeSubView:StopStageExpandAnimation()
    self:ClearStageExpandTick()
    self.stageAnimatingVisibleCount = nil
    self:RefreshStageAlphas()
end

function ActivityIntegrationStepRechargeSubView:UpdateLeftTime()
    if not self.timeLabel or not self.activityId then
        return
    end
    local _, endTime = ActivityTieredBundleProxy.Instance:GetGlobalActTime(self.activityId)
    if not endTime
        and LoopActIntegrationProxy
        and LoopActIntegrationProxy.Instance
        and self.staticData then
        local activityTime, activityTime2 = LoopActIntegrationProxy.Instance:GetActivityTime(self.staticData)
        endTime = activityTime2
    end
    if not endTime then
        self.timeLabel.gameObject:SetActive(false)
        return
    end
    local leftTime = endTime - ServerTime.CurServerTime() / 1000
    if leftTime <= 0 then
        self.timeLabel.gameObject:SetActive(false)
        TimeTickManager.Me():ClearTick(self, 1061)
        return
    end
    self.timeLabel.gameObject:SetActive(true)
    local day, hour, min, sec = ClientTimeUtil.FormatTimeBySec(leftTime)
    if 0 < day then
        self.timeLabel.text = string.format(ZhString.PlayerTip_ExpireTime, day)
            .. ZhString.PlayerTip_Day
    else
        local timeText = string.format("%02d:%02d:%02d", hour, min, sec)
        self.timeLabel.text = string.format(ZhString.PlayerTip_ExpireTime, timeText)
    end
end

function ActivityIntegrationStepRechargeSubView:OnClickDayReward()
    if self.activityId then
        local batchID = ActivityTieredBundleProxy.Instance:GetBatchID(self.activityId)
        ServiceActivityCmdProxy.Instance:CallTieredBundleDayRewardActCmd(self.activityId, batchID)
        return
    else
        return
    end
end

function ActivityIntegrationStepRechargeSubView:HandleClickReceive(cell)
    local cfg = cell and cell.staticData
    if not self.activityId or not cfg then
        return
    end
    if ActivityTieredBundleProxy.Instance:IsUnlocked(self.activityId, cfg) then
        local batchID = ActivityTieredBundleProxy.Instance:GetBatchID(self.activityId)
        ServiceActivityCmdProxy.Instance:CallTieredBundleRewardActCmd(self.activityId, batchID,
            cfg.id)
        return
    end
    MsgManager.FloatMsg(nil, ZhString.ActivityIntegrationStepRecharge_UnlockPreTip)
end

function ActivityIntegrationStepRechargeSubView:HandleClickBuy(cell)
    local cfg = cell and cell.staticData
    if not self.activityId or not cfg then
        return
    end
    if not ActivityTieredBundleProxy.Instance:IsUnlocked(self.activityId, cfg) then
        MsgManager.FloatMsg(nil, ZhString.ActivityIntegrationStepRecharge_UnlockPreTip)
        return
    end
    if ActivityTieredBundleProxy.Instance:IsDepositStage(cfg) then
        local info = cell:GetDepositInfo()
        if info then
            self:DoPurchaseDeposit(info, 1)
            return
        end
        redlog("ActivityIntegrationStepRechargeSubView no deposit info",
            ActivityTieredBundleProxy.Instance:GetDepositID(cfg))
        return
    end
    if not ActivityTieredBundleProxy.Instance:IsCostStage(cfg) then
        return
    end
    if ActivityTieredBundleProxy.Instance:HasCostEnough(cfg) then
        local itemId, itemNum = ActivityTieredBundleProxy.Instance:GetCostItem(cfg)
        MsgManager.RichConfirmMsgByID(206,
            function()
                self:DoPurchaseCostItem(cfg)
            end,
            nil, nil, nil, nil, itemId, itemId, itemNum)
        return
    end
    MsgManager.ShowMsgByID(8)
end

function ActivityIntegrationStepRechargeSubView:DoPurchaseCostItem(cfg)
    if not self.activityId or not cfg then
        return
    end
    if ActivityTieredBundleProxy.Instance:HasCostEnough(cfg) then
        local batchID = ActivityTieredBundleProxy.Instance:GetBatchID(self.activityId)
        ServiceActivityCmdProxy.Instance:CallTieredBundleRewardActCmd(self.activityId, batchID,
            cfg.id)
        return
    end
    MsgManager.ShowMsgByID(8)
end

function ActivityIntegrationStepRechargeSubView:DoPurchaseDeposit(info, count)
    self:PurchaseDeposit(info, count)
end

function ActivityIntegrationStepRechargeSubView:PurchaseDeposit(info, count)
    if not ActivityPaySignView or not ActivityPaySignView.PurchaseDeposit then
        return
    else
        return ActivityPaySignView.PurchaseDeposit(self, info, count)
    end
end
