-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/QuestAction/FunctionQuest.txt

FunctionQuest = class("FunctionQuest", EventDispatcher)
autoImport("GuideMaskView")
autoImport("VideoPanel")
FunctionQuest.UpdateTraceInfo = "MAINVIEWTASKQUESTPAGE_UPDATETRACEINFO"
FunctionQuest.RemoveTraceInfo = "MAINVIEWTASKQUESTPAGE_REMOVETRACEINFO"
FunctionQuest.AddTraceInfo = "MAINVIEWTASKQUESTPAGE_ADDTRACEINFO"
FunctionQuest.DefaultTriggerInfinite = 99999
FunctionQuest.DefaultEffectTriggerInfinite = 20
local cmdArgs = {}
local tempPos = LuaVector3()

function FunctionQuest.Me()
    if nil == FunctionQuest.me then
        FunctionQuest.me = FunctionQuest.new()
    end
    return FunctionQuest.me
end

function FunctionQuest:ctor()
    self.triggerCheck = Game.AreaTrigger_Mission
    self.iconAtlas = { "itemIcon", "skillIcon", "uiIcon", "npcIcon", "interactiveIcon" }
    self:Init_AudioPreDL()
end

function FunctionQuest:handleCameraQuestStart(pos)
    local temp = GameObject("Temp")
    temp.transform.position = pos
    self.go = temp
    if not ((FunctionCameraEffect.Me())):Bussy() then
        self.cft = CameraEffectFocusTo.new(temp.transform, CameraConfig.NPC_Dialog_ViewPort, 0.6,
            function()
                TimeTickManager.Me():CreateOnceDelayTick(1000,
                    function(owner, deltaTime)
                        self:handleCameraquestEnd()
                    end,
                    self)
            end)
        FunctionCameraEffect.Me():Start(self.cft)
    end
end

function FunctionQuest:handleCameraquestEnd(msg)
    FunctionCameraEffect.Me():End(self.cft)
    self.cft = nil
    GameObject.Destroy(self.go)
    self.go = nil
end

function FunctionQuest:test()
    local datas = {}
    datas.items = {}
    local data = {}
    data = {}
    data.id = 40301
    data.count = 2
    table.insert(datas.items, data)
    ServiceItemProxy.Instance:RecvItemShow(datas)
end

local function questStepOnFunc(callbackData)
    helplog("quest StepOn", questId)
    if callbackData.endfunc and callbackData.endfunc == 1 then
        Game.PlotStoryManager:AddUIView(Game.PlotStoryManager.PlotStoryUIId)
    end
    QuestProxy.Instance:notifyQuestState(callbackData.scope, callbackData.id)
end

local _clientStepTypeFunc = {
    brickShadow = function(questData)
        local imageRaidId = ServicePlayerProxy.Instance:GetCurMapImageId()
        FunctionShadowBricks.Me():Launch(imageRaidId, questData)
    end,
    brickShadowFinished = function(questData)
        local function finishCall()
            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                questData.staticData.FinishJump)
        end

        FunctionShadowBricks.Me():SetQuestFinishCallback(finishCall)
    end,
    showMiniMapPart = function(questData)
        GameFacade.Instance:sendNotification(MiniMapEvent.ActivePart,
            { questData.params.ids, questData.params.opt })
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
    end
}

function FunctionQuest:SetNewChapterCd(time)
    if time then
        self.chapter_cd = time + ServerTime.CurServerTime() / 1000
        return
    else
        return
    end
end

function FunctionQuest:CheckNewChapterValid()
    return not self.chapter_cd or self.chapter_cd < ServerTime.CurServerTime() / 1000
end

