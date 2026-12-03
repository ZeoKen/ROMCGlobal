-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MainSubviews/MainViewNewTaskQuestPage.txt

autoImport("DeathPopView")
autoImport("SingleQuestCell")
autoImport("TaskQuestCell")
MainViewNewTaskQuestPage = class("MainViewNewTaskQuestPage", SubView)
local showInterval = 5

function MainViewNewTaskQuestPage:Init()
    self.traceNewVer = false
    self:InitView()
    self:AddViewEvts()
    self:AddMapEvts()
    self:InitData()
end

function MainViewNewTaskQuestPage:InitView()
    self.gameObject = self:FindGO("TaskQuestBord")
    self.seperateTraceBord = self:FindGO("SeperateTraceBord")
    self.singleTraceQuestGO = self:FindGO("SingleTraceQuest")
    self.singleTraceQuest = SingleQuestCell.new(self.singleTraceQuestGO)
    self.singleTraceQuest_TweenAlpha = self.singleTraceQuestGO:GetComponent(TweenAlpha)
    self.singleTraceQuest_TweenPos = self.singleTraceQuestGO:GetComponent(TweenPosition)
    self.singleTraceQuest:AddEventListener(QuestEvent.QuestTraceShowList, self.openMultiQuestList,
        self)
    self.multiTraceQuest = self:FindGO("MultiTraceQuest")
    self.multiTraceQuest_TweenPos = self.multiTraceQuest:GetComponent(TweenPosition)
    self.multiTraceQuest_TweenAlpha = self.multiTraceQuest:GetComponent(TweenAlpha)
    self.scrollview = self:FindGO("taskQuestScrollView", self.multiTraceQuest):GetComponent(UIScrollView)

    function self.scrollview.onDragStarted()
        self.closeTickTime = ServerTime.CurServerTime() / 1000 + showInterval
    end

    self.noneMultiQuestTip = self:FindGO("NoneMultiQuestList")
    self.noneMultiQuestTipLabel = self:FindGO("NoneMultiQuestListLabel"):GetComponent(UILabel)
    self.taskBord = self:FindChild("taskBord", self.multiTraceQuest)
    self.taskQuestTable = self.taskBord:GetComponent(UITable)
    self.questList = UIGridListCtrl.new(self.taskQuestTable, TaskQuestCell, "TaskQuestCell")
    self.questList:AddEventListener(MouseEvent.MouseClick, self.questCellClick, self)
    local objLua = self.gameObject:GetComponent(GameObjectForLua)

    function objLua.onEnable()
        self:SetQuestData()
    end

    self.taskQuestBG = self:FindGO("bgShadow")
    self.taskQuestBG_TweenPos = self.taskQuestBG:GetComponent(TweenPosition)
    self.taskQuestBG_TweenScale = self.taskQuestBG:GetComponent(TweenScale)
    self.commonQuestBtn = self:FindGO("CommonQuestBtn")
    self.commonQuestBtn_Icon = self:FindGO("icon", self.commonQuestBtn):GetComponent(UISprite)
    self.commonQuestBtn_Bg = self:FindGO("bg", self.commonQuestBtn):GetComponent(UISprite)
    self.commonQuestBtn_Bg.CurrentState = 1
    self.specialQuestBtn = self:FindGO("SpecialQuestBtn")
    self.specialQuestBtn_Icon = self:FindGO("icon", self.specialQuestBtn):GetComponent(UISprite)
    self.specialQuestBtn_Bg = self:FindGO("bg", self.specialQuestBtn):GetComponent(UISprite)
    self.specialQuestBtn_Bg.CurrentState = 0
    self.newQuestTag = self:FindGO("NewQuest", self.specialQuestBtn)
    self.newQuestTag:SetActive(false)
    self.showDetailBtn = self:FindGO("ShowDetailBtn")
    self.newQuestNotice = self:FindGO("NewQuestNotice")
    self.noticeLabel = self:FindGO("NoticeLabel"):GetComponent(UILabel)
    self.notice_TweenPos = self.newQuestNotice:GetComponent(TweenPosition)
    self.addPointNotice = self:FindGO("AddPointNotice", self.gameObject)
    self.AddPointLabel = self:FindGO("AddPointLabel", self.addPointNotice):GetComponent(UILabel)
    self.pointNotice_Tween = self.addPointNotice:GetComponent(TweenPosition)
    self:AddClickEvent(self.addPointNotice,
        function()
            if self.lvType == SceneUserEvent.BaseLevelUp then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.Charactor, viewdata = { tab = 1 } })
            elseif self.lvType == SceneUserEvent.JobLevelUp then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.SkillView })
            end
        end)
    self.closeNotice = self:FindGO("CloseNotice", self.addPointNotice)
    self:AddClickEvent(self.closeNotice,
        function()
            self:HideNotice()
        end)
end

function MainViewNewTaskQuestPage:AddViewEvts()
    self:AddClickEvent(self.commonQuestBtn,
        function()
            self:clickQuestSortBtn(1)
        end)
    self:AddClickEvent(self.specialQuestBtn,
        function()
            self.initNewTag = true
            self.newQuestTag:SetActive(false)
            self:clickQuestSortBtn(2)
        end)
    self:AddClickEvent(self.showDetailBtn,
        function()
            self:closeMultiQuestList()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.QuestTracePanel })
        end)
    self:AddClickEvent(self.newQuestNotice,
        function()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.QuestTracePanel })
        end)
end

