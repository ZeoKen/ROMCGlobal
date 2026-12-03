-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RoguelikeTarotView.txt

RoguelikeTarotView = class("RoguelikeTarotView", BaseView)
RoguelikeTarotView.ViewType = UIViewType.PopUpLayer
RoguelikeTarotViewStage = {
    Check = RoguelikeCmd_pb.EROGUETAROTPROG_NO_CONFIRM,
    Draw = RoguelikeCmd_pb.EROGUETAROTPROG_CONFIRM,
    Confirm = RoguelikeCmd_pb.EROGUETAROTPROG_SELECT
}
local str = "tarot_back"
local shuffleTickId = 99999
local num = 1
local num2 = 2
local num3 = 1
local tarotClickEffectDuration = 0.5
local arr = { -350, 0, 350 }
local tarotInvisiblePosXes = { -1200, 1200, 1200 }
local TarotNum = GameConfig.Roguelike.TarotNum
local ArrayFindIndex = TableUtility.ArrayFindIndex
local getTempV3 = LuaGeometry.GetTempVector3
local num4 = 60
local num5 = 300
local tarotLabelNormalLocalPos = -117
local validColor = LuaColor.New(0.984313725490196, 0.9215686274509803, 0.8156862745098039)
local dungeonIns, picIns, tickIns = nil

function RoguelikeTarotView:Init()
    if not dungeonIns then
        dungeonIns = DungeonProxy.Instance
        picIns = PictureManager.Instance
        tickIns = TimeTickManager.Me()
    end
    self:FindObjs()
    self:InitView()
    self:AddEvents()
end

function RoguelikeTarotView:FindObjs()
    self.coinIcon = self:FindComponent("Coin", UISprite)
    self.coinLabel = self:FindComponent("CoinLabel", UILabel)
    self.tipLabel = self:FindComponent("TipLabel", UILabel)
    self.refreshNumLabel = self:FindComponent("RefreshNum", UILabel)
    self.redrawNumLabel = self:FindComponent("RedrawNum", UILabel)
    self.redrawBtn = self:FindGO("RedrawBtn")
    self.redrawIcon = self:FindComponent("RedrawIcon", UISprite)
    self.refreshIcon = self:FindComponent("RefreshIcon", UISprite)
    local transform = self:FindGO("Controls").transform
    local child, go = nil
    self.stageCtrlGrids = {}
    for i = 1, transform.childCount do
        child = transform:GetChild(i - 1)
        self.stageCtrlGrids[tonumber(child.name)] = child:GetComponent(UIGrid)
    end
    self.cardBackParent = self:FindGO("CardBacks")
    local cardBackGOs = {}
    local cardBackTexes = {}
    local cardBackTweens = {}
    self.cardBackEffectContainers = {}
    self.cardBackTweens = cardBackTweens
    self.cardBackTexes = cardBackTexes
    self.cardBackGOs = cardBackGOs
    for i = 1, TarotNum do
        child = self.cardBackParent.transform:GetChild(i - 1)
        if child then
            go = child.gameObject
            local key = tonumber(go.name)
            self.cardBackGOs[key] = go
            self.cardBackTexes[key] = child:GetComponent(UITexture)
            self.cardBackTweens[key] = child:GetComponent(TweenRotation)
            self.cardBackEffectContainers[key] = self:FindGO("EffectContainer", go)
        end
    end
    self.cardParent = self:FindGO("Cards")
    local cardGOs = {}
    local cardLabels = {}
    local cardTweens = {}
    local cardTexes = {}
    self.cardTexNames = {}
    self.cardTexes = cardTexes
    self.cardTweens = cardTweens
    self.cardLabels = cardLabels
    self.cardGOs = cardGOs
    local cardArrows = {}
    local cardArrowBgs = {}
    local cardOrigDescs = {}
    self.cardTipLabels = {}
    self.cardOrigDescs = cardOrigDescs
    self.cardArrowBgs = cardArrowBgs
    self.cardArrows = cardArrows
    for i = 1, TarotNum do
        child = self.cardParent.transform:GetChild(i - 1)
        if child then
            go = child.gameObject
            local key = tonumber(go.name)
            self.cardGOs[key] = go
            self.cardTexes[key] = self:FindComponent("Tex", UITexture, go)
            self.cardLabels[key] = self:FindComponent("CardLabel", UILabel, go)
            self.cardTweens[key] = child:GetComponent(TweenRotation)
            self.cardTipLabels[key] = self:FindComponent("Tip", UILabel, go)
            self.cardArrowBgs[key] = self:FindComponent("ArrowBg", UISprite, go)
            self.cardArrows[key] = self:FindComponent("Arrow", UISprite, go)
            self:AddClickEvent(self.cardArrows[key].gameObject,
                function()
                    local cardArrow = self.cardArrows[key]
                    local lab = self.cardLabels[key]
                    if cardArrow.flip == 2 then
                        cardArrow.flip = 0
                        lab.overflowMethod = 3
                        lab.text = self.cardOrigDescs[key]
                        if lab.height > num5 then
                            lab.overflowMethod = 1
                            lab.height = num5
                            UIUtil.WrapLabel(lab)
                        end
                        lab.transform.localPosition = LuaGeometry.GetTempVector3(0,
                            tarotLabelNormalLocalPos - num4 + lab.height)
                    elseif cardArrow.flip == 0 then
                        self:SetTarotLabel(key, self.cardOrigDescs[key])
                    end
                end)
        end
    end