function FunctionQuest:executeQuest(questData, clientClick)
    if QuestProxy.Instance:IsQuestInNotifyCD(questData.id) then
        redlog("CD中")
        return
    end
    if questData then
        redlog("executeQuest content:", questData.id, questData.questDataStepType)
        self:AudioPreDL_OnExecuteBgData(questData)
    end
    local isInHand, master = Game.Myself:IsHandInHand()
    if isInHand and not master then
        MsgManager.ShowMsgByID(824)
        return
    end
    local isDead = Game.Myself:IsDead()
    if isDead and not QuestProxy.Instance:checkCanExcuteWhenDead(questData) then
        MsgManager.ShowMsgByID(2500)
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_LEVEL
        or questData.questDataStepType == "prestige_system_level" then
        local level = nil
        if not questData.params or not questData.params.base then
            if questData.params and questData.params.level then
                level = questData.params.level
            end
        else
            level = questData.params.base
        end
        local groupid = questData.params and questData.params.groupid
        if groupid then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.NoviceExpGuideView,
                    viewdata = { level = level, groupid = groupid }
                })
        end
        return
    end
    if questData.questDataStepType == "snow_level" then
        do
            local level = questData.params and questData.params.need_level
            local groupid = questData.params and questData.params.groupid
            if groupid then
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.NoviceExpGuideView,
                        viewdata = { level = level, groupid = groupid }
                    })
            end
        end
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_WAIT then
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_SELFIE_SYS then
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_GUIDE then
        local guideType = questData.params.type
        if guideType == QuestDataGuideType.QuestDataGuideType_explain then
            ((FunctionGuide.Me())):stopGuide()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.GuidePanel, viewdata = { questData = questData } })
        else
            FunctionGuide.Me():showGuideByQuestData(questData, clientClick)
        end
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_Client then
        local t = questData.params.type
        local func = t and _clientStepTypeFunc[t]
        if func then
            func(questData)
        end
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_CLIENT_PLOT then
        local plotid = questData.params.id
        local endfunc = questData.params.endfunc
        if plotid then
            Game.PlotStoryManager:ForceStart(plotid, questStepOnFunc,
                { id = questData.id, scope = questData.scope, endfunc = endfunc })
        end
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_PLAY_CG then
        local id = questData.params.id
        local video = Table_Video[id]
        if video then
            helplog("此处应该播一段视频:", video.Name)
            FunctionVideoStorage.Me():CheckoutAndPlayVideo(id, nil,
                function()
                    self:CGquestCallback(questData)
                end)
        else
            helplog("未找到该视频任务配置Table_View,id=", id)
        end
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_CAMERA_FILTER then
        if not questData
            or not questData.params
            or not questData.params.filtername
            or questData.params.filtername.on ~= 1 then
            CameraFilterProxy.Instance:CFQuit()
        else
            local cfData = Table_CameraFilters[questData.params.filtername]
            if cfData then
                CameraFilterProxy.Instance:CFSetEffectAndSpEffect(cfData.FilterName,
                    cfData.SpecialEffectsName)
            end
        end
        return
    end
    if questData.questDataStepType == "killorder" then
        if questData.params and questData.params.hideui ~= 1 then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.QuestMiniGame3Panel, viewdata = questData })
        end
    elseif questData.questDataStepType == "choose_branch" then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.ChooseProfessionBranchPopup, viewdata = questData })
    elseif questData.questDataStepType == "game" then
        local gameType = questData.params and questData.params.gameType or 0
        if gameType == 1 then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.QuestMiniGame2Panel, viewdata = questData })
        elseif gameType == 2 then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.QuestMiniGame1Panel, viewdata = questData })
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PICTURE then
        if not questData.params or not questData.params or not questData.params.id then
            redlog("Picture任务类型：ID为" .. questData.id .. "的任务未配置路径")
        else
            local path = questData.params.id
            local time = questData.params and questData.params.time or 2
            helplog("Picture任务类型路径为" .. path .. "时间长度为" .. time)
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.IllustrationShowView,
                    viewdata = { questData = questData, time = time, path = path }
                })
        end
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_TRANSIT then
        local time = questData.params and questData.params.time or 2
        helplog("transit任务类型路径为时间长度为" .. time)
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.ChapterEditableView, viewdata = { questData = questData } })
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_NEWCHAPTER then
        if self:CheckNewChapterValid() then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.NewChapterView, viewdata = { questData = questData } })
        else
            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                questData.staticData.FinishJump)
        end
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PLAYER_MOVE then
        if not questData.params or not questData.params or not questData.params.pos then
            redlog("PlayerMove任务类型：ID为" .. questData.id .. "的任务未配置Pos点")
            return
        end
        do
            local pos = questData.params.pos
            if not pos then
                redlog("player_move未配置pos点")
                return
            end
            LuaVector3.Better_Set(tempPos, pos[1] or 0, pos[2] or 0, pos[3] or 0)
            local cmd = MissionCommandFactory.CreateCommand({ targetPos = tempPos },
                MissionCommandMove)
            if cmd then
                Game.Myself:Client_SetMissionCommand(cmd)
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
            end
        end
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PLAYER_DIR then
        if not questData.params or not questData.params or not questData.params.dir then
            redlog("PlayerDir任务类型：ID为" .. questData.id .. "的任务未配置Dir")
        else
            local dir = questData.params.dir
            if dir ~= nil then
                Game.Myself:Client_SetDirCmd(AI_CMD_SetAngleY.Mode.SetAngleY, dir / 1000, true)
            end
        end
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_SHOWVIEW then
        if not questData.params or not questData.params or not questData.params.panelid then
            redlog("ShowView任务类型：ID为" .. questData.id .. "的任务未配置面板ID")
        else
            local panelId = questData.params.panelid
            local showType = questData.params.showtype
            helplog("ShowView任务类型,打开目标面板ID为" .. panelId .. "showtype为" .. showType)
            if showType == PlotViewShowType.Enter then
                Game.PlotStoryManager:AddUIView(panelId)
            else
                Game.PlotStoryManager:CloseUIView(panelId)
            end
        end
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_ADDBUTTON then
        local eventType = questData.params.eventtype
        helplog("Addbutton任务类型,eventtype为" .. eventType)
        if eventType then
            helplog("button_" .. eventType)
            local func = self["button_" .. eventType]
            if func then
                local buttonData = {}
                buttonData.id = questData.params.id or 1
                buttonData.clickEvent = func
                buttonData.text = questData.params.text
                buttonData.pos = questData.params.pos
                buttonData.questData = questData
                buttonData.removeWhenClick = true
                Game.PlotStoryManager:AddButton(self.plotid, questData.params.id, buttonData)
            end
        else
            redlog("Addbutton任务类型：ID为" .. questData.id .. "的任务未配置eventType")
        end
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_STARTFILTER then
        if not questData.params or not questData.params or not questData.params.filter then
            redlog("StartFilter任务类型：ID为" .. questData.id .. "的任务未配置FilterID")
        else
            FunctionSceneFilter.Me():StartFilter(questData.params.filter)
        end
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_ENDFILTER then
        if not questData.params or not questData.params or not questData.params.filter then
            redlog("EndFilter任务类型：ID为" .. questData.id .. "的任务未配置FilterID")
        else
            FunctionSceneFilter.Me():EndFilter(questData.params.filter)
        end
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return
    elseif questData.questDataStepType == "cutscene" then
        GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.BuildingLayer)
        if questData and questData.staticData then
            local scope = questData.scope
            local id = questData.id
            local FinishJump = questData.staticData.FinishJump
            local ids = {}
            TableUtility.TableShallowCopy(ids, questData.params.ids)
            if VideoPanel.CheckLimit() then
                for i = #ids, 1, -1 do
                    if 0 < TableUtility.ArrayFindIndex(GameConfig.LimitCutscene, ids[i]) then
                        table.remove(ids, i)
                    end
                end
            end
            local questData_cp = {
                isMapStep = questData.isMapStep,
                staticData = questData.staticData,
                scope = questData.scope,
                id = questData.id,
                params = questData.params
            }

            local function CGquestCallback()
                self:CGquestCallback2(questData_cp)
            end

            local showSkip = true
            if questData.params.noskip then
                local checkTeamCutScene = math.floor(questData.params.noskip / 1000)
                local ori_noskip = questData.params.noskip - checkTeamCutScene * 1000
                showSkip = ori_noskip ~= 1
                if checkTeamCutScene ~= 0 then
                    local cond1 = TeamProxy.Instance:CheckIHaveLeaderAuthority()
                    local cond2 = TeamProxy.Instance:IHaveTeam()
                        and TeamProxy.Instance:IsSameMapWithNowLeader()
                    if cond2 and not cond1 then
                        showSkip = false
                    end
                end
            end
            local skipDelay = questData.params.skipDelay
            local extraParams, anchorPos, anchorDir = nil
            local uniqueId = questData.params.cutSceneTargetUniqueId
            if uniqueId then
                local npcId = Game.MapManager:GetNpcIDByUniqueID(uniqueId)
                anchorPos = Game.MapManager:GetNpcPosByUniqueID(uniqueId)
                local npcConfig = Table_Npc[npcId]
                if npcConfig and npcConfig.Feature == 64 then
                    NavMeshUtility.SelfSample(anchorPos, 1)
                end
                local dir = Game.MapManager:GetNpcDirByUniqueID(uniqueId)
                if dir then
                    anchorDir = LuaVector3.Zero()
                    LuaVector3.Better_Set(anchorDir, 0, dir, 0)
                end
                extraParams = { target = uniqueId }
            elseif questData.params.cutSceneAnchorPlayer == 1 then
                anchorPos = Game.Myself:GetPosition()
                local dir = Game.Myself:GetAngleY()
                anchorDir = LuaVector3.Zero()
                LuaVector3.Better_Set(anchorDir, 0, dir, 0)
            end
            Game.PlotStoryManager:Launch()
            local result = Game.PlotStoryManager:Start_SEQ_PQTLP(ids, CGquestCallback, nil, nil,
                showSkip, nil, extraParams, nil, nil,
                function()
                    TimeTickManager.Me():CreateOnceDelayTick(2000,
                        function(owner, deltaTime)
                            if SceneProxy.Instance:IsNeedWaitCutScene() then
                                SceneProxy.Instance:ClearNeedWaitCutScene()
                                GameFacade.Instance:sendNotification(LoadSceneEvent.CloseLoadView)
                            end
                        end,
                        self)
                end,
                nil, skipDelay, anchorPos, anchorDir)
        end
    elseif questData.questDataStepType == "simulation" then
        local simuType = questData.params and questData.params.action
        if simuType == "team_invite" then
            NewbieCollegeProxy.Instance:InviteFakeTeam(questData)
            GameFacade.Instance:sendNotification(NewbieCollegeEvent.RaidNpcFakeTeamInvite,
                { questData = questData, configid = questData.id })
        elseif simuType == "team_enter" then
            NewbieCollegeProxy.Instance:EnterFakeTeam(questData)
        end
    else
        if questData.questDataStepType == "create_single_team" then
            TeamProxy.Instance:ForceCreateSingleTeam(function()
                    QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                        questData.staticData.FinishJump)
                end,
                function()
                    QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                        questData.staticData.FailJump)
                end)
            return
        end
        if questData.questDataStepType == "postcard" then
            local postcard_id = questData.staticData and questData.staticData.Params.postcard_id
            local postcard_cfg = postcard_id
                and Table_QuestPostcard
                and Table_QuestPostcard[postcard_id]
            if not postcard_cfg then
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
                return
            end
            local postcard = PostcardData.new()
            postcard:Config_SetData(postcard_cfg)
            postcard:SetAsReceiveTemp()
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.PostcardView,
                    viewdata = { usageType = 2, postcard = postcard, questData = questData }
                })
        elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_WAITQTE then
            EventManager.Me():PassEvent(ChasingScene.StartQTE,
                { questData = questData, configid = questData.params.id })
        elseif questData.questDataStepType == "puzzle" then
            RaidPuzzleManager.Me():StartCheckPuzzleActionQuest(questData)
        elseif questData.questDataStepType == "puzzle_refresh" then
            RaidPuzzleManager.Me():StartRefreshPuzzleActionQuest(questData)
        elseif questData.questDataStepType == "puzzle_light" then
            RaidPuzzleManager.Me():StartPuzzleLightQuest(questData)
        elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_ShakeScreen then
            if not questData.params then
                return
            end
            local wait = questData.params.wait_msec and questData.params.wait_msec / 1000 or 1
            local range = questData.params.amplitude and questData.params.amplitude / 100 or 10
            local duration = questData.params.msec and questData.params.msec / 1000 or 1
            do
                local curve = questData.params.shaketype or 1
                TimeTickManager.Me():CreateOnceDelayTick(wait * 1000,
                    function(owner, deltaTime)
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FinishJump)
                        CameraAdditiveEffectManager.Me():StartShake(range, duration, curve)
                    end,
                    self, 2)
            end
            return
        elseif questData.questDataStepType == "puzzle_npc_sync_move" then
            RaidPuzzleManager.Me():StartPuzzleNpcMoveQuest(questData)
        elseif questData.questDataStepType == "check_light_puzzle" then
            LightPuzzleManager.Me():StartLightPuzzleQuest(questData)
        elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_WAITCLIENT then
            local params = questData.params
            local type2 = params.type or 3521
            local param = params.param
            if type2 == 3521 and not param then
                param = 1
            end
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = type2, viewdata = { params = param, questData = questData } })
            return
        elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PARTNERMOVE then
            local str = "OnEventInterruptByQuest"
            local Me = RandomAIManager.Me()
            Me[str](Me, questData)
        else
            if questData.questDataStepType == QuestDataStepType.QuestDataStepType_SHOWEVIDENCE then
                xdlog("showevidence")
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.EvidenceShowPanel, viewdata = { questData = questData } })
                return
            end
            if questData.questDataStepType == QuestDataStepType.QuestDataStepType_JOINT_REASON then
                xdlog("joint_reason")
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.JointInferencePanel, viewdata = { questData = questData } })
                return
            end
            if questData.questDataStepType == QuestDataStepType.QuestDataStepType_TAPPING then
                local str = "StartTappingQuest"
                local Me = TappingManager.Me()
                Me[str](Me, questData)
            elseif questData.questDataStepType == "waitui" then
                local callbackList = {
                    {
                        param = questData.id,
                        func = function(npc, param)
                            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                                questData.staticData.FinishJump)
                        end
                    }
                }
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = questData.staticData.Params.id,
                        viewdata = {
                            callbackList = callbackList,
                            questId = questData.id,
                            params = questData.params
                        }
                    })
            elseif questData.questDataStepType == "mind_enter" then
                local str = "OnMindEnter"
                local Me = FunctionMindLocker.Me()
                Me[str](Me, questData)
            elseif questData.questDataStepType == "mind_exit" then
                local str = "OnMindExit"
                local Me = FunctionMindLocker.Me()
                Me[str](Me, questData)
            elseif questData.questDataStepType == "mind_unlock_perform" then
                local str = "PlayUnlockEffect"
                local Me = FunctionMindLocker.Me()
                Me[str](Me, questData)
            elseif questData.questDataStepType == "mind_scene_anim" then
                local str = "PlaySceneAnim"
                local Me = FunctionMindLocker.Me()
                Me[str](Me, questData)
            elseif questData.questDataStepType == "mind_play_action" then
                local params = questData.params
                if params then
                    local str = "PlayRoleAction"
                    local Me = FunctionMindLocker.Me()
                    Me[str](Me, params.actionId, params.expressionId, params.speed,
                        params.isOnceAction)
                end
                local str = "notifyQuestState"
                local Instance = QuestProxy.Instance
                Instance[str](Instance, questData.scope, questData.id,
                    questData.staticData.FinishJump)
            elseif questData.questDataStepType == "mind_play_effect" then
                local str = "PlayRaidEffect"
                local Me = FunctionMindLocker.Me()
                Me[str](Me, questData)
                local params = questData.params
                if not params or not params.buttonSize then
                    local str2 = "notifyQuestState"
                    local Instance = QuestProxy.Instance
                    Instance[str2](Instance, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                end
            elseif questData.questDataStepType == "follow_npc" then
                local params = questData.params
                if params then
                    local type2 = params.type
                    local result = nil
                    if type2 == 1 then
                        local str = "CreateNpc"
                        local Me = FollowNpcAIManager.Me()
                        result = Me[str](Me, params.npcids, true)
                    elseif type2 == 2 then
                        local str = "RemoveNpc"
                        local Me = FollowNpcAIManager.Me()
                        result = Me[str](Me, params.npcids)
                    end
                    if result then
                        local str = "notifyQuestState"
                        local Instance = QuestProxy.Instance
                        Instance[str](Instance, questData.scope, questData.id,
                            questData.staticData.FinishJump)
                    end
                end
            elseif questData.questDataStepType == "ai_event" then
                local params = questData.params
                if params then
                    local type2 = params.type
                    local npcIds = params.npcids
                    local eventId = params.eventid
                    if type2 == 1 then
                        local str = "AddNpcEvent"
                        local Me = FollowNpcAIManager.Me()
                        Me[str](Me, npcIds, eventId)
                    elseif type2 == 2 then
                        local str = "RemoveNpcEvent"
                        local Me = FollowNpcAIManager.Me()
                        Me[str](Me, npcIds, eventId)
                    elseif type2 == 3 then
                        local str = "ExecuteNpcEvent"
                        local Me = FollowNpcAIManager.Me()
                        Me[str](Me, npcIds, eventId)
                    end
                    local str = "notifyQuestState"
                    local Instance = QuestProxy.Instance
                    Instance[str](Instance, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                end
            else
                if questData.questDataStepType == "client_raid_pass" then
                    local str = "addQuest"
                    local Me = SgAIManager.Me()
                    Me[str](Me, questData)
                    return
                end
                if questData.questDataStepType == QuestDataStepType.QuestDataStepType_MUSICGAME then
                    xdlog("MusicGame")
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.MusicGamePanel, viewdata = { questData = questData } })
                    return
                end
                if questData.questDataStepType == QuestDataStepType.QuestDataStepType_EXCHANGE then
                    local panelid = questData.params.ui
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = panelid, viewdata = { questData = questData } })
                    return
                end
                if questData.questDataStepType == "remove_local_ai" then
                    local str = "DestroyAIRunner"
                    local Me = LocalSimpleAIManager.Me()
                    Me[str](Me, questData.params.uid)
                    local str2 = "notifyQuestState"
                    local Instance = QuestProxy.Instance
                    Instance[str2](Instance, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                    return
                end
                if questData.questDataStepType == "remove_local_interact" then
                    local str = "DestroyInteractGroup"
                    local Me = InteractLocalManager.Me()
                    Me[str](Me, questData.params.uid)
                    local str2 = "notifyQuestState"
                    local Instance = QuestProxy.Instance
                    Instance[str2](Instance, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                    return
                end
                if questData.questDataStepType == QuestDataStepType.QuestDataStepType_AddSKill then
                    xdlog("AddSkill")
                    local params = questData.params
                    local id = params and params.id
                    local str = "AddQuestSkill"
                    local Instance = SkillProxy.Instance
                    Instance[str](Instance, id)
                    GameFacade.Instance:sendNotification(SkillEvent.UpdateQuestSkill)
                    local str2 = "notifyQuestState"
                    local Instance2 = QuestProxy.Instance
                    Instance2[str2](Instance2, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_DelSKill then
                    redlog("delSkill")
                    local params = questData.params
                    local id = params and params.id
                    local str = "RemoveQuestSkill"
                    local Instance = SkillProxy.Instance
                    Instance[str](Instance, id)
                    GameFacade.Instance:sendNotification(SkillEvent.UpdateQuestSkill)
                    local str2 = "notifyQuestState"
                    local Instance2 = QuestProxy.Instance
                    Instance2[str2](Instance2, questData.scope, questData.id,
                        questData.staticData.FinishJump)
                else
                    if questData.questDataStepType == "check_star_ark" then
                        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                            { view = PanelConfig.PveView, viewdata = { initialGroupId = 30 } })
                        return
                    end
                    if questData.questDataStepType == "check_home" then
                        local str = "CallByQuestFinishID"
                        local Me = FuncShortCutFunc.Me()
                        Me[str](Me, { 399160001 })
                        return
                    end
                    if questData.questDataStepType == "battlefield_area"
                        or questData.questDataStepType == "battlefield"
                        or questData.questDataStepType == "battlefield_win" then
                        local str = "IsPVPMode_EndlessBattleField"
                        local MapManager = Game.MapManager
                        if MapManager[str](MapManager) then
                            return
                        end
                        local shortCutPowerID = questData
                            and questData.params
                            and questData.params.shortcutpower
                            or 8345
                        if shortCutPowerID then
                            xdlog("CallByID", shortCutPowerID)
                            local str2 = "CallByID"
                            local Me = FuncShortCutFunc.Me()
                            Me[str2](Me, shortCutPowerID)
                        end
                        return
                    elseif questData.questDataStepType == "client_delay" then
                        local params = questData.params
                        local time = params and params.time
                        if time then
                            TimeTickManager.Me():CreateOnceDelayTick(time * 1000,
                                function()
                                    QuestProxy.Instance:notifyQuestState(questData.scope,
                                        questData.id, questData.staticData.FinishJump)
                                end,
                                self)
                        else
                            local str = "notifyQuestState"
                            local Instance = QuestProxy.Instance
                            Instance[str](Instance, questData.scope, questData.id,
                                questData.staticData.FinishJump)
                        end
                    else
                        if self.cmdData
                            and self.cmdData.id == questData.id
                            and self.cmdData.step == questData.step then
                            return
                        end
                        local sameNpcVisit = self:handleVisitQuest(questData)
                        if sameNpcVisit then
                            return
                        end
                        TableUtility.TableClear(cmdArgs)
                        cmdArgs.targetMapID = questData.map
                        cmdArgs.targetPos = questData.pos
                        cmdArgs.distance = questData.params.distance
                        if questData.type ~= QuestDataType.QuestDataType_ACTIVITY_TRACEINFO then
                            cmdArgs.customType = AccessCustomType.Quest
                            cmdArgs.custom = questData.id
                        end

                        function cmdArgs.callback(cmd, event)
                            self:missionCallback(cmd, event)
                        end

                        local cmdClass = nil
                        local questStepType = questData.questDataStepType
                        if QuestDataStepType.QuestDataStepType_VISIT == questStepType then
                            if self:HandleVisitNpcInHome(questData) then
                                return
                            end
                            cmdArgs.npcUID = questData.params.uniqueid
                            if nil == cmdArgs.npcUID then
                                if type(questData.params.npc) == "table" then
                                    cmdArgs.npcID = questData.params.npc[1]
                                else
                                    cmdArgs.npcID = questData.params.npc
                                end
                                local wantedNpcMap = GameConfig.Quest.wantedNpcConfig
                                    and GameConfig.Quest.wantedNpcConfig[cmdArgs.npcID]
                                if wantedNpcMap then
                                    cmdArgs.targetPos = LuaVector3.Zero()
                                    local str = "GetMapID"
                                    local MapManager = Game.MapManager
                                    local curMapID = MapManager[str](MapManager)
                                    if 0 < TableUtility.ArrayFindIndex(wantedNpcMap, curMapID) then
                                        cmdArgs.targetMapID = curMapID
                                        local str2 = "npcUID"
                                        local str3 = "GetUniqueIdByNpc"
                                        local MapManager2 = Game.MapManager
                                        cmdArgs[str2] = MapManager2[str3](MapManager2, cmdArgs.npcID)
                                    else
                                        local costMinMap, changeCount = nil
                                        for i = 1, #wantedNpcMap do
                                            local redID, retCost, changeMapCount = MapTeleportUtil.FindNearlyMap(wantedNpcMap[i],
                                                function(nSID)
                                                    local TransferTeleport2 = TransferTeleport[nSID]
                                                    if not TransferTeleport2 then
                                                        return TransferTeleport2
                                                    end
                                                    return TransferTeleport[nSID][1] ~= nil
                                                end)
                                            if not changeCount or changeMapCount < changeCount then
                                                changeCount = changeMapCount
                                                costMinMap = wantedNpcMap[i]
                                            end
                                        end
                                        cmdArgs.targetMapID = costMinMap
                                        local mapData = Table_Map[costMinMap]
                                        if mapData then
                                            local sceneName = mapData.NameEn
                                            sceneName = "Scene_" .. sceneName
                                            local sceneInfo = autoImport(sceneName)
                                            local scenePartInfo = {}
                                            if sceneInfo and sceneInfo.PVE then
                                                scenePartInfo = sceneInfo.PVE
                                                if scenePartInfo
                                                    and scenePartInfo.nps
                                                    and 0 < #scenePartInfo.nps then
                                                    local nps = scenePartInfo.nps
                                                    for i = 1, #nps do
                                                        if nps[i].ID == cmdArgs.npcID then
                                                            cmdArgs.npcUID = nps[i].uniqueID
                                                            local npcPos = nps[i].position
                                                            LuaVector3.Better_Set(tempPos, npcPos[1],
                                                                npcPos[2], npcPos[3])
                                                            cmdArgs.targetPos = tempPos
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                                local str = "IsSnowRealmMap"
                                local Me = HomeManager.Me()
                                if Me[str](Me, cmdArgs.targetMapID) then
                                    local str2 = "GetMySelfHomeIndex"
                                    local Instance = SnowRealmProxy.Instance
                                    local myHomeIndex = Instance[str2](Instance)
                                    redlog("雪花家园引导任务寻路 npcUID=", myHomeIndex)
                                    if myHomeIndex and 0 < myHomeIndex then
                                        cmdArgs.npcUID = myHomeIndex
                                    end
                                end
                            end
                            cmdClass = MissionCommandVisitNpc
                        elseif QuestDataStepType.QuestDataStepType_KILL == questStepType
                            or QuestDataStepType.QuestDataStepType_KILLALL
                                == string.lower(questStepType) then
                            local group_id = questData.params.group_id
                            local call_ids = questData.params.call_ids or {}
                            local call_id = questData.params.call_id
                            local any_monster = questData.params.any_monster
                            local isKillAll = QuestDataStepType.QuestDataStepType_KILLALL
                                == string.lower(questStepType)
                            if group_id then
                                if type(group_id) == "number" then
                                    if not cmdArgs.targetPos and isKillAll then
                                        local str = "AutoBattleOn"
                                        local AutoBattleManager = Game.AutoBattleManager
                                        AutoBattleManager[str](AutoBattleManager)
                                        return
                                    end
                                    local str = "GetNPCPointMap"
                                    local MapManager = Game.MapManager
                                    local npcPointMap = MapManager[str](MapManager)
                                    if npcPointMap then
                                        local npcPoint = npcPointMap[group_id]
                                        if npcPoint then
                                            cmdArgs.npcID = npcPoint.ID
                                        end
                                    end
                                elseif 0 < #group_id then
                                    local str = "GetNPCPointMap"
                                    local MapManager = Game.MapManager
                                    local npcPointMap = MapManager[str](MapManager)
                                    if not npcPointMap then
                                        local str2 = "AutoBattleOn"
                                        local AutoBattleManager = Game.AutoBattleManager
                                        AutoBattleManager[str2](AutoBattleManager)
                                        return
                                    end
                                    local ids = {}
                                    for i = 1, #group_id do
                                        local npcPoint = npcPointMap[ group_id[i] ]
                                        if npcPoint then
                                            table.insert(ids, npcPoint.ID)
                                        end
                                    end
                                    cmdArgs.npcIDs = ids
                                end
                            elseif not call_ids or not (0 < #call_ids) then
                                if call_id then
                                    cmdArgs.npcID = call_id
                                else
                                    if any_monster then
                                        local str = "AutoBattleOn"
                                        local AutoBattleManager = Game.AutoBattleManager
                                        AutoBattleManager[str](AutoBattleManager)
                                        return
                                    end
                                    cmdArgs.groupID = questData.params.groupId
                                    cmdArgs.npcID = questData.params.monster
                                    cmdArgs.npcUID = questData.params.uniqueid
                                    cmdArgs.npcIDs = questData.params.ids
                                end
                            else
                                cmdArgs.npcIDs = questData.params.call_ids
                            end
                            local value, value2
                            if cmdArgs.targetMapID
                                and value2[value](value2) == cmdArgs.targetMapID
                                and not cmdArgs.targetPos then
                                local pos = nil
                                if cmdArgs.groupID then
                                    local str = "GetMonsterPosByGroupID"
                                    local MapManager = Game.MapManager
                                    pos = MapManager[str](MapManager, cmdArgs.groupID)
                                elseif cmdArgs.npcUID then
                                    pos = Game.MapManager:GetNpcPosByUniqueID(cmdArgs.npcUID)
                                elseif cmdArgs.npcID then
                                    local str = "GetNpcPosByID"
                                    local MapManager = Game.MapManager
                                    pos = MapManager[str](MapManager, cmdArgs.npcID)
                                elseif cmdArgs.npcIDs then
                                    local str = "GetNpcPosByID"
                                    local MapManager = Game.MapManager
                                    pos = MapManager[str](MapManager, cmdArgs.npcIDs[1])
                                end
                                if pos then
                                    cmdArgs.targetPos = pos
                                end
                            end
                            cmdClass = MissionCommandSkill
                        elseif questStepType == "npchp" then
                            local monsterid = questData.params.id
                            if not cmdArgs.targetPos then
                                local str = "AutoBattleOn"
                                local AutoBattleManager = Game.AutoBattleManager
                                AutoBattleManager[str](AutoBattleManager)
                                return
                            end
                            cmdArgs.npcID = monsterid
                            cmdClass = MissionCommandSkill
                        elseif QuestDataStepType.QuestDataStepType_COLLECT == questStepType then
                            cmdArgs.groupID = questData.params.groupId
                            cmdArgs.npcID = questData.params.monster
                            cmdArgs.npcIDs = questData.params.ids
                            local skillid = questData.params.skillid
                            if skillid then
                                local validSkills = GameConfig.NewRole.collectskill
                                if validSkills
                                    and 0 < TableUtility.ArrayFindIndex(validSkills, skillid) then
                                    cmdArgs.skillID = skillid
                                end
                            end
                            if not cmdArgs.skillID then
                                cmdArgs.skillID = GameConfig.NewRole.riskskill[1]
                            end
                            local str = "Client_IsCurrentCommand_Skill"
                            local Myself = Game.Myself
                            local isCurrentCommend_Skill = Myself[str](Myself)
                            if isCurrentCommend_Skill then
                                return
                            end
                            cmdArgs.npcUID = questData.params.uniqueid
                            cmdClass = MissionCommandSkill
                        elseif QuestDataStepType.QuestDataStepType_USE == questStepType then
                            cmdClass = MissionCommandMove
                        elseif QuestDataStepType.QuestDataStepType_SELFIE == questStepType then
                            cmdClass = MissionCommandMove
                        elseif QuestDataStepType.QuestDataStepType_GATHER == questStepType then
                            cmdArgs.npcID = questData.params.monster
                            cmdArgs.groupID = questData.params.groupId
                            cmdArgs.npcUID = questData.params.uniqueid
                            cmdArgs.npcIDs = questData.params.ids
                            local value, value2
                            if cmdArgs.targetMapID
                                and value2[value](value2) == cmdArgs.targetMapID
                                and not cmdArgs.targetPos then
                                local pos = nil
                                if cmdArgs.groupID then
                                    local str = "GetMonsterPosByGroupID"
                                    local MapManager = Game.MapManager
                                    pos = MapManager[str](MapManager, cmdArgs.groupID)
                                elseif cmdArgs.npcUID then
                                    pos = Game.MapManager:GetNpcPosByUniqueID(cmdArgs.npcUID)
                                elseif cmdArgs.npcID then
                                    local str = "GetNpcPosByID"
                                    local MapManager = Game.MapManager
                                    pos = MapManager[str](MapManager, cmdArgs.npcID)
                                end
                                if pos then
                                    cmdArgs.targetPos = pos
                                end
                            end
                            cmdClass = MissionCommandSkill
                        elseif QuestDataStepType.QuestDataStepType_MOVE == questStepType then
                            cmdClass = MissionCommandMove
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_TALK then
                            if cmdArgs.targetMapID ~= nil or cmdArgs.targetPos ~= nil then
                                if questData.pos then
                                    cmdClass = MissionCommandMove
                                end
                                self:handleAutoTrigger(questData)
                            else
                                self:executeTalkQuest(questData)
                            end
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_RAID then
                            if cmdArgs.targetMapID ~= nil or cmdArgs.targetPos ~= nil then
                                cmdClass = MissionCommandMove
                                self:handleAutoTrigger(questData)
                            else
                                local str = "CallQuestRaidCmd"
                                local Instance = ServiceQuestProxy.Instance
                                Instance[str](Instance, questData.id)
                            end
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_PLAY_CAMERAPLOT then
                            if cmdArgs.targetMapID ~= nil or cmdArgs.targetPos ~= nil then
                                cmdClass = MissionCommandMove
                                self:handleAutoTrigger(questData)
                            elseif questData.map == nil then
                                local str = "notifyQuestState"
                                local Instance = QuestProxy.Instance
                                Instance[str](Instance, questData.scope, questData.id,
                                    questData.staticData.FinishJump)
                                return
                            end
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_RANDOM_BUFF then
                            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                {
                                    view = PanelConfig.BlackCatFishingView,
                                    viewdata = { questData = questData }
                                })
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_DAILY then
                            if cmdArgs.targetMapID == nil and cmdArgs.targetPos == nil then
                                return
                            end
                            cmdClass = MissionCommandMove
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_ITEM
                            or questData.questDataStepType == "item_count"
                            or questData.questDataStepType == "item_num" then
                            if cmdArgs.targetMapID == nil and cmdArgs.targetPos == nil then
                                return
                            end
                            local creatureId = questData.params.monster
                            cmdArgs.npcID = creatureId
                            cmdArgs.npcUID = questData.params.uniqueid
                            if not creatureId or not Table_Monster[creatureId] then
                                if not creatureId or not Table_Npc[creatureId] then
                                    if questData.params and questData.params.servant then
                                        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                            { view = PanelConfig.ServantNewMainView })
                                        return
                                    end
                                    local level = nil
                                    if not questData.params or not questData.params.base then
                                        if questData.params and questData.params.level then
                                            level = questData.params.level
                                        end
                                    else
                                        level = questData.params.base
                                    end
                                    local groupid = questData.params and questData.params.groupid
                                    if groupid then
                                        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                            {
                                                view = PanelConfig.NoviceExpGuideView,
                                                viewdata = { level = level, groupid = groupid }
                                            })
                                    end
                                    return
                                else
                                    cmdClass = MissionCommandVisitNpc
                                end
                            else
                                cmdArgs.groupID = questData.params.groupId
                                cmdClass = MissionCommandSkill
                            end
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_SEAL then
                            if cmdArgs.targetMapID == nil and cmdArgs.targetPos == nil then
                                return
                            end
                            cmdArgs.npcUID = questData.params.uniqueid
                            if nil == cmdArgs.npcUID then
                                if type(questData.params.npc) == "table" then
                                    cmdArgs.npcID = questData.params.npc[1]
                                else
                                    cmdArgs.npcID = questData.params.npc
                                end
                            end
                            cmdClass = MissionCommandVisitNpc
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_GUIDELOCKMONSTER then
                            self:handleAutoTrigger(questData)
                            cmdClass = MissionCommandMove
                        elseif questData.questDataStepType == "checkmenu" then
                            if cmdArgs.targetMapID ~= nil or cmdArgs.targetPos ~= nil then
                                if questData.pos then
                                    cmdClass = MissionCommandMove
                                end
                                self:handleAutoTrigger(questData)
                            else
                                local viewdata = {
                                    viewname = "DialogView",
                                    dialoglist = questData.params.dialog,
                                    extrajump = questData.staticData.ExtraJump,
                                    callbackData = questData.id,
                                    questId = questData.id,
                                    showPurikura = questData.params.showpurikura,
                                    specialMarks = specialMarks,
                                    forceNotify = true,
                                    callback = function(questId, optionid, state)
                                        if state then
                                            QuestProxy.Instance:notifyQuestState(questData.scope,
                                                questId, 2)
                                        end
                                    end
                                }
                                GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                            end
                        elseif questData.questDataStepType
                            == QuestDataStepType.QuestDataStepType_ActivateTransfer then
                            local params = questData.params
                            local transmitterIds = params and params.NpcId
                            if transmitterIds and 0 < #transmitterIds then
                                local activeMap = WorldMapProxy.Instance.activeTransmitterPoints
                                local inactivePoints = {}
                                for i = 1, #transmitterIds do
                                    local transferNpcID = transmitterIds[i]
                                    local str = "GetTransmitterIDByNpcID"
                                    local Instance = WorldMapProxy.Instance
                                    local transferID = Instance[str](Instance, transferNpcID)
                                    if not activeMap[transferID] then
                                        table.insert(inactivePoints, transferID)
                                    end
                                end
                                local myPos = Game.Myself:GetPosition()
                                local str = "GetMapID"
                                local MapManager = Game.MapManager
                                local curMap = MapManager[str](MapManager)
                                local targetTransferID, targetDistance = nil
                                for i = 1, #inactivePoints do
                                    local config = Table_DeathTransferMap[ inactivePoints[i] ]
                                    local map = config and config.MapID
                                    if curMap == map then
                                        local pos = config and config.Position
                                        local distance = LuaVector3.Distance_Square(pos, myPos)
                                        if not targetDistance or distance < targetDistance then
                                            targetDistance = distance
                                            targetTransferID = inactivePoints[i]
                                            local str2 = "targetMapID"
                                            local value = config and config.MapID
                                            cmdArgs[str2] = value
                                            LuaVector3.Better_Set(tempPos, pos[1], pos[2], pos[3])
                                            cmdArgs.targetPos = tempPos
                                        end
                                    end
                                end
                                if not targetTransferID then
                                    local config = Table_DeathTransferMap[ inactivePoints[1] ]
                                    local pos = config and config.Position
                                    if config then
                                        local map = config.MapID
                                    end
                                    local str2 = "targetMapID"
                                    local value = config and config.MapID
                                    cmdArgs[str2] = value
                                    LuaVector3.Better_Set(tempPos, pos[1], pos[2], pos[3])
                                    cmdArgs.targetPos = tempPos
                                end
                            end
                            cmdClass = MissionCommandVisitNpc
                        elseif cmdArgs.targetPos then
                            cmdClass = MissionCommandMove
                        end
                        local params = questData.params
                        local showPic = params and params.ShowPic
                        if showPic and showPic ~= "" then
                            local value, value2, value3
                            if cmdArgs.targetMapID and value == value3[value2](value3) then
                                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                    {
                                        view = PanelConfig.ShowPicturePopup,
                                        viewdata = { questData = questData }
                                    })
                                return
                            end
                            cmdArgs.targetPos = nil
                        end
                        local playTL = params and params.playTL
                        if playTL then
                            local value, value2, value3
                            if cmdArgs.targetMapID and value == value3[value2](value3) then
                                Game.PlotStoryManager:Start_SEQ_PQTLP(tostring(playTL), nil, nil,
                                    nil, true)
                                return
                            end
                            cmdArgs.targetPos = nil
                        end
                        if nil ~= cmdClass then
                            local str = "TryUseQuickRide"
                            local Myself = Game.Myself
                            Myself[str](Myself)
                            if cmdClass == MissionCommandSkill then
                                local autoBattle = Game.AutoBattleManager.on
                                if autoBattle then
                                    local str2 = "Client_GetAutoBattleLockIDs"
                                    local Myself2 = Game.Myself
                                    local lockids = Myself2[str2](Myself2)
                                    if next(lockids) then
                                        if cmdArgs.npcID and lockids[cmdArgs.npcID] then
                                            return
                                        end
                                        local str3 = "AutoBattleOff"
                                        local AutoBattleManager = Game.AutoBattleManager
                                        AutoBattleManager[str3](AutoBattleManager)
                                    else
                                        local str3 = "AutoBattleOff"
                                        local AutoBattleManager = Game.AutoBattleManager
                                        AutoBattleManager[str3](AutoBattleManager)
                                    end
                                end
                            elseif Game.AutoBattleManager.on then
                                local str2 = "AutoBattleOff"
                                local AutoBattleManager = Game.AutoBattleManager
                                AutoBattleManager[str2](AutoBattleManager)
                            end
                            local cmd = MissionCommandFactory.CreateCommand(cmdArgs, cmdClass)
                            Game.Myself:Client_SetMissionCommand(cmd)
                        end
                        TableUtility.TableClear(cmdArgs)
                    end
                end
            end
        end
    end
