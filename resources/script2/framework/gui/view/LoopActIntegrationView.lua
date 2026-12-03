-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/LoopActIntegrationView.txt

LoopActIntegrationView = class("LoopActIntegrationView", ContainerView)
LoopActIntegrationView.ViewType = UIViewType.NormalLayer
autoImport("ActivityIntegrationTabCell")
autoImport("ActivityBattlePassView")
autoImport("ActivityFlipCardView")
autoImport("ActivityIntegrationTaskSubView")
autoImport("ActivityIntegrationTaskSubViewType2")
autoImport("LoopActBannerSubView")
autoImport("LoopActPreviewSubView")
autoImport("LoopActIntegrationProxy")
autoImport("ActivityIntegrationShopSubView")
autoImport("ActivityIntegrationLotteryRaidShopSubView")
autoImport("ActivityDungeonMvpCardView")
autoImport("ActivityPaySignView")
autoImport("ActivityIntegrationStepRechargeSubView")
autoImport("ReturnInviteSubView")
autoImport("ReturnInviteReturnerView")
autoImport("ReturnInviteBindSubView")
local picIns = PictureManager.Instance
local DefaultDecorateTexName = "activityintegration_bg_bottom_01"

function LoopActIntegrationView:Init()
    self:FindObjs()
    self:AddViewEvts()
    self:AddMapEvts()
    self:InitDatas()
    self:InitShow()
end

function LoopActIntegrationView:FindObjs()
    self.goBTNBack = self:FindGO("BTN_Back", self.gameObject)
    self.u_bgTex = self:FindComponent("MainBG", UITexture, self.gameObject)
    PictureManager.ReFitFullScreen(self.u_bgTex, 1)
    self.tabLine = self:FindGO("TabLine", self.gameObject):GetComponent(UISprite)
    self.tagScrollView = self:FindGO("TagScrollView"):GetComponent(UIScrollView)
    self.tabGrid = self:FindGO("TabGrid"):GetComponent(UIGrid)
    self.tabSelectListCtrl = UIGridListCtrl.new(self.tabGrid, self:GetTabCellClass(),
        self:GetTabCellPrefab())
    self.tabSelectListCtrl:AddEventListener(MouseEvent.MouseClick, self.handleClickTabCell, self)
    self.bottom_01 = self:FindComponent("bottom_01", UITexture, self.gameObject)
    self.helpBtn = self:FindGO("HelpBtn")
end

function LoopActIntegrationView:GetTabCellClass()
    return ActivityIntegrationTabCell
end

function LoopActIntegrationView:GetTabCellPrefab()
    return "ActivityIntegrationTabCell"
end

function LoopActIntegrationView:GetTabRedTipOffset()
    return { -90, -30 }
end

function LoopActIntegrationView:UpdateTabLine(count)
    if not count then
        count = 0
    end
    if not self.tabLine then
        return
    end
    if count <= 0 then
        self.tabLine.width = 0
        return
    end
    self.tabLine.width = 42 + (count - 1) * 148.2
end

function LoopActIntegrationView:CustomizeSubViewLoaders()

end

function LoopActIntegrationView:AddMapEvts()
    self:AddListenEvt(LoadSceneEvent.FinishLoad, self.CloseSelf)
    self:AddListenEvt(ReturnInviteEvent.BindSuccess, self.OnInviteBindSuccess)
    self:AddListenEvt(ServiceEvent.ActivityCmdUserReturnInviteCmd, self.OnInviteInfoUpdated)
end

function LoopActIntegrationView:OnInviteInfoUpdated()
    if self.currentSubType ~= 15 then
        return
    end
    local proxy = ReturnActivityProxy.Instance
    local target = nil
    if proxy:GetActivityMode() == ReturnActivityProxy.MODE_RETURNER then
        target = proxy.bBind and self.returnInviteReturnerView or self.returnInviteBindView
    else
        target = self.returnInviteView
    end
    if not target or target ~= self.currentSubView then
        self:OnInviteBindSuccess()
        return
    else
        return
    end
end

function LoopActIntegrationView:OnInviteBindSuccess()
    if not self.tabSelectListCtrl or not self.tabList then
        return
    end
    local cells = self.tabSelectListCtrl:GetCells()
    for i = 1, #self.tabList do
        local staticData = self.tabList[i].staticData
        if staticData and staticData.Type == "return_invite" and cells[i] then
            self:handleClickTabCell(cells[i])
            return
        end
    end
