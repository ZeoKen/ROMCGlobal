-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/CardUpgradePage.txt

autoImport("CardUpgradeCell")
autoImport("CardUpgradeMaterialCell")
autoImport("CardNCell")
autoImport("CardUpgradeData")
CardUpgradePage = class("CardUpgradePage", SubView)
CardUpgradePage.SortFilter = { [1] = ZhString.CardMake_NotOwned, [2] = ZhString.CardMake_Makeable }
local _ArrayPushBack = TableUtility.ArrayPushBack
local _ArrayFindIndex = TableUtility.ArrayFindIndex
local _ArrayClear = TableUtility.ArrayClear
local _TableClear = TableUtility.TableClear
local _ArrayClearByDeleter = TableUtility.ArrayClearByDeleter
local Prefab_Path = ResourcePathHelper.UIView("CardUpgradePage")
local BgName = "preview_bg_figure_03"
CardUpgradePage.JumpMsgId = { LevelExceed = 43740, MaxLv = 43741, ConfirmOverMax = 43742 }

function CardUpgradePage:Init(initParam)
    self:InitData(initParam)
    self:LoadPrefab()
    self:FindObjs()
    self:AddViewEvts()
    self:InitTitle()
    self:RefreshJumpModeUI()
    self.tipData = {}
    self.tipData.funcConfig = {}
end

function CardUpgradePage:InitData(initParam)
    self.tabIndex = initParam
    self.cardMap = {}
    self.filterCardList = {}
    self.lockedCardList = {}
    self.cardExpend = false
    self.upgradeCount = 1
    self.isJumpMode = initParam == 1708
    self:UpdateCardMap()
end