end

function FunctionQuest:HandleVisitNpcInHome(questData)
    if not ((HomeManager.Me())):IsAtHome()
        or HomeManager.Me():IsSnowRealmMap(Game.MapManager:GetMapID()) then
        return false
    end
    local npcID = questData.params.uniqueid
    local creatures = nil
    if npcID then
        creatures = NSceneNpcProxy.Instance:FindNpcByUniqueId(npcID)
    end
    if nil == creatures or 0 == #creatures then
        if type(questData.params.npc) == "table" then
            npcID = questData.params.npc[1]
        else
            npcID = questData.params.npc
        end
    end
    creatures = NSceneNpcProxy.Instance:FindNpcs(npcID)
    if nil == creatures or 0 == #creatures then
        return false
    end
    Game.Myself:Client_AccessTarget(creatures[1])
    return true
end

function FunctionQuest:getCurCmdData()
    return self.cmdData
end

function FunctionQuest:stopCurrentCmd(questData)
    if self.cmdData and self.cmdData.id == questData.id and self.cmdData.step == questData.step then
        self.cmdData = nil
    end
end

function FunctionQuest:CGquestCallback(questData)
    if not questData
        or not questData.scope
        or not questData.id
        or not questData.staticData
        or not questData.staticData.FinishJump then
        redlog("FunctionQuest CGquestCallback: questData is NULL")
    else
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
    end