end

function LoopActIntegrationView:AddViewEvts()
    self:AddClickEvent(self.goBTNBack,
        function()
            self:CloseSelf()
        end)
end

function LoopActIntegrationView:OnEnter()
    if not self.uiMediator then
        self.uiMediator = UIMediator.new(self.__cname, self)
    end
    if self.uiMediator then
        GameFacade.Instance:registerMediator(self.uiMediator)
    end
end

function LoopActIntegrationView:OnExit()
    if self.currentSubView and self.currentSubView.OnHide then
        self.currentSubView:OnHide()
    end
    if self.uiMediator then
        GameFacade.Instance:removeMediator(self.uiMediator.mediatorName)
    end
    LoopActIntegrationView.super.OnExit(self)
end

function LoopActIntegrationView:InitDatas()
    local viewdata = self.viewdata and self.viewdata.viewdata
    self.currentTab = viewdata and viewdata.tab
    self.groupID = viewdata and viewdata.group or 1
    local groupInfo = LoopActIntegrationProxy.Instance:GetGroupInfo(self.groupID)
    self.activityIDs = groupInfo and groupInfo.activityIDs
    self.bannerActivityID = groupInfo and groupInfo.bannerActivityID
    self.validIDs = viewdata and viewdata.ids
end

function LoopActIntegrationView:CheckIdValid(id)
    if not self.validIDs then
        return false
    end
    return 0 < TableUtility.ArrayFindIndex(self.validIDs, id)
end

local RedTipMap = {
    [1] = SceneTip_pb.EREDSYS_ACT_BP,
    [2] = SceneTip_pb.EREDSYS_NEW_SERVER_CHALLENGE,
    [3] = ActivityFlipCardProxy.RedTipId,
    [ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN] = SceneTip_pb.EREDSYS_ACT_PAY_SIGN,
    [ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE] = SceneTip_pb.EREDSYS_TIERED_BUNDLE
}

