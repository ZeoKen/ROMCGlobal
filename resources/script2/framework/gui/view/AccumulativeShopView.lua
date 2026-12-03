-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/AccumulativeShopView.txt

autoImport("AccumulativeShopRewardCell")
AccumulativeShopView = class("AccumulativeShopView", ContainerView)
AccumulativeShopView.ViewType = UIViewType.NormalLayer
local proxy = nil
local DepositConfig = GameConfig.AccumDeposit
local num = 35
local fovMax = 65
AccumulativeShopView.cameraConfig = {
    position = LuaVector3.New(1.28, 1.61, -2.34),
    rotation = LuaQuaternion.Euler(7.12, -28.5, 0),
    fieldOfView = 45,
    backScale = LuaVector3.New(16, 9, 1)
}

function AccumulativeShopView:Init()
    if not proxy then
        proxy = AccumulativeShopProxy.Instance
    end
    self:InitObjEvents()
    self:AddViewEvts()
    self:InitView()
end

function AccumulativeShopView:OnEnter()
    AccumulativeShopView.super.OnEnter(self)
    self.curPage = nil
    self.defaultPageResolved = false
    self.userPaged = false
    self:RequestQueryChargeCnt()
    RedTipProxy.Instance:SeenNew(AccumulativeShopProxy.RedTipID)
    self.timeTick = TimeTickManager.Me():CreateTick(0, 1000, self.UpdateDate, self, 1)
end

function AccumulativeShopView:RequestQueryChargeCnt()
    ServiceUserEventProxy.Instance:CallQueryChargeCnt()
end

function AccumulativeShopView:OnExit()
    AccumulativeShopView.super.OnExit(self)
    if self.timeTick then
        TimeTickManager.Me():ClearTick(self)
        self.timeTick = nil
    end
end

function AccumulativeShopView:InitObjEvents()
    self.titleLabel = self:FindComponent("Title", UILabel, self:FindGO("BgGroup"))
    self.periodGroupGO = self:FindGO("PeriodGroup")
    self.periodTitle = self:FindGO("PeriodTitle"):GetComponent(UILabel)
    self.periodTitle.text = ZhString.NoviceShop_PeriodLabel
    self.periodLabel = self:FindGO("PeriodLabel"):GetComponent(UILabel)
    self.helpBtnGO = self:FindGO("HelpButton", self.periodGroupGO)
    self.rewardCells = {}
    for i = 1, 6 do
        local cellGO = self:FindGO("AccumulativeShopRewardCell" .. i)
        self.rewardCells[i] = AccumulativeShopRewardCell.new(cellGO)
        self.rewardCells[i]:AddEventListener(MouseEvent.MouseClick, self.OnRewardCellClicked, self)
    end
    self.rewardView = self:FindGO("RewardView")
    if proxy:UpdateaRewardTip() then
        redlog("UpdateRedTip")
    else
        redlog("RemoveWholeTip")
    end
    self.modelPreview = self:FindGO("ModelPreview")
    self.texturePreview = self:FindGO("TexturePreview")
    self.previewTexture = self:FindGO("previewTexture", self.modelPreview):GetComponent(UITexture)
    self:AddDragEvent(self.previewTexture.gameObject,
        function(go, delta)
            self:RotateRoleEvt(go, delta)
        end)
    local textureRewardGO = self:FindGO("TextureRewardIcon", self.texturePreview)
    if textureRewardGO then
        self.textureRewardIcon = textureRewardGO:GetComponent(UISprite)
        self:AddClickEvent(textureRewardGO,
            function()
                self:OnTextureRewardClick()
            end)
    end
    local textureAdGO = self:FindGO("TextureAdLabel", self.texturePreview)
    if textureAdGO then
        self.textureAdLabel = textureAdGO:GetComponent(UILabel)
    end
    self.fovScrollBar = self:FindGO("FovScrollBar")
    self.fovScrollBarCtrl = self:FindComponent("BackGround", UICustomScrollBar, self.fovScrollBar)
    EventDelegate.Add(self.fovScrollBarCtrl.onChange,
        function()
            if not self.fovScrollBarCtrl or Slua.IsNull(self.fovScrollBarCtrl) then
                return
            end
            if not self.fovScrollBarCtrl.isDragging or not self.uiModelCell then
                return
            end
            local value = 1 - self.fovScrollBarCtrl.value
            AccumulativeShopView.cameraConfig.fieldOfView = (fovMax - num) * value + num
            self.uiModelCell:_SetCameraConfig(AccumulativeShopView.cameraConfig)
        end)
    local help = self:FindGO("HelpButton")
    self:RegistShowGeneralHelpByHelpID(35254, help)
    self.depositGroupGO = self:FindGO("DepositGroup")
    self.depositLabel = self:FindGO("DepositLabel"):GetComponent(UILabel)
    local mask = self:FindGO("BlackMask"):GetComponent(UISprite)
    mask.height = Screen.height * 2
    mask.width = Screen.width * 2
    self.AdLabel = self:FindGO("AdLabel", self.modelPreview):GetComponent(UILabel)
    self.ADSprite = self:FindGO("ADSprite", self.modelPreview)
    self.leftBtn = self:FindGO("LeftBtn")
    self.rightBtn = self:FindGO("RightBtn")
    if self.leftBtn then
        self.leftBtnWidget = self.leftBtn:GetComponent(UIWidget)
        self:AddClickEvent(self.leftBtn,
            function()
                self:TurnPage(-1)
            end)
    end
    if self.rightBtn then
        self.rightBtnWidget = self.rightBtn:GetComponent(UIWidget)
        self:AddClickEvent(self.rightBtn,
            function()
                self:TurnPage(1)
            end)
    end
    self.nodeBG = self:FindComponent("NodeBG", UISprite)
    self.nodeGrid = self:FindComponent("Grid", UIGrid)
    local nodeCellTemplate = self.nodeGrid and self:FindGO("NodeCell", self.nodeGrid.gameObject)
        or nil
    self.nodeCellTemplate = nodeCellTemplate
    self.nodeCells = {}