function MainViewNewTaskQuestPage:AddMapEvts()
    self:AddListenEvt(ServiceEvent.QuestQuestUpdate, self.QuestQuestUpdate)
    self:AddListenEvt(ServiceEvent.QuestQuestList, self.QuestQuestList)
    self:AddListenEvt(ServiceEvent.QuestQuestStepUpdate, self.QuestQuestStepUpdate)
    self:AddListenEvt(QuestEvent.QuestDelete, self.questDelete)
    self:AddListenEvt(QuestEvent.QuestAdd, self.questAdd)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.ItemUpdate)
    self:AddListenEvt(MyselfEvent.MyDataChange, self.ItemUpdate)
    self:AddListenEvt(QuestEvent.ProcessChange, self.ProcessChange)
    self:AddListenEvt(QuestEvent.QuestTraceSwitch, self.questTraceSwitch)
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.handlePlayerMapChange)
    EventManager.Me():AddEventListener(QuestManualEvent.BeforeGoClick, self.taskBookQuestTrace, self)
    EventManager.Me():AddEventListener(ServantImproveEvent.BeforeGoClick, self.servantQuestTrace,
        self)
    EventManager.Me():AddEventListener(ServantImproveEvent.GotomodeTrace, self.servantQuestTrace,
        self)
    EventManager.Me():AddEventListener(MyselfEvent.MissionCommandChanged, self.handleMissionCommand,
        self)
    self:AddListenEvt(MyselfEvent.LevelUp, self.NewPointNotice, self)
end

function MainViewNewTaskQuestPage:InitData()
    self.closeTickTime = ServerTime.CurServerTime() / 1000
    self.onGoingQuestId = nil
    self.curSort = 1
    self.initNewTag = false
end

function MainViewNewTaskQuestPage:SetQuestData()
    if not self.singleTraceQuest or self.singleTraceQuest.data == nil then
        self.singleTraceQuest:SetNoneStatus()
        return
    end
    do
        local questId = self.singleTraceQuest.data.id
        local lockTrace = self.singleTraceQuest.lockTrace
        if lockTrace then
            self:ShowDirAndDis()
            return
        end
        local data = QuestProxy.Instance:getQuestDataByIdAndType(questId)
        if data then
            self.singleTraceQuest:SetData(data)
            self:ShowDirAndDis()
        else
            self.singleTraceQuest:SetNoneStatus()
        end
    end
end

function MainViewNewTaskQuestPage:adjustScrollView()
    local panel = self.scrollview.panel
    local cellCtrl = self:getTraceCellByQuestId(self.onGoingQuestId)
    if not cellCtrl or cellCtrl.indexInList == 1 then
        redlog("第一个 不滑")
        return
    end
    local bound = NGUIMath.CalculateRelativeWidgetBounds(panel.cachedTransform,
        cellCtrl.gameObject.transform)
    local offset = panel:CalculateConstrainOffset(bound.min, bound.max)
    offset = Vector3(0, offset.y + 50, 0)
    self.scrollview:MoveRelative(offset)
    xdlog("滑动", offset.y)
    cellCtrl:setISShowDir(true)
end

function MainViewNewTaskQuestPage:updateTaskQuestBordStatus()
    if not (self.closeTickTime - ServerTime.CurServerTime() / 1000 < 0) then
        return
    end
    TimeTickManager.Me():ClearTick(self, 1)
    self.questList:RemoveAll()
    if self.singleTraceQuest.groupid then
        xdlog("关闭后  该任务有组合id")
        self.singleTraceQuest:SetData(self.singleTraceQuest.questData)
        self:closeMultiQuestList()
        return
    end
    do
        local isShowDirAndDis = QuestProxy.Instance:checkIsShowDirAndDis(self.singleTraceQuest.data)
        xdlog("isShowDirAndDis", isShowDirAndDis)
        if isShowDirAndDis then
            if self.singleTraceQuest.data.id ~= self.onGoingQuestId then
                self:stopShowDirAndDis(self.onGoingQuestId)
            end
            self:closeMultiQuestList()
            local data = QuestProxy.Instance:getQuestDataByIdAndType(self.singleTraceQuest.data.id)
            if not data then
                redlog("no data")
            end
            self.singleTraceQuest:SetData(self.singleTraceQuest.data)
            self:ShowDirAndDis()
        else
            self:closeMultiQuestList()
            self.singleTraceQuest:SetNoneStatus()
        end
    end
end

function MainViewNewTaskQuestPage:RefreshQuestTraceMapLimit()
    if not self.mapLimitGroup then
        return
    end
    local questIns = QuestProxy.Instance
    local questId = self.singleTraceQuest.data and self.singleTraceQuest.data.id
    local isValid
    if not questId or isValid then
        return
    end
    self:stopShowDirAndDis(self.onGoingQuestId)
    do
        local list = questIns:getValidAcceptQuestList(true, self.mapLimitGroup)
        local single = list and list[1]
        self.singleTraceQuest:SetData(single)
        self:ShowDirAndDis()
    end
end

function MainViewNewTaskQuestPage:QuestQuestUpdate(note)
    xdlog("QuestQuestUpdate")
    if not self.singleTraceQuest or self.singleTraceQuest.data == nil then
        self.singleTraceQuest:SetNoneStatus()
    else
        local questId = self.singleTraceQuest.data.id
        local data = QuestProxy.Instance:getQuestDataByIdAndType(questId)
        if not data or not data.trace then
            self.singleTraceQuest:SetNoneStatus()
        else
            self:SetQuestData()
        end
    end
    QuestProxy.Instance:checkIfNeedRemoveGuideView()
end

function MainViewNewTaskQuestPage:QuestQuestList()
    local id = LocalSaveProxy.Instance:getLastTraceQuestId()
    local data = QuestProxy.Instance:getQuestDataByIdAndType(id)
    if data then
        self.singleTraceQuest:SetData(data)
        self:ShowDirAndDis()
    end
    QuestProxy.Instance:checkIfNeedRemoveGuideView()