function LoopActIntegrationView:InitShow()
    self:InitSubViewLoaders()
    local tabList = {}
    local hasTimetable = false
    if self.activityIDs then
        for i = 1, #self.activityIDs do
            local timetableData = Table_ActivityNew[ self.activityIDs[i] ]
            if timetableData and timetableData.Type == "timetable" then
                hasTimetable = true
                break
            end
        end
    end
    if self.bannerActivityID and not hasTimetable then
        local bannerStaticData = Table_ActivityNew[self.bannerActivityID]
        if bannerStaticData then
            local groupID = bannerStaticData.Group or 1
            local monthlyRewards = LoopActIntegrationProxy.Instance:GetMonthlyShowInfo(groupID)
            local hasRewards = monthlyRewards and 0 < #monthlyRewards
            if hasRewards then
                local timeValid, realStartTime, realEndTime = LoopActIntegrationProxy.Instance:CheckTimeValid(bannerStaticData)
                local startTimeStr, endTimeStr = nil
                if timeValid and realStartTime and realEndTime then
                    local format = "%d-%d-%d %d:%d:%d"
                    local startTimeTable = ServerTime.Ori_OsDate("*t", realStartTime)
                    local endTimeTable = ServerTime.Ori_OsDate("*t", realEndTime)
                    startTimeStr = string.format(format, startTimeTable.year, startTimeTable.month,
                        startTimeTable.day, startTimeTable.hour, startTimeTable.min,
                        startTimeTable.sec)
                    endTimeStr = string.format(format, endTimeTable.year, endTimeTable.month,
                        endTimeTable.day, endTimeTable.hour, endTimeTable.min, endTimeTable.sec)
                end
                local bannerData = {
                    startTime = startTimeStr,
                    endTime = endTimeStr,
                    id = self.bannerActivityID,
                    staticData = bannerStaticData,
                    isBanner = true
                }
                table.insert(tabList, bannerData)
            end
        end
    end
    if self.activityIDs and 0 < #self.activityIDs then
        for i = 1, #self.activityIDs do
            local activityID = self.activityIDs[i]
            local staticData = Table_ActivityNew[activityID]
            if staticData then
                local subType = LoopActIntegrationProxy.Instance:GetSubType(staticData)
                local isValid = LoopActIntegrationProxy.Instance:CheckActivityValid(activityID)
                if subType and self.subViews[subType] then
                    if isValid or self:CheckIdValid(activityID) then
                        local configuredRedTip = staticData.Params_Inte
                            and staticData.Params_Inte.RedTip
                        local redtip = configuredRedTip or RedTipMap[subType]
                        local subRedtip = nil
                        if subType == 1 then
                            subRedtip = staticData.id
                        elseif subType == 2 then
                            subRedtip = staticData.id
                        elseif subType == 3 then
                            if staticData.Params then
                                local ActivityId = staticData.Params.ActivityId
                                subRedtip = ActivityId or staticData.id
                            else
                                subRedtip = staticData.id
                            end
                        elseif subType == ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN then
                            subRedtip = activityID
                        elseif subType == ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE then
                            subRedtip = activityID
                        elseif subType == 4 and redtip == SceneTip_pb.EREDSYS_SHOP_ANNIVERSARY then
                            subRedtip = staticData.ShopId
                        end
                        local startTime, endTime = self:GetTabActivityTime(staticData)
                        local startTimeStr, endTimeStr = nil
                        if startTime and endTime then
                            local format = "%d-%d-%d %d:%d:%d"
                            local startTimeTable = ServerTime.Ori_OsDate("*t", startTime)
                            local endTimeTable = ServerTime.Ori_OsDate("*t", endTime)
                            startTimeStr = string.format(format, startTimeTable.year,
                                startTimeTable.month, startTimeTable.day, startTimeTable.hour,
                                startTimeTable.min, startTimeTable.sec)
                            endTimeStr = string.format(format, endTimeTable.year, endTimeTable.month,
                                endTimeTable.day, endTimeTable.hour, endTimeTable.min,
                                endTimeTable.sec)
                        end
                        local value = {
                            startTime = startTimeStr,
                            endTime = endTimeStr,
                            id = activityID,
                            staticData = staticData,
                            Redtip = redtip,
                            subRedtip = subRedtip,
                            isTimetable = staticData.Type == "timetable"
                        }
                        value.extraRedtips = subType == ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE
                            and { SceneTip_pb.EREDSYS_TIERED_BUNDLE_DAY_REWARD }
                            or nil
                        table.insert(tabList, value)
                    end
                end
            end
        end
    end
    if 1 < #tabList then
        local pinnedTabs = {}
        local normalTabs = {}
        for i = 1, #tabList do
            local tabData = tabList[i]
            if tabData.isTimetable or tabData.isBanner then
                table.insert(pinnedTabs, tabData)
            else
                table.insert(normalTabs, tabData)
            end
        end

        local function sortByTime(a, b)
            if a.isTimetable == b.isTimetable then
                if not a.startTime or not b.startTime then
                    if a.startTime then
                        return true
                    end
                    if b.startTime then
                        return false
                    end
                    return a.id < b.id
                else
                    return a.startTime < b.startTime
                end
            else
                return a.isTimetable and not b.isTimetable
            end
        end

        table.sort(pinnedTabs, sortByTime)
        table.sort(normalTabs, sortByTime)
        tabList = {}
        for i = 1, #pinnedTabs do
            table.insert(tabList, pinnedTabs[i])
        end
        for i = 1, #normalTabs do
            table.insert(tabList, normalTabs[i])
        end
    end
    self.tabList = tabList
    self.tabSelectListCtrl:ResetDatas(self.tabList)
    self:UpdateTabLine(#tabList)
    self:LoadSubViews(tabList)
    local cells = self.tabSelectListCtrl:GetCells()
    for i = 1, #cells do
        if cells[i].data.Redtip then
            self:RegisterRedTipCheck(cells[i].data.Redtip, cells[i].gameObject, 42,
                self:GetTabRedTipOffset(), nil, cells[i].data.subRedtip)
        end
        local extraRedtips = cells[i].data.extraRedtips
        if extraRedtips then
            for j = 1, #extraRedtips do
                self:RegisterRedTipCheck(extraRedtips[j], cells[i].gameObject, 42,
                    self:GetTabRedTipOffset(), nil, cells[i].data.subRedtip)
            end
        end
    end
    if self.currentTab then
        local cells2 = self.tabSelectListCtrl:GetCells()
        for i = 1, #self.tabList do
            if self.tabList[i].id == self.currentTab then
                if cells2[i] then
                    self:handleClickTabCell(cells2[i])
                end
                return
            end
        end
        redlog("循环整合页签不存在", self.groupID, self.currentTab)
        return
    end
    if not (0 < #self.tabList) then
        return
    end
    do
        local cells2 = self.tabSelectListCtrl:GetCells()
        if cells2[1] then
            self:handleClickTabCell(cells2[1])
        end
    end
end

function LoopActIntegrationView:GetTabActivityTime(staticData)
    local startTime, endTime = LoopActIntegrationProxy.Instance:GetActivityTime(staticData)
    if not staticData or staticData.Type ~= "return_invite" then
        return startTime, endTime
    end
    local configEnd = EnvChannel.IsTFBranch() and staticData.TfEndTime or staticData.EndTime
    if configEnd and configEnd ~= "" then
        endTime = KFCARCameraProxy.Instance:GetSelfCustomDate(configEnd)
    end
    return startTime, endTime
end

function LoopActIntegrationView:InitSubViewLoaders()
    if self.subViews then
        return
    end
    self.subViews = {}

    local function loadBannerView(viewdata)
        if not self.bannerView then
            self.bannerView = self:AddSubView("LoopActBannerSubView", LoopActBannerSubView,
                self.subViewContainer, viewdata)
            self.bannerView.parentView = self
            self.bannerView.gameObject:SetActive(false)
        end
        return self.bannerView
    end

    local function loadPreviewView(viewdata)
        if not self.previewView then
            self.previewView = self:AddSubView("LoopActPreviewSubView", LoopActPreviewSubView,
                self.subViewContainer, viewdata)
            self.previewView.parentView = self
            self.previewView.gameObject:SetActive(false)
        end
        return self.previewView
    end

    local function loadBPView(viewdata)
        if not self.bpView then
            self.bpView = self:AddSubView("ActivityBattlePassView", ActivityBattlePassView, nil,
                viewdata)
            self.bpView.parentView = self
            self.bpView.gameObject:SetActive(false)
        end
        return self.bpView
    end

    local function loadTaskView(viewdata)
        local taskType = viewdata and viewdata.Type
        if taskType == 2 then
            if not self.taskViewType2 then
                self.taskViewType2 = self:AddSubView("ActivityIntegrationTaskSubViewType2",
                    ActivityIntegrationTaskSubViewType2, nil, viewdata)
                self.taskViewType2.parentView = self
                self.taskViewType2.gameObject:SetActive(false)
            end
            return self.taskViewType2
        end
        if not self.taskView then
            self.taskView = self:AddSubView("ActivityIntegrationTaskSubView",
                ActivityIntegrationTaskSubView, nil, viewdata)
            self.taskView.parentView = self
            self.taskView.gameObject:SetActive(false)
        end
        return self.taskView
    end

    local function loadFlipCardView(viewdata)
        if not self.flipCardView then
            self.flipCardView = self:AddSubView("ActivityFlipCardView", ActivityFlipCardView, nil,
                viewdata)
            self.flipCardView.parentView = self
            self.flipCardView.gameObject:SetActive(false)
        end
        return self.flipCardView
    end

    local function loadShopView(viewdata)
        if not self.shopView then
            self.shopView = self:AddSubView("ActivityIntegrationShopSubView",
                ActivityIntegrationShopSubView, nil, viewdata)
            self.shopView.parentView = self
            self.shopView.gameObject:SetActive(false)
        end
        return self.shopView
    end

    local function loadLotteryRaidShopView(viewdata)
        if not self.lotteryRaidShopView then
            self.lotteryRaidShopView = self:AddSubView("ActivityIntegrationLotteryRaidShopSubView",
                ActivityIntegrationLotteryRaidShopSubView, nil, viewdata)
            self.lotteryRaidShopView.parentView = self
            self.lotteryRaidShopView.gameObject:SetActive(false)
        end
        return self.lotteryRaidShopView
    end

    local function loadDungeonMvpCardView(viewdata)
        if not self.dungeonMvpCardView then
            self.dungeonMvpCardView = self:AddSubView("ActivityDungeonMvpCardView",
                ActivityDungeonMvpCardView, nil, viewdata)
            self.dungeonMvpCardView.parentView = self
            self.dungeonMvpCardView.gameObject:SetActive(false)
        end
        return self.dungeonMvpCardView
    end

    local function loadPaySignView(viewdata)
        if not self.paySignView then
            self.paySignView = self:AddSubView("ActivityPaySignView", ActivityPaySignView, nil,
                viewdata)
            self.paySignView.parentView = self
            self.paySignView.gameObject:SetActive(false)
        end
        return self.paySignView
    end

    local function loadStepRechargeView(viewdata)
        if not self.stepRechargeView then
            self.stepRechargeView = self:AddSubView("ActivityIntegrationStepRechargeSubView",
                ActivityIntegrationStepRechargeSubView, nil, viewdata)
            self.stepRechargeView.parentView = self
            self.stepRechargeView.gameObject:SetActive(false)
        end
        return self.stepRechargeView
    end

    local function loadReturnInviteView(viewdata)
        local proxy = ReturnActivityProxy.Instance
        if proxy.activityMode == nil and not proxy.bBind then
            proxy:CallInviteInfo()
        end
        if proxy:GetActivityMode() == ReturnActivityProxy.MODE_RETURNER then
            if proxy.bBind then
                if not self.returnInviteReturnerView then
                    self.returnInviteReturnerView = self:AddSubView("ReturnInviteReturnerView",
                        ReturnInviteReturnerView, nil, viewdata)
                    self.returnInviteReturnerView.parentView = self
                    self.returnInviteReturnerView.gameObject:SetActive(false)
                end
                return self.returnInviteReturnerView
            end
            if not self.returnInviteBindView then
                self.returnInviteBindView = self:AddSubView("ReturnInviteBindSubView",
                    ReturnInviteBindSubView, nil, viewdata)
                self.returnInviteBindView.parentView = self
                self.returnInviteBindView.gameObject:SetActive(false)
            end
            return self.returnInviteBindView
        end
        if not self.returnInviteView then
            self.returnInviteView = self:AddSubView("ReturnInviteSubView", ReturnInviteSubView, nil,
                viewdata)
            self.returnInviteView.parentView = self
            self.returnInviteView.gameObject:SetActive(false)
        end
        return self.returnInviteView
    end

    self.subViews.banner = loadBannerView
    self.subViews.preview = loadPreviewView
    self.subViews[1] = loadBPView
    self.subViews[2] = loadTaskView
    self.subViews[3] = loadFlipCardView
    self.subViews[4] = loadShopView
    self.subViews[14] = loadLotteryRaidShopView
    self.subViews[12] = loadDungeonMvpCardView
    self.subViews[15] = loadReturnInviteView
    self.subViews[ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN] = loadPaySignView
    self.subViews[ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE] = loadStepRechargeView
    self:CustomizeSubViewLoaders()
end

function LoopActIntegrationView:LoadSubViews(tabList)
    if not tabList or #tabList == 0 then
        return
    end
    self:InitSubViewLoaders()
    for i = 1, #tabList do
        local data = tabList[i]
        local staticData = data.staticData
        if staticData then
            if data.isBanner then
                if self.subViews.banner then
                    local viewdata = data
                    self.subViews.banner(viewdata)
                end
            else
                local subType = LoopActIntegrationProxy.Instance:GetSubType(staticData)
                if subType and self.subViews[subType] then
                    local viewdata = self:GetViewDataForSubType(subType, staticData)
                    self.subViews[subType](viewdata)
                end
            end
        end
    end
end

function LoopActIntegrationView:GetViewDataForSubType(subType, staticData)
    local activityId = staticData.Params and staticData.Params.ActivityId or staticData.id
    if subType == 1 then
        return { ActivityId = activityId }
    end
    if subType == 2 then
        local tbl = { activityId = staticData.id }
        tbl.Type = staticData.Params_Inte and staticData.Params_Inte.Type
        return tbl
    end
    if subType == 3 then
        return { ActivityId = activityId }
    end
    if subType == 12 then
        local bgName = staticData.Params_Inte and staticData.Params_Inte.Texture or ""
        local gotoMode = staticData.Misc and staticData.Misc.ShortCutPower
        local cardId = LoopActIntegrationProxy.Instance:GetBossSceneSeasonCardId(staticData.id)
        return { Texture = bgName, Item = cardId, GoToMode = gotoMode }
    end
    if subType == ActivityCmd_pb.GACTIVITY_ACT_PAY_SIGN then
        return { ActivityId = activityId }
    end
    if subType == ActivityCmd_pb.GACTIVITY_ACT_TIERED_BUNDLE then
        return { ActivityId = activityId }
    end
    return subType == 15 and { ActivityId = activityId } or {}
end

function LoopActIntegrationView:handleClickTabCell(cellCtrl)
    if not cellCtrl then
        return
    end
    local data = cellCtrl.data
    if not data then
        return
    end
    local staticData = data.staticData
    if not staticData then
        return
    end
    local id = data.id
    local subType = nil
    subType = data.isBanner and "banner" or LoopActIntegrationProxy.Instance:GetSubType(staticData)
    if not subType or not self.subViews or not self.subViews[subType] then
        return
    end
    local viewdata = nil
    if data.isBanner then
        viewdata = data
    else
        viewdata = self:GetViewDataForSubType(subType, staticData)
    end
    local subView = self.subViews[subType](viewdata)
    if not self.currentSubView or self.currentSubView == subView then
        if self.currentSubType and self.currentSubType ~= subType then
            local prevSubView = self.subViews[self.currentSubType]()
            if prevSubView then
                prevSubView.gameObject:SetActive(false)
                if prevSubView.OnHide then
                    prevSubView:OnHide()
                end
            end
        end
    else
        self.currentSubView.gameObject:SetActive(false)
        if self.currentSubView.OnHide then
            self.currentSubView:OnHide()
        end
    end
    self.currentSubType = subType
    self.currentSubView = subView
    self.currentTab = id
    self.currentData = data
    self:RefreshHelpBtn(staticData)
    if subView then
        subView.gameObject:SetActive(true)
        if subView.OnShow then
            subView:OnShow()
        end
        if subView.OnEnter then
            if data.isBanner then
                subView:OnEnter(data)
            else
                subView:OnEnter(staticData.id)
            end
        end
    end
    self:ChangeSubSelectorOnSelect(staticData.id)
    local bgTextureName = staticData.BgTextture
    if not bgTextureName or bgTextureName == "" then
        bgTextureName = "mall_twistedegg_bg_bottom"
    end
    self:HandleSwitchBG(bgTextureName)
end

function LoopActIntegrationView:ChangeSubSelectorOnSelect(id)
    local ssCells = self.tabSelectListCtrl:GetCells()
    for i = 1, #ssCells do
        local sstab = ssCells[i].data.staticData.id
        ssCells[i]:SetSelect(sstab == id)
    end
end

function LoopActIntegrationView:RefreshHelpBtn(staticData)
    if not self.helpBtn then
        return
    end
    local helpID = staticData and staticData.HelpID
    if helpID then
        self:RegistShowGeneralHelpByHelpID(helpID, self.helpBtn)
        return
    end
    self.helpBtn:SetActive(false)
end

function LoopActIntegrationView:HandleSwitchBG(textureName)
    if self.textureName and textureName == self.textureName then
        return
    end
    if self.textureName then
        PictureManager.Instance:UnLoadUI(self.textureName, self.u_bgTex)
    end
    self.textureName = textureName
    PictureManager.Instance:SetUI(self.textureName, self.u_bgTex)
end

function LoopActIntegrationView:Destroy()
    if self.textureName then
        PictureManager.Instance:UnLoadUI(self.textureName, self.u_bgTex)
        self.textureName = nil
    end
    if self.bpView then
        self.bpView:CloseSelf()
        self.bpView = nil
    end
    if self.taskView then
        self.taskView:CloseSelf()
        self.taskView = nil
    end
    if self.taskViewType2 then
        self.taskViewType2:CloseSelf()
        self.taskViewType2 = nil
    end
    if self.flipCardView then
        self.flipCardView:CloseSelf()
        self.flipCardView = nil
    end
    if self.stepRechargeView then
        self.stepRechargeView:CloseSelf()
        self.stepRechargeView = nil
    end
    if self.returnInviteView then
        self.returnInviteView:CloseSelf()
        self.returnInviteView = nil
    end
    if self.returnInviteReturnerView then
        self.returnInviteReturnerView:CloseSelf()
        self.returnInviteReturnerView = nil
    end
    if self.returnInviteBindView then
        self.returnInviteBindView:CloseSelf()
        self.returnInviteBindView = nil
    end
    if self.tabSelectListCtrl then
        self.tabSelectListCtrl:Destroy()
        self.tabSelectListCtrl = nil
    end
    self.subViews = nil
    self.currentSubType = nil
    self.currentSubView = nil
end

return LoopActIntegrationView