end

function FunctionQuest:CGquestCallback2(questData)
    if questData.isMapStep then
        ServiceQuestProxy.Instance:CallMapStepFinishCmd(questData.id)
        return
    end
    if questData.params and questData.params.skip_broadcast then
        ServiceFuBenCmdProxy.Instance:CallSkipAnimationFuBenCmd()
    end
    local scope = questData.scope
    local id = questData.id
    local FinishJump = questData.staticData and questData.staticData.FinishJump
    if not scope or not id or not FinishJump then
        redlog("FunctionQuest CGquestCallback: questData is NULL")
    else
        QuestProxy.Instance:notifyQuestState(scope, id, FinishJump)
    end
end

function FunctionQuest:button_goon(buttonData)
    if buttonData and buttonData.id then
        Game.PlotStoryManager:SetButtonState(self.plotid, buttonData.id, 2)
    end
end

function FunctionQuest:missionCallback(cmd, event)

end

function FunctionQuest:handleMissShutdown(questId)
    if not questId then
        return
    end
    local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
    if not questData then
        return
    end
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_KILL
        or questData.questDataStepType == QuestDataStepType.QuestDataStepType_GATHER
        or questData.questDataStepType == QuestDataStepType.QuestDataStepType_KILLALL
        or questData.questDataStepType == "npchp"
        or questData.questDataStepType == QuestDataStepType.QuestDataStepType_COLLECT then
        FunctionSystem.InterruptMyselfAI()
    end