end

function AccumulativeShopView:UpdateDeposit()
    if BranchMgr.IsChina() then
        self.depositLabel.text = string.format(ZhString.AccumulativeShop_CurrentAccumulated,
            proxy:GetCurrencyType(), proxy:GetAccumulatedDeposit())
    else
        self.depositLabel.text = string.format(ZhString.AccumulativeShop_CurrentAccumulated_Oversea,
            proxy:GetCurrencyType(), proxy:GetAccumulatedDeposit())
    end
end

function AccumulativeShopView:CheckValidTime()
    if proxy:CheckValidTime() then
        return true
    end
    MsgManager.ShowMsgByID(40973)
    return false
end

function AccumulativeShopView:RotateRoleEvt(go, delta)
    if self.model then
        local deltaAngle = -delta.x * 360 / 400
        self.model:RotateDelta(deltaAngle)
    end
end

function AccumulativeShopView:ClearView()

end

function AccumulativeShopView:ShowShopList(b)

end

function AccumulativeShopView:ShowRewardView(b)
    self.rewardView:SetActive(b == true)
    if b then
        self:UpdateRewardCells()
        self:UpdateModel()
    end
end

function AccumulativeShopView:EnsurePage()
    local count = proxy:GetPageCount()
    if not self.curPage then
        self.curPage = self:GetDefaultPage()
    end
    if not self.defaultPageResolved and proxy.rewardConfig and 0 < #proxy.rewardConfig then
        if not self.userPaged then
            self.curPage = self:GetDefaultPage()
        end
        self.defaultPageResolved = true
    end
    if count < self.curPage then
        self.curPage = count
    end
    if self.curPage < 1 then
        self.curPage = 1
    end
end

function AccumulativeShopView:GetDefaultPage()
    local count = proxy:GetPageCount()
    local firstUnfinishedPage = nil
    for page = 1, count do
        for slot = 1, AccumulativeShopProxy.PageSize do
            local data = proxy:GetPageReward(page, slot)
            if data then
                if data.state == AccumulativeShopProxy.RewardState.Unlock then
                    return page
                end
                if not firstUnfinishedPage
                    and data.state ~= AccumulativeShopProxy.RewardState.Finished then
                    firstUnfinishedPage = page
                end
            end
        end
    end
    return firstUnfinishedPage or 1
end

function AccumulativeShopView:UpdateRewardCells()
    self:EnsurePage()
    local page = self.curPage or 1
    for i = 1, AccumulativeShopProxy.PageSize do
        local data = proxy:GetPageReward(page, i)
        local gameObject = self.rewardCells[i].gameObject
        gameObject:SetActive(data ~= nil)
        if data then
            self.rewardCells[i]:SetData(data)
        end
    end
    self:UpdatePageBtns()
    self:UpdatePageNodes(proxy:GetPageCount(), page)
end

function AccumulativeShopView:SetPageBtn(btn, widget, visible, enabled)
    if not btn then
        return
    end
    btn:SetActive(visible)
    if not visible then
        return
    end
    if widget then
        widget.alpha = enabled and 1 or 0.5
    end
    local col = btn:GetComponent(BoxCollider)
    if not col then
        return
    end
    col.enabled = enabled and true or false
end

function AccumulativeShopView:UpdatePageBtns()
    local count = proxy:GetPageCount()
    local page = self.curPage or 1
    local multi = 1 < count
    self:SetPageBtn(self.leftBtn, self.leftBtnWidget, multi, 1 < page)
    self:SetPageBtn(self.rightBtn, self.rightBtnWidget, multi, page < count)
