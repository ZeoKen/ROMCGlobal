-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/GuideFuntion/FunctionGuide.txt

FunctionGuide = class("FunctionGuide", EventDispatcher)
autoImport("GuideFun")
autoImport("GuideMaskView")
autoImport("FunctionGuide_Map")

function FunctionGuide.Me()
    if nil == FunctionGuide.me then
        FunctionGuide.me = FunctionGuide.new()
    end
    return FunctionGuide.me
end

function FunctionGuide:ctor()

end

function FunctionGuide:stopGuide()
    if GuideMaskView.Instance then
        GuideMaskView.Instance:CloseSelf()
    end
end

function FunctionGuide:tryStopGuide()
    local instance = GuideMaskView.Instance
    if instance and instance:isAutoComplete() then
        instance:CloseSelf()
    end
end

function FunctionGuide:skillPointCheck(value)
    self:checkQuestGuide(3, value)
end

function FunctionGuide:buyItemCheck(value)
    self:checkQuestGuide(2, value)
end

function FunctionGuide:attrPointCheck(value)
    self:checkQuestGuide(1, value)
end

function FunctionGuide:attrPointReduceCheck(value)
    self:checkQuestGuide(4, value)
end

function FunctionGuide:checkQuestGuide(optionId, value)
    local instance = GuideMaskView.Instance
    if not instance or not instance.guideData then
        return
    end
    do
        local sGuideData = instance.guideData.staticData
        if not sGuideData or not sGuideData.optionId or sGuideData.optionId ~= optionId then
            return
        end
        local optionData = Table_GuideOption[optionId]
        if not optionData then
            return
        end
        local type = optionData.content.type
        local dataValue = optionData.content.value
        local complete = false
        if type == ">" then
            if dataValue < value then
                complete = true
            end
        elseif type == "<" then
            if value < dataValue then
                complete = true
            end
        elseif type == "==" and value == dataValue then
            complete = true
        end
        if not complete then
            return
        end
        if instance.lastOption == optionId then
            return
        end
        instance.lastOption = optionId
        local questData = instance.guideData.questData
        if questData then
            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                questData.staticData.FinishJump)
        end
    end
end

function FunctionGuide:checkGuideStateWhenExit(singleOrList)
    local instance = GuideMaskView.Instance
    local guideData = instance and instance.guideData
    local sGuideData = guideData and instance.guideData.staticData
    if not sGuideData then
        return
    end
    local questData = instance and instance.guideData and instance.guideData.questData
    local currentGuideId = instance.currentGuideId
    local curBtnId = instance.currentTriggerId or -1
    if type(singleOrList) == "table" then
        for i = 1, #singleOrList do
            local single = singleOrList[i]
            if currentGuideId == single.id then
                if curBtnId ~= sGuideData.ButtonID or sGuideData.ButtonID ~= 202 then
                    instance:restoreParent()
                else
                    instance:restoreParent(true)
                end
                if sGuideData ~= nil then
                    if not guideData.clientKey or not guideData.closeuijump then
                        if curBtnId ~= sGuideData.ButtonID then
                            if questData then
                                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                                    questData.staticData.FailJump)
                            end
                            instance:CloseSelf()
                            return
                        end
                    else
                        if guideData.closeuijump == 0 then
                            self:finishClientGuide(guideData.clientKey, false)
                        else
                            self:stepClientGuide(guideData.clientKey, guideData.closeuijump)
                        end
                        instance:CloseSelf()
                        return
                    end
                end
            end
        end
        return
    end
    if currentGuideId ~= singleOrList or curBtnId == sGuideData.ButtonID then
        return
    end
    if questData then
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FailJump)
    end
    instance:CloseSelf()
end

function FunctionGuide:triggerWithTag(tag)
    local instance = GuideMaskView.Instance
    local guideData = instance and instance.guideData
    if not guideData then
        return
    end
    local staticData = guideData.staticData
    do
        local questData = guideData.questData
        local btnId = staticData.ButtonID
        if not btnId or btnId ~= tag then
            return
        end
        local sameButton = not not (instance.currentTriggerId and instance.currentTriggerId == btnId)
        local clickCauseComplete = staticData.press
        if clickCauseComplete then
            clickCauseComplete = clickCauseComplete == 1
        end
        if not clickCauseComplete or sameButton then
            return
        end
        instance.currentTriggerId = btnId
        if not instance:isAutoComplete() then
            if questData then
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
            elseif guideData.clientKey then
                self:stepClientGuide(guideData.clientKey)
            end
        end
        local guideType = guideData.guideType
        if guideType == QuestDataGuideType.QuestDataGuideType_force
            or guideType == QuestDataGuideType.QuestDataGuideType_force_with_arrow then
            instance:restoreParent()
        end
        if not instance:HideOnClick() then
            instance:Show(instance.mask)
        end
        if instance:isAutoComplete() or instance:CloseOnClick() then
            self:stopGuide()
        end
    end