end

function FunctionQuest:executeTalkQuest(questData)
    if questData and QuestProxy.Instance.questDebug then
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return
    end
    if not questData then
        return
    end
    if questData.params.openui == 1 then
        do
            local viewdata = {
                viewname = "ChooseRouteView",
                dialoglist = questData.params.dialog,
                iconlist = questData.params.Icon,
                callbackData = questData.id,
                questId = questData.id,
                forceNoChoose = questData.params.forceNoChoose,
                callback = function(questId, optionid, state)
                    if state then
                        helplog("run to option dialog", questData.id, questData.scope, optionid)
                        QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionid)
                    else
                        local questData2 = QuestProxy.Instance:getQuestDataByIdAndType(questId)
                        if questData2 then
                            helplog("run FailJump", questData2.id, questData2.scope,
                                questData2.staticData.FailJump)
                            QuestProxy.Instance:notifyQuestState(questData2.scope, questId,
                                questData2.staticData.FailJump)
                        end
                    end
                end
            }
            GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
        end
        return
    end
    if questData.params.isExtendDialog == 1 then
        local tbl = {
            viewname = "ExtendDialogView",
            dialoglist = questData.params.dialog,
            callbackData = questData.id,
            questId = questData.id,
            forceNotify = true,
            keepOpen = questData.params.keepOpen == 1
        }
        local viewdata = { reEntnerNotDestory = questData.params.reEnter == 1 }
        tbl.viewdata = viewdata

        function tbl.callback(questId, optionid, state)
            if state then
                QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionid)
            else
                local questData2 = QuestProxy.Instance:getQuestDataByIdAndType(questId)
                if questData2 then
                    QuestProxy.Instance:notifyQuestState(questData2.scope, questId,
                        questData2.staticData.FinishJump)
                end
            end
        end

        GameFacade.Instance:sendNotification(UIEvent.ShowUI, tbl)
        return
    end
    if LinkCharacterProxy.Instance:CheckIsQuestIdOfLinkCharacter(questData.id) then
        return
    end
    if questData.params.only_captain == 1 and not TeamProxy.Instance:CheckIHaveLeaderAuthority() then
        return
    end
    do
        local specialMarks = nil
        if questData.type == QuestDataType.QuestDataType_DAHUANG then
            specialMarks = questData.id
        end
        local tbl = {}
        tbl.viewname = questData.params.popup and "DialogView_Popup" or "DialogView"
        tbl.dialoglist = questData.params.dialog
        tbl.callbackData = questData.id
        tbl.questId = questData.id
        tbl.showPurikura = questData.params.showpurikura
        tbl.specialMarks = specialMarks
        tbl.forceNotify = true

        function tbl.callback(questId, optionid, state)
            if state then
                if BranchMgr.IsChina() then
                    QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionid)
                elseif questId ~= 396520001 or optionid ~= 4 then
                    if questId ~= 396520001 or optionid ~= 8 then
                        QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionid)
                    else
                        OverseaHostHelper:GachaUseComfirm(10,
                            function()
                                QuestProxy.Instance:notifyQuestState(questData.scope, questId,
                                    optionid)
                            end,
                            nil,
                            function()
                                QuestProxy.Instance:notifyQuestState(questData.scope, questId,
                                    optionid + 1)
                            end)
                    end
                else
                    OverseaHostHelper:GachaUseComfirm(10,
                        function()
                            QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionid)
                        end,
                        nil,
                        function()
                            QuestProxy.Instance:notifyQuestState(questData.scope, questId,
                                optionid + 1)
                        end)
                end
            else
                local questData2 = QuestProxy.Instance:getQuestDataByIdAndType(questId)
                if questData2 then
                    QuestProxy.Instance:notifyQuestState(questData2.scope, questId,
                        questData2.staticData.FinishJump)
                end
            end
        end

        GameFacade.Instance:sendNotification(UIEvent.ShowUI, tbl)
    end
end