end

function MainViewNewTaskQuestPage:QuestQuestStepUpdate(note)
    local data = note.body
    local questId = data.id
    local curTraceQuestID = self.singleTraceQuest
        and self.singleTraceQuest.data
        and self.singleTraceQuest.data.id
    if curTraceQuestID then
        if curTraceQuestID and curTraceQuestID == questId then
            local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
            self.singleTraceQuest:SetData(questData)
            self:ShowDirAndDis()
        end
    else
        redlog("当前无任务 挂")
        local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
        self.singleTraceQuest:SetData(questData)
    end
    QuestProxy.Instance:checkIfNeedRemoveGuideView()
end

function MainViewNewTaskQuestPage:ItemUpdate()
    if not self.singleTraceQuest or self.singleTraceQuest.data == nil then
        return
    end
    do
        local data = self.singleTraceQuest.data
        if data and QuestProxy.Instance:checkUpdateWithItemUpdate(data) then
            self:SetQuestData()
        end
    end
end

function MainViewNewTaskQuestPage:ProcessChange(note)
    local data = note.body
    local questId = data.id
    if self.singleTraceQuest
        and self.singleTraceQuest.data ~= nil
        and questId == self.singleTraceQuest.data.id then
        self:SetQuestData()
    end
end

function MainViewNewTaskQuestPage:handlePlayerMapChange(note)
    MyselfProxy.Instance:SetQuestRepairMode(false)
    self:RefreshMapLimitQuest()
    self:RefreshQuestTraceMapLimit()
    local curRaidId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
    if 0 ~= curRaidId then
        local raidConfig = Table_MapRaid[curRaidId]
        local showTrace = not not (raidConfig
            and raidConfig.Feature
            and 0 < raidConfig.Feature & FeatureDefines_MapRaid.DefineAsCommonMap)
        if not showTrace then
            self.isInFuben = true
            self.seperateTraceBord:SetActive(false)
            return
        end
    end
    if note.type == LoadSceneEvent.StartLoad then
        self.isInFuben = false
        self.seperateTraceBord:SetActive(true)
        self:closeMultiQuestList()
        return
    end
    local data = note.body
    if data.dmapID == 0 then
        if not self.isInHand then
            self.seperateTraceBord:SetActive(true)
            self:closeMultiQuestList()
        end
        self.isInFuben = false
        self:sendNotification(UIEvent.CloseUI, DeathPopView.ViewType)
    else
        local raidConfig = Table_MapRaid[data.dmapID]
        local showTrace = raidConfig
            and raidConfig.Feature
            and 0 < raidConfig.Feature & FeatureDefines_MapRaid.DefineAsCommonMap
        if showTrace then
            self.isInFuben = false
            self.seperateTraceBord:SetActive(true)
            self:closeMultiQuestList()
        else
            self.isInFuben = true
            self.seperateTraceBord:SetActive(false)
        end
    end
end

function MainViewNewTaskQuestPage:questDelete(note)
    local data = note.body
    local curTraceQuestID = self.singleTraceQuest
        and self.singleTraceQuest.data
        and self.singleTraceQuest.data.id
    if not curTraceQuestID then
        return
    end
    for i = 1, #data do
        local single = data[i]
        if single.id == curTraceQuestID then
            if self:checkQuestTraceHide(single.id) then
                self.singleTraceQuest:SetNoneStatus()
            end
            FunctionQuest.Me():handleMissShutdown(single.id)
            break
        end
    end
end