end

function FunctionGuide:triggerWithoutTag()
    local instance = GuideMaskView.Instance
    local guideData = instance and instance.guideData
    if not guideData then
        return
    end
    local staticData = guideData.staticData
    do
        local questData = guideData.questData
        local isShowHollowMask = staticData.hollows and 0 < #staticData.hollows
        if guideData.guideType ~= QuestDataGuideType.QuestDataGuideType_force_with_arrow
            or not isShowHollowMask then
            return
        end
        instance:restoreMask()
        if not instance:isAutoComplete() then
            if questData then
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FinishJump)
            elseif guideData.clientKey then
                self:stepClientGuide(guideData.clientKey)
            end
        end
        if instance:isAutoComplete() or instance:CloseOnClick() then
            self:stopGuide()
        end
    end
end

local function _NotifyGuideQuest(questData, isEnd)
    if isEnd then
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FailJump)
    end
end

function FunctionGuide:showGuideByQuestData(questData)
    if not questData then
        return
    end
    if not questData.params or not questData.params.guidekey then
        local instance = GuideMaskView.getInstance()
        if instance and instance.forbid then
            return
        end
        instance:restoreParent()
        instance:resetData()
        local guideId = questData.params.guideID
        local guideType = questData.params.type
        local sGuideData = Table_GuideID[guideId]
        local guideAutoComplete = questData.params.autocomplete
        if guideId == 66 then
            QuestProxy.Instance:SelfDebug("showGuideByQuestData这个是背包中的东西 要十分谨慎的处理guideId:"
                .. guideId)
        end
        if not sGuideData then
            QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                questData.staticData.FailJump)
            return
        end
        do
            local tag = sGuideData.ButtonID
            local moveToTag = sGuideData.ButtonID2
            if sGuideData.Preguide
                and sGuideData.Preguide ~= instance.currentGuideId
                and sGuideData.IsJump ~= 1 then
                QuestProxy.Instance:SelfDebug("当前任务的前置引导未完成需要回退  sGuideData.Preguide："
                    .. tostring(sGuideData.Preguide) .. "instance.currentGuideId:"
                    .. tostring(instance.currentGuideId))
                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                    questData.staticData.FailJump)
                return
            end
            if not tag or moveToTag ~= nil then
                if guideType == QuestDataGuideType.QuestDataGuideType_showDialog then
                    if self:checkGuideMap(questData.map) then
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                        GameFacade.Instance:sendNotification(GuideEvent.ShowBubble,
                            sGuideData.BubbleID)
                        helplog("QuestDataGuideType_showDialog Show Bubble guide !FinishJump:",
                            questData.staticData.FinishJump, sGuideData.BubbleID)
                    else
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                        helplog("QuestDataGuideType_showDialog Show Bubble guide !FailJump:",
                            questData.staticData.FailJump, sGuideData.BubbleID)
                    end
                    instance:CloseSelf()
                elseif guideType == QuestDataGuideType.QuestDataGuideType_showDialog_Repeat then
                    if self:checkGuideMap(questData.map) then
                        local bubbleId = sGuideData.BubbleID
                        if bubbleId and Table_BubbleID[bubbleId] then
                            GameFacade.Instance:sendNotification(GuideEvent.ShowBubble, bubbleId)
                            local bubbleData = Table_BubbleID[bubbleId]
                            local delayTime = bubbleData.RepeatDeltaTime or 60
                            local questId = questData.id
                            local step = questData.step
                            self:CheckBubbleGuideRepeat(questId, step, delayTime)
                        end
                    else
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                    end
                    instance:CloseSelf()
                elseif guideType == QuestDataGuideType.QuestDataGuideType_showDialog_Anim then
                    if self:checkGuideMap(questData.map) then
                        local bubbleId = sGuideData.BubbleID
                        GameFacade.Instance:sendNotification(GuideEvent.MiniMapAnim,
                            { questData = questData, bubbleId = bubbleId })
                    else
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                    end
                    instance:CloseSelf()
                elseif guideType == QuestDataGuideType.QuestDataGuideType_force_with_arrow then
                    local isShowHollowMask = sGuideData.hollows and 0 < #sGuideData.hollows
                    if isShowHollowMask then
                        instance:showGuideByQuestData(questData)
                    end
                else
                    if guideType ~= QuestDataGuideType.QuestDataGuideType_slide then
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FailJump)
                        return
                    end
                    instance:showGuideByQuestData(questData)
                end
            else
                local tagObj = GuideTagCollection.getGuideItemById(tag)
                local targetUI = UIManagerProxy.Instance:GetNodeByViewName(sGuideData.uiID)
                local isTargetUIVisible = true
                if targetUI then
                    local uiCam = NGUIUtil:GetCameraByLayername("UI")
                    local viewPos = uiCam:WorldToViewportPoint(targetUI.gameObject.transform.position)
                    local activeInHierarchy = targetUI.gameObject.activeInHierarchy
                    isTargetUIVisible = activeInHierarchy
                        and 0 <= viewPos.x
                        and viewPos.x <= 1
                        and 0 <= viewPos.y
                        and viewPos.y <= 1
                end
                if not tagObj
                    or Game.GameObjectUtil:ObjectIsNULL(tagObj)
                    or not tagObj.gameObject.activeInHierarchy
                    or not isTargetUIVisible then
                    if tagObj or sGuideData.ServerEvent == "" then
                        if tagObj then
                            helplog("obj activeInHierarchy:", tagObj.gameObject.activeInHierarchy)
                        end
                        QuestProxy.Instance:SelfDebug("can't find obj by tag:", tag,
                            questData.staticData.FailJump)
                        local FailJump = sGuideData.FailJump
                        QuestProxy.Instance:SelfDebug("can't find obj by tag:1")
                        if FailJump == 1 then
                            if tag ~= 201 or BagProxy.Instance:GetItemsByStaticID(5400) == nil then
                                QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                                    questData.staticData.FailJump)
                                QuestProxy.Instance:SelfDebug("can't find obj by tag:2")
                            else
                                QuestProxy.Instance:SelfDebug("说明这个时候在背包内但是没显示 所以要持续检查")
                                FunctionGuideChecker.Me():AddGuideCheck(questData)
                            end
                        else
                            FunctionGuideChecker.Me():AddGuideCheck(questData)
                            QuestProxy.Instance:SelfDebug("can't find obj by tag:3")
                        end
                        return
                    end
                    helplog("wait ServerEvent:", sGuideData.ServerEvent)
                    instance:waitServerEvent(sGuideData.ServerEvent, questData)
                else
                    QuestProxy.Instance:SelfDebug("instance:showGuideByQuestData(questData)")
                    instance:showGuideByQuestData(questData)
                    if guideAutoComplete then
                        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
                            questData.staticData.FinishJump)
                    end
                end
            end
        end
        return
    end
    if questData.params.endstep then
        self:startClientGuide(questData.params.guidekey, _NotifyGuideQuest, questData:cloneSelf())
    else
        self:startClientGuide(questData.params.guidekey)
    end