end

local NodeBG_Padding = 20

function AccumulativeShopView:UpdatePageNodes(pageCount, page)
    if not self.nodeBG and not self.nodeGrid then
        return
    end
    if not pageCount then
        pageCount = proxy:GetPageCount()
    end
    if not page then
        page = self.curPage or 1
    end
    local showTabs = 1 < pageCount
    if self.nodeBG then
        self.nodeBG.gameObject:SetActive(showTabs)
    end
    if self.nodeGrid then
        self.nodeGrid.gameObject:SetActive(showTabs)
    end
    if showTabs then
        self:BuildNodeCells(pageCount)
        self:RefreshNodeCells(pageCount, page)
        return
    else
        return
    end
end

function AccumulativeShopView:BuildNodeCells(count)
    if not self.nodeCellTemplate or not self.nodeGrid then
        return
    end
    if self.nodeBuiltCount == count then
        return
    end
    for i = 2, #self.nodeCells do
        local cell = self.nodeCells[i]
        if cell and cell.go then
            GameObject.Destroy(cell.go)
        end
    end
    self.nodeCells = {}
    for i = 1, count do
        local go = nil
        if i == 1 then
            go = self.nodeCellTemplate
        else
            go = GameObject.Instantiate(self.nodeCellTemplate)
            go.transform:SetParent(self.nodeGrid.transform, false)
        end
        go.name = "NodeCell" .. i
        self.nodeCells[i] = {
            go = go,
            base = self:FindGO("Base", go),
            selected = self:FindGO("Selected", go)
        }
        if i ~= 1 or not self.nodeTemplateBound then
            self:AddClickEvent(go,
                function()
                    self:TurnPageTo(i)
                end)
        end
    end
    self.nodeTemplateBound = true
    self.nodeBuiltCount = count
    self.nodeGrid:Reposition()
    if not self.nodeBG then
        return
    end
    do
        local cellWidth = self.nodeGrid.cellWidth
        if not cellWidth or cellWidth <= 0 then
            cellWidth = 33
        end
        self.nodeBG.width = cellWidth * count + NodeBG_Padding
    end
end

function AccumulativeShopView:RefreshNodeCells(count, page)
    for i = 1, count do
        local cell = self.nodeCells[i]
        if cell then
            local selected = i == page
            if cell.base then
                cell.base:SetActive(not selected)
            end
            if cell.selected then
                cell.selected:SetActive(selected)
            end
        end
    end
end

function AccumulativeShopView:TurnPageTo(page)
    local pageCount = proxy:GetPageCount()
    if not page or page < 1 or pageCount < page then
        return
    end
    local current = self.curPage or 1
    if page == current then
        return
    end
    self:TurnPage(page - current)
end

function AccumulativeShopView:TurnPage(delta)
    self:EnsurePage()
    local target = self.curPage or 1
    target = target + delta
    if target < 1 or proxy:GetPageCount() < target then
        return
    end
    self.curPage = target
    self.userPaged = true
    self:UpdateRewardCells()
    self:UpdateModel()
end

function AccumulativeShopView:AddViewEvts()
    self:AddListenEvt(MyselfEvent.MyDataChange, self.OnMyDataChange)
    self:AddListenEvt(ServiceEvent.SessionShopBuyShopItem, self.RefreshView)
    self:AddListenEvt(ServiceEvent.SessionShopQueryShopConfigCmd, self.RecvQueryShopConfig)
    self:AddListenEvt(ServiceEvent.NUserUpdateShopGotItem, self.UpdataShopGotItem)
    self:AddListenEvt(ServiceEvent.SceneUser3AccumDepositInfo, self.RefreshView)
    self:AddListenEvt(ServiceEvent.SceneUser3AccumDepositReward, self.RefreshView)
    self:AddListenEvt(ServiceEvent.UserEventQueryChargeCnt, self.RefreshView)
end

function AccumulativeShopView:RecvQueryShopConfig()
    self:InitView()
end

function AccumulativeShopView:UpdataShopGotItem()
    self:InitView()
end

function AccumulativeShopView:InitView()
    self:UpdateTitle()
    self:UpdateDeposit()
    self:UpdateDate()
    self:ShowRewardView(true)
end

function AccumulativeShopView:UpdateTitle()
    self.titleLabel.text = proxy:GetActivityName()
end

function AccumulativeShopView:RefreshView()
    self:UpdateTitle()
    self:UpdateDeposit()
    self:UpdateRewardCells()
    self:UpdateModel()
end

function AccumulativeShopView:UpdateMoney()

end

local day, hour, min, sec = nil
local DAY_SECOND = 86400
local HOUR_SECOND = 3600