function MainViewNewTaskQuestPage:questAdd(note)
    if not self.singleTraceQuest.curTracingQuestId or not self.singleTraceQuest.isMainTrace then
        redlog("非主线任务  不自动跳转继承")
        return
    end
    local data = note.body
    local tempQuestData = {}
    for i = 1, #data do
        local single = data[i]
        local qData = nil
        local singleStatus = 0
        if QuestProxy.Instance:getQuestDataByIdAndType(single, SceneQuest_pb.EQUESTLIST_ACCEPT) then
            qData = QuestProxy.Instance:getQuestDataByIdAndType(single,
                SceneQuest_pb.EQUESTLIST_ACCEPT)
            singleStatus = 1
        elseif QuestProxy.Instance:getQuestDataByIdAndType(single, SceneQuest_pb.EQUESTLIST_SUBMIT) then
            qData = QuestProxy.Instance:getQuestDataByIdAndType(single,
                SceneQuest_pb.EQUESTLIST_SUBMIT)
            singleStatus = 2
        end
        if qData then
            local cellData = {
                questData = qData,
                type = qData.questListType,
                status = singleStatus
            }
            table.insert(tempQuestData, cellData)
        end
    end
    if not tempQuestData or not (0 < #tempQuestData) then
        return
    end
    table.sort(tempQuestData, MainViewNewTaskQuestPage.QuestTraceItemSortFunc)
    local questNotice = false
    for i = 1, #tempQuestData do
        local targetQuest = tempQuestData[i].questData
        if targetQuest and targetQuest.type == QuestDataType.QuestDataType_DAILY then
            self.singleTraceQuest:SetNoneStatus()
            self:NewQuestNotice(targetQuest)
            return
        end
        if not targetQuest or not targetQuest:IsPrequest(self.singleTraceQuest.curTracingQuestId) then
            if not questNotice then
                self:NewQuestNotice(targetQuest)
                questNotice = true
            end
        elseif self:checkQuestForceToIgnore(targetQuest.id) then
            self.singleTraceQuest:SetNoneStatus()
        else
            self.singleTraceQuest:SetData(targetQuest)
            if tempQuestData[i].status ~= 2 then
                self.singleTraceQuest:SetData(targetQuest)
                self:ShowDirAndDis()
                return
            end
            self.singleTraceQuest:SetNoneStatus()
        end
    end
end

function MainViewNewTaskQuestPage:questTraceSwitch(note)
    local data = note.body
    local questData = QuestProxy.Instance:getQuestDataByIdAndType(data.id)
    if questData then
        self.singleTraceQuest:SetData(questData)
        self:ShowDirAndDis()
    end
end

function MainViewNewTaskQuestPage:NewQuestNotice(questData)
    xdlog("新任务推送！")
    local map = questData.map
    if not map then
        return
    end
    local mapData = Table_Map[map]
    if mapData then
        self.notice_TweenPos:ResetToBeginning()
        self.notice_TweenPos:PlayForward()
        self.noticeLabel.text = string.format(ZhString.TaskQuestCell_NewQuestNotice, mapData.CallZh)
        return
    end
    redlog("任务指定地图Map中缺少配置！")
end

function MainViewNewTaskQuestPage:handleMissionCommand(note)
    local data = note.data
    local oldCmd = data[1]
    local newCmd = data[2]
    local oldQuestId, newQuestId = nil
    if oldCmd then
        oldQuestId = oldCmd.args.custom
    end
    if newCmd then
        newQuestId = newCmd.args.custom
    end
    if oldQuestId and oldQuestId ~= newQuestId and self.singleTraceQuest then
        self.singleTraceQuest:setIsOngoing(false)
    end
    if newQuestId and oldQuestId ~= newQuestId and self.singleTraceQuest then
        self.singleTraceQuest:setIsOngoing(true)
    end
end

function MainViewNewTaskQuestPage:ShowDirAndDis()
    if self.singleTraceQuest and self.singleTraceQuest.data then
        local id = self.singleTraceQuest.data.id
        local data = self.singleTraceQuest.data
        self.onGoingQuestId = id
        local args = ReusableTable.CreateTable()
        local questData = data
        args.questData = questData
        args.owner = self.singleTraceQuest
        args.callback = self.singleTraceQuest.Update
        FunctionQuestDisChecker.Me():AddQuestCheck(args)
        ReusableTable.DestroyAndClearTable(args)
        FunctionQuest.Me():addQuestMiniShow(questData)
        FunctionQuest.Me():addMonsterNamePre(questData)
        LocalSaveProxy.Instance:setLastTraceQuestId(self.onGoingQuestId)
    end
end

function MainViewNewTaskQuestPage:ShowQuestListDirAndDis(cellCtrl)
    self.onGoingQuestId = cellCtrl.data.id
    local args, questData
    if not self.isInFuben then
        args = ReusableTable.CreateTable()
        questData = cellCtrl.data
        args.questData = questData
        args.owner = cellCtrl
        args.callback = cellCtrl.Update
        FunctionQuestDisChecker.Me():AddQuestCheck(args)
        ReusableTable.DestroyAndClearTable(args)
        FunctionQuest.Me():addQuestMiniShow(questData)
        FunctionQuest.Me():addMonsterNamePre(questData)
        cellCtrl:setISShowDir(true)
        LocalSaveProxy.Instance:setLastTraceQuestId(self.onGoingQuestId)
        return
    end
    local curID = Game.MapManager:GetRaidID() or 0
    if curID == cellCtrl.data.map then
        args = ReusableTable.CreateTable()
        questData = cellCtrl.data
        args.questData = questData
        args.owner = cellCtrl
        args.callback = cellCtrl.Update
        FunctionQuestDisChecker.Me():AddQuestCheck(args)
        ReusableTable.DestroyAndClearTable(args)
        FunctionQuest.Me():addQuestMiniShow(questData)
        FunctionQuest.Me():addMonsterNamePre(questData)
        cellCtrl:setISShowDir(true)
        LocalSaveProxy.Instance:setLastTraceQuestId(self.onGoingQuestId)
        return
    else
        return
    end
end

function MainViewNewTaskQuestPage:ShowCombinedQuestDirAndDis(cellCtrl)
    if not cellCtrl.questList or not (0 < #cellCtrl.questList) then
        redlog("questList长度不够")
        return
    end
    if cellCtrl.curChoose.id == self.onGoingQuestId and not noSwitch then
        cellCtrl:SwitchTracedQuestInCombinedGroup()
    end
    helplog("切换后的ID", cellCtrl.curChoose.id)
    self.onGoingQuestId = cellCtrl.curChoose.id
    cellCtrl.questData.curTraceQuest = self.onGoingQuestId
    local args, questData
    if not self.isInFuben then
        args = ReusableTable.CreateTable()
        questData = cellCtrl.curChoose
        args.questData = questData
        args.owner = cellCtrl
        args.callback = cellCtrl.Update
        FunctionQuestDisChecker.Me():AddQuestCheck(args)
        ReusableTable.DestroyAndClearTable(args)
        FunctionQuest.Me():addQuestMiniShow(questData)
        FunctionQuest.Me():addMonsterNamePre(questData)
        LocalSaveProxy.Instance:setLastTraceQuestId(self.onGoingQuestId)
        return
    end
    local curID = Game.MapManager:GetRaidID() or 0
    if curID == cellCtrl.data.map then
        args = ReusableTable.CreateTable()
        questData = cellCtrl.curChoose
        args.questData = questData
        args.owner = cellCtrl
        args.callback = cellCtrl.Update
        FunctionQuestDisChecker.Me():AddQuestCheck(args)
        ReusableTable.DestroyAndClearTable(args)
        FunctionQuest.Me():addQuestMiniShow(questData)
        FunctionQuest.Me():addMonsterNamePre(questData)
        LocalSaveProxy.Instance:setLastTraceQuestId(self.onGoingQuestId)
        return
    else
        return
    end
end

function MainViewNewTaskQuestPage:stopShowDirAndDis(id)
    if not id then
        return
    end
    FunctionQuest.Me():stopQuestMiniShow(id)
    if not self.singleTraceQuest
        or not self.singleTraceQuest.data
        or self.singleTraceQuest.data.id ~= id then
        redlog("steopshowdirand Dis 不满足条件")
    else
        FunctionQuestDisChecker.RemoveQuestCheck(id)
        self.singleTraceQuest:SetNoneStatus()
    end
end

function MainViewNewTaskQuestPage:stopShowQuestListDirAndDis(id)
    if not id then
        return
    end
    FunctionQuest.Me():stopQuestMiniShow(id)
    local cells = self.questList:GetCells()
    for j = 1, #cells do
        local cell = cells[j]
        local data = cell.data
        if cell.curChoose and cell.curChoose.id == id then
            FunctionQuestDisChecker.RemoveQuestCheck(id)
            cell:setISShowDir(false)
            break
        end
        if data and id == data.id then
            FunctionQuestDisChecker.RemoveQuestCheck(id)
            cell:setISShowDir(false)
            break
        end
    end
end

function MainViewNewTaskQuestPage:getTraceCellByQuestId(id, type)
    if not id then
        return
    end
    local cells = self.questList:GetCells()
    if Table_FinishTraceInfo and Table_FinishTraceInfo[id] then
        local groupid = Table_FinishTraceInfo[id].QuestKey
        for i = 1, #cells do
            local cell = cells[i]
            if cell.groupid and cell.groupid == groupid then
                return cell, i
            end
        end
    end
    for j = 1, #cells do
        local cell = cells[j]
        local data = cell.data
        if data and id == data.id and not type then
            return cell, j
        end
        if data and id == data.id and type == data.type then
            return cell, j
        end
    end
end

function MainViewNewTaskQuestPage:openMultiQuestList(cellCtrl)
    self.singleTraceQuest_TweenAlpha:PlayForward()
    self.singleTraceQuest_TweenPos:PlayForward()
    self.multiTraceQuest_TweenPos:PlayForward()
    self.multiTraceQuest_TweenAlpha:PlayForward()
    self.taskQuestBG_TweenScale:PlayForward()
    self.taskQuestBG_TweenPos:PlayForward()
    self.singleTraceQuest:ShowChooseEffect(false)
    self:SetTracedQuestList()
    self.closeTickTime = ServerTime.CurServerTime() / 1000 + showInterval
    TimeTickManager.Me():CreateTick(0, 1000, self.updateTaskQuestBordStatus, self, 1)
    if not self.initNewTag then
        local isNew = self:CheckTraceNewTag()
        self.newQuestTag:SetActive(isNew)
    end
end

function MainViewNewTaskQuestPage:closeMultiQuestList()
    self.singleTraceQuest_TweenAlpha:PlayReverse()
    self.singleTraceQuest_TweenPos:PlayReverse()
    self.multiTraceQuest_TweenPos:PlayReverse()
    self.multiTraceQuest_TweenAlpha:PlayReverse()
    self.taskQuestBG_TweenScale:PlayReverse()
    self.taskQuestBG_TweenPos:PlayReverse()
    self.singleTraceQuest:ShowChooseEffect(true)
    TimeTickManager.Me():ClearTick(self, 1)
end

function MainViewNewTaskQuestPage:SetTracedQuestList()
    local questIns = QuestProxy.Instance
    local list = questIns:getValidAcceptQuestList(true, self.mapLimitGroup)
    if self.curSort == 2 then
        local traceDatas = questIns:getTraceDatas()
        if traceDatas and not self.mapLimitGroup then
            for i = 1, #traceDatas do
                table.insert(list, traceDatas[i])
            end
        end
        QuestProxy.Instance:SetTraceCellCount(#list)
        local dahuangTrace = questIns:GetTraceDahuangQuestData()
        if dahuangTrace then
            for i = 1, #dahuangTrace do
                local single = dahuangTrace[i]
                table.insert(list, single)
            end
        end
        local acceptMainQuest = questIns:GetCanAcceptMainQuestList()
        if acceptMainQuest then
            for i = 1, #acceptMainQuest do
                table.insert(list, acceptMainQuest[i])
            end
        end
    end
    list = self:sortQuestList(list)
    self:sortPoriorty(list)
    self.questList:ResetDatas(list)
    self.noneMultiQuestTip:SetActive(not not (list and #list == 0))
    self.scrollview:ResetPosition()
    self:adjustScrollView()
end

local sortQuestType = { 1, 3, 6, 7, 21, 22 }

function MainViewNewTaskQuestPage:sortMultiQuestList(list)
    if not list or #list == 0 then
        return
    end
    local tempResult = {}
    for i = 1, #list do
        local single = list[i]
        local colorFromServer = single and single.staticData and single.staticData.ColorFromServer
            or 99
        if self.curSort == 1 then
            if single.trace and 0 < TableUtility.ArrayFindIndex(sortQuestType, colorFromServer) then
                table.insert(tempResult, single)
            end
        elseif self.curSort == 2
            and TableUtility.ArrayFindIndex(sortQuestType, colorFromServer) == 0 then
            table.insert(tempResult, single)
        end
    end
    return tempResult
end

function MainViewNewTaskQuestPage:sortQuestList(list)
    local tempResult = ReusableTable.CreateTable()
    local Result = ReusableTable.CreateTable()
    local curMap = Game.MapManager:GetMapID()
    local worldGroup, isWorldMap = self:CheckWorldQuestMap()
    local finishList = QuestProxy.Instance:getQuestListInOrder(SceneQuest_pb.EQUESTLIST_SUBMIT)
    if 0 < #list then
        for i = 1, #list do
            local single = list[i]
            local questid = list[i].id
            local singleItem = tempResult[questid]
            if singleItem then
                redlog("出现重复ID!", questid)
            end
            if not Table_FinishTraceInfo or not Table_FinishTraceInfo[questid] then
                if isWorldMap then
                    if single.type == "world"
                        or single.type == "worldboss"
                        or single.type == "acc_world"
                        or single.type == "acc_daily_world" then
                        for i2 = 1, #GameConfig.Quest.worldquestmap[worldGroup].map do
                            if GameConfig.Quest.worldquestmap[worldGroup].map[i2] == single.map then
                                tempResult[questid] = single
                                tempResult[questid].isCombined = false
                                break
                            end
                            FunctionQuestDisChecker.RemoveQuestCheck(single.id)
                        end
                    else
                        tempResult[questid] = single
                        tempResult[questid].isCombined = false
                    end
                elseif single.type == "world"
                    or single.type == "worldboss"
                    or single.type == "acc_world"
                    or single.type == "acc_daily_world" then
                    FunctionQuestDisChecker.RemoveQuestCheck(single.id)
                else
                    tempResult[questid] = single
                    tempResult[questid].isCombined = false
                end
            else
                local traceGroupID = Table_FinishTraceInfo[questid].QuestKey
                if tempResult[traceGroupID] then
                    single.isFinish = false
                    table.insert(tempResult[traceGroupID].questList, single)
                else
                    tempResult[traceGroupID] = {}
                    tempResult[traceGroupID].isCombined = true
                    tempResult[traceGroupID].curTraceQuest = self.onGoingQuestId
                    tempResult[traceGroupID].groupid = traceGroupID
                    if not tempResult[traceGroupID].type then
                        tempResult[traceGroupID].type = single.type
                    end
                    if not tempResult[traceGroupID].orderId then
                        tempResult[traceGroupID].orderId = questid
                    end
                    tempResult[traceGroupID].questList = {}
                    single.isFinish = false
                    table.insert(tempResult[traceGroupID].questList, single)
                end
            end
        end
    end
    for i = 1, #finishList do
        local single = finishList[i]
        if Table_FinishTraceInfo and Table_FinishTraceInfo[single.id] then
            local traceGroupID = Table_FinishTraceInfo[single.id].QuestKey
            if tempResult[traceGroupID] then
                single.isFinish = true
                table.insert(tempResult[traceGroupID].questList, single)
            end
        end
    end
    for _, temp in pairs(tempResult) do
        table.insert(Result, temp)
    end
    return Result
end

function MainViewNewTaskQuestPage:questCellClick(cellCtrl)
    if not cellCtrl or not cellCtrl.data then
        return
    end
    if cellCtrl.data.type == "world" or cellCtrl.data.type == "worldboss" then
        xdlog("尝试移除点击")
        LocalSaveProxy.Instance:RemoveWorldQuestTrace(cellCtrl.data.id)
    end
    if cellCtrl.groupid then
        xdlog("任务有组")
        self:stopShowDirAndDis(self.onGoingQuestId)
        self:ShowCombinedQuestDirAndDis(cellCtrl)
        Game.QuestMiniMapEffectManager:ShowMiniMapDirEffect(cellCtrl.curChoose.id)
        local data = QuestProxy.Instance:getQuestDataByIdAndType(cellCtrl.data.id)
        self.singleTraceQuest:SetData(cellCtrl.questData)
        return
    end
    local canAutoExcute = QuestProxy.Instance:checkMainQuestAutoExcute(cellCtrl.data)
    xdlog("canAutoExcute", canAutoExcute, cellCtrl.data.id)
    if canAutoExcute then
        FunctionQuest.Me():executeQuest(cellCtrl.data)
    end
    if cellCtrl.data.id ~= self.onGoingQuestId then
        self:stopShowQuestListDirAndDis(self.onGoingQuestId)
    end
    local data = QuestProxy.Instance:getQuestDataByIdAndType(cellCtrl.data.id)
    if not data then
        redlog("no data")
    end
    self.singleTraceQuest:SetData(data)
    self:ShowQuestListDirAndDis(cellCtrl)
    self:ShowDirAndDis()
    Game.QuestMiniMapEffectManager:ShowMiniMapDirEffect(cellCtrl.data.id)
end

function MainViewNewTaskQuestPage:clickQuestSortBtn(type)
    self.curSort = type
    if type == 1 then
        self.commonQuestBtn_Bg.CurrentState = 1
        self.specialQuestBtn_Bg.CurrentState = 0
        self.commonQuestBtn_Icon.color = LuaGeometry.GetTempVector4(0.3843137254901961,
            0.4392156862745098, 0.49019607843137253, 1)
        self.specialQuestBtn_Icon.color = LuaGeometry.GetTempVector4(0.7294117647058823,
            0.7686274509803922, 0.8470588235294118, 1)
    elseif type == 2 then
        self.commonQuestBtn_Bg.CurrentState = 0
        self.specialQuestBtn_Bg.CurrentState = 1
        self.commonQuestBtn_Icon.color = LuaGeometry.GetTempVector4(0.7294117647058823,
            0.7686274509803922, 0.8470588235294118, 1)
        self.specialQuestBtn_Icon.color = LuaGeometry.GetTempVector4(0.3843137254901961,
            0.4392156862745098, 0.49019607843137253, 1)
    end
    self.closeTickTime = ServerTime.CurServerTime() / 1000 + showInterval
    self:SetTracedQuestList()
end

function MainViewNewTaskQuestPage:taskBookQuestTrace(cell)
    local isShowDirAndDis = QuestProxy.Instance:checkIsShowDirAndDis(cell.data.data.questData)
    if cell.data.data.questData.id ~= self.onGoingQuestId then
        self:stopShowDirAndDis(self.onGoingQuestId)
    end
    self:closeMultiQuestList()
    self.singleTraceQuest:SetData(cell.data.data.questData, true)
    self:ShowDirAndDis()
    self.questList:RemoveAll()
    EventManager.Me():DispatchEvent(QuestManualEvent.GoClick, self)
end

function MainViewNewTaskQuestPage:servantQuestTrace(note)
    local questData = note.data and note.data.questData
    if not questData then
        return
    end
    if questData.id ~= self.onGoingQuestId then
        self:stopShowDirAndDis(self.onGoingQuestId)
    end
    self.singleTraceQuest:SetData(questData, true)
    self:ShowDirAndDis()
    EventManager.Me():DispatchEvent(QuestManualEvent.GoClick, self)
end

function MainViewNewTaskQuestPage:checkQuestTraceHide(questid)
    local config = GameConfig.NoviceTargetPointCFG.CloseQuestTrace
    if not config then
        return false
    end
    return 0 < TableUtility.ArrayFindIndex(config, questid)
end

function MainViewNewTaskQuestPage:checkQuestForceToIgnore(questid)
    local config = GameConfig.NoviceTargetPointCFG.ForceCloseQuest
    if not config then
        return false
    end
    return 0 < TableUtility.ArrayFindIndex(config, questid)
end

function MainViewNewTaskQuestPage.QuestTraceItemSortFunc(a, b)
    local a_Quest = a.questData
    local b_Quest = b.questData
    if a_Quest.questListType == b_Quest.questListType then
        local a_QuestType = a_Quest.type
        local b_QuestType = b_Quest.type
        if a_QuestType == b_QuestType then
            return a_Quest.id < b_Quest.id
        end
        local leftWeight, rightWeight = nil
        if QuestData.QuestDataTypeSortWeight[a_QuestType] then
            leftWeight = QuestData.QuestDataTypeSortWeight[a_QuestType]
        else
            leftWeight = 0
        end
        if QuestData.QuestDataTypeSortWeight[b_QuestType] then
            rightWeight = QuestData.QuestDataTypeSortWeight[b_QuestType]
        else
            rightWeight = 0
        end
        if leftWeight ~= 0 or rightWeight ~= 0 then
            return rightWeight < leftWeight
        else
            return a.questData.id < b.questData.id
        end
    else
        return a_Quest.questListType < b_Quest.questListType
    end
end

local function func(t1, t2)
    if t1.type == t2.type then
        if not t1.staticData or t1.staticData.IconFromServer ~= 6 then
            if not t2.staticData or t2.staticData.IconFromServer ~= 6 then
                if t1.staticData and t1.staticData.IconFromServer == 6 then
                    leftWeight = 90
                    return
                end
                if t1.type == QuestDataType.QuestDataType_WANTED then
                    return t1.time > t2.time
                end
                if not t1.staticData or t1.staticData.IconFromServer ~= 7 then
                    if not t2.staticData or t2.staticData.IconFromServer ~= 7 then
                        return t1.orderId < t2.orderId
                    end
                end
                local leftWeight2 = 80
                leftWeight2 = (not t1.staticData or t1.staticData.IconFromServer ~= 7) and 0 or 80
                local rightWeight = 80
                rightWeight = (not t2.staticData or t2.staticData.IconFromServer ~= 7) and 0 or 80
                if leftWeight2 ~= 0 or rightWeight ~= 0 then
                    if leftWeight2 ~= 80 or rightWeight ~= 80 then
                        return rightWeight < leftWeight2
                    else
                        return t1.orderId < t2.orderId
                    end
                else
                    return t1.orderId < t2.orderId
                end
            end
        end
        local leftWeight2 = 90
        leftWeight2 = (not t1.staticData or t1.staticData.IconFromServer ~= 6) and 0 or 90
        local rightWeight = 90
        rightWeight = (not t2.staticData or t2.staticData.IconFromServer ~= 6) and 0 or 90
        if leftWeight2 ~= 0 or rightWeight ~= 0 then
            if leftWeight2 ~= 90 or rightWeight ~= 90 then
                return rightWeight < leftWeight2
            else
                return t1.orderId < t2.orderId
            end
        else
            return t1.orderId < t2.orderId
        end
    elseif t1.type ~= t2.type then
        local leftWeight2 = 200
        if not t1.staticData or t1.staticData.IconFromServer ~= 6 then
            if not t1.staticData or t1.staticData.IconFromServer ~= 7 then
                if not t1.staticData or t1.staticData.IconFromServer ~= 5 then
                    if not t1.staticData or t1.staticData.IconFromServer ~= 1 then
                        if not t1.staticData or t1.staticData.IconFromServer ~= 2 then
                            if not t1.staticData or t1.staticData.IconFromServer ~= 3 then
                                if not t1.staticData or t1.staticData.IconFromServer ~= 4 then
                                    if not t1.staticData or t1.staticData.IconFromServer ~= 20 then
                                        leftWeight2 = t1.type == QuestDataType.QuestDataType_DAHUANG
                                            and 210
                                            or t1.type == QuestDataType.QuestDataType_INVADE and 200
                                            or t1.type
                                                == QuestDataType.QuestDataType_ACTIVITY_TRACEINFO
                                                and 180
                                            or t1.type == QuestDataType.QuestDataType_MAIN and 60
                                            or t1.type == QuestDataType.QuestDataType_WANTED and 50
                                            or t1.type == QuestDataType.QuestDataType_SEALTR and 40
                                            or t1.type == QuestDataType.QuestDataType_DAILY and 30
                                            or t1.type == QuestDataType.QuestDataType_ELITE and 20
                                            or t1.type == QuestDataType.QuestDataType_BRANCH and 10
                                            or 0
                                    else
                                        leftWeight2 = 90
                                    end
                                else
                                    leftWeight2 = 20
                                end
                            else
                                leftWeight2 = 10
                            end
                        else
                            leftWeight2 = 30
                        end
                    else
                        leftWeight2 = 60
                    end
                else
                    leftWeight2 = 70
                end
            else
                leftWeight2 = 80
            end
        else
            leftWeight2 = 100
        end
        local rightWeight = 200
        if not t2.staticData or t2.staticData.IconFromServer ~= 6 then
            if not t2.staticData or t2.staticData.IconFromServer ~= 7 then
                if not t2.staticData or t2.staticData.IconFromServer ~= 5 then
                    if not t2.staticData or t2.staticData.IconFromServer ~= 1 then
                        if not t2.staticData or t2.staticData.IconFromServer ~= 2 then
                            if not t2.staticData or t2.staticData.IconFromServer ~= 3 then
                                if not t2.staticData or t2.staticData.IconFromServer ~= 4 then
                                    if not t2.staticData or t2.staticData.IconFromServer ~= 20 then
                                        rightWeight = t2.type == QuestDataType.QuestDataType_DAHUANG
                                            and 210
                                            or t2.type == QuestDataType.QuestDataType_INVADE and 200
                                            or t2.type
                                                == QuestDataType.QuestDataType_ACTIVITY_TRACEINFO
                                                and 180
                                            or t2.type == QuestDataType.QuestDataType_MAIN and 60
                                            or t2.type == QuestDataType.QuestDataType_WANTED and 50
                                            or t2.type == QuestDataType.QuestDataType_SEALTR and 40
                                            or t2.type == QuestDataType.QuestDataType_DAILY and 30
                                            or t2.type == QuestDataType.QuestDataType_ELITE and 20
                                            or t2.type == QuestDataType.QuestDataType_BRANCH and 10
                                            or 0
                                    else
                                        rightWeight = 90
                                    end
                                else
                                    rightWeight = 20
                                end
                            else
                                rightWeight = 10
                            end
                        else
                            rightWeight = 30
                        end
                    else
                        rightWeight = 60
                    end
                else
                    rightWeight = 70
                end
            else
                rightWeight = 80
            end
        else
            rightWeight = 100
        end
        if leftWeight2 ~= 0 or rightWeight ~= 0 then
            return rightWeight < leftWeight2
        else
            return t1.orderId < t2.orderId
        end
    end
end

function MainViewNewTaskQuestPage:sortPoriorty(questList)
    if questList ~= nil and #questList ~= 0 then
        table.sort(questList, func)
    end
end

function MainViewNewTaskQuestPage:CheckTraceNewTag()
    local list = LocalSaveProxy.Instance:GetWorldQuestTraceList()
    if not list then
        return false
    end
    local isNew = false
    for k, v in pairs(list) do
        if v == false then
            isNew = true
            break
        end
    end
    return isNew
end

function MainViewNewTaskQuestPage:CheckWorldQuestMap()
    local curMapId = Game.MapManager:GetMapID()
    if not GameConfig or not GameConfig.Quest then
        return
    end
    if not GameConfig.Quest.worldquestmap or type(GameConfig.Quest.worldquestmap[1].map) ~= "table" then
        return nil, false
    end
    local mapGroup = GameConfig.Quest.worldquestmap
    for k, v in pairs(mapGroup) do
        for i = 1, #v.map do
            if curMapId == v.map[i] then
                return k, true
            end
        end
    end
    return nil, false
end

function MainViewNewTaskQuestPage:RefreshMapLimitQuest()
    local curMap = Game.MapManager:GetMapID()
    local config = GameConfig.Quest.QuestHideMapGroup
    if not config then
        return
    end
    for k, v in pairs(config) do
        if v.map and 0 < #v.map then
            for i = 1, #v.map do
                if v.map[i] == curMap then
                    local menuid = v.MenuID or 0
                    if not FunctionUnLockFunc.Me():CheckCanOpen(menuid) then
                        self.mapLimitGroup = k
                        return
                    end
                end
            end
        end
    end
    self.mapLimitGroup = nil
end

function MainViewNewTaskQuestPage:handleNewMenu(note)
    self:RefreshMapLimitQuest()
    local data = note.body
    if not data then
        return
    end
    do
        local list = data.list
        if not list or not (0 < #list) then
            return
        end
        local groupid = self.mapLimitGroup or 1
        local refreshMenuId = GameConfig.Quest.QuestHideMapGroup[groupid].MenuID or 9961
        if 0 < TableUtility.ArrayFindIndex(list, refreshMenuId) then
            xdlog("Menu解锁")
        end
    end
end

function MainViewNewTaskQuestPage:NewPointNotice(note)
    self.pointNotice_Tween:ResetToBeginning()
    self.pointNotice_Tween:PlayForward()
    local data = note.body
    self.lvType = data.lvType
    if lvType == SceneUserEvent.BaseLevelUp then
        self.AddPointLabel.text = ZhString.LevelUpNotice_Base
    elseif lvType == SceneUserEvent.JobLevelUp then
        self.AddPointLabel.text = ZhString.LevelUpNotice_Job
    end
end

function MainViewNewTaskQuestPage:HideNotice()
    self.pointNotice_Tween:ResetToBeginning()
end