end

function RoguelikeTarotView:InitView()
    self.moveTweens = {}
    self.refreshNumLabel.text = GameConfig.Roguelike.RefreshTarotGroupCoin
    self.redrawNumLabel.text = GameConfig.Roguelike.TarotSelectAgainCoin
    local iconName = Table_Item[DungeonProxy.RoguelikeCoinId].Icon
    IconManager:SetItemIcon(iconName, self.coinIcon)
    IconManager:SetItemIcon(iconName, self.redrawIcon)
    IconManager:SetItemIcon(iconName, self.refreshIcon)
end

function RoguelikeTarotView:AddEvents()
    self:AddListenEvt(ServiceEvent.RoguelikeCmdRoguelikeRaidInfoCmd, self.UpdateMyCoin)
    self:AddListenEvt(ServiceEvent.RoguelikeCmdRogueTarotInfoCmd, self.OnTarotInfo)
    self:AddListenEvt(PVEEvent.Roguelike_Shutdown, self.CloseSelf)

    local function tarotOperate(key, index)
        if not TeamProxy.Instance:CheckIHaveLeaderAuthority() then
            MsgManager.ShowMsgByID(26266)
            return
        end
        ServiceRoguelikeCmdProxy.Instance:CallRogueTarotOperateCmd(RoguelikeCmd_pb["EROGUETAROTOPETATE_"
                .. key]
                or 0,
            index)
    end

    self:AddButtonEvent("DrawBtn",
        function()
            tarotOperate("CONFIRM_THREE")
        end)
    self:AddButtonEvent("RefreshBtn",
        function()
            if self:CheckRefreshCoin() then
                tarotOperate("RE_THREE")
                return
            end
            MsgManager.ShowMsgByID(2)
        end)
    self:AddButtonEvent("ConfirmBtn",
        function()
            tarotOperate("CONFIRM_TAROT")
        end)
    self:AddButtonEvent("RedrawBtn",
        function()
            if not self:CheckRedrawCoin() then
                MsgManager.ShowMsgByID(2)
                return
            end
            if TeamProxy.Instance:CheckIHaveLeaderAuthority() then
                self:UpdateStage(RoguelikeTarotViewStage.Draw)
                return
            end
            MsgManager.ShowMsgByID(26266)
        end)
    for i, tex in pairs(self.cardBackTexes) do
        self:AddClickEvent(tex.gameObject,
            function()
                if self.isSelecting then
                    tarotOperate("SELECT", i)
                    self.cardBackClickTime = ServerTime.CurClientTime()
                    self:PlayUIEffect(EffectMap.UI.TarotClick, self.cardBackEffectContainers[i],
                        true)
                    return
                else
                    return
                end
            end)
    end
end

function RoguelikeTarotView:OnEnter()
    RoguelikeTarotView.super.OnEnter(self)
    if not Game.MapManager:IsPVEMode_Roguelike() then
        LogUtility.Error("You're trying to open RoguelikeTarotView outside the roguelike map!!")
        self:CloseSelf()
    end
    self:UpdateMyCoin()
    for _, tex in pairs(self.cardBackTexes) do
        picIns:SetRoguelikeTarot(str, tex)
    end
    self:OnTarotInfo()