function CardUpgradePage:UpdateCardMap()
    if not Game.CardUpgradeMap then
        return
    end
    _TableClear(self.cardMap)
    local _bagProxy = BagProxy.Instance
    for id, v in pairs(Game.CardUpgradeMap) do
        local items = _bagProxy:GetItemsByStaticID(id)
        if not items or not (0 < #items) then
            local itemData = ItemData.new(id, id)
            local data = CardUpgradeData.new(itemData)
            self.cardMap[data.guid] = data
        else
            for i = 1, #items do
                local data = CardUpgradeData.new(items[i])
                self.cardMap[data.guid] = data
            end
        end
    end
end

function CardUpgradePage:LoadPrefab()
    local obj = self:LoadPreferb_ByFullPath(Prefab_Path, self.container.container, true)
    obj.name = "CardUpgradePage"
    self.gameObject = obj
end

function CardUpgradePage:FindObjs()
    self.bgTex = self:FindComponent("TargetCardBg", UITexture)
    self.titleLabel = self:FindComponent("Title", UILabel)
    self.materialRoot = self:FindGO("MaterialRoot")
    self.materialsPartGO = self:FindGO("MaterialsPart")
    self.costRootGO = self:FindGO("CostRoot")
    self.jumpTipGO = self:FindGO("JumpTip")
    self.jumpTipLabel = self:FindComponent("JumpTip", UILabel)
    if self.jumpTipLabel then
        self.jumpTipLabel.text = ZhString.CardUpgrade_JumpTip
    end
    self.targetName = self:FindComponent("TargetName", UILabel)
    self.confirmButton = self:FindComponent("ConfirmButton", UIMultiSprite)
    self.confirmCollider = self.confirmButton.gameObject:GetComponent(BoxCollider)
    self:AddClickEvent(self.confirmButton.gameObject,
        function()
            self:OnConfirm()
        end)
    self.confirmLabel = self:FindComponent("Label", UILabel, self.confirmButton.gameObject)
    self.cost = self:FindComponent("cost", UILabel)
    self.costIcon = self:FindGO("CoinIcon"):GetComponent(UISprite)
    IconManager:SetItemIcon(Table_Item[GameConfig.MoneyId.Zeny].Icon, self.costIcon)
    local container = self:FindGO("CardContainer")
    self.cardListCtrl = ListCtrl.new(container, CardUpgradeCell, "CardUpgradeCell")
    self.cardListCtrl:AddEventListener(MouseEvent.MouseClick, self.HandleClickCell, self)
    self.cardListCtrl:AddEventListener(MouseEvent.LongPress, self.HandleLongPress, self)
    self.materialGridGO = self:FindGO("MaterialGrid")
    local materialGrid = self.materialGridGO:GetComponent(UIGrid)
    self.materialCtl = UIGridListCtrl.new(materialGrid, CardUpgradeMaterialCell,
        "CardUpgradeMaterialCell")
    self.materialCtl:AddEventListener(MouseEvent.MouseClick, self.HandleMaterialTip, self)
    local cardCellGO = self:FindGO("CardNNewCell")
    self.cardIcon = self:FindComponent("IconTex", UITexture, cardCellGO)
    self.loading = self:FindGO("Loading", cardCellGO)
    self.lockGO = self:FindGO("Lock", cardCellGO)
    self.curLvLabel = self:FindComponent("CurLevel", UILabel)
    self.nextLvLabel = self:FindComponent("NextLevel", UILabel)
    self.maxLvPreviewLabel = self:FindComponent("MaxLvPreview", UILabel)
    self.attrTable = self:FindComponent("AttrTable", UITable)
    self.attrLabels = {}
    self.attrLabelPfb = self:FindGO("LabelPfb")
    self.previewBtn = self:FindGO("PreviewBtn")
    self:AddClickEvent(self.previewBtn,
        function()
            self:OnPreview()
        end)
    self.previewIcon = self:FindComponent("Icon", UIMultiSprite, self.previewBtn)
    self.previewLvGO = self:FindGO("Label", self.previewBtn)
    self.previewLabel = self:FindComponent("Label2", UILabel, self.previewBtn)
    self.tipGO = self:FindGO("TipBg")
    self.tipLabel = self:FindComponent("TipLabel", UILabel, self.tipGO)
    self.cardCellSperate = self:FindGO("CardSperate")
    self.cardExpendBtn = self:FindGO("Sperate", self.cardCellSperate)
    self:AddClickEvent(self.cardExpendBtn,
        function()
            self:OnCardExpend()
        end)
    self.sperateArrow = self:FindComponent("Arrow", UISprite, self.cardCellSperate)
    self.lockedCardGrid = self:FindComponent("Grid", UIGrid, self.cardCellSperate)
    self.lockedCardListCtrl = UIGridListCtrl.new(self.lockedCardGrid, CardUpgradeCell,
        "CardUpgradeCell")
    self.lockedCardListCtrl:AddEventListener(MouseEvent.MouseClick, self.HandleClickCell, self)
    self.lockedCardListCtrl:AddEventListener(MouseEvent.LongPress, self.HandleLongPress, self)
    self.shareBtn = self:FindGO("ShareBtn")
    self:AddClickEvent(self.shareBtn,
        function()
            self:OnShare()
        end)
    self.effectContainer = self:FindGO("EffectContainer")
    self.discountBg = self:FindGO("DiscountBg")
    self.discountItemLabel = self:FindComponent("DiscountItem", UILabel)
    self.countdownLabel = self:FindComponent("Countdown", UILabel)
    self.materialCountdownLabel = self:FindComponent("MaterialCountdown", UILabel)
end

function CardUpgradePage:RefreshTitle()
    if not self.titleLabel then
        return
    end
    if self.isJumpMode then
        local npcFunc = Table_NpcFunction[1708]
        self.titleLabel.text = npcFunc and npcFunc.NameZh or ""
    else
        local npcFunc = Table_NpcFunction[1706]
        self.titleLabel.text = npcFunc and npcFunc.NameZh or ""
    end
end

function CardUpgradePage:SetJumpMode(isJump)
    isJump = isJump and true or false
    if self.isJumpMode == isJump then
        self:RefreshTitle()
        return
    end
    self.isJumpMode = isJump
    if not isJump then
        self:SelectJumpTicket(nil)
    end
    self:RefreshTitle()
    self:RefreshJumpModeUI()
    self:UpdateCard()
    self:SelectCard()
    self:UpdateInfo(self.isPreview)
end

function CardUpgradePage:RefreshJumpModeUI()
    local showMaterial = not self.isJumpMode
    if self.materialsPartGO then
        self.materialsPartGO:SetActive(showMaterial)
    end
    if self.costRootGO and not showMaterial then
        self.costRootGO:SetActive(false)
    end
end

function CardUpgradePage:ApplyBagSelectTicket(ticket)
    self.pendingBagTicket = ticket
    self:SetJumpMode(true)
    self:TryApplyPendingTicket()
end

function CardUpgradePage:TryApplyPendingTicket()
    local ticket = self.pendingBagTicket
    if not ticket then
        return
    end
    self.pendingBagTicket = nil
    self:SetJumpMode(true)
    if self:CheckTicketValid(ticket) then
        self:SelectJumpTicket(ticket)
        self:UpdateInfo(self.isPreview)
    end
end

function CardUpgradePage:SelectJumpTicket(data)
    self.selectTicket = data
end

function CardUpgradePage:GetJumpTickets()
    Game.Preprocess_CardLvupTicket()
    local rets = {}
    if not Game.CardLvupTicketMap then
        return rets
    end
    local _bagProxy = BagProxy.Instance
    for sid, _ in pairs(Game.CardLvupTicketMap) do
        local items = _bagProxy:GetItemsByStaticID(sid)
        if items then
            for i = 1, #items do
                rets[#rets + 1] = items[i]
            end
        end
    end
    table.sort(rets,
        function(a, b)
            local aValid = self:CheckTicketValid(a) and 1 or 0
            local bValid = self:CheckTicketValid(b) and 1 or 0
            if aValid == bValid then
                local aLv = CardUpgradeData.GetTicketDestLv(a) or 0
                local bLv = CardUpgradeData.GetTicketDestLv(b) or 0
                if aLv == bLv then
                    return a.staticData.id < b.staticData.id
                else
                    return bLv < aLv
                end
            else
                return bValid < aValid
            end
        end)
    return rets
end

function CardUpgradePage:GetJumpTicketInUse()
    if self:CheckTicketValid(self.selectTicket) then
        return self.selectTicket
    end
    local tickets = self:GetJumpTickets()
    for i = 1, #tickets do
        if self:CheckTicketValid(tickets[i]) then
            return tickets[i]
        end
    end
    return nil
end

function CardUpgradePage:CheckTicketValid(ticket)
    if not ticket or not CardUpgradeData.IsJumpTicket(ticket) then
        return false
    end
    if not self.chooseCardData or not self.chooseCardData:CanJump() then
        return false
    end
    if self.chooseCardData:IsLocked() then
        return false
    end
    local itemData = self.chooseCardData.itemData
    local cfg = Game.CardUpgradeMap and Game.CardUpgradeMap[itemData.staticData.id]
    if not cfg then
        return false
    end
    local curLv = itemData.cardLv or 0
    local maxLv = cfg[#cfg].Level
    if maxLv <= curLv then
        return false, CardUpgradePage.JumpMsgId.MaxLv
    end
    local destLv = CardUpgradeData.GetTicketDestLv(ticket)
    if not destLv then
        return false
    end
    if destLv <= curLv then
        return false, CardUpgradePage.JumpMsgId.LevelExceed
    else
        return true
    end
end

function CardUpgradePage:ShowJumpInvalidMsg(msgId)
    if msgId then
        MsgManager.ShowMsgByID(msgId)
    end
end

function CardUpgradePage:AddViewEvts()

end

function CardUpgradePage:InitTitle()
    self:RefreshTitle()
end

function CardUpgradePage:HandleItemUpdate()
    self:UpdateCardMap()
    if self.selectTicket and not BagProxy.Instance:GetItemByGuid(self.selectTicket.id) then
        self:SelectJumpTicket(nil)
    end
    self:RefreshView()
end

function CardUpgradePage:InitFilter()
    local filters = self:GetFilters()
    self.filterTipData = {
        callback = self.FilterPropCallback,
        param = self,
        curCustomProps = nil,
        curPropData = nil,
        curKeys = nil,
        customTitle = ZhString.CardMake_PartTitle,
        customProps = filters
    }
    self:AddClickEvent(self.filterBtn,
        function()
            TipManager.Instance:ShowNewPropTypeTip(self.filterTipData, self.filterBtnSp,
                NGUIUtil.AnchorSide.AnchorSide, { 90, -50 })
        end)
end

function CardUpgradePage:InitSortFilter()
    self.sortFilter = self:FindComponent("SortPop", UIPopupList)
    EventDelegate.Add(self.sortFilter.onChange,
        function()
            self:OnSortChoose()
        end)
    self.sortFilter:Clear()
    local list = CardUpgradePage.SortFilter
    for i = 1, #list do
        self.sortFilter:AddItem(list[i], i)
    end
    local selectIndex = CardUpgradeProxy.Instance:GetSortFilterIndex() or 1
    self.sortFilter.value = list[selectIndex]
end

function CardUpgradePage:GetFilters()
    return GameConfig.CardMake.MakeFilter
end

function CardUpgradePage:OnEnter()
    self:RefreshView()
    PictureManager.Instance:SetUI(BgName, self.bgTex)
end

function CardUpgradePage:OnExit()
    PictureManager.Instance:UnLoadUI(BgName, self.bgTex)
    if self.assetname ~= nil then
        Game.AssetLoadEventDispatcher:RemoveEventListener(self.assetname,
            CardUpgradePage.LoadPicComplete, self)
        self.assetname = nil
    end
    if self.cardInfoName ~= nil then
        PictureManager.Instance:UnLoadCard(self.cardInfoName, self.cardIcon)
        self.cardInfoName = nil
    end
    self:ClearAttrLabels()
end

function CardUpgradePage:RefreshView()
    local isDiscount, discountItem, discount = self:UpdateDiscount()
    self.discount = discount
    self.discountItem = discountItem
    self.isDiscount = isDiscount
    self:UpdateCard()
    self:SelectCard()
    self:TryApplyPendingTicket()
end

function CardUpgradePage:FilterPropCallback(customProp, propData, keys)
    if self.filterTipData then
        self.filterTipData.curCustomProps = customProp
        self.filterTipData.curPropData = propData
        self.filterTipData.curKeys = keys
    end
    self:RefreshView()
end

function CardUpgradePage:OnSortChoose()
    if not self.sortFilter.data then
        return
    end
    local data = self.sortFilter.data
    local isOwned = data == 1
    local isMakeable = data == 2
    CardUpgradeProxy.Instance:SetSortParam(isOwned, isMakeable)
    self:RefreshView()
    CardUpgradeProxy.Instance:SetSortFilterIndex(data)
end

function CardUpgradePage:AcceptCardForCurrentMode(v)
    if not v or not v:IsTimeValid() then
        return false
    end
    if self.isJumpMode then
        return v:CanJump()
    else
        return true
    end
end

function CardUpgradePage:FilterCardByTypes(types)
    _ArrayClear(self.filterCardList)
    _ArrayClear(self.lockedCardList)
    local checkType = types and 0 < #types
    for k, v in pairs(self.cardMap) do
        if self:AcceptCardForCurrentMode(v) then
            if not checkType or 0 < _ArrayFindIndex(types, v.itemData.staticData.Type) then
                if v:IsLocked() then
                    _ArrayPushBack(self.lockedCardList, v)
                else
                    _ArrayPushBack(self.filterCardList, v)
                end
            end
        end
    end
    self:SortCard()
end

local function sortFunc(l, r)
    local cardCfgl = l.itemData.cardInfo
    local cardCfgr = r.itemData.cardInfo
    local posl = cardCfgl.Position
    local posr = cardCfgr.Position
    local levell = l.itemData.cardLv or 0
    local levelr = r.itemData.cardLv or 0
    local qualityl = 5 <= levell and 5 or l.itemData.staticData.Quality
    local qualityr = 5 <= levelr and 5 or r.itemData.staticData.Quality
    if posl == posr then
        if qualityl == qualityr then
            if levell == levelr then
                return l.itemData.staticData.id < r.itemData.staticData.id
            else
                return levelr < levell
            end
        else
            return qualityr < qualityl
        end
    else
        return posl < posr
    end
end

function CardUpgradePage:SortCard()
    table.sort(self.filterCardList, sortFunc)
    table.sort(self.lockedCardList, sortFunc)
end

function CardUpgradePage:UpdateCard()
    self:FilterCardByTypes()
    self.cardListCtrl:ResetDatas(self.filterCardList, nil, false)
    self.lockedCardListCtrl:ResetDatas(self.lockedCardList)
    self:LayoutCards()
end

local CellSpace = 10

function CardUpgradePage:LayoutCards()
    local cells = self.cardListCtrl:GetCells()
    local posY = 0
    for i = 1, #cells do
        local cell = cells[i]
        LuaGameObject.SetLocalPositionGO(cell.gameObject, 0, posY, 0)
        posY = posY - cell.height - CellSpace
    end
    self.cardCellSperate:SetActive(0 < #self.lockedCardList)
    LuaGameObject.SetLocalPositionGO(self.cardCellSperate, 0, posY + 31, 0)
    local gameObject = self.lockedCardGrid.gameObject
    gameObject:SetActive(self.cardExpend or false)
    self.sperateArrow.flip = self.cardExpend and 2 or 0
end

function CardUpgradePage:SelectCard()
    local cells = self.cardListCtrl:GetCells()
    local chooseCell = self:FindChooseCell(cells)
    if not chooseCell then
        cells = self.lockedCardListCtrl:GetCells()
        chooseCell = self:FindChooseCell(cells)
    end
    self:HandleClickCell(chooseCell)
end

function CardUpgradePage:FindChooseCell(cells)
    if not cells then
        return
    end
    local chooseCell = nil
    for i = 1, #cells do
        local cell = cells[i]
        if cell.data.guid == self.chooseCardGuid then
            chooseCell = cell
            break
        end
    end
    if not chooseCell then
        chooseCell = cells[1]
    end
    return chooseCell
end

function CardUpgradePage:UpdateMaterial()
    if not self.chooseCardData then
        return
    end
    local materials, zeny, isLack = self.chooseCardData:GetNextLvMaterials(self.isDiscount,
        self.discountItem, self.discount)
    if materials then
        self.materialCtl:ResetDatas(materials)
    end
    self.cost.text = StringUtil.NumThousandFormat(zeny)
    if not self.costRootGO then
        self:UpdateConfirmBtn(isLack)
        return
    end
    self.costRootGO:SetActive(zeny ~= nil and 0 < zeny)
    self:UpdateConfirmBtn(isLack)
end

function CardUpgradePage:UpdateCardAttrs(level)
    if not self.chooseCardData then
        return
    end
    self:ClearAttrLabels()
    local attrs = self.chooseCardData:GetAttrs(level)
    for i = 1, #attrs do
        local attr = attrs[i]
        local labelObj = self:CopyGameObject(self.attrLabelPfb)
        labelObj:SetActive(true)
        labelObj.name = string.format("AttrLabel%02d", i)
        self.attrLabels[i] = SpriteLabel.new(labelObj, nil, nil, nil, true, nil, "a0adc6")
        self.attrLabels[i]:SetText(attr)
    end
    self.attrTable:Reposition()
end

function CardUpgradePage:ClearAttrLabels()
    _ArrayClearByDeleter(self.attrLabels,
        function(label)
            local go = label.richLabel.gameObject
            label:Destroy()
            GameObject.DestroyImmediate(go)
        end)
end

function CardUpgradePage:UpdateConfirmBtn(isGray)
    self:SetConfirm(isGray)
end

function CardUpgradePage:UpdateInfo(isPreview)
    if not self.chooseCardData then
        return
    end
    local itemData = self.chooseCardData.itemData
    if not itemData then
        return
    end
    local isLocked = self.chooseCardData:IsLocked()
    self.lockGO:SetActive(isLocked)
    local itemId = itemData.staticData.id
    local cfg = Game.CardUpgradeMap and Game.CardUpgradeMap[itemId]
    if not cfg then
        return
    end
    do
        local maxLv = cfg[#cfg].Level
        local curLv = itemData.cardLv or 0
        local isMaxLv = maxLv <= curLv
        local jump = self.isJumpMode
        local jumpTicket = jump and self:GetJumpTicketInUse() or nil
        local destLv = jump and CardUpgradeData.GetTicketDestLv(jumpTicket) or nil
        if destLv and maxLv < destLv then
            destLv = maxLv
        end
        local gameObject = self.curLvLabel.gameObject
        local SetActive = gameObject.SetActive
        local ok
        if isMaxLv then
            ok = false
        else
            ok = not isPreview
        end
        SetActive(gameObject, ok)
        local gameObject2 = self.maxLvPreviewLabel.gameObject
        gameObject2:SetActive(isMaxLv or isPreview or false)
        self.tipGO:SetActive(isLocked or isMaxLv or isPreview or false)
        local showCost
        if isLocked or isMaxLv then
            showCost = false
        else
            showCost = not isPreview
        end
        self.materialRoot:SetActive(showCost)
        if self.jumpTipGO then
            self.jumpTipGO:SetActive(jump and showCost)
        end
        if showCost then
            self:RefreshJumpModeUI()
        end
        self.previewBtn:SetActive(not isMaxLv)
        self.shareBtn:SetActive(isMaxLv and not isPreview)
        local tipStr = ""
        if isLocked then
            tipStr = ZhString.CardUpgrade_LockedTip
        elseif isMaxLv then
            tipStr = ZhString.CardUpgrade_MaxLvTip
        elseif isPreview then
            tipStr = ZhString.CardUpgrade_MaxLvPreviewTip
        end
        self.tipLabel.text = tipStr
        if isMaxLv then
            self.maxLvPreviewLabel.text = ZhString.CardUpgrade_MaxLv
            self.nextLvLabel.text = "+" .. curLv
        elseif isPreview then
            self.maxLvPreviewLabel.text = ZhString.CardUpgrade_MaxLvPreview
            self.nextLvLabel.text = "+" .. maxLv
        else
            self.curLvLabel.text = "+" .. curLv
            if jump then
                self.nextLvLabel.text = destLv and "+" .. destLv or "+" .. curLv
                self:RefreshJumpModeUI()
                self:UpdateConfirmBtn(jumpTicket == nil)
            else
                self.nextLvLabel.text = "+" .. curLv + 1
                self:RefreshJumpModeUI()
                self:UpdateMaterial()
            end
        end
        self.previewLabel.text = isPreview and ZhString.CardUpgrade_CancelPreview
            or ZhString.CardUpgrade_MaxLvPreview
        self.previewIcon.CurrentState = isPreview and 0 or 1
        self.previewLvGO:SetActive(not isPreview)
        local attrLv = nil
        if isMaxLv or isPreview then
            attrLv = maxLv
        else
            attrLv = jump and destLv or curLv + 1
        end
        self:UpdateCardAttrs(attrLv)
        if jump and self.discountBg then
            self.discountBg:SetActive(false)
        end
        if jump and self.materialCountdownLabel then
            self.materialCountdownLabel.gameObject:SetActive(false)
        end
    end
end

function CardUpgradePage:HandleClickCell(cell)
    if not cell then
        return
    end
    local lastGuid = self.chooseCardGuid
    self.chooseCardData = cell.data
    self.chooseCardGuid = self.chooseCardData.guid
    if lastGuid ~= self.chooseCardGuid then
        self:SelectJumpTicket(nil)
    end
    if not self.chooseCardData then
        return
    end
    do
        local itemData = self.chooseCardData.itemData
        self:SetTargetCard()
        self.targetName.text = itemData and itemData.staticData and itemData.staticData.NameZh or ""
        self:UpdateInfo(self.isPreview)
        cell:SetChoose(true)
        self:ClearOtherChoose(cell)
    end
end

function CardUpgradePage:ClearOtherChoose(cell)
    if not cell then
        return
    end
    local cells = self.cardListCtrl:GetCells()
    for i = 1, #cells do
        if cells[i] ~= cell then
            cells[i]:SetChoose(false)
        end
    end
    cells = self.lockedCardListCtrl:GetCells()
    for i = 1, #cells do
        if cells[i] ~= cell then
            cells[i]:SetChoose(false)
        end
    end
end

function CardUpgradePage:HandleLongPress(cell)
    local data = cell.data
    if data then
        self.tipData.itemdata = data.itemData
        self:ShowItemTip(self.tipData, cell.icon, NGUIUtil.AnchorSide.Right, { 220, 0 })
    end
end

function CardUpgradePage:OnPreview()
    self.isPreview = not self.isPreview
    self:UpdateInfo(self.isPreview)
end

local LoadingName = "card_loading"

function CardUpgradePage:SetTargetCard()
    if not self.chooseCardData then
        return
    end
    local itemData = self.chooseCardData.itemData
    if not itemData then
        return
    end
    local cardInfo = itemData.cardInfo
    if not cardInfo then
        return
    end
    local picture = itemData.GetCardPicture and itemData:GetCardPicture() or cardInfo.Picture
    if self.cardInfoName ~= nil and self.cardInfoName ~= picture then
        PictureManager.Instance:UnLoadCard(self.cardInfoName, self.cardIcon)
        self.cardInfoName = nil
    end
    local _AssetLoadEventDispatcher = Game.AssetLoadEventDispatcher
    local assetname = _AssetLoadEventDispatcher:AddRequestUrl(ResourcePathHelper.ResourcePath(PictureManager.Config.Pic.Card
        .. picture))
    if self.assetname ~= nil and self.assetname ~= assetname then
        _AssetLoadEventDispatcher:RemoveEventListener(self.assetname,
            CardUpgradePage.LoadPicComplete, self)
    end
    self.assetname = assetname
    if assetname == nil then
        self.cardInfoName = picture
    else
        _AssetLoadEventDispatcher:AddEventListener(assetname, CardUpgradePage.LoadPicComplete, self)
        self.cardInfoName = LoadingName
    end
    PictureManager.Instance:SetCard(self.cardInfoName, self.cardIcon)
    self.loading:SetActive(assetname ~= nil)
end

function CardUpgradePage:LoadPicComplete(args)
    if not args.success then
        return
    end
    self.loading:SetActive(false)
    do
        local itemData = self.chooseCardData and self.chooseCardData.itemData
        if not itemData or not itemData.cardInfo then
            return
        end
        self.cardInfoName = itemData.GetCardPicture and itemData:GetCardPicture()
            or itemData.cardInfo.Picture
        PictureManager.Instance:SetCard(self.cardInfoName, self.cardIcon)
    end
end

function CardUpgradePage:SetConfirm(isGray)
    self.confirmCollider.enabled = not isGray
    if isGray then
        self.confirmButton.CurrentState = 1
        self.confirmLabel.effectStyle = UILabel.Effect.None
    else
        self.confirmButton.CurrentState = 0
        self.confirmLabel.effectStyle = UILabel.Effect.Outline
    end
end

function CardUpgradePage:HandleMaterialTip(cell)
    local data = cell.data
    if data then
        self.tipData.itemdata = data
        self:ShowItemTip(self.tipData, cell.icon, NGUIUtil.AnchorSide.Left, { -220, 0 })
    end
end

function CardUpgradePage:OnCardExpend()
    self.cardExpend = not self.cardExpend
    self:LayoutCards()
end

function CardUpgradePage:DoJumpConfirm(ticket, destLv)
    if not self.chooseCardData then
        return
    end
    local itemData = self.chooseCardData.itemData
    if not itemData or not ticket then
        return
    end
    ServiceItemProxy.Instance:CallItemUse(ticket, nil, nil, nil, { itemData.id })
    local effectName = 5 <= destLv and EffectMap.UI.CardUpgrade_Advanced
        or EffectMap.UI.CardUpgrade_Normal
    self:PlayUIEffect(effectName, self.effectContainer, true)
end

function CardUpgradePage:OnConfirm()
    if not self.chooseCardData then
        return
    end
    local itemData = self.chooseCardData.itemData
    if not itemData then
        return
    end
    local isLocked = self.chooseCardData:IsLocked()
    if isLocked then
        return
    end
    local itemId = itemData.staticData.id
    local cfg = Game.CardUpgradeMap and Game.CardUpgradeMap[itemId]
    if not cfg then
        return
    end
    local curLv = itemData.cardLv or 0
    local maxLv = cfg[#cfg].Level
    if maxLv <= curLv then
        return
    end
    if self.isJumpMode then
        local ticket = self:GetJumpTicketInUse()
        local ok, msgId = self:CheckTicketValid(ticket)
        if not ok then
            self:ShowJumpInvalidMsg(msgId)
            return
        end
        local destLv = CardUpgradeData.GetTicketDestLv(ticket) or 0
        if maxLv < destLv then
            MsgManager.ConfirmMsgByID(CardUpgradePage.JumpMsgId.ConfirmOverMax,
                function()
                    self:DoJumpConfirm(ticket, maxLv)
                end)
            return
        end
        self:DoJumpConfirm(ticket, destLv)
        return
    end
    ServiceItemProxy.Instance:CallCardLevelupItemCmd(self.chooseCardData.guid,
        curLv + self.upgradeCount)
    local effectName = 5 <= curLv + self.upgradeCount and EffectMap.UI.CardUpgrade_Advanced
        or EffectMap.UI.CardUpgrade_Normal
    self:PlayUIEffect(effectName, self.effectContainer, true)
end

function CardUpgradePage:OnShare()
    if not self.chooseCardData then
        return
    end
    local item = self.chooseCardData.itemData
    local cardLv = item.cardLv or 0
    local shareLv = GameConfig.CardUpgrade and GameConfig.CardUpgrade.ShareLevel or 5
    if cardLv == shareLv then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.CardUpgradeShareView, viewdata = { itemData = item } })
    end
end

function CardUpgradePage:UpdateDiscount()
    local actId = GameConfig.Card and GameConfig.Card.LevelUpActID
    local config = Table_ActPersonalTimer[actId]
    if not config then
        return false, nil, 0
    end
    local isTFBranch = EnvChannel.IsTFBranch()
    local startTimeStr = isTFBranch and config.TfStartTime or config.StartTime
    local endTimeStr = isTFBranch and config.TfEndTime or config.EndTime
    local startTime = ClientTimeUtil.GetOSDateTime(startTimeStr)
    local endTime = ClientTimeUtil.GetOSDateTime(endTimeStr)
    local curTime = ServerTime.CurServerTime() / 1000
    local discountItem = config.Misc and config.Misc.DiscountItem
    local dicountCount = config.Misc and config.Misc.DiscountCount or 0
    local discount = config.Misc and config.Misc.Discount or 1
    local usedDiscountCount = CardMakeProxy.Instance:GetCardUpgradeUsedDiscountCount(actId)
    local isActOpen = startTime
        and endTime
        and startTime <= curTime
        and curTime < endTime
        and usedDiscountCount < dicountCount
    self.discountBg:SetActive(isActOpen)
    self.materialCountdownLabel.gameObject:SetActive(isActOpen)
    if not isActOpen then
        return isActOpen, discountItem, discount
    end
    do
        local itemConfig = Table_Item[discountItem]
        self.discountItemLabel.text = string.format(ZhString.CardUpgrade_DiscountItem,
            itemConfig and itemConfig.NameZh or "")
        local remainTime = endTime - curTime
        local day = math.floor(remainTime / 86400)
        local str = ""
        if 0 < day then
            str = string.format(ZhString.CardUpgrade_RemainDay, day)
        else
            local min = math.floor(remainTime / 60)
            local str2 = string.format(ZhString.CardUpgrade_RemainMin, min)
        end
        self.countdownLabel.text = string.format(ZhString.CardUpgrade_DiscountCountdown, str)
        self.materialCountdownLabel.text = string.format(ZhString.CardUpgrade_DiscountCountdown, str)
    end
    return isActOpen, discountItem, discount
end
