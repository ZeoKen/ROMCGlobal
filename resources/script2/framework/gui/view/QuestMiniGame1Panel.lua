-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/QuestMiniGame1Panel.txt

autoImport("TimeTickManager")
autoImport("QuestMini1Point")
autoImport("QuestMini1Line")
autoImport("QuestMini1StillPoint")
QuestMiniGame1Panel = class("QuestMiniGame1Panel", BaseView)
QuestMiniGame1Panel.ViewType = UIViewType.NormalLayer
local pointPfb = "QuestMini1Point"
local linePfb = "QuestMini1Line"
local isRunOnEditor = ApplicationInfo.IsRunOnEditor()
local isRunOnStandalone = Application.platform == RuntimePlatform.WindowsPlayer
    or Application.platform == RuntimePlatform.OSXPlayer
local screenWidth, screenHeight, tickInstance = nil
local num = 50
local lineVaild = 60
local pointVaild = num * Screen.width / 1280
lineVaild = lineVaild * Screen.width / 1280

function QuestMiniGame1Panel:Init()
    tickInstance = TimeTickManager.Me()
    self.title = self:FindComponent("title", UILabel)
    self.container = self:FindGO("container")
    self.effectContainer = self:FindGO("effectContainer")
    self.closeBtn = self:FindGO("CloseButton")
end

function QuestMiniGame1Panel:OnEnter()
    QuestMiniGame1Panel.super.OnEnter(self)
    screenWidth, screenHeight = NGUITools.screenSize.x, NGUITools.screenSize.y
    if 1.7777777777777777 < screenWidth / screenHeight then
        screenWidth = screenHeight / 9 * 16
    else
        screenHeight = screenWidth / 16 * 9
    end
    Game.GUISystemManager:AddMonoLateUpdateFunction(self.LateUpdate, self)
    self:ShowUI()
end

function QuestMiniGame1Panel:OnExit()
    Game.GUISystemManager:ClearMonoLateUpdateFunction(self)
    if self.stillPoint then
        self.stillPoint:Destroy()
        self.stillPoint = nil
    end
    self:RemoveAllTick()
    QuestMiniGame1Panel.super.OnExit(self)
end

function QuestMiniGame1Panel:ShowUI()
    self:RemoveTimeoutTick()
    self.questData = self.viewdata.viewdata
    self.Params = self.questData.params
    if not self.Params then
        return
    end
    self:ParseStep(self.Params)
    self.title.text = self.opType == "drag" and ZhString.QuestMiniGame1_for_drag
        or ZhString.QuestMiniGame1_for_click
end

function QuestMiniGame1Panel:ParseStep(Params)
    self.container:SetActive(true)
    self.time = Params and Params.qteTime / 1000
    self.opType = Params and Params.qteType
    self.usePrecent = Params and Params.qteUsePrecent or 0
    self.posIndex = 0
    if self.opType == "click" then
        self.pos = Params.qtePos
            and LuaVector2(screenWidth * Params.qtePos[1] / 100 + NGUITools.screenSize.x / 2,
                screenHeight * Params.qtePos[2] / 100 + NGUITools.screenSize.y / 2)
    elseif self.opType == "drag" then
        if self.posList then
            TableUtility.ArrayClear(self.posList)
        else
            self.posList = {}
        end
        for i = 2, #Params.qtePos, 2 do
            TableUtility.ArrayPushBack(self.posList,
                LuaVector2(screenWidth * Params.qtePos[i - 1] / 100 + NGUITools.screenSize.x / 2,
                    screenHeight * Params.qtePos[i] / 100 + NGUITools.screenSize.y / 2))
        end
        self.progress = 0
    elseif self.opType == "stillclick" then
        self.stillPoint = QuestMini1StillPoint.Create(self.gameObject)
        self.stillPoint:AddEventListener(MouseEvent.MouseClick, self.ClickStillPoint, self)
        self.stillPoint:AddEventListener(QuestMini1StillPoint.ClickBackground,
            self.ClickStillBackground, self)
        self.stillPoint:SetProgress(0, self.Params.qteNumber)
        self.stillPoint:PlayMarkEffect(true)
        self.stillPoint:SetPos(self.Params.qtePos[1], self.Params.qtePos[2], 0)
    end
    self:DrawStep()