function FunctionQuest:handleAutoTrigger(questData)
    local qData = questData
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_USE then
        local questParam = nil
        for i = 1, #self.iconAtlas do
            questParam = questData.params[ self.iconAtlas[i] ]
            if questParam then
                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddQuickUseCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance, self.iconAtlas[i], questParam, qData.params.name,
                    questData.params.button, qData, curImageId, questData.params.distance2)
                QuestUseFuncManager.Me():AddQuest(questData)
                break
            end
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_SELFIE then
        if questData.params.itemIcon ~= nil then
            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            self.triggerCheck:AddQuickUseCheck(questData.id, questData.map, questData.pos,
                questData.params.distance, "itemIcon", questData.params.itemIcon, qData.params.name,
                questData.params.button, qData, curImageId, questData.params.distance2)
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_MOVE then
        local function func(owner, questData)
            if questData and questData.staticData then
                redlog("通知move", questData.id)
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
            end
        end

        local onExitFunc = nil
        if questData.params.nobody then
            onExitFunc = func
        end
        local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
        self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
            questData.params.distance, qData, nil, func, onExitFunc, curImageId,
            qData.params.rectPos, qData.params.waittime)
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_TALK then
        if questData.map ~= nil or questData.pos == nil then
            if questData.map ~= nil or questData.pos ~= nil then
                if not questData.pos and questData.params.distance then
                    errorLog("pos is nil but distance is:" .. questData.params.distance)
                end

                local function func(owner, questData)
                    if questData and questData.staticData then
                        self:executeTalkQuest(questData)
                    end
                end

                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil,
                    func, nil, curImageId)
            end
        end
    elseif questData.questDataStepType == "checkmenu" then
        if questData.map ~= nil or questData.pos == nil then
            if questData.map ~= nil or questData.pos ~= nil then
                if not questData.pos and questData.params.distance then
                    errorLog("pos is nil but distance is:" .. questData.params.distance)
                end

                local function func(owner, questData)
                    local viewdata = {
                        viewname = "DialogView",
                        dialoglist = questData.params.dialog,
                        extrajump = questData.staticData.ExtraJump,
                        callbackData = questData.id,
                        questId = questData.id,
                        showPurikura = questData.params.showpurikura,
                        specialMarks = specialMarks,
                        forceNotify = true,
                        callback = function(questId, optionid, state)
                            if state then
                                QuestProxy.Instance:notifyQuestState(questData.scope, questId, 2)
                            end
                        end
                    }
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                end

                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil,
                    func, nil, curImageId)
            else
                errorLog(" talk quest map is nil ,pos is nil;questId:" .. questData.id)
            end
        else
            errorLog(" talk quest map is nil ;questId:" .. questData.id)
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_RAID then
        if questData.map ~= nil or questData.pos == nil then
            if questData.map ~= nil or questData.pos ~= nil then
                if questData.pos or questData.params.distance then

                end

                local function func(owner, questData)
                    ServiceQuestProxy.Instance:CallQuestRaidCmd(questData.id)
                end

                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil,
                    func, nil, curImageId)
            end
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PLAY_CAMERAPLOT then
        if questData.map == nil then
            errorLog("Camera_show步骤 缺少地图配置" .. questData.id)
        else
            local function func(owner, questData)
                local groupid = questData.params.id
                redlog("后端推送cameraPlot. groupid: 到达地图  执行 ", groupid)
                TimeTickManager.Me():ClearTick(self, 1);
                ((FunctionCameraEffect.Me())):ResetCameraPlotParams()
                TimeTickManager.Me():CreateTick(0, 20,
                    function(self, deltatime)
                        local result = FunctionCameraEffect.Me():PlayCameraPlot(groupid,
                            function()
                                self:CGquestCallback(questData)
                            end)
                        if result then
                            TimeTickManager.Me():ClearTick(self, 1)
                        end
                    end,
                    self, 1)
            end

            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil, func,
                nil, curImageId)
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_GUIDELOCKMONSTER then
        local function enter(owner, questData)
            if not questData then
                return
            end
            do
                local guideId = questData.params.guideID
                local guideData = Table_GuideID[guideId]
                local bubbleId = guideData.BubbleID
                if bubbleId and Table_BubbleID[bubbleId] then
                    GameFacade.Instance:sendNotification(GuideEvent.ShowAutoFightBubble,
                        { bubbleId = bubbleId, isShow = true })
                end
            end
        end

        local function exsit(owner, questData)
            local guideId = questData.params.guideID
            local guideData = Table_GuideID[guideId]
            local bubbleId = guideData.BubbleID
            if bubbleId and Table_BubbleID[bubbleId] then
                GameFacade.Instance:sendNotification(GuideEvent.ShowAutoFightBubble,
                    { bubbleId = bubbleId, isShow = false })
            end
        end

        local guideId = questData.params.guideID
        local guideData = Table_GuideID[guideId]
        local monsterId = guideData.guideLockMonster
        TableUtility.TableClear(cmdArgs)
        cmdArgs.questId = questData.id
        cmdArgs.monsterId = monsterId
        QuestProxy.Instance:addOrRemoveLockMonsterGuide(cmdArgs)
        self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
            questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil, enter,
            exsit)
    elseif questData.questDataStepType == "movetrigger" then
        local params = questData.params

        local function func(owner, questData, id)
            for i = 1, #questData.params do
                if questData.id .. i == id then
                    if questData.params[i].type == 1 then
                        helplog("type == 1,dialog")
                        local viewdata = {
                            viewname = "DialogView",
                            dialoglist = questData.params[i].dialog
                        }
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                        self.triggerCheck:RemoveQuestCheck(id)
                    elseif questData.params[i].type == 2 then
                        helplog("type==2, notifyQuestState")
                        local viewdata = {
                            viewname = "DialogView",
                            dialoglist = questData.params[i].dialog
                        }
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                        if questData and questData.staticData then
                            helplog("推进任务:", questData.id)
                            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                                questData.staticData.FinishJump)
                        end
                    end
                end
            end
        end

        for i = 1, #params do
            local singleParams = params[i]
            local tempID = questData.id .. i
            local pos = LuaVector3(singleParams.pos[1], singleParams.pos[2], singleParams.pos[3])
            self.triggerCheck:AddCallBackCheck(tempID, questData.map, pos, singleParams.distance,
                qData, nil, func)
        end
    elseif questData.questDataStepType == "steptrigger" then
        local params = questData.params

        local function func(owner, questData, id)
            for i = 1, #questData.params do
                if questData.id .. i == id then
                    if questData.params[i].type == 1 then
                        helplog("type == 1,dialog")
                        local viewdata = {
                            viewname = "DialogView",
                            dialoglist = questData.params[i].dialog
                        }
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                        self.triggerCheck:RemoveQuestCheck(id)
                        if questData.params[i + 1] then
                            table.remove(questData.params, 1)
                            self:handleAutoTrigger(questData)
                            return
                        end
                    elseif questData.params[i].type == 2 then
                        helplog("type==2, notifyQuestState")
                        local viewdata = {
                            viewname = "DialogView",
                            dialoglist = questData.params[i].dialog
                        }
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
                        if questData.staticData then
                            helplog("推进任务:", questData.id)
                            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                                questData.staticData.FinishJump)
                        end
                    end
                end
            end
        end

        for i = 1, #params do
            local singleParams = params[i]
            if singleParams then
                do
                    local tempID = questData.id .. i
                    local pos = LuaVector3(singleParams.pos[1], singleParams.pos[2],
                        singleParams.pos[3])
                    self.triggerCheck:AddCallBackCheck(tempID, questData.map, pos,
                        singleParams.distance, qData, nil, func)
                end
                return
            end
        end
    elseif questData.questDataStepType == "shot" or questData.questDataStepType == "shot_advanced" then
        local questParam = nil
        for i = 1, #self.iconAtlas do
            questParam = questData.params[ self.iconAtlas[i] ]
            if questParam then
                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddQuickUseCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance, self.iconAtlas[i], questParam, qData.params.name,
                    questData.params.button, qData, curImageId, questData.params.distance2)
                break
            end
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_PICKING_SORT then
        local questParam = nil
        for i = 1, #self.iconAtlas do
            questParam = questData.params[ self.iconAtlas[i] ]
            if questParam then
                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddQuickUseCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance, self.iconAtlas[i], questParam, qData.params.name,
                    questData.params.button, qData, curImageId, questData.params.distance2)
                break
            end
        end
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_SHARE then
        local function func(owner, questData)
            if questData and questData.staticData then
                self:handleShareQuest(questData)
            end
        end

        local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
        self.triggerCheck:AddCallBackCheck(questData.id, questData.map, nil,
            questData.params.distance or FunctionQuest.DefaultTriggerInfinite, qData, nil, func, nil,
            curImageId)
    else
        local exitExecute
        if questData.questDataStepType == QuestDataStepType.QuestDataStepType_GUIDE then
            local viewName = questData.params.viewName
            exitExecute = questData.params.exitExecute
            if not StringUtil.IsEmpty(viewName) then
                local function enterFunc(_, questId)
                    local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
                    if questData
                        and not StringUtil.IsEmpty(questData.params.viewName)
                        and not exitExecute then
                        self:executeQuest(questData)
                    end
                end

                local function exitFunc(viewName, questId)
                    local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
                    if not questData then
                        FunctionQuestUIChecker.Me():RemoveCheck(viewName)
                        return
                    end
                    if exitExecute then
                        self:executeQuest(questData)
                    else
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                    end
                    FunctionQuestUIChecker.Me():RemoveCheck(viewName)
                end

                FunctionQuestUIChecker.Me():AddCheck(viewName, questData.id, enterFunc, exitFunc)
            end
        elseif questData.questDataStepType == "race" then
            local function func(owner, questData)
                if questData and questData.staticData then
                    xdlog("玩家到达终点", questData.id)
                    ServiceNUserProxy.Instance:CallRaceGameFinishUserCmd(true)
                    QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                        questData.staticData.FinishJump)
                end
            end

            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                questData.params.distance, qData, nil, func, nil, curImageId)
        elseif questData.questDataStepType == "boss_scene_time" then
            local params = questData.params
            if params then
                GameFacade.Instance:sendNotification(PVEEvent.BossRaid_CountdownUpdate,
                    { time = params.time })
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
            end
        elseif questData.questDataStepType == "area" then
            local function enterFunc(owner, questData)
                xdlog("进圈")
                local id = questData.id
                local curFubenData = QuestProxy.Instance.fubenQuestMap[id]
                if curFubenData then
                    curFubenData.hideInFuben = false
                    GameFacade.Instance:sendNotification(ServiceEvent.FuBenCmdFubenStepSyncCmd)
                    return
                end
                redlog("没有副本信息", id)
            end

            local function exitFunc(owenr, questData)
                xdlog("出圈")
                local id = questData.id
                local curFubenData = QuestProxy.Instance.fubenQuestMap[id]
                if curFubenData then
                    curFubenData.hideInFuben = true
                    GameFacade.Instance:sendNotification(ServiceEvent.FuBenCmdFubenStepSyncCmd)
                    return
                end
                redlog("没有副本信息", id)
            end

            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                questData.params.distance, qData, nil, enterFunc, exitFunc, curImageId,
                qData.params.rectPos, qData.params.waittime)
        elseif questData.questDataStepType == "add_local_interact" then
            local questData2 = {
                id = questData.id,
                map = questData.map,
                scope = questData.scope,
                staticData = table.deepcopy(questData.staticData),
                params = table.deepcopy(questData.params)
            }

            local function enterFunc(owner, questData)
                xdlog("add_local_interact 进入区域", questData.params.uid)
                if not InteractLocalManager.Me():TryGetInteractGroup(questData.params.uid) then
                    local function successCb()
                        redlog("add_local_interact", questData.id, "successCb")
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FinishJump)
                        local keepOnSuccess = questData.params.keepOnSuccess
                            and questData.params.keepOnSuccess == 1
                        local times = questData.params.times
                        if not times or times <= 0 then
                            InteractLocalManager.Me():DestroyInteractGroup(questData.params.uid,
                                keepOnSuccess)
                        end
                    end

                    local function failCb()
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                    end

                    InteractLocalManager.Me():CreateInteractGroup(questData.params.uid,
                        questData.params, successCb, failCb)
                end
                InteractLocalManager.Me():ActivateInteractGroup(questData.params.uid)
            end

            local function exitFunc(owenr, questData)
                xdlog("add_local_interact 离开区域", questData.params.uid)
                InteractLocalManager.Me():DeactivateInteractGroup(questData.params.uid)
            end

            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            local pos = InteractLocalManager.GetGroupCenterPos(questData2.params)
            local questTrigger = self.triggerCheck:AddCallBackCheck(questData2.id, questData2.map,
                pos, questData2.params.distance, qData, nil, enterFunc, exitFunc, curImageId,
                qData.params.rectPos, qData.params.waittime, nil, true)
            questTrigger.requireMapChangeReCheck = true
        elseif questData.questDataStepType == "interact_local_ai" then
            local questData2 = {
                id = questData.id,
                map = questData.map,
                scope = questData.scope,
                staticData = table.deepcopy(questData.staticData),
                params = table.deepcopy(questData.params)
            }

            local function enterFunc(owner, questData)
                xdlog("interact_local_ai 进入区域", questData.params.uid)
                if not LocalSimpleAIManager.Me():TryGetAIRunner(questData.params.uid) then
                    local function successCb()
                        redlog("interact_local_ai", questData.id, "successCb")
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FinishJump)
                        if not questData.params.keepOnSuccess then
                            LocalSimpleAIManager.Me():DestroyAIRunner(questData.params.uid)
                            return
                        end
                        local keepOnSuccess = questData.params.keepOnSuccess == 1
                        LocalSimpleAIManager.Me():DestroyAIRunner(questData.params.uid)
                    end

                    local function failCb()
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                    end

                    LocalSimpleAIManager.Me():CreateAIRunner(questData.params.uid, questData.params,
                        successCb, failCb)
                end
                LocalSimpleAIManager.Me():ActivateAIRunner(questData.params.uid)
            end

            local function exitFunc(owenr, questData)
                xdlog("interact_local_ai 离开区域", questData.params.uid)
                LocalSimpleAIManager.Me():DeactivateAIRunner(questData.params.uid)
            end

            local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
            local pos = LocalSimpleAIRunner.GetRunnerCenterPos(questData2.params)
            local questTrigger = self.triggerCheck:AddCallBackCheck(questData2.id, questData2.map,
                pos, 999, qData, nil, enterFunc, exitFunc, curImageId, qData.params.rectPos,
                qData.params.waittime, nil, true)
            questTrigger.requireMapChangeReCheck = true
        else
            local questData2
            if questData.questDataStepType == "interact_local_visit" then
                questData.params.type = "serversimple"
                questData.params.uid = questData.params.npc
                questData2 = {
                    id = questData.id,
                    map = questData.map,
                    scope = questData.scope,
                    staticData = table.deepcopy(questData.staticData),
                    params = table.deepcopy(questData.params)
                }
                if not InteractLocalManager.Me():TryGetInteractGroup(questData2.params.uid) then
                    local function successCb()
                        redlog("interact_local_visit", questData2.id, "successCb")
                        QuestProxy.Instance:notifyQuestState(questData2.scope, questData2.id,
                            questData2.staticData.FinishJump)
                        local keepOnSuccess = questData2.params.keepOnSuccess
                        if not keepOnSuccess then
                            InteractLocalManager.Me():DestroyInteractGroup(questData2.params.uid,
                                keepOnSuccess)
                            return
                        end
                        keepOnSuccess = questData2.params.keepOnSuccess == 1
                        InteractLocalManager.Me():DestroyInteractGroup(questData2.params.uid,
                            keepOnSuccess)
                    end

                    local function failCb()
                        QuestProxy.Instance:notifyQuestState(questData2.scope, questData2.id,
                            questData2.staticData.FailJump)
                    end

                    InteractLocalManager.Me():CreateInteractGroup(questData2.params.uid,
                        questData2.params, successCb, failCb)
                end
                InteractLocalManager.Me():ActivateInteractGroup(questData2.params.uid)
            elseif questData.questDataStepType == "open_cannon" then
                if questData.scope == QuestDataScopeType.QuestDataScopeType_CITY
                    or not questData.params
                    or questData.params.close ~= 1 then
                    FunctionBatteryCannon.Me():InitAsServerCannonAndOpenView(questData)
                else
                    ((FunctionBatteryCannon.Me())):Shutdown()
                end
            elseif questData.questDataStepType == "effect" then
                questData2 = questData.params.se
                exitExecute = questData.pos
                if not questData2 or not exitExecute then
                    redlog("缺少配置")
                end
                if not self.areaAudio then
                    self.areaAudio = {}
                end

                local function enterFunc(owner, questData)
                    if not self.areaAudio[questData.id] then
                        self.areaAudio[questData.id] = AudioUtility.PlayLoop_At(questData2,
                            exitExecute[1], exitExecute[2], exitExecute[3], AudioSourceType.SCENE)
                    end
                end

                local function exitFunc(owenr, questData)
                    if self.areaAudio[questData.id]
                        and not Slua.IsNull(self.areaAudio[questData.id]) then
                        self.areaAudio[questData.id]:Stop()
                        self.areaAudio[questData.id] = nil
                    end
                end

                local curImageId = ServicePlayerProxy.Instance:GetCurMapImageId() or 0
                self.triggerCheck:AddCallBackCheck(questData.id, questData.map, questData.pos,
                    questData.params.distance, qData, nil, enterFunc, exitFunc, curImageId,
                    qData.params.rectPos, qData.params.waittime)
            end
        end
    end
