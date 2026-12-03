-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivitySelfChooseCardView.txt

autoImport("ActivitySelfChooseCardCell")
autoImport("ActivitySelfChooseTaskCell")
autoImport("CardNCell")
autoImport("BossComposeCardCell")
ActivitySelfChooseCardView = class("ActivitySelfChooseCardView", SubView)
local Prefab_Path = ResourcePathHelper.UIView("ActivitySelfChooseCardView")
local CardNCellResPath = ResourcePathHelper.UICell("CardNNewCell")
local BagCardCellResPath = ResourcePathHelper.UICell("BagCardCell")
local BgName = "MVPcard_bg_02"
local TargetCardBaName = "MVPcard_bg_07"
local tempVector3 = LuaVector3.Zero()

local function _IsOtherActivityEvt(self, note)
    local actId = note and note.body and note.body.act_id
    return actId and actId ~= 0 and actId ~= self.act_id
end

function ActivitySelfChooseCardView:Init()
    self:InitData()
    self:LoadPrefab()
    self:FindObjs()
    self:AddListenEvts()
    self.tipData = {}
    self.tipData.funcConfig = { 79 }
end

local function _CardSortFunc(l, r)
    local lid = l.sortId
    local rid = r.sortId
    return lid < rid
end

function ActivitySelfChooseCardView:InitData(activityId)
    self.act_id = activityId or self.subViewData and self.subViewData.ActivityId or 0
    self.cards = {}
    local actConfig = Table_ActPersonalTimer[self.act_id]
    local groupWeight = actConfig and actConfig.Misc and actConfig.Misc.GroupWeight
    local totalGroupWeight = 0
    local groupProbability = {}
    local groupCardNum = {}
    if groupWeight then
        for i = 1, #groupWeight do
            totalGroupWeight = totalGroupWeight + groupWeight[i]
        end
        for i = 1, #groupWeight do
            groupProbability[i] = groupWeight[i] / totalGroupWeight
        end
    end
    local config = Game.FateSelectPool[self.act_id]
    if config then
        for _, data in pairs(config) do
            local itemId = data.ItemID
            local collector = data.Collector == 1
            local itemData = ItemData.new("", itemId)
            itemData:SetCollector(collector)
            local num = ActivitySelfChooseProxy.Instance:GetSelfChooseItemNum(self.act_id, itemId,
                collector)
            itemData.act_id = self.act_id
            itemData.num = num
            itemData.composeId = data.ComposeID
            itemData.sortId = data.SortID
            local group = data.Group
            groupCardNum[group] = groupCardNum[group] or 0
            groupCardNum[group] = groupCardNum[group] + 1
            itemData.group = group
            self.cards[#self.cards + 1] = itemData
        end
    end
    table.sort(self.cards, _CardSortFunc)
    for i = 1, #self.cards do
        local itemData = self.cards[i]
        local group = itemData.group
        itemData.RateShow = groupProbability[group] / groupCardNum[group] * 100
    end
end

function ActivitySelfChooseCardView:SetActivityId(activityId)
    if not activityId or activityId == self.act_id then
        return
    end
    self:ResetData(activityId)
end

function ActivitySelfChooseCardView:ResetData(activityId)
    if self.selectCardCell then
        self.selectCardCell:SetCardSelectState(false)
        self.selectCardCell = nil
    end
    self.composeItemData = nil
    if self.cardDetail then
        self:ShowCardDetail(false)
    end
    if self.composeCardContainer then
        self.composeCardContainer:SetActive(false)
    end
    self:InitData(activityId)
    if self.cardList then
        self:RefreshView()
        self:RefreshTaskList()
        self:RefreshRemainTime()
    end
end

function ActivitySelfChooseCardView:LoadPrefab()
    local obj = self:LoadPreferb_ByFullPath(Prefab_Path, self.container, true)
    obj.name = "ActivitySelfChooseCardView"
    self.gameObject = obj
end

function ActivitySelfChooseCardView:FindObjs()
    self.bgTex = self:FindComponent("BgTex", UITexture)
    self.remainTimeLabel = self:FindComponent("RemainTime", UILabel)
    self.tipLabel = self:FindComponent("Tip", UILabel)
    local helpBtn = self:FindGO("HelpBtn")
    self:AddClickEvent(helpBtn,
        function()
            self:OnHelpBtnClick()
        end)
    local possibilityBtn = self:FindGO("PossibilityBtn")
    self:AddClickEvent(possibilityBtn,
        function()
            self:OnPossibilityBtnClick()
        end)
    local grid = self:FindComponent("Grid", UIGrid)
    self.cardList = UIGridListCtrl.new(grid, ActivitySelfChooseCardCell,
        "ActivitySelfChooseCardCell")
    self.cardList:AddEventListener(MouseEvent.MouseClick, self.OnCardChoose, self)
    self.anchor_right = self:FindGO("Anchor_Right")
    local taskGrid = self:FindComponent("TaskGrid", UIGrid)
    self.taskList = UIGridListCtrl.new(taskGrid, ActivitySelfChooseTaskCell,
        "ActivitySelfChooseTaskCell")
    self.getCardBtn = self:FindGO("GetBtn")
    self:AddClickEvent(self.getCardBtn,
        function()
            self:OnGetCardBtnClick()
        end)
    self.getCardBtnGrey = self:FindGO("GetBtnGrey")
    self.cardDetail = self:FindGO("CardDetailPanel")
    self.targetCardBg = self:FindComponent("CardDetailBg", UITexture)
    self.targetCard = self:FindGO("TargetCard")
    local obj = Game.AssetManager_UI:CreateAsset(CardNCellResPath, self.targetCard)
    LuaVector3.Better_Set(tempVector3, 0, 0, 0)
    obj.transform.localPosition = tempVector3
    LuaVector3.Better_Set(tempVector3, 1.25, 1.25, 1)
    obj.transform.localScale = tempVector3
    self.targetCardCell = CardNCell.new(obj)
    self.targetCardCell:Hide(self.targetCardCell.useButton.gameObject)
    local closeDetailBtn = self:FindGO("CloseDetailBtn")
    self:AddClickEvent(closeDetailBtn,
        function()
            self:OnCardDetailClose()
        end)
    self.composeCardContainer = self:FindGO("ComposeCardContainer")
    obj = Game.AssetManager_UI:CreateAsset(BagCardCellResPath, self.composeCardContainer)
    LuaVector3.Better_Set(tempVector3, 0, 0, 0)
    obj.transform.localPosition = tempVector3
    LuaVector3.Better_Set(tempVector3, 1, 1, 1)
    obj.transform.localScale = tempVector3
    self.composeCardCell = BagCardCell.new(obj)
    self.composeCardCell:AddEventListener(MouseEvent.MouseClick, self.OnComposeCardClick, self)
end

function ActivitySelfChooseCardView:AddListenEvts()
    self:AddListenEvt(ServiceEvent.ActivityCmdFateSelectSyncInfoCmd, self.RefreshView)
    self:AddListenEvt(ServiceEvent.ActivityCmdFateSelectDrawCmd, self.OnCardDrawed)
    self:AddListenEvt(ServiceEvent.ActivityCmdFateSelectTargetUpdateCmd, self.RefreshTaskList)
    self:AddListenEvt(ServiceEvent.ActivityCmdFateSelectRewardCmd, self.OnRewardGet)
end

function ActivitySelfChooseCardView:OnEnter()
    PictureManager.Instance:SetSelfChooseTexture(BgName, self.bgTex)
    PictureManager.Instance:SetSelfChooseTexture(TargetCardBaName, self.targetCardBg)
    self:RefreshView()
    self:RefreshTaskList()
    self:RefreshRemainTime()
end

function ActivitySelfChooseCardView:RefreshRemainTime()
    if not self.remainTimeLabel then
        return
    end
    local remainDay, remainHour = ActivitySelfChooseProxy.Instance:GetRemainDay(self.act_id)
    if 0 < remainDay then
        self.remainTimeLabel.text = string.format(ZhString.RemainTimeDay, remainDay)
    else
        self.remainTimeLabel.text = string.format(ZhString.RemainTimeHour, remainHour)
    end
end

function ActivitySelfChooseCardView:OnExit()
    PictureManager.Instance:UnloadSelfChooseTexture(BgName, self.bgTex)
    PictureManager.Instance:UnloadSelfChooseTexture(TargetCardBaName, self.targetCardBg)
    self.targetCardCell:OnCellDestroy()
    self.targetCardCell = nil
    self.composeCardCell:OnCellDestroy()
    self.composeCardCell = nil
end

function ActivitySelfChooseCardView:RefreshView(note)
    if _IsOtherActivityEvt(self, note) then
        return
    end
    local _ActivitySelfChooseProxy = ActivitySelfChooseProxy.Instance
    self.cardList:ResetDatas(self.cards)
    local drawedNum = _ActivitySelfChooseProxy:GetSelfChooseDrawedNum(self.act_id)
    local targetNum = _ActivitySelfChooseProxy:GetSelfChooseTargetDrawNum(self.act_id)
    self.tipLabel.text = string.format(ZhString.SelfChoose_Tip, drawedNum, targetNum)
    self:RefreshGetCardBtn()
end

function ActivitySelfChooseCardView:RefreshTaskList(note)
    if _IsOtherActivityEvt(self, note) then
        return
    end
    local tasks = ActivitySelfChooseProxy.Instance:GetSelfChooseTasks(self.act_id)
    self.taskList:ResetDatas(tasks)
end

function ActivitySelfChooseCardView:RefreshGetCardBtn()
    local state = not not (ActivitySelfChooseProxy.Instance:IsSelfChooseItemCanGet(self.act_id)
        and self.selectCardCell
        and not self.selectCardCell.isMask)
    self:SetGetCardBtnState(state)
end

function ActivitySelfChooseCardView:SetGetCardBtnState(state)
    self.getCardBtn:SetActive(state)
    self.getCardBtnGrey:SetActive(not state)
end

function ActivitySelfChooseCardView:OnCardChoose(cell)
    if cell == self.selectCardCell then
        return
    end
    local data = cell.data
    local path = ResourcePathHelper.ResourcePath(PictureManager.Config.Pic.Card
        .. data:GetCardPicture())
    local chooseState = Game.AssetLoadEventDispatcher:IsFileExist(path) == 0
    if self.targetCardCell.use ~= nil then
        chooseState = self.targetCardCell.use
    end
    self.targetCardCell:SetData(data, chooseState)
    if not data.composeId or data.composeId == 0 then
        self.composeCardContainer:SetActive(false)
    else
        self.composeCardContainer:SetActive(true)
        if self.composeItemData then
            if self.composeItemData.staticData.id ~= data.composeId then
                self.composeItemData:ResetData("ComposeCard", data.composeId)
            end
        else
            self.composeItemData = ItemData.new("ComposeCard", data.composeId)
            self.composeItemData.num = 1
            local config = Table_ActPersonalTimer[self.act_id]
            local shortcutId = config and config.Misc and config.Misc.compose_shortcut_id
            self.composeItemData.shortcutId = shortcutId
        end
        self.composeCardCell:SetData(self.composeItemData)
    end
    self:ShowCardDetail(true)
    if self.selectCardCell then
        self.selectCardCell:SetCardSelectState(false)
    end
    cell:SetCardSelectState(true)
    self.selectCardCell = cell
    self:RefreshGetCardBtn()
end

function ActivitySelfChooseCardView:ShowCardDetail(isShow)
    self.cardDetail:SetActive(isShow)
    self.anchor_right:SetActive(not isShow)
end

function ActivitySelfChooseCardView:OnGetCardBtnClick()
    MsgManager.ConfirmMsgByID(43499,
        function()
            if self.selectCardCell then
                ServiceActivityCmdProxy.Instance:CallFateSelectRewardCmd(self.act_id,
                    self.selectCardCell.itemId, self.selectCardCell.collector)
            end
        end)
end

function ActivitySelfChooseCardView:OnComposeCardClick()
    self.tipData.itemdata = self.composeItemData
    self:ShowItemTip(self.tipData, self.composeCardCell.widget, NGUIUtil.AnchorSide.Left,
        { -400, 0 })
end

function ActivitySelfChooseCardView:OnCardDetailClose()
    self:ShowCardDetail(false)
    if self.selectCardCell then
        self.selectCardCell:SetCardSelectState(false)
        self.selectCardCell = nil
        self:RefreshGetCardBtn()
    end
end

function ActivitySelfChooseCardView:OnHelpBtnClick()
    self:ShowHelp(1)
end

function ActivitySelfChooseCardView:OnPossibilityBtnClick()
    self:ShowHelp(2)
end

function ActivitySelfChooseCardView:ShowHelp(jumpIndex)
    local config = Table_ActPersonalTimer[self.act_id]
    if not config then
        return
    end
    do
        local datas = {}
        local helpId = config.Misc.help_id
        if helpId then
            local helpData = Table_Help[helpId]
            if helpData then
                datas[#datas + 1] = helpData
            end
        end
        local data = {}
        data.Title = ZhString.SelfChoose_HelpRewardTitle
        datas[#datas + 1] = data
        local cellDatas = {}
        for i = 1, #self.cards do
            local card = self.cards[i]
            local cellData = ItemData.new("", card.staticData.id)
            cellData:SetCollector(card:IsCollectorCard())
            cellData.num = 1
            cellData.RateShow = card.RateShow
            cellDatas[i] = cellData
        end
        TipsView.Me():ShowSelfChooseHelp(datas, nil, cellDatas, BossComposeCardCell, "BagCardCell",
            jumpIndex)
    end
end

function ActivitySelfChooseCardView:OnCardDrawed(note)
    local body = note.body
    local cardId = body and body.result
    local collector = body and body.result_collector == true
    for i = 1, #self.cards do
        local itemData = self.cards[i]
        if itemData.staticData.id == cardId and itemData:IsCollectorCard() == collector then
            itemData.num = itemData.num + 1
            break
        end
    end
    self:ShowAward(cardId, true, collector)
end

function ActivitySelfChooseCardView:OnRewardGet(note)
    local body = note.body
    self:ShowAward(body and body.select_item, nil, body and body.collector == true)
    self.container:CloseSelf()
end

function ActivitySelfChooseCardView:ShowAward(cardId, isDrawed, collector)
    local itemData = ItemData.new("ExchangeCard", cardId)
    itemData:SetCollector(collector)
    local args = ReusableTable.CreateTable()
    args.disableMsg = true
    if isDrawed then
        args.leftBtnText = ZhString.FloatAwardView_Confirm

        function args.leftBtnCallback()
            if not self.cardList then
                return
            end
            self:RefreshView()
            do
                local cells = self.cardList:GetCells()
                for i = 1, #cells do
                    local cell = cells[i]
                    if cell.itemId == cardId and cell.collector == collector then
                        self.cardList:ScrollToIndex(i)
                        cell:PlayEffect()
                        break
                    end
                end
            end
        end
    end
    FloatAwardView.addItemDatasToShow({ itemData }, args)
    ReusableTable.DestroyAndClearTable(args)
end