end

function FunctionGuide:setGuideUIActive(tag, bRet)
    local instance = GuideMaskView.Instance
    if not instance or not instance.guideData then
        return
    end
    do
        local sGuideData = instance.guideData.staticData
        local btnId = sGuideData.ButtonID
        if btnId and btnId == tag then
            instance:setGuideUIActive(bRet)
        end
    end
end

function FunctionGuide:checkGuideMap(map)
    local currentMapID = Game.MapManager:GetMapID()
    return currentMapID == map
end

function FunctionGuide:CanRemoveGuideInDialog()
    local instance = GuideMaskView.Instance
    local guideData = instance and instance.guideData
    if not guideData then
        return
    end
    local staticData = guideData.staticData
    local questData = guideData.questData
    if guideData.uiID ~= "DialogView" and questData then
        QuestProxy.Instance:notifyQuestState(questData.scope, questData.id,
            questData.staticData.FailJump)
        self:stopGuide()
    end
end

function FunctionGuide:CheckBubbleGuideRepeat(questId, step, delayTime)
    TimeTickManager.Me():CreateOnceDelayTick(delayTime * 1000,
        function(owner, deltaTime)
            local data = QuestProxy.Instance:getQuestDataByIdAndType(questId)
            local count = QuestProxy.Instance:GetTraceCellCount()
            local noTraceCells = not count or count <= 0
            if not data or data.step ~= step or not noTraceCells then
                if data then
                    QuestProxy.Instance:notifyQuestState(data.scope, questId,
                        data.staticData.FinishJump)
                end
            else
                QuestProxy.Instance:notifyQuestState(data.scope, questId, data.staticData.FailJump)
            end
        end,
        self)
end

function FunctionGuide:checkHasGuide(questId)
    local questData = QuestProxy.Instance:getQuestDataByIdAndType(questId)
    if questData == nil then
        return nil
    else
        return questData
    end
end

function FunctionGuide:finishedSlideGuide()
    if GuideMaskView.Instance ~= nil then
        GuideMaskView.Instance:finishedSlideGuide()
    end
end