end

function FunctionQuest:handleEffectTrigger(questData)
    local qData = questData
    if questData.questDataStepType == QuestDataStepType.QuestDataStepType_USE
        or questData.questDataStepType == QuestDataStepType.QuestDataStepType_SELFIE
        or questData.questDataStepType == QuestDataStepType.QuestDataStepType_MOVE then
        local id = QuestProxy.Instance:getAreaTriggerIdByQuestId(questData.id)
        self.triggerCheck:AddShowAreaEffectCheck(id, questData.map, questData.pos,
            FunctionQuest.DefaultEffectTriggerInfinite, qData)
    elseif questData.questDataStepType == QuestDataStepType.QuestDataStepType_TALK
        and questData.map
        and questData.pos then
        local id = QuestProxy.Instance:getAreaTriggerIdByQuestId(questData.id)
        self.triggerCheck:AddShowAreaEffectCheck(id, questData.map, questData.pos,
            FunctionQuest.DefaultEffectTriggerInfinite, qData)
    end
end

function FunctionQuest:handleAutoExcute(questData)
    if questData.staticData and questData.staticData.Auto == 1 then
        self:executeQuest(questData)
    end
end

function FunctionQuest:handleAutoQuest(questData)
    self:handleAutoExcute(questData)
    self:handleAutoTrigger(questData)
end

function FunctionQuest:handleQuestInit(questData)
    if questData.questListType == SceneQuest_pb.EQUESTLIST_ACCEPT
        and QuestProxy.Instance:checkIfNeedAutoTrigger(questData) then
        self:handleAutoTrigger(questData)
    end
    if questData.questListType ~= SceneQuest_pb.EQUESTLIST_ACCEPT
        or QuestProxy.Instance:checkIfNeedEffectTrigger(questData) then

    end
    if questData.questListType == SceneQuest_pb.EQUESTLIST_ACCEPT
        and QuestProxy.Instance:checkIfNeedAutoExcuteAtInit(questData) then
        self:handleAutoExcute(questData)
    end
end

function FunctionQuest:handleVisitQuest(questData)
    if questData.questDataStepType ~= QuestDataStepType.QuestDataStepType_VISIT then
        return
    end
    local target = ((FunctionVisitNpc.Me())):GetTarget()
    local npcId = questData.params.npc
    local uniqueid = questData.params.uniqueid
    local targetData = target and target.data or nil
    local staticData = targetData and targetData.staticData or nil
    if not staticData then
        return
    end
    local isSameNpc = false
    local targetId = staticData.id
    if uniqueid == targetData.uniqueid then
        isSameNpc = true
    elseif type(npcId) == "table" then
        for i = 1, #npcId do
            local single = npcId[i]
            if single == targetId then
                isSameNpc = true
                break
            end
        end
    elseif targetId == npcId then
        isSameNpc = true
    end
    if isSameNpc then
        FunctionVisitNpc.Me():AccessTarget(target, questData.id, AccessCustomType.Quest)
        return true
    else
        return
    end
end

function FunctionQuest:handleShareQuest(questData)
    local stepData = questData:getCurrentStepData()
    local shareTips = stepData and stepData.shareTips
    if shareTips then
        local viewdata = {
            viewname = "DialogView",
            dialoglist = shareTips,
            callbackData = questData.id,
            questId = questData.id,
            callback = function(questId, optionId, state)
                QuestProxy.Instance:notifyQuestState(questData.scope, questId, optionId)
            end
        }
        GameFacade.Instance:sendNotification(UIEvent.ShowUI, viewdata)
        return
    end
    QuestProxy.Instance:notifyQuestState(questData.scope, questId)
end

function FunctionQuest:stopTrigger(questData)
    self:AudioPreDL_OnRecvDelByData(questData)
    self:stopMisstionTrigger(questData)
    self:stopQuestCheck(questData)
    self:stopQuestMiniShow(questData.id)
    self:stopAutoFightGuideQuest(questData)
    self:stopGuideChecker(questData)
    self:stopGuildChecker(questData)
    self:stopCountDownChecker(questData)
    self:removeMonsterNamePre(questData)
    self:stopAreaAudio(questData)
    TappingManager.Me():EndTappingQuest(questData.id)
    QuestUseFuncManager.Me():RemoveQuest(questData.id)
end

function FunctionQuest:stopCountDownChecker(questData)
    Game.QuestCountDownManager:RemoveQuestEffect(questData.id)
end

function FunctionQuest:stopGuildChecker(questData)
    Game.QuestGuildManager:RemoveQuestEffect(questData.id)
end

function FunctionQuest:stopQuestCheck(questData)
    if questData.questDataStepType == "steptrigger" then
        helplog("特殊处理trigger: steptrigger")
        for i = 1, #questData.params do
            local combineId = questData.id .. i
            helplog("删除trigger" .. combineId)
            FunctionQuestDisChecker.RemoveQuestCheck(combineId)
        end
    else
        FunctionQuestDisChecker.RemoveQuestCheck(questData.id)
    end
end

function FunctionQuest:stopGuideChecker(questData)
    FunctionGuideChecker.RemoveGuideCheck(questData.id)
end

function FunctionQuest:removeMonsterNamePre(questData)
    if self.currentShowQuest
        and self.currentShowQuest.id == questData.id
        and QuestProxy.Instance:checkIfShowMonsterNamePre(questData) then
        GameFacade.Instance:sendNotification(SceneUIEvent.RemoveMonsterNamePre, questData)
        self.currentShowQuest = nil
    end
end

function FunctionQuest:stopAreaAudio(questData)
    if self.areaAudio
        and self.areaAudio[questData.id]
        and not Slua.IsNull(self.areaAudio[questData.id]) then
        self.areaAudio[questData.id]:Stop()
        self.areaAudio[questData.id] = nil
    end
end

function FunctionQuest:addMonsterNamePre(questData)
    if self.currentShowQuest then
        self:removeMonsterNamePre(self.currentShowQuest)
    end
    if QuestProxy.Instance:checkIfShowMonsterNamePre(questData) then
        GameFacade.Instance:sendNotification(SceneUIEvent.AddMonsterNamePre, questData)
        self.currentShowQuest = questData
    end
end

function FunctionQuest:checkShowMonsterNamePre(creature)
    if not self.currentShowQuest then
        return
    end
    local groupID = self.currentShowQuest.params.groupId
    local npcID = self.currentShowQuest.params.monster
    local npcUID = self.currentShowQuest.params.uniqueid
    if npcID and creature.data.staticData.id == npcID then
        return true
    end
    if groupID and creature.data.GetGroupID and creature.data:GetGroupID() == groupID then
        return true
    end
    if not npcUID or creature.data.uniqueid ~= npcUID then
        return
    else
        return true
    end
end

function FunctionQuest:stopAutoFightGuideQuest(questData)
    if questData.questDataStepType ~= QuestDataStepType.QuestDataStepType_GUIDELOCKMONSTER then
        return
    end
    do
        local guideId = questData.params.guideID
        local guideData = Table_GuideID[guideId]
        local bubbleId = guideData.BubbleID
        local monsterId = guideData.guideLockMonster
        if bubbleId and Table_BubbleID[bubbleId] then
            GameFacade.Instance:sendNotification(GuideEvent.ShowAutoFightBubble,
                { bubbleId = bubbleId, isShow = false })
        end
        TableUtility.TableClear(cmdArgs)
        cmdArgs.questId = questData.id
        QuestProxy.Instance:addOrRemoveLockMonsterGuide(cmdArgs)
    end
end

function FunctionQuest:stopQuestMiniShow(id)
    self.lastQuestData = nil
    Game.QuestMiniMapEffectManager:RemoveQuestEffect(id)
end

function FunctionQuest:addQuestMiniShow(questData)
    if not questData then
        return
    end
    self.lastQuestData = questData
    if not questData.params.invisible then
        local showLight = true
        Game.QuestMiniMapEffectManager:AddQuestEffect(questData.id, showLight)
    end
end

function FunctionQuest:refreshQuestMiniShow()
    local d = self.lastQuestData
    if d then
        self:stopQuestMiniShow(d.id)
        self:addQuestMiniShow(d)
    end
end