end

function QuestMiniGame1Panel:ClickStillPoint()
    if self.stillClickFinish then
        return
    end
    if self.stillClickCount then
        self.stillClickCount = self.stillClickCount + 1
    else
        self.stillClickCount = 1
    end
    self.stillPoint:SetProgress(self.stillClickCount, self.Params.qteNumber)
    if self.stillClickCount == self.Params.qteNumber then
        self.stillClickFinish = true
        self:SubmitResult(true)
    end
end

function QuestMiniGame1Panel:ClickStillBackground()
    self.stillClickFinish = true
    self:SubmitResult(false)
end

function QuestMiniGame1Panel:DrawStep()
    local uiCamera = NGUIUtil:GetCameraByLayername("UI")
    if not uiCamera then
        return
    end
    if self.pointList then
        TableUtility.ArrayClear(self.pointList)
    else
        self.pointList = {}
    end
    if self.lineList then
        TableUtility.ArrayClear(self.lineList)
    else
        self.lineList = {}
    end
    if self.opType == "click" then
        local pointpfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(pointPfb))
        pointpfb.transform:SetParent(self.container.transform, false)
        pointpfb.transform.position = uiCamera:ScreenToWorldPoint(LuaGeometry.GetTempVector3(self.pos.x,
            self.pos.y, 0))
        local point = QuestMini1Point.new(pointpfb)
        point:SetText("")
        point:SetEffectContainer(self.effectContainer)
        TableUtility.ArrayPushBack(self.pointList, point)
    elseif self.opType == "drag" then
        for i = 1, #self.posList do
            local pointpfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(pointPfb))
            pointpfb.transform:SetParent(self.container.transform, false)
            pointpfb.transform.position = uiCamera:ScreenToWorldPoint(LuaGeometry.GetTempVector3(self.posList[i].x,
                self.posList[i].y, 0))
            local point = QuestMini1Point.new(pointpfb)
            point:SetText(i)
            point:SetEffectContainer(self.effectContainer)
            TableUtility.ArrayPushBack(self.pointList, point)
        end
        for i = 1, #self.pointList - 1 do
            local linepfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(linePfb))
            linepfb.transform:SetParent(self.container.transform, false)
            local line = QuestMini1Line.new(linepfb)
            line:SetLine(self.pointList[i].gameObject.transform.localPosition,
                self.pointList[i + 1].gameObject.transform.localPosition, i)
            TableUtility.ArrayPushBack(self.lineList, line)
        end
    end
    self:MarkPoint(1)
    tickInstance:ClearTick(self)
    tickInstance:CreateTickFromTo(0, 1, 0, self.time * 1000,
        function(owner, deltaTime, curValue)
            if not self.pointList or not (0 < #self.pointList) then
                if self.stillPoint then
                    self.stillPoint:SetTimeOut(curValue)
                end
            else
                for i = 1, #self.pointList do
                    self.pointList[i]:SetTimeOut(curValue)
                end
            end
        end,
        self, 1):SetCompleteFunc(function(owner, id)
        self.stillClickFinish = true
        self:SubmitResult(false)
    end)
end

function QuestMiniGame1Panel:MarkPoint(idx)
    for i = 1, #self.pointList do
        self.pointList[i]:PlayMarkEffect(false)
    end
    if not idx then
        idx = self.posIndex + 1
    end
    if self.pointList and self.pointList[idx] then
        self.pointList[idx]:PlayMarkEffect(true)
    end
end

function QuestMiniGame1Panel:ResultPoint(result, idx)
    if not idx then
        idx = self.posIndex
    end
    if not idx then
        return
    end
    if not result or not idx then
        idx = idx + 1
    end
    if self.pointList and self.pointList[idx] then
        self.pointList[idx]:PlayResultEffect(result, idx)
    end
    if self.stillPoint then
        self.stillPoint:PlayResultEffect(result)
    end
end

function QuestMiniGame1Panel:LateUpdate()
    if not self.opType then
        return
    end
    if isRunOnStandalone or isRunOnEditor then
        local touchPos = LuaVector2(Input.mousePosition.x, Input.mousePosition.y)
        if self.opType == "drag" then
            if Input.GetMouseButtonDown(0) then
                if LuaVector2.Magnitude(touchPos - self.posList[1]) > lineVaild then
                    self:SubmitResult(false)
                    return
                end
                self.posIndex = 1
                self:MarkPoint()
                self:ResultPoint(true)
            end
            if not Input.GetMouseButtonUp(0) or not (0 < self.posIndex) then
                if Input.GetMouseButton(0) and 0 < self.posIndex then
                    local checkdis, enddis, progress = self:LineRangeDistance(self.posList[self.posIndex],
                        self.posList[math.min(self.posIndex + 1, #self.posList)], touchPos)
                    self.progress = math.max(self.progress, progress)
                    local curLine = self.lineList[self.posIndex]
                    if curLine then
                        curLine:SetProgress(self.progress)
                    end
                    if lineVaild < checkdis then
                        self:SubmitResult(false)
                        return
                    end
                    if enddis < lineVaild then
                        if curLine then
                            curLine:SetProgress(1)
                        end
                        self.progress = 0
                        self.posIndex = self.posIndex + 1
                        if self.posIndex >= #self.posList then
                            self:SubmitResult(true)
                            return
                        end
                        self:MarkPoint()
                        self:ResultPoint(true)
                    end
                end
            else
                if LuaVector2.Magnitude(touchPos - self.posList[#self.posList]) > lineVaild
                    or self.posIndex < #self.posList then
                    self:SubmitResult(false)
                    return
                end
                self:SubmitResult(true)
                return
            end
        elseif self.opType == "click" and Input.GetMouseButtonDown(0) then
            if LuaVector2.Magnitude(touchPos - self.pos) > pointVaild then
                self:SubmitResult(false)
                return
            end
            self.posIndex = 1
            self:SubmitResult(true)
            return
        end
        return
    end
    if not (0 < Input.touchCount) then
        return
    end
    local touch = Input.GetTouch(0)
    local phase = touch.phase
    local touchPos = touch.position
    if self.opType == "drag" then
        if phase == TouchPhase.Began then
            if LuaVector2.Magnitude(touchPos - self.posList[1]) > lineVaild then
                self:SubmitResult(false)
                return
            end
            self.posIndex = 1
            self:MarkPoint()
            self:ResultPoint(true)
            return
        end
        if (phase == TouchPhase.Ended or phase == TouchPhase.Cancelled) and 0 < self.posIndex then
            if LuaVector2.Magnitude(touchPos - self.posList[#self.posList]) > lineVaild
                or self.posIndex < #self.posList then
                self:SubmitResult(false)
                return
            end
            self:SubmitResult(true)
            return
        end
        if phase ~= TouchPhase.Moved or not (0 < self.posIndex) then
            return
        end
        local checkdis, enddis, progress = self:LineRangeDistance(self.posList[self.posIndex],
            self.posList[math.min(self.posIndex + 1, #self.posList)], touchPos)
        self.progress = math.max(self.progress, progress)
        local curLine = self.lineList[self.posIndex]
        if curLine then
            curLine:SetProgress(self.progress)
        end
        if lineVaild < checkdis then
            self:SubmitResult(false)
            return
        end
        if not (enddis < lineVaild) then
            return
        end
        if curLine then
            curLine:SetProgress(1)
        end
        self.progress = 0
        self.posIndex = self.posIndex + 1
        if self.posIndex >= #self.posList then
            self:SubmitResult(true)
            return
        end
        self:MarkPoint()
        self:ResultPoint(true)
        return
    end
    if self.opType ~= "click" or phase ~= TouchPhase.Began then
        return
    end
    if LuaVector2.Magnitude(touchPos - self.pos) > pointVaild then
        self:SubmitResult(false)
        return
    end
    self.posIndex = 1
    self:SubmitResult(true)
end

function QuestMiniGame1Panel:CloseSelf()
    self.closeBtn:SetActive(false)
    if self.opType ~= nil then
        self:EndGame(false)
        self:DoSubmitResult()
    end
    self.cancel_quit = true
    self:RemoveAllTick()
    self:ClearAllWidgets()
    self.super.CloseSelf(self)
end

function QuestMiniGame1Panel:SubmitResult(result)
    if self.cancel_quit then
        return
    end
    self.closeBtn:SetActive(false)
    self:ResultPoint(result)
    self:EndGame(result)
    TimeTickManager.Me():CreateOnceDelayTick(500,
        function(owner, deltaTime)
            self:DoSubmitResult()
            self:RemoveAllTick()
            if not self.result or self.Params.qteEnd == 1 then
                self.super.CloseSelf(self)
            end
        end,
        self, 2)
end

function QuestMiniGame1Panel:EndGame(result)
    self.result = result
    self.opType = nil
    self:RemoveTimeoutTick()
    self.container:SetActive(false)
end

function QuestMiniGame1Panel:DoSubmitResult()
    if self.result then
        if not self.questData
            or not self.questData.scope
            or not self.questData.id
            or not self.questData.staticData
            or not self.questData.staticData.FinishJump then
            redlog("qte小游戏：任务数据有误")
        else
            QuestProxy.Instance:notifyQuestState(self.questData.scope, self.questData.id,
                self.questData.staticData.FinishJump)
        end
    elseif not self.questData
        or not self.questData.scope
        or not self.questData.id
        or not self.questData.staticData
        or not self.questData.staticData.FailJump then
        redlog("qte小游戏：任务数据有误")
    else
        QuestProxy.Instance:notifyQuestState(self.questData.scope, self.questData.id,
            self.questData.staticData.FailJump)
    end
end

local Zero = LuaVector2.Zero()
local Zero2 = LuaVector2.Zero()
local vec3 = LuaVector2.Zero()

function QuestMiniGame1Panel:LineRangeDistance(p1, p2, p)
    LuaVector2.Better_Sub(p1, p, Zero)
    LuaVector2.Better_Sub(p2, p, Zero2)
    LuaVector2.Better_Sub(p1, p2, vec3)
    local p1Dis = LuaVector2.Magnitude(Zero)
    local p2Dis = LuaVector2.Magnitude(Zero2)
    local len = LuaVector2.Magnitude(vec3)
    local lDis = math.abs((Zero[1] * Zero2[2] - Zero[2] * Zero2[1]) / len / 2)
    LuaVector2.Better_Sub(p2, p1, vec3)
    local prog = LuaVector2.Dot(-Zero, vec3) / len / len
    return math.min(math.min(p1Dis, p2Dis), lDis), p2Dis, prog
end

function QuestMiniGame1Panel:RemoveTimeoutTick()
    tickInstance:ClearTick(self, 1)
end

function QuestMiniGame1Panel:RemoveAllTick()
    tickInstance:ClearTick(self)
end

function QuestMiniGame1Panel:ClearAllWidgets()
    if self.pointList then
        for i = 1, #self.pointList do
            self.pointList[i]:DestroyEffects()
            GameObject.DestroyImmediate(self.pointList[i].gameObject)
        end
        TableUtility.ArrayClear(self.pointList)
    end
    if not self.lineList then
        return
    end
    for i = 1, #self.lineList do
        self.lineList[i]:DestroyEffects()
        GameObject.DestroyImmediate(self.lineList[i].gameObject)
    end
    TableUtility.ArrayClear(self.lineList)
end
