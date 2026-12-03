-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/CardContainerView.txt

autoImport("CardDecomposeNewPage")
autoImport("CardRandomMakeNewPage")
autoImport("BossCardComposeNewPage")
autoImport("CardMakeNewPage")
autoImport("MvpCardComposeNewPage")
autoImport("CardTabCell")
autoImport("DungeonMvpCardComposeNewPage")
autoImport("CardUpgradePage")
autoImport("CardUpgradeData")
CardContainerView = class("CardContainerView", ContainerView)
CardContainerView.ViewType = UIViewType.NormalLayer
local SubViewEnum = {
    CARDMAKE = 1701,
    BOSSCARDCOMPOSE = 1703,
    MVPCARDCOMPOSE = 1704,
    CARDRANDOMMAKE = 1700,
    CARDDECOMPOSE = 1702,
    DUNGEONMVPCARDCOMPOSE = 1705,
    CARDUPGRADE = 1706,
    CARDUPGRADEJUMP = 1708
}

local function IsCardUpgradeTab(id)
    return id == SubViewEnum.CARDUPGRADE or id == SubViewEnum.CARDUPGRADEJUMP
end

function CardContainerView:Init()
    local viewdata = self.viewdata.viewdata or {}
    local npcdata = viewdata.npcdata
    local jumpOnly = self.viewdata.view ~= nil
        and self.viewdata.view.id == PanelConfig.CardUpgradeJumpView.id
    if jumpOnly then
        self.npcId = npcdata and npcdata.data.id
        self.npcFunction = { { type = SubViewEnum.CARDUPGRADEJUMP } }
        self.tabIndex = SubViewEnum.CARDUPGRADEJUMP
    else
        if npcdata then
            self.npcId = npcdata.data.id
            self.npcFunction = npcdata.data.staticData.NpcFunction
        else
            local npcFunction = {}
            local tbl = {}
            tbl.type = viewdata.tabIndex or SubViewEnum.CARDUPGRADE
            npcFunction[1] = tbl
            self.npcFunction = npcFunction
        end
        self.tabIndex = viewdata.tabIndex
    end
    self.selectTicket = viewdata.selectTicket
    self.subViews = {}
    self:FindObjs()
    self:AddViewEvts()
    if not IsCardUpgradeTab(self.tabIndex) then
        ServiceItemProxy.Instance:CallQueryBossCardComposeRateCmd()
    end
end

function CardContainerView:FindObjs()
    self.container = self:FindGO("Container")
    self.tabs = {}
    self.toggles = {}
    self.sps = {}
    local grid = self:FindComponent("Grid", UIGrid)
    self.tabList = UIGridListCtrl.new(grid, CardTabCell, "CardTabCell")
    self:AddButtonEvent("CloseButton",
        function()
            self:CloseSelf()
        end)
    self.skipBtn = self:FindComponent("skipBtn", UISprite)
    self:AddClickEvent(self.skipBtn.gameObject,
        function()
            self:OnSkip()
        end)
    local beforePanel = self:FindComponent("BeforePanel", UIPanel)
    local parentPanel = self.gameObject:GetComponent(UIPanel)
    beforePanel.depth = beforePanel.depth + parentPanel.depth
end

function CardContainerView:AddViewEvts()
    self:AddListenEvt(MyselfEvent.MyDataChange, self.UpdateTotalCost)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleItemUpdate)
    self:AddListenEvt(ServiceEvent.ItemExchangeCardItemCmd, self.HandleExchangeCardItem)
    self:AddListenEvt(ServiceEvent.RecordTradeQueryItemPriceRecordTradeCmd, self.OnTradeReqPrice)
    self:AddListenEvt(ServiceEvent.ItemQueryBossCardComposeRateCmd, self.OnBossCardRateQuery)
end