function FunctionQuest:stopMisstionTrigger(questData)
    if not QuestProxy.Instance:checkIfNeedAutoTrigger(questData) then
        return
    end
    do
        local triggerCheck = Game.AreaTrigger_Mission
        if triggerCheck == nil then
            return
        end
        if questData.questDataStepType == "steptrigger" then
            for i = 1, #questData.params do
                local combineId = questData.id .. i
                triggerCheck:RemoveQuestCheck(combineId)
            end
        else
            triggerCheck:RemoveQuestCheck(questData.id)
        end
    end
end

function FunctionQuest:stopEffectTrigger(questData)
    if not QuestProxy.Instance:checkIfNeedEffectTrigger(questData) then
        return
    end
    do
        local id = QuestProxy.Instance:getAreaTriggerIdByQuestId(questData.id)
        local triggerCheck = Game.AreaTrigger_Mission
        if triggerCheck ~= nil then
            triggerCheck:RemoveQuestCheck(id)
        end
    end
end

function FunctionQuest:playMediaQuest(mapId)
    local quest, video = self:getMediaQuest(mapId)
    if not quest then
        return false
    end
    QuestProxy.Instance:notifyQuestState(quest.scope, quest.id, quest.staticData.FinishJump)
    helplog("此处应该播一段视频:", video.Name)
    if Game.MapManager:Previewing() then
        Game.MapManager:StopPreview()
        FunctionBGMCmd.Me():SetMute(true)
    end
    FunctionVideoStorage.Me():PlayVideoByID(video.id, nil,
        function()
            ((FunctionBGMCmd.Me())):ResetDefault()
            FunctionBGMCmd.Me():SetMute(false)
        end)
    return true
end

function FunctionQuest:CheckPlayQuestVideo()

end

function FunctionQuest:getMediaQuest(mapId)
    local type = SceneQuest_pb.EQUESTLIST_ACCEPT
    local list = QuestProxy.Instance.questList[type]
    if not list then
        return nil
    end
    for i = 1, #list do
        local single = list[i]
        if not (single.questDataStepType ~= QuestDataStepType.QuestDataStepType_MEDIA
            or single.map ~= mapId) then
            local id = single.params.id
            local table = Table_Video[id]
            if table then
                return single, table
            end
        end
    end
    return nil
end

function FunctionQuest:updateTraceView(traceData)
    EventManager.Me():PassEvent(FunctionQuest.UpdateTraceInfo, traceData)
end

function FunctionQuest:removeTraceView(traceData)
    EventManager.Me():PassEvent(FunctionQuest.RemoveTraceInfo, traceData)
end

function FunctionQuest:addTraceView(traceData)
    EventManager.Me():PassEvent(FunctionQuest.AddTraceInfo, traceData)
end

function FunctionQuest:getIllustrationQuest(mapId)
    local questData = QuestProxy.Instance:getIllustrationQuest(mapId)
    if questData then
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FinishJump)
        return questData.params.id
    else
        return nil
    end
end

function FunctionQuest:executeManualQuest(questData)
    if not questData or not questData.staticData then
        return
    end
    if self.onGoingQuestId then
        self:stopQuestMiniShow(self.onGoingQuestId)
    end
    self:ShowDirAndDis(questData)
    do
        local symbol = questData.staticData.Params.symbol
        self:executeQuest(questData)
    end
end

function FunctionQuest:ShowDirAndDis(questData)
    self:addQuestMiniShow(questData)
    self:addMonsterNamePre(questData)
    Game.QuestMiniMapEffectManager:ShowMiniMapDirEffect(questData.id)
    GameFacade.Instance:sendNotification(QuestEvent.ShowManualGoEffect, { questid = questData.id })
    self.onGoingQuestId = questData.id
end

function FunctionQuest:TestEquip()
    for k, v in pairs(Table_GM_CMD) do
        local func = loadstring(v.Cmd .. "Func")
        if func then
            func()
        end
    end
end

function additemFunc()
    local cmd = v.Cmd .. " "
    local params = v.Param
    local symbol = "({(.-)})"
    for str, param in string.gmatch(params, symbol) do
        local split = string.split(param, ",")
        local input = ""
        local result = split[2] .. "=" .. input
        cmd = cmd .. result
    end
    ServiceGMProxy.Instance:Call(cmd)
end

function FunctionQuest:_getDepSE(type, id, gid, sgid)
    pcall(function()
        autoImport("Table_QuestPlotAudioDep")
    end)
    local depIdxTable = Table_QuestPlotAudioDep
        and Table_QuestPlotAudioDep[string.upper(type) .. "_SE"]
    if depIdxTable then
        depIdxTable = depIdxTable[id]
    end
    if depIdxTable then
        depIdxTable = depIdxTable[gid]
    end
    if sgid and depIdxTable then
        depIdxTable = depIdxTable[sgid]
    end
    if not depIdxTable then
        return
    end
    local logstr = ""
    local result = StringListWrap()
    for i = 1, #depIdxTable do
        result:Add(ResourcePathHelper.ResourcePath(ResourcePathHelper.NewAudioSE(Table_QuestPlotAudioDep.SE[ depIdxTable[i] ])))
        logstr = logstr .. "," .. Table_QuestPlotAudioDep.SE[ depIdxTable[i] ]
    end
    redlog("QUESTSE", "PREDL", logstr)
    return result
end

function FunctionQuest._trvTreeNode(tree, cb)
    if not tree or not cb then
        return
    end
    if type(tree) == "table" then
        for k, v in pairs(tree) do
            FunctionQuest._trvTreeNode(v, cb)
        end
    else
        cb(tree)
    end
end

function FunctionQuest:AudioPreDL_OnRecvAdd(type, Id, Group, SubGroup)

end

function FunctionQuest:AudioPreDL_OnRecvDel(type, Id, Group, SubGroup)
    self:AudioPreDL_Terminate(type, Id, Group, SubGroup)
end

function FunctionQuest:AudioPreDL_OnRecvDelByData(questData)
    if not questData or not questData.staticData then
        return
    end
    local type = questData.scope == QuestDataScopeType.QuestDataScopeType_CITY and "quest" or "raid"
    local Id, Group, SubGroup = nil
    if type == "quest" then
        Id = questData.id / 10000
        Group = questData.id % 10000
        SubGroup = questData.staticData.SubGroup
    else
        Id = questData.staticData.RaidID
        Group = questData.staticData.starID
    end
    self:AudioPreDL_OnRecvDel(type, Id, Group, SubGroup)
end

function FunctionQuest:AudioPreDL_OnRecvStep(type, Id, Group, SubGroup)
    self:AudioPreDL_Start(type, Id, Group, SubGroup)
end

function FunctionQuest:AudioPreDL_OnExecute(type, Id, Group, SubGroup)
    self:AudioPreDL_Start(type, Id, Group, SubGroup)
end

function FunctionQuest:AudioPreDL_OnExecuteBgData(questData)
    if not questData then
        return
    end
    local type = questData.scope == QuestDataScopeType.QuestDataScopeType_CITY and "quest" or "raid"
    local Id, Group, SubGroup = nil
    if type == "quest" then
        Id = math.floor(questData.id / 10000)
        Group = questData.id % 10000
        SubGroup = questData.staticData and questData.staticData.SubGroup
    else
        Id = questData.staticData and questData.staticData.RaidID
        Group = questData.staticData and questData.staticData.starID
    end
    self:AudioPreDL_OnExecute(type, Id, Group, SubGroup)
end

function FunctionQuest:AudioPreDL_Start(type, Id, Group, SubGroup)
    if not type or not Id then
        return
    end
    local depList, sMap, sId, sG, sSg = nil
    local _AssetLoadEventDispatcher = Game.AssetLoadEventDispatcher
    sMap = self.apd_statusMap[type]
    sId = sMap[Id]
    if not sId then
        sId = {}
        sMap[Id] = sId
    end
    if type == "quest" then
        sG = sId[Group]
        if not sG then
            sG = {}
            sId[Group] = sG
        end
        sSg = sG[SubGroup]
        if not sSg then
            depList = self:_getDepSE(type, Id, Group, SubGroup)
            if not depList then
                return
            end
            sSg = _AssetLoadEventDispatcher:AddGroupRequestUrl(depList)
            if sSg then
                sG[SubGroup] = sSg
                _AssetLoadEventDispatcher:AddEventListener(sSg, FunctionQuest.AudioPreDL_OnDLFinish,
                    self)
                self.apd_pendingList[sSg] = { type, Id, Group, SubGroup }
            else
                sG[SubGroup] = "__done"
            end
        end
    else
        sG = sId[Group]
        if not sG then
            depList = self:_getDepSE(type, Id, Group, SubGroup)
            if not depList then
                return
            end
            sG = Game.AssetLoadEventDispatcher:AddGroupRequestUrl(depList)
            if sG then
                sId[Group] = sG
                _AssetLoadEventDispatcher:AddEventListener(sG, FunctionQuest.AudioPreDL_OnDLFinish,
                    self)
                self.apd_pendingList[sG] = { type, Id, Group, SubGroup }
            else
                sId[Group] = "__done"
            end
        end
    end
end

function FunctionQuest:AudioPreDL_Terminate(type, Id, Group, SubGroup)
    if not type or not Id then
        return
    end
    local r = self.apd_statusMap[type]
    local t, k = nil
    if r[Id] then
        t = r
        k = Id
        r = r[Id]
    end
    if Group and r then
        t = r
        k = Group
        r = r[Group]
    end
    if SubGroup and r then
        t = r
        k = SubGroup
        r = r[SubGroup]
    end
    local _AssetLoadEventDispatcher = Game.AssetLoadEventDispatcher
    self._trvTreeNode(r,
        function(v)
            if v ~= "__done" then
                _AssetLoadEventDispatcher:CancelRequest(v)
            end
        end)
    t[k] = nil
end

function FunctionQuest:AudioPreDL_OnDLFinish(args)
    if not args or not args.assetName then
        return
    end
    Game.AssetLoadEventDispatcher:RemoveEventListener(args.assetName,
        FunctionQuest.AudioPreDL_OnDLFinish, self)
    local apd_pendingList = self.apd_pendingList[args.assetName]
    do
        local r = nil
        if not apd_pendingList then
            return
        end
        self.apd_pendingList[args.assetName] = nil
        r = self.apd_statusMap[ apd_pendingList[1] ]
        for i = 2, #apd_pendingList - 1 do
            if r then
                r = r[ apd_pendingList[i] ]
            end
        end
        if not r then
            return
        end
        if args.success then
            r[ apd_pendingList[#apd_pendingList] ] = "__done"
        else
            r[ apd_pendingList[#apd_pendingList] ] = nil
        end
    end
end

function FunctionQuest:Init_AudioPreDL()
    if not self.apd_statusMap then
        self.apd_statusMap = { quest = {}, raid = {} }
    end
    if not self.apd_pendingList then
        self.apd_pendingList = {}
    end
end

function FunctionQuest:Dispose_AudioPreDL()
    self.apd_statusMap = nil
    self.apd_pendingList = nil
end