function FunctionGuide:startClientGuide(guideKey, finishCall, finishCallParam)
    if not GuideFun or not GuideFun[guideKey] then
        return
    end
    self:stopGuide()
    if not self.clientGuideData then
        self.clientGuideData = {}
    end
    local info = self.clientGuideData[guideKey]
    if not info then
        info = {}
        self.clientGuideData[guideKey] = info
    end
    info.finishCall = finishCall
    info.finishCallParam = finishCallParam
    info.step = 0
    self:clearCustomGuideParam(guideKey)
    self:stepClientGuide(guideKey)
end

function FunctionGuide:stepClientGuide(guideKey, step)
    local info = self.clientGuideData and self.clientGuideData[guideKey]
    if not info then
        return
    end
    local instance = GuideMaskView.Instance
    if instance then
        instance:restoreParent()
        instance:ResetGirlHintCt()
    end
    if info.config and info.config.params.finish then
        self:finishClientGuide(guideKey, true)
        return
    end
    if step then
        info.step = step
    else
        info.step = info.step + 1
    end
    info.config = GuideFun[guideKey][info.step]
    if info.config then
        self:excuteClientGuide(guideKey, info.config)
    else
        self:finishClientGuide(guideKey, true)
    end
end

local guideClientFunc = {
    guide = function(config, key)
        local instance = GuideMaskView.getInstance()
        if instance and instance.forbid then
            return
        end
        instance:SetClientGuideData(config, key)
        local serverEvent = instance.guideData.staticData.ServerEvent
        if instance:showGuide() then
            return
        end
        if type(serverEvent) == "string" and serverEvent ~= "" then
            instance:clientWaitGuide(instance.guideData)
        end
        if config.params and config.params.waitbuttonenable then
            instance:waitButtonEnable()
        end
    end,
    check_techtreefull = function(config, key)
        local costItem = GameConfig.NoviceTechTree.CostItem or 6927
        local bagNum = HappyShopProxy.Instance:GetItemNum(costItem)
        return 0 < bagNum and 1 or 0
    end,
    trace_crackraid = function(config, key)
        FunctionGuide.Me():setCustomGuideParam(key, "trace_crackraid", config.params)
        return 1
    end,
    fake_crackraid = function(config, key)
        FunctionGuide.Me():setCustomGuideParam(key, "fake_crackraid", config.params)
        return 1
    end
}
local guideClientDelay = { guide = 33 }

function FunctionGuide:excuteClientGuide(guideKey, config)
    local func = guideClientFunc[config.type]
    if not func then
        return
    end
    do
        local delay = guideClientDelay[config.type]
        if delay then
            TimeTickManager.Me():CreateOnceDelayTick(delay,
                function(owner, deltaTime)
                    local retBranch = func(config, guideKey)
                    if not retBranch then
                        return
                    end
                    do
                        local retStep = config.branch and config.branch[retBranch]
                        self:stepClientGuide(guideKey, retStep)
                    end
                end,
                self)
        else
            local retBranch = func(config, guideKey)
            if retBranch then
                local retStep = config.branch and config.branch[retBranch]
                self:stepClientGuide(guideKey, retStep)
            end
        end
    end
end

function FunctionGuide:finishClientGuide(guideKey, isEnd)
    redlog("client引导结束", guideKey)
    local info = self.clientGuideData and self.clientGuideData[guideKey]
    if not info then
        return
    end
    if info.finishCall then
        info.finishCall(info.finishCallParam, isEnd)
    end
    self.clientGuideData[guideKey] = nil
end

function FunctionGuide:setCustomGuideParam(guideKey, paramKey, params)
    if not self.customGuideParam then
        self.customGuideParam = {}
    end
    if not self.customGuideParam[guideKey] then
        self.customGuideParam[guideKey] = {}
    end
    self.customGuideParam[guideKey][paramKey] = params
end

function FunctionGuide:tryTakeCustomGuideParam(guideKey, paramKey)
    if not self.customGuideParam then
        return nil
    end
    local ret = nil
    if guideKey == nil then
        for key, guideParam in pairs(self.customGuideParam) do
            if guideParam[paramKey] then
                ret = guideParam[paramKey]
                guideParam[paramKey] = nil
                break
            end
        end
    elseif self.customGuideParam[guideKey] and self.customGuideParam[guideKey][paramKey] then
        ret = self.customGuideParam[guideKey][paramKey]
        self.customGuideParam[guideKey][paramKey] = nil
    end
    return ret
end

function FunctionGuide:clearCustomGuideParam(guideKey)
    if self.customGuideParam then
        self.customGuideParam[guideKey] = nil
    end
end

function FunctionGuide:checkClientGuide()
    local canHire = FunctionUnLockFunc.Me():CheckCanOpen(3050)
    local noServant = MyselfProxy.Instance:GetMyServantID() == 0
    if canHire and noServant then
        FunctionClientGuide.Me():StartGuide("hireservant")
    end
end