function CardContainerView:TabChangeHandler(key)
    if not key then
        return
    end
    if self.curTab == key then
        return
    end
    self.curTab = key
    local cells = self.tabList:GetCells()
    if self.subViews[key] or not cells[key] then
        if self.subViews[key] then
            self.subViews[key]:Show()
            local curId = cells[key] and cells[key].id
            if IsCardUpgradeTab(curId) then
                local subView = self.subViews[key]
                subView:SetJumpMode(curId == SubViewEnum.CARDUPGRADEJUMP)
            end
        end
    else
        local id = cells[key].id
        if id == SubViewEnum.CARDMAKE then
            self.subViews[key] = self:AddSubView("CardMakeNewPage", CardMakeNewPage, id)
        elseif id == SubViewEnum.BOSSCARDCOMPOSE then
            self.subViews[key] = self:AddSubView("BossCardComposeNewPage", BossCardComposeNewPage,
                id)
        elseif id == SubViewEnum.CARDRANDOMMAKE then
            self.subViews[key] = self:AddSubView("CardRandomMakeNewPage", CardRandomMakeNewPage, id)
        elseif id == SubViewEnum.CARDDECOMPOSE then
            self.subViews[key] = self:AddSubView("CardDecomposeNewPage", CardDecomposeNewPage, id)
        elseif id == SubViewEnum.MVPCARDCOMPOSE then
            self.subViews[key] = self:AddSubView("MvpCardComposeNewPage", MvpCardComposeNewPage, id)
        elseif id == SubViewEnum.DUNGEONMVPCARDCOMPOSE then
            self.subViews[key] = self:AddSubView("DungeonMvpCardComposeNewPage",
                DungeonMvpCardComposeNewPage, id)
        elseif IsCardUpgradeTab(id) then
            if not self.cardUpgradePage then
                self.cardUpgradePage = self:AddSubView("CardUpgradePage", CardUpgradePage, id)
            end
            self.subViews[key] = self.cardUpgradePage
            self.cardUpgradePage:Show()
            self.cardUpgradePage:SetJumpMode(id == SubViewEnum.CARDUPGRADEJUMP)
            if self.selectTicket then
                self.cardUpgradePage:ApplyBagSelectTicket(self.selectTicket)
                self.selectTicket = nil
            end
        end
    end
    local curView = self.subViews[key]
    for k, subView in pairs(self.subViews) do
        if k ~= key and subView ~= curView then
            subView:Hide()
        end
    end
    cells[key].toggle.value = true
    local skipType = self.subViews[key].skipType
    local gameObject = self.skipBtn.gameObject
    gameObject:SetActive(skipType ~= nil)
end

local skipTipOffset = { -100, 50 }

function CardContainerView:OnSkip()
    local skipType = self.subViews[self.curTab].skipType
    TipManager.Instance:ShowSkipAnimationTip(skipType, self.skipBtn, NGUIUtil.AnchorSide.Left,
        skipTipOffset)
end

function CardContainerView:OnEnter()
    CardContainerView.super.OnEnter(self)
    if IsCardUpgradeTab(self.tabIndex) then
        self:InitTabList()
    end
end

function CardContainerView:UpdateTotalCost()
    local cells = self.tabList:GetCells()
    local id
    if self.curTab and cells[self.curTab] and id == SubViewEnum.CARDDECOMPOSE then
        self.subViews[self.curTab]:UpdateTotalCost()
    end
end

function CardContainerView:HandleItemUpdate()
    local handled = {}
    for _, subView in pairs(self.subViews) do
        if subView and not handled[subView] then
            handled[subView] = true
            subView:HandleItemUpdate()
        end
    end
end

function CardContainerView:HandleExchangeCardItem(note)
    local data = note.body
    if data == nil or data.charid ~= Game.Myself.data.id then
        return
    end
    do
        local skipType = self.subViews[self.curTab].skipType
        if not skipType then
            self:CloseSelf()
            return
        end
        local value = LocalSaveProxy.Instance:GetSkipAnimation(skipType)
        if not value then
            self:CloseSelf()
        end
    end
end

function CardContainerView:OnTradeReqPrice(note)
    local cells = self.tabList:GetCells()
    local id = cells[self.curTab].id
    if id == SubViewEnum.CARDDECOMPOSE or id == SubViewEnum.CARDRANDOMMAKE then
        self.subViews[self.curTab]:OnTradeReqPrice(note)
    end
end

function CardContainerView:OnBossCardRateQuery(note)
    self:InitTabList()
    local cells = self.tabList:GetCells()
    local id = cells[self.curTab].id
    if id == SubViewEnum.BOSSCARDCOMPOSE
        or id == SubViewEnum.MVPCARDCOMPOSE
        or id == SubViewEnum.DUNGEONMVPCARDCOMPOSE then
        self.subViews[self.curTab]:InitCardList()
    end
    for i = 1, #cells do
        cells[i]:CheckRateUp()
    end
end

function CardContainerView:InitTabList()
    if self.npcFunction then
        local datas = ReusableTable.CreateArray()
        for i = 1, #self.npcFunction do
            local func = self.npcFunction[i]
            local id = func.type
            if 1 < id then
                if id ~= SubViewEnum.DUNGEONMVPCARDCOMPOSE
                    or CardMakeProxy.Instance:IsHaveUpRateCards(CardMakeProxy.MakeType.DungeonMvpCardCompose) then
                    datas[#datas + 1] = id
                end
            end
        end
        if #datas == 0 and self.tabIndex then
            datas[#datas + 1] = self.tabIndex
        end
        self.tabList:ResetDatas(datas)
        ReusableTable.DestroyArray(datas)
    end
    local tabId = self.tabIndex or SubViewEnum.CARDRANDOMMAKE
    local tab = 1
    local cells = self.tabList:GetCells()
    for i = 1, #cells do
        local cell = cells[i]
        self:AddTabChangeEvent(cell.gameObject, nil, i)
        if tabId == cell.id then
            tab = i
        end
    end
    self:TabChangeHandler(tab)
end