function AccumulativeShopView:UpdateDate()
    local endDate = proxy:GetEndDate() or 0
    local lefttime = endDate - ServerTime.CurServerTime() / 1000
    if 0 < lefttime then
        day, hour, min = ClientTimeUtil.FormatTimeBySec(lefttime)
        min = min ~= 0 and min or 1
        if DAY_SECOND <= lefttime then
            self.periodLabel.text = string.format(ZhString.NoviceShop_LefttimeInDays, day)
        elseif HOUR_SECOND <= lefttime then
            self.periodLabel.text = string.format(ZhString.NoviceShop_LefttimeInHours, hour)
        else
            self.periodLabel.text = string.format(ZhString.NoviceShop_LefttimeInMins, min)
        end
        return
    end
    if self.timeTick then
        TimeTickManager.Me():ClearTick(self)
        self.timeTick = nil
    end
    proxy:ClearEndDate()
    self:sendNotification(AccumulativeShop.RefreshBtn)
    self.periodLabel.text = ""
    self.periodTitle.text = ZhString.NoviceShop_End
end

function AccumulativeShopView:OnMyDataChange()
    self:UpdateMoney()
end

function AccumulativeShopView:OnItemCellClicked(cell)

end

function AccumulativeShopView:OnRewardCellClicked(cell)

end

function AccumulativeShopView:UpdateModel()
    local npcid, adtext, itemId = proxy:GetPageShow(self.curPage or 1)
    self.showItemId = itemId
    if not itemId or itemId == 0 then
        self:ShowModelPreview(npcid, adtext)
    else
        self:ShowTexturePreview(itemId, adtext)
    end
end

function AccumulativeShopView:ShowModelPreview(npcid, adtext)
    if self.modelPreview then
        self.modelPreview:SetActive(true)
    end
    if self.texturePreview then
        self.texturePreview:SetActive(false)
    end
    UIMultiModelUtil.Instance:RemoveModels()
    self.model = nil
    if npcid then
        self:ShowNpcModel(npcid)
    end
    if not adtext or adtext == "" then
        self.AdLabel.text = ""
        if self.ADSprite then
            self.ADSprite:SetActive(false)
        end
    else
        self.AdLabel.text = adtext
        if self.ADSprite then
            self.ADSprite:SetActive(true)
        end
    end
end

function AccumulativeShopView:ShowTexturePreview(itemId, adtext)
    UIMultiModelUtil.Instance:RemoveModels()
    self.model = nil
    if self.modelPreview then
        self.modelPreview:SetActive(false)
    end
    if self.texturePreview then
        self.texturePreview:SetActive(true)
    end
    local item = Table_Item[itemId]
    if item and self.textureRewardIcon then
        IconManager:SetItemIcon(item.Icon, self.textureRewardIcon)
    end
    if not self.textureAdLabel then
        return
    end
    self.textureAdLabel.text = adtext or ""
end

function AccumulativeShopView:OnTextureRewardClick()
    if not self.showItemId or self.showItemId == 0 then
        return
    end
    local sdata = { itemdata = ItemData.new("accumulativeshop", self.showItemId), funcConfig = {} }
    TipManager.Instance:ShowItemFloatTip(sdata, self.textureRewardIcon, NGUIUtil.AnchorSide.Right,
        { 20, 0 })
end

function AccumulativeShopView:ShowNpcModel(npcid)
    if not npcid then
        return
    end
    local sdata = Table_Npc[npcid]
    if not sdata then
        return
    end
    local otherScale = 1
    if sdata.Shape then
        local UIModelScale = GameConfig.UIModelScale[sdata.Shape]
        otherScale = UIModelScale or 1
    else
        helplog(string.format("Npc:%s Not have Shape", sdata.id))
    end
    if sdata.Scale then
        otherScale = sdata.Scale
    end
    self.modelId = sdata.id
    if self.model then
        self.model:Destroy()
    end
    UIModelUtil.Instance:SetNpcModelTexture(self.previewTexture, sdata.id,
        AccumulativeShopView.cameraConfig,
        function(rolePart, dataID)
            if self.modelId ~= dataID then
                return
            end
            self.uiModelCell = UIModelUtil.Instance:GetUIModelCell(self.previewTexture)
            self.model = rolePart
            if not self.model then
                return
            end
            do
                local showPos = sdata.LoadShowPose
                if showPos and #showPos == 3 then
                    self.model:SetPosition(LuaGeometry.GetTempVector3(showPos[1] or 0,
                        showPos[2] or 0, showPos[3] or 0))
                end
                if sdata.LoadShowRotate then
                    self.model:SetEulerAngleY(sdata.LoadShowRotate)
                end
                if sdata.LoadShowSize then
                    otherScale = sdata.LoadShowSize
                end
                self.model:SetScale(otherScale)
            end
        end,
        sdata.id)
    UIModelUtil.Instance:SetCellTransparent(self.previewTexture)
end