end

function RoguelikeTarotView:OnExit()
    tickIns:ClearTick(self)
    for _, tex in pairs(self.cardBackTexes) do
        picIns:UnLoadRoguelikeTarot(str, tex)
    end
    for i, name in pairs(self.cardTexNames) do
        picIns:UnLoadRoguelikeTarot(name, self.cardTexes[i])
    end
    RoguelikeTarotView.super.OnExit(self)
end

function RoguelikeTarotView:OnTarotInfo()
    self:UpdateStage()
end

function RoguelikeTarotView:UpdateMyCoin()
    if not dungeonIns.roguelikeRaid then
        LogUtility.Warning("Cannot find roguelikeRaid")
        return
    end
    self.coinLabel.text = dungeonIns.roguelikeRaid.coinCount
    self.refreshNumLabel.color = self:CheckRefreshCoin() and ColorUtil.NGUIWhite or ColorUtil.Red
    self.redrawNumLabel.color = self:CheckRedrawCoin() and ColorUtil.NGUIWhite or ColorUtil.Red
end

function RoguelikeTarotView:UpdateStage(stage)
    if not stage then
        stage = dungeonIns.roguelikeTarotStage
    end
    if stage == RoguelikeCmd_pb.EROGUETAROTPROG_DONE then
        helplog("RoguelikeTarot is done")
        self:CloseSelf()
        return
    end
    local stage2 = self.stage
    local roguelikeTarotIds = dungeonIns.roguelikeTarotIds
    local unlockedTarotDatas = dungeonIns.roguelikeUnlockedTarotDatas
    self.stage = stage
    helplog("Updating Stage", stage, stage2, roguelikeTarotIds and #roguelikeTarotIds,
        unlockedTarotDatas and #unlockedTarotDatas)
    self.tipLabel.text = ZhString["Roguelike_TarotTip" .. tostring(self.stage)] or ""
    for key, grid in pairs(self.stageCtrlGrids) do
        grid.gameObject:SetActive(key == stage)
    end
    tickIns:ClearTick(self)
    self:InterruptTweens()
    if stage == RoguelikeTarotViewStage.Check then
        for i = 1, TarotNum do
            self:UpdateTarot(i, roguelikeTarotIds and roguelikeTarotIds[i])
            self:SetTarotPos(i, true, false)
            self:SetTarotPos(i, false, true)
        end
    elseif stage == RoguelikeTarotViewStage.Draw then
        if stage2 == RoguelikeTarotViewStage.Confirm then
            local curIndex, x = nil
            for i = 1, TarotNum do
                x = LuaGameObject.GetLocalPosition(self.cardGOs[i].transform)
                if x == 0 then
                    curIndex = i
                    break
                end
            end
            if curIndex then
                local animed, uIndex = ReusableTable.CreateTable()
                for _, uData in pairs(unlockedTarotDatas) do
                    uIndex = uData.index
                    self:UpdateTarot(uIndex, uData.id)
                    self:SetTarotGrey(uIndex, true)
                    self:CardMoveIn(uIndex,
                        uIndex == curIndex
                            and function()
                                self.isSelecting = true
                            end
                            or false)
                    animed[uIndex] = true
                end
                for i = 1, TarotNum do
                    if not animed[i] then
                        self:CardBackMoveIn(i)
                    end
                end
                ReusableTable.DestroyAndClearTable(animed)
            else
                LogUtility.Warning("Cannot get last selected tarot")
            end
        else
            for i = 1, TarotNum do
                self:UpdateTarot(i, roguelikeTarotIds and roguelikeTarotIds[i])
                self:SetTarotPos(i, true, false)
                self:SetTarotPos(i, false, true)
            end
            tickIns:CreateOnceDelayTick(num3 * 1000,
                function(self)
                    local arr = ReusableTable.CreateArray()
                    for i = 1, TarotNum do
                        arr[i] = i
                    end
                    self:CardsTurnOver(arr,
                        function()
                            self:Shuffle(function()
                                self.isSelecting = true
                            end)
                        end)
                    ReusableTable.DestroyAndClearArray(arr)
                end,
                self)
        end
    elseif stage == RoguelikeTarotViewStage.Confirm then
        self.isSelecting = nil
        self.stageCtrlGrids[stage].gameObject:SetActive(false)
        for i = 1, TarotNum do
            self:SetTarotPos(i, true, true)
            self:SetTarotPos(i, false, false)
        end
        local unlockedTarotCount = unlockedTarotDatas and #unlockedTarotDatas or 0
        local index = self:GetLastSelectedTarotIndex(unlockedTarotDatas)
        if 0 < index then
            local uIndex = nil
            for _, uData in pairs(unlockedTarotDatas) do
                uIndex = uData.index
                self:UpdateTarot(uIndex, uData.id)
                if uIndex ~= index then
                    self:SetTarotPos(uIndex, true, false)
                    self:SetTarotPos(uIndex, false, true)
                    self:SetTarotGrey(uIndex, true)
                    self:CardMoveOut(uIndex)
                end
            end
            for i = 1, TarotNum do
                if i ~= index then
                    self:CardBackMoveOut(i)
                end
            end
            local arr = ReusableTable.CreateArray()
            table.insert(arr, index)
            self:CardsTurnOver(arr,
                function()
                    self:Move(self.cardGOs[index], 0,
                        function()
                            local flag = unlockedTarotCount < TarotNum
                            self.redrawBtn:SetActive(flag)
                            self.stageCtrlGrids[self.stage].gameObject:SetActive(true)
                            tickIns:CreateOnceDelayTick(16,
                                function(self)
                                    self.stageCtrlGrids[self.stage]:Reposition()
                                end,
                                self)
                            if flag then
                                self.tipLabel.text = ZhString.Roguelike_TarotTip3_2
                            end
                        end)
                end)
            ReusableTable.DestroyAndClearArray(arr)
        else
            LogUtility.Warning("Cannot get last selected tarot")
            TableUtil.Print(unlockedTarotDatas)
        end
    end
end

function RoguelikeTarotView:UpdateTarot(cardIndex, tarotId)
    if not cardIndex or cardIndex <= 0 or #self.cardTexes < cardIndex then
        return
    end
    local sData = Table_RoguelikeTarot[tarotId]
    if not sData then
        LogUtility.WarningFormat("Cannot find tarot data of id = {0} from RoguelikeTarot", tarotId)
        return
    end
    local tex = self.cardTexes[cardIndex]
    if self.cardTexNames[cardIndex] then
        picIns:UnLoadRoguelikeTarot(self.cardTexNames[cardIndex], tex)
        self.cardTexNames[cardIndex] = nil
    end
    picIns:SetRoguelikeTarot(sData.Art, tex)
    self.cardTexNames[cardIndex] = sData.Art
    self:SetTarotLabel(cardIndex, sData.Desc)
    self:SetTarotTip(cardIndex, tarotId)
    self:SetTarotGrey(cardIndex, false)
end

function RoguelikeTarotView:SetTarotLabel(index, text)
    self.cardOrigDescs[index] = text
    local cardLabel = self.cardLabels[index]
    local arrow = self.cardArrows[index]
    arrow.flip = 2
    cardLabel.overflowMethod = 1
    cardLabel.height = num4
    cardLabel.text = text
    cardLabel.transform.localPosition = LuaGeometry.GetTempVector3(0, tarotLabelNormalLocalPos)
    local bWrap = UIUtil.WrapLabel(cardLabel)
    arrow.gameObject:SetActive(not bWrap)
end

function RoguelikeTarotView:SetTarotTip(cardIndex, tarotId)
    if not cardIndex or cardIndex <= 0 or #self.cardTexes < cardIndex then
        return
    end
    local Table_RoguelikeTarot2 = Table_RoguelikeTarot[tarotId]
    local tipText = ""
    if Table_RoguelikeTarot2 then
        local itemMaxLevel = DungeonProxy.GetRoguelikeItemMaxLevel(Table_RoguelikeTarot2.ItemID)
        if 0 < itemMaxLevel
            and itemMaxLevel
                == dungeonIns:GetRoguelikeItemNumByStaticId(Table_RoguelikeTarot2.ItemID) then
            tipText = ZhString.Roguelike_TarotMaxLevel
        end
    end
    local hasText = not StringUtil.IsEmpty(tipText)
    self.cardTipLabels[cardIndex].gameObject:SetActive(hasText)
    if hasText then
        self.cardTipLabels[cardIndex].text = tipText
    end
end

function RoguelikeTarotView:SetTarotGrey(cardIndex, flag)
    if not cardIndex or cardIndex <= 0 or #self.cardTexes < cardIndex then
        return
    end
    local cardTex = self.cardTexes[cardIndex]
    cardTex.color = flag
        and LuaGeometry.GetTempColor(0.00392156862745098, 0.00784313725490196, 0.011764705882352941,
            1)
        or LuaGeometry.GetTempColor()
    local cardLabel = self.cardLabels[cardIndex]
    cardLabel.color = flag and LuaGeometry.GetTempColor() or validColor
    self.cardArrowBgs[cardIndex].gameObject:SetActive(not flag)
    if flag then
        self.cardTipLabels[cardIndex].gameObject:SetActive(false)
    end
end

function RoguelikeTarotView:Move(go, targetPosX, onFinished)
    if not go then
        LogUtility.WarningFormat("Cannot call Move function with go == nil!!")
        return
    end
    if not targetPosX then
        targetPosX = 0
    end
    local t = TweenPosition.Begin(go, num, getTempV3(targetPosX), false)
    t.method = 0 < ArrayFindIndex(tarotInvisiblePosXes, targetPosX) and 1 or 2
    if onFinished then
        t:SetOnFinished(onFinished)
    end
    if ArrayFindIndex(self.moveTweens, t) == 0 then
        TableUtility.ArrayPushBack(self.moveTweens, t)
    end
end

local function checkIndex(index)
    if not index or TarotNum < index or index <= 0 then
        LogUtility.WarningFormat("Invalid index: {0}", index)
        return false
    else
        return true
    end
end

function RoguelikeTarotView:CardBackMoveIn(index, onFinished)
    if checkIndex(index) then
        self:Move(self.cardBackGOs[index], arr[index], onFinished)
        return
    else
        return
    end
end

function RoguelikeTarotView:CardBackMoveOut(index, onFinished)
    if checkIndex(index) then
        self:Move(self.cardBackGOs[index], tarotInvisiblePosXes[index], onFinished)
        return
    else
        return
    end
end

function RoguelikeTarotView:CardMoveIn(index, onFinished)
    if checkIndex(index) then
        self:Move(self.cardGOs[index], arr[index], onFinished)
        return
    else
        return
    end
end

function RoguelikeTarotView:CardMoveOut(index, onFinished)
    if checkIndex(index) then
        self:Move(self.cardGOs[index], tarotInvisiblePosXes[index], onFinished)
        return
    else
        return
    end
end

function RoguelikeTarotView:CardsTurnOver(cardIndices, onFinished)
    if type(cardIndices) ~= "table" then
        return
    end
    local length = #cardIndices
    local card, cardBack, cardPosX, cardBackPosX = nil
    for i = 1, length do
        local item = cardIndices[i]
        local setOnFinished = i == length and onFinished ~= nil
        card, cardBack = self.cardGOs[item], self.cardBackGOs[item]
        if not card or not cardBack then
            LogUtility.WarningFormat("Cannot find card or card back with index == {0}", item)
        else
            cardPosX, cardBackPosX = card.transform.localPosition.x, cardBack.transform.localPosition.x
            if not (0 < ArrayFindIndex(arr, cardPosX))
                or not (0 < ArrayFindIndex(tarotInvisiblePosXes, cardBackPosX)) then
                if not (0 < ArrayFindIndex(tarotInvisiblePosXes, cardPosX))
                    or not (0 < ArrayFindIndex(arr, cardBackPosX)) then
                    LogUtility.WarningFormat("TurnOver failed with index == {0}", item)
                else
                    local function action(self)
                        self:TweenPlay(self.cardBackTweens[item], true,
                            function()
                                self:SetTarotPos(item, true, false)
                                self:SetTarotPos(item, false, true)
                                self:TweenPlay(self.cardTweens[item], true,
                                    function()
                                        if setOnFinished then
                                            onFinished()
                                        end
                                    end)
                            end)
                    end

                    if self.cardBackClickTime then
                        local deltaT = ServerTime.CurClientTime() - self.cardBackClickTime
                        if deltaT < tarotClickEffectDuration * 1000 then
                            tickIns:CreateOnceDelayTick(deltaT, action, self)
                        else
                            action(self)
                        end
                        self.cardBackClickTime = nil
                    else
                        action(self)
                    end
                end
            else
                self:TweenPlay(self.cardTweens[item], false,
                    function()
                        self:SetTarotPos(item, true, true)
                        self:SetTarotPos(item, false, false)
                        self:TweenPlay(self.cardBackTweens[item], false,
                            function()
                                if setOnFinished then
                                    onFinished()
                                end
                            end)
                    end)
            end
        end
    end
end

function RoguelikeTarotView:Shuffle(onFinished)
    for i = 1, TarotNum do
        self:SetTarotPos(i, true, true)
        self:SetTarotPos(i, false, false)
    end
    tickIns:ClearTick(self, shuffleTickId)
    self.onShuffleFinished, self.shuffleTime, self.shuffleDeltaInterval = onFinished, 0, 16
    self.shuffleDeltas = self.shuffleDeltas or {}
    for i = 1, TarotNum do
        self.shuffleDeltas[i] = Game.Myself.data:GetRandom() * 0.75 + 30
    end
    tickIns:CreateTick(0, self.shuffleDeltaInterval, self._Shuffle, self, shuffleTickId)
end

local function shuffleStepAction(go, deltaX)
    local transform = go.transform
    local localPosition = LuaGameObject.GetLocalPosition(transform)
    local halfWidth = tarotInvisiblePosXes[#tarotInvisiblePosXes]
    transform.localPosition = getTempV3((localPosition + halfWidth + deltaX) % (halfWidth * 2)
        - halfWidth)
end

function RoguelikeTarotView:_Shuffle(interval)
    self.shuffleTime = self.shuffleTime + interval / 1000
    if self.shuffleTime > num2 then
        tickIns:ClearTick(self, shuffleTickId)
        for i = 1, TarotNum do
            self:Move(self.cardBackGOs[i], tarotInvisiblePosXes[#tarotInvisiblePosXes],
                function()
                    local value = self
                    local CardBackMoveIn = value.CardBackMoveIn
                    local value2 = i
                    local onShuffleFinished
                    if i == TarotNum then
                        onShuffleFinished = self.onShuffleFinished
                    else
                        onShuffleFinished = false
                    end
                    CardBackMoveIn(value, value2, onShuffleFinished)
                end)
        end
    end
    for i = 1, TarotNum do
        shuffleStepAction(self.cardBackGOs[i],
            self.shuffleDeltas[i] * interval / self.shuffleDeltaInterval)
        self.shuffleDeltas[i] = self.shuffleDeltas[i] * (1 - 0.3
            / ApplicationInfo.GetTargetFrameRate())
    end
end

local function interruptTweens(tweens)
    for _, t in pairs(tweens) do
        t.enabled = false
    end
end

function RoguelikeTarotView:InterruptTweens()
    interruptTweens(self.cardTweens)
    interruptTweens(self.cardBackTweens)
    interruptTweens(self.moveTweens)
end

local function _tweenPlay(tween, isForward)
    if isForward == false then
        tween:PlayReverse()
    else
        tween:PlayForward()
    end
end

function RoguelikeTarotView:TweenPlay(tween, isForward, onFinished)
    if tween then
        _tweenPlay(tween, isForward)
        tween:ResetToBeginning()
        tween:SetOnFinished(onFinished)
        _tweenPlay(tween, isForward)
        return
    end
    LogUtility.Error("Cannot get tween while calling TweenPlay")
end

function RoguelikeTarotView:GetLastSelectedTarotIndex(unlockedTarotDatas)
    return (type(unlockedTarotDatas) ~= "table" or not next(unlockedTarotDatas)) and 0
        or unlockedTarotDatas[#unlockedTarotDatas].index
end

function RoguelikeTarotView:SetTarotPos(index, isCardBack, isVisible)
    if not checkIndex(index) then
        return
    end
    if isVisible == nil then
        isVisible = true
    end
    local arr2 = isCardBack and self.cardBackGOs or self.cardGOs
    local x = isVisible and arr[index] or tarotInvisiblePosXes[index]
    arr2[index].transform.localPosition = getTempV3(x)
end

function RoguelikeTarotView:CheckRefreshCoin()
    return (dungeonIns:CheckRoguelikeCoin(GameConfig.Roguelike.RefreshTarotGroupCoin))
end

function RoguelikeTarotView:CheckRedrawCoin()
    return (dungeonIns:CheckRoguelikeCoin(GameConfig.Roguelike.TarotSelectAgainCoin))
end
