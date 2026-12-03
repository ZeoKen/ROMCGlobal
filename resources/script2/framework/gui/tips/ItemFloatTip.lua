-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/ItemFloatTip.txt

autoImport("BaseTip")
ItemFloatTip = class("ItemFloatTip", BaseTip)
autoImport("FashionPreviewTip")
autoImport("ItemTipComCell")
autoImport("UseWayTip")
autoImport("FramePreviewTip")
autoImport("GiftDetailTip")
autoImport("PetSkillTip")
local getTempV3 = LuaGeometry.GetTempVector3

function ItemFloatTip:Init()
    self:AddGameObjectComp()
    self:InitCells()
    self.root = Game.GameObjectUtil:FindCompInParents(self.gameObject, UIRoot)
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    self.gpContainer = self:FindGO("GetPathContainer")
    self.foldButton = self:FindGO("FoldButton")
    self.foldArrowSp = self:FindComponent("FoldArrow", UISprite)
    self:AddClickEvent(self.foldButton,
        function()
            if self.foldArrowSp.flip == 0 then
                for i = 1, #self.cells do
                    if 1 < i then
                        self.cells[i].gameObject.transform.localPosition = getTempV3(10000)
                    end
                end
                local x = LuaGameObject.GetLocalPosition(self.cells[1].gameObject.transform)
                self.foldButton.transform.localPosition = getTempV3(x - 198)
                self.foldArrowSp.flip = 1
            else
                self:Reposition()
            end
        end)
end

function ItemFloatTip:InitCells()
    self.grid = self:FindComponent("Grid", UIGrid)
    if not self.isInit then
        self.isInit = true
        self.cells = {}
        for i = 1, 3 do
            local obj = self:LoadPreferb("cell/ItemTipComCell", self.grid.gameObject)
            obj.name = string.format("%d_ItemTipComCell%d", 4 - i, i)
            obj:SetActive(i == 1)
            self.cells[i] = ItemTipComCell.new(obj, i)
            self.cells[i]:AddEventListener(ItemTipEvent.ClickTipFuncEvent, self.ClickTipFuncEvent,
                self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowGetPath, self.ShowGetPath, self)
            self.cells[i]:AddEventListener(ItemTipEvent.StoreToAdvManual, self.StoreToAdvManual,
                self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowFashionPreview, self.ShowFashionPreview,
                self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowGotoUse, self.ShowDoGotoUse, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowEquipUpgrade, self.ShowEquipUpgrade,
                self)
            self.cells[i]:AddEventListener(ItemTipEvent.ConfirmMsgShowing,
                self.HandleConfirmMsgShowing, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowPortraitFramePreview,
                self.ShowPortraitFramePreview, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ClickItemUrl, self.ClickItemUrl, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowAncientRandom, self.ShowAncientRandom,
                self)
            self.cells[i]:AddEventListener(ItemTipEvent.ClickBufferUrl, self.ClickBufferUrl, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowGiftDetail, self.ShowGiftDetail, self)
            self.cells[i]:AddEventListener(ItemTipEvent.ShowPetSkillTip, self.ShowPetSkillTip, self)
        end
    end
    local cellTop = self:FindGO("3_Cell1")
    if not cellTop then
        return
    end
    if not BranchMgr.IsSEA() and not BranchMgr.IsEU() then
        return
    end
    do
        local top = self:FindGO("Top", cellTop)
        local phoneplat
        if top and phoneplat == "iOS" then
            self.appleMusicButton = self:LoadPreferb("cell/AppleMusicButton", top)
            local sprite = self:FindComponent("Sprite", UISprite, self.appleMusicButton)
            sprite.depth = 100
            self.appleMusicButton.transform.localPosition = getTempV3(128, -13, 0)
            self.appleMusicButton:SetActive(false)
            self:AddClickEvent(sprite.gameObject,
                function(go)
                    OverseaHostHelper:JumpToAppleMusic()
                end)
        end
    end
end

function ItemFloatTip:ClickTipFuncEvent(cellCtl)
    self:CloseSelf()
end

function ItemFloatTip:ShowGetPath(cell)
    if not cell or not cell.gameObject then
        return
    end
    self:CloseGotouseBord()
    self:CloseFashionPreview()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    if self.bdt then
        self:CloseGetPath()
    else
        self.gpContainer.transform.localScale = LuaGeometry.Const_V3_one
        if not self.pos then
            self.pos = self.gameObject.transform.localPosition
        end
        local go, tempX = nil
        for _, c in pairs(self.cells) do
            go = c.gameObject
            tempX = (not go.activeInHierarchy or go.name ~= cell.gameObject.name) and 10000
                or 10 < math.abs(self.pos.x) and 0
                or (c.data.equiped == 1 and 1 or -1) * 198
            go.transform.localPosition = getTempV3(tempX, 0, 0)
        end
        local x = LuaGameObject.InverseTransformPointByTransform(self.root.transform,
            cell.gameObject.transform, Space.World)
        self.gpContainer.transform.position = cell.gameObject.transform.position
        local lx, ly = LuaGameObject.GetLocalPosition(self.gpContainer.transform)
        local transform = self.gpContainer.transform
        transform.localPosition = getTempV3(lx - (0 < x and 1 or -1) * 198, ly + 275, 0)
        local data = cell.data
        if data and data.staticData then
            self.bdt = GainWayTip.new(self.gpContainer)
            self.bdt:SetAnchorPos(x <= 0)
            self.bdt:SetData(data.staticData.id, self.context)
            self.bdt:AddEventListener(ItemEvent.GoTraceItem,
                function()
                    self:CloseSelf()
                end,
                self)
            self.bdt:AddIgnoreBounds(self.gameObject)
            self:AddIgnoreBounds(self.bdt.gameObject)
            self.bdt:AddEventListener(GainWayTip.CloseGainWay, self.GetPathCloseCall, self)
        end
        self:PassEvent(ItemTipEvent.ShowGetPath, self.bdt)
    end
end

function ItemFloatTip:GetPathCloseCall()
    if self.__destroyed then
        return
    end
    if self.itemUrlClicked then
        self.cells[2]:SetData()
        self.cells[3]:SetData()
    end
    self:Reposition()
    self.closecomp:ReCalculateBound()
    self.bdt = nil
    self:PassEvent(GainWayTip.CloseGainWay)
end

function ItemFloatTip:CloseGetPath()
    if self.bdt then
        self.bdt:OnExit()
        self.bdt = nil
    end
end

function ItemFloatTip:StoreToAdvManual(cell)
    local t = cell and cell:GetStoreType()
    if not t then
        return
    end
    ServiceSceneManualProxy.Instance:CallStoreManualCmd(t, cell.data.id)
    if cell and cell.gameObject then
        cell:SetData(nil)
    end
end

function ItemFloatTip:ShowFashionPreview(cell)
    if not cell or not cell.gameObject then
        return
    end
    if self.showFrom ~= "ZenyShopItem" then
        for i = 1, #self.cells do
            if self.cells[i] ~= cell then
                self.cells[i]:SetData(nil)
            end
        end
    end
    self:CloseGotouseBord()
    self:CloseGetPath()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    if self.sfp then
        self:CloseFashionPreview()
    else
        local scale = 1
        self.gpContainer.transform.localScale = getTempV3(scale, scale, scale)
        local x = LuaGameObject.InverseTransformPointByTransform(self.root.transform,
            cell.gameObject.transform, Space.World)
        self.gpContainer.transform.position = cell.gameObject.transform.position
        local lx, ly = LuaGameObject.GetLocalPosition(cell.gameObject.transform)
        local transform = self.gpContainer.transform
        transform.localPosition = getTempV3(0 < x and lx - 198 or lx + 198, ly + 278, 0)
        local data = cell.data
        if data and data.staticData then
            self.sfp = FashionPreviewTip.new(self.gpContainer)
            self.sfp:SetAnchorPos(x <= 0)
            if data:IsPic() then
                local cid = data.staticData.ComposeID
                local composeData = cid and Table_Compose[cid]
                if composeData then
                    self.sfp:SetData(composeData.Product.id)
                end
            else
                local equipPreview = GameConfig.BattlePass.EquipPreview
                    and GameConfig.BattlePass.EquipPreview[data.staticData.id]
                local equipInfo = data.equipInfo
                local fashionGroupEquip = equipInfo and equipInfo:GetMyGroupFashionEquip()
                if equipPreview then
                    local field = MyselfProxy.Instance:GetMySex() == 2 and "female" or "male"
                    self.sfp:SetData(equipPreview[field])
                elseif fashionGroupEquip then
                    self.sfp:SetData(fashionGroupEquip.id)
                elseif data:GetComposeFashionTarget() == nil then
                    self.sfp:SetData(data.staticData.id)
                else
                    self.sfp:SetData(data:GetComposeFashionTarget())
                end
            end
            self.sfp:AddEventListener(ItemEvent.GoTraceItem,
                function()
                    self:CloseSelf()
                end,
                self)
            self.sfp:AddIgnoreBounds(self.gameObject)
            self:AddIgnoreBounds(self.sfp.gameObject)
            self.sfp:AddEventListener(FashionPreviewEvent.Close, self.FashionPreViewCloseCall, self)
        end
        self:PassEvent(ItemTipEvent.ShowFashionPreview, self.sfp)
    end
end

function ItemFloatTip:FashionPreViewCloseCall()
    self.closecomp:ReCalculateBound()
    self.sfp = nil
    self:Refresh()
    self:PassEvent(FashionPreviewEvent.Close)
end

function ItemFloatTip:CloseFashionPreview()
    if self.sfp then
        self.sfp:OnExit()
        self.sfp = nil
    end
end

function ItemFloatTip:CloseGotouseBord()
    if self.uwt then
        self.uwt:OnExit()
        self.uwt = nil
    end
end

function ItemFloatTip:ShowDoGotoUse(cell)
    if not cell or not cell.gameObject then
        return
    end
    self:CloseFashionPreview()
    self:CloseGetPath()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    for i = 1, #self.cells do
        if self.cells[i] ~= cell then
            self.cells[i]:SetData(nil)
        end
    end
    if self.uwt then
        self:CloseGotouseBord()
    else
        local x = LuaGameObject.InverseTransformPointByTransform(self.root.transform,
            cell.gameObject.transform, Space.World)
        self.gpContainer.transform.position = cell.gameObject.transform.position
        local lx, ly = LuaGameObject.GetLocalPosition(cell.gameObject.transform)
        local transform = self.gpContainer.transform
        transform.localPosition = getTempV3(lx - (0 < x and 1 or -1) * 198, ly + 275, 0)
        local data = cell.data
        if data and data.staticData then
            self.uwt = UseWayTip.new(self.gpContainer)
            self.uwt:SetAnchorPos(x <= 0)
            self.uwt:SetData(data)
            self.uwt:AddEventListener(ItemTipEvent.ClickGotoUse, self.ClickGotoUse, self)
            self.uwt:AddEventListener(ItemTipEvent.CloseShowGotoUse, self.CloseGotoModeCall, self)
            self.uwt:AddIgnoreBounds(self.gameObject)
            self:AddIgnoreBounds(self.uwt.gameObject)
        end
    end
end

function ItemFloatTip:ShowEquipUpgrade(cell)
    local packageEnter = BagProxy.Instance.packageEnter
    local packageViewTab = BagProxy.Instance.packageTab or 1
    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
        { viewname = "EquipIntegrateView", viewdata = { itemdata = cell.data, index = 3 } })
    if packageEnter then
        local function exitCallback()
            if packageViewTab then
                BagProxy.Instance:SetPackageViewTab(packageViewTab)
            end
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.Bag })
        end

        EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
    end
    self:CloseSelf()
end

function ItemFloatTip:ClickGotoUse(param)
    local item = param[1]
    local gotoCell = param[2]
    if item and gotoCell then
        FuncShortCutFunc.Me():CallByID(gotoCell.data.GotoMode)
        self:CloseSelf()
    end
end

function ItemFloatTip:CloseGotoModeCall()
    self.closecomp:ReCalculateBound()
    self.uwt = nil
    self:Refresh()
end

function ItemFloatTip:CloseSelf()
    if self.callback then
        self.callback(self.callbackParam)
    end
    ((TipsView.Me())):HideCurrent()
end

function ItemFloatTip:SetData(data)
    self:ClosePetSkillTip()
    self.data = data
    self.context = data and data.context
    self:Refresh()
    self:Reposition()
end

function ItemFloatTip:Refresh()
    local data = self.data
    if data == nil then
        return
    end
    if (BranchMgr.IsSEA() or BranchMgr.IsEU()) and self.appleMusicButton ~= nil then
        self.appleMusicButton:SetActive(data.itemdata.staticData.id == 1000021)
    end
    self.cells[1]:SetData(data.itemdata, data.showFrom, data.showFullAttr, data.equipBuffUpSource,
        data.showButton)
    self.cells[1]:UpdateTipFunc(data.funcConfig)
    self.cells[1]:SetClickBgFunc(data.funcClickBg)
    if not data.funcConfig or not next(data.funcConfig) and data.customFuncConfig then
        self.cells[1]:UpdateCustomTipFunc(data.customFuncConfig)
    end
    self.cells[2]:SetData(data.compdata1, nil, nil, data.compEquipBuffUpSource1, data.showButton)
    self.cells[2]:UpdateTipFunc()
    self.cells[2]:SetClickBgFunc(data.funcClickBg)
    self.cells[3]:SetData(data.compdata2, nil, nil, data.compEquipBuffUpSource2, data.showButton)
    self.cells[3]:UpdateTipFunc()
    self.cells[3]:SetClickBgFunc(data.funcClickBg)
    if data.showUpTip ~= nil then
        if data.showUpTip == false then
            for i = 1, #self.cells do
                self.cells[i]:TrySetShowUpBtnActive(false)
            end
        else
            for i = 1, #self.cells do
                self.cells[i]:UpdateShowUpButton()
            end
        end
    end
    local cell = self.cells[1]
    cell:SetDelTimeTip(data.showDelTime == nil or data.showDelTime == true)
    if data.tip then
        self.cells[1]:SetDownTipText(data.tip)
    end
    if data.hideGetPath then
        self.cells[1]:HideGetPath()
    end
    if data.noSelfClose then
        self.closecomp.enabled = false
    else
        self.closecomp.enabled = true
    end
    if data.hideItemIcon then
        self:HideItemIcon()
    end
    if data.needLocker then
        self:ShowMonsterlvLocker()
    end
    if data.applyClose then
        for i = 1, #self.cells do
            self.cells[i]:SetApplyClose(data.applyClose)
        end
    end
    if data.showCloseBtn then
        self:TrySetCloseBtn(true)
    end
    self.closecomp:ReCalculateBound()
    self.callback = data.callback
    self.callbackParam = data.callbackParam
    self.clickItemUrlCallback = data.clickItemUrlCallback
    self.showFrom = data.showFrom
    self.ignoreBounds = data.ignoreBounds
    self.defaultShowGetPath = data.defaultShowGetPath
end

function ItemFloatTip:Reset()
    self.data = nil
    self:CloseGetPath()
    self:CloseFashionPreview()
    self:CloseGiftDetail()
    self.closecomp:ClearTarget()
    TimeTickManager.Me():ClearTick(self)
end

function ItemFloatTip:OnEnter()
    if type(self.ignoreBounds) == "table" then
        for i = 1, #self.ignoreBounds do
            if not self:ObjIsNil(self.ignoreBounds[i]) then
                self:AddIgnoreBounds(self.ignoreBounds[i])
            end
        end
    end
    if self.defaultShowGetPath then
        TimeTickManager.Me():CreateOnceDelayTick(100,
            function(owner, deltaTime)
                self:ShowGetPath(self.cells[1])
            end,
            self, 5)
    end
    local colliders = Game.GameObjectUtil:GetAllComponentsInChildren(self.gameObject, BoxCollider,
        true)
    for i = 1, #colliders do
        colliders[i].enabled = false
    end
    TimeTickManager.Me():CreateOnceDelayTick(300,
        function(owner, deltaTime)
            for i = 1, #colliders do
                if not self:ObjIsNil(colliders[i]) then
                    colliders[i].enabled = true
                end
            end
            for i = 1, #self.cells do
                self.cells[i]:UpdateCountChooseBordButton()
            end
        end,
        self)
end

function ItemFloatTip:SetPos(pos)
    self:Reset()
    ItemFloatTip.super.SetPos(self, pos)
    TimeTickManager.Me():CreateOnceDelayTick(40,
        function(self)
            self:Reposition()
        end,
        self)
end

function ItemFloatTip:Reposition(pivot)
    self.grid.pivot = pivot or UIWidget.Pivot.Center
    self.grid:Reposition()
    self:TranslateCellWhenMultiple(1, 10)
    local cellDataCount = self:GetCellDataCount()
    self.foldButton:SetActive(1 < cellDataCount)
    self.foldButton.transform.localPosition = getTempV3(-198 * cellDataCount)
    self.foldArrowSp.flip = 0
end

function ItemFloatTip:TranslateCellWhenMultiple(index, x, y, z)
    if not self.cells[2].data then
        return
    end
    if not index then
        index = 1
    end
    if 3 < index or index < 1 then
        return
    end
    if not x then
        x = 0
    end
    if not y then
        y = 0
    end
    if not z then
        z = 0
    end
    local cellTrans = self.cells[index].gameObject.transform
    local x0, y0, z0 = LuaGameObject.GetLocalPosition(cellTrans)
    cellTrans.localPosition = getTempV3(x0 + x, y0 + y, z0 + z)
end

function ItemFloatTip:DestroySelf()
    GameObject.Destroy(self.gameObject)
end

function ItemFloatTip:AddIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function ItemFloatTip:RemoveIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:RemoveTarget(obj.transform)
    end
end

function ItemFloatTip:HideItemIcon()
    for k, cell in pairs(self.cells) do
        cell:HideItemIcon()
    end
end

function ItemFloatTip:GetCell(index)
    return self.cells[index]
end

function ItemFloatTip:HideEquipedSymbol()
    for _, cell in pairs(self.cells) do
        cell:HideEquipedSymbol()
    end
end

function ItemFloatTip:ShowMonsterlvLocker()
    for _, cell in pairs(self.cells) do
        cell:ShowMonsterlvTip()
    end
end

function ItemFloatTip:OnExit()
    self:ClosePetSkillTip()
    for _, cell in pairs(self.cells) do
        cell:Exit()
    end
    self:Reset()
    self.callback = nil
    self.callbackParam = nil
    self.clickItemUrlCallback = nil
    self.itemUrlClicked = nil
    self.closecomp = nil
    self.context = nil
    return true
end

function ItemFloatTip:ShowPetSkillTip(args)
    if not args or not args.data then
        return
    end
    self:ClosePetSkillTip()
    self.petSkillCell = args.skillCell
    local tipsView = TipsView.Me()
    self.petSkillTip = PetSkillTip.new("SkillTip", tipsView.gameObject)
    self.petSkillTip:SetData({ data = args.data })
    self:ResetPetSkillTipPanelDepth(tipsView)
    local stick = self.cells[1].bg
    local side = NGUIUtil.AnchorSide.Left
    local offset = { -205, 0 }
    local camera = NGUITools.FindCameraForLayer(stick.gameObject.layer)
    if camera and camera:WorldToViewportPoint(stick.transform.position).x < 0.5 then
        side = NGUIUtil.AnchorSide.Right
        offset = { 205, 0 }
    end
    self.petSkillTip:SetPos(NGUIUtil.GetAnchorPoint(self.petSkillTip, stick, side, offset))
    tipsView.panel:ConstrainTargetToBounds(self.petSkillTip.gameObject.transform, true)

    function self.petSkillTip.closecomp.call()
        self:ClosePetSkillTip()
    end

    self.petSkillTip:SetCheckClick(function()
        local click = UICamera.selectedObject
        return click and args.skillGrid and click.transform:IsChildOf(args.skillGrid) or false
    end)
    self.petSkillTip:OnEnter()
    self:AddIgnoreBounds(self.petSkillTip.gameObject)
end

function ItemFloatTip:ResetPetSkillTipPanelDepth(tipsView)
    local depth = tipsView.panel.depth
    local itemPanels = Game.GameObjectUtil:GetAllComponentsInChildren(self.gameObject, UIPanel,
        false)
    for i = 1, #itemPanels do
        depth = math.max(depth, itemPanels[i].depth)
    end
    local panels = Game.GameObjectUtil:GetAllComponentsInChildren(self.petSkillTip.gameObject,
        UIPanel, false)
    table.sort(panels,
        function(a, b)
            return a.depth < b.depth
        end)
    for i = 1, #panels do
        panels[i].depth = depth + i
    end
end

function ItemFloatTip:ClosePetSkillTip()
    if self.petSkillCell
        and self.petSkillCell.gameObject
        and not Slua.IsNull(self.petSkillCell.gameObject) then
        self.petSkillCell:SetSelect(false)
    end
    self.petSkillCell = nil
    if not self.petSkillTip then
        return
    end
    local tip = self.petSkillTip
    self.petSkillTip = nil
    if self.closecomp then
        self:RemoveIgnoreBounds(tip.gameObject)
    end
    tip:OnExit()
    tip:DestroySelf()
end

function ItemFloatTip:ActiveFavorite()
    for _, cell in pairs(self.cells) do
        cell:TrySetFavoriteButtonActive(true)
    end
end

function ItemFloatTip:UpdateFavorite(itemdata)
    if itemdata and self.data then
        self.data.itemdata = itemdata
        if self.cells[1] then
            self.cells[1].data = itemdata
        end
    end
    for _, cell in pairs(self.cells) do
        cell:UpdateFavorite()
    end
end

function ItemFloatTip:HideShowTpBtn()
    for _, cell in pairs(self.cells) do
        cell:TrySetShowTpBtnActive(false)
    end
end

function ItemFloatTip:HideShowUpBtn()
    for _, cell in pairs(self.cells) do
        cell:TrySetShowUpBtnActive(false)
    end
end

function ItemFloatTip:TrySetCloseBtn(bool)
    for _, cell in pairs(self.cells) do
        cell:TrySetCloseBtn(bool)
    end
end

function ItemFloatTip:HandleConfirmMsgShowing(isShowing)
    self.closecomp.enabled = not isShowing
end

function ItemFloatTip:OnDestroy()
    ItemFloatTip.super.OnDestroy(self)
    for _, v in pairs(self.cells) do
        v:OnDestroy()
    end
    self.__destroyed = true
end

function ItemFloatTip:ShowPortraitFramePreview(cell)
    if not cell or not cell.gameObject then
        return
    end
    if self.showFrom ~= "ZenyShopItem" then
        for i = 1, #self.cells do
            if self.cells[i] ~= cell then
                self.cells[i]:SetData(nil)
            end
        end
    end
    self:CloseGotouseBord()
    self:CloseGetPath()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    if self.sfp then
        self:CloseFramePreview()
    else
        local scale = 1
        self.gpContainer.transform.localScale = getTempV3(scale, scale, scale)
        local x = LuaGameObject.InverseTransformPointByTransform(self.root.transform,
            cell.gameObject.transform, Space.World)
        self.gpContainer.transform.position = cell.gameObject.transform.position
        local lx, ly = LuaGameObject.GetLocalPosition(cell.gameObject.transform)
        local transform = self.gpContainer.transform
        transform.localPosition = getTempV3(0 < x and lx - 198 or lx + 198, ly + 275, 0)
        local data = cell.data
        if data and data.staticData then
            self.sfp = FramePreviewTip.new(self.gpContainer)
            self.sfp:SetAnchorPos(x <= 0)
            local isPortrait, effectID = data:IsPortraitFrame()
            local isBackground, eID = data:IsBackground()
            local isChatframe, chatframeID = data:IsChatframe()
            if isPortrait then
                self.sfp:SetHeadIconCell(effectID)
            elseif isBackground then
                self.sfp:SetTeamMemberCell(eID)
            elseif isChatframe then
                self.sfp:SetChatframe(chatframeID)
            end
            self.sfp:AddIgnoreBounds(self.gameObject)
            self:AddIgnoreBounds(self.sfp.gameObject)
            self.sfp:AddEventListener(FramePreviewEvent.Close, self.FramePreviewCloseCall, self)
        end
    end
end

function ItemFloatTip:GetCellDataCount()
    local cellDataCount = 0
    for i = 1, #self.cells do
        cellDataCount = cellDataCount + (self.cells[i].data and 1 or 0)
    end
    return cellDataCount
end

function ItemFloatTip:ClickItemUrl(id)
    local f = self.clickItemUrlCallback or self.DefaultClickItemUrl
    self.itemUrlClicked = true
    f(self, id)
end

local itemClickUrlData = nil

function ItemFloatTip:DefaultClickItemUrl(id, pivot)
    local split = string.split(id, "+")
    id = tonumber(split[1])
    self:CloseGetPath()
    self:CloseFashionPreview()
    self:CloseGotouseBord()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    if not itemClickUrlData then
        itemClickUrlData = ItemData.new()
    end
    itemClickUrlData:ResetData("itemClickUrl", id)
    if itemClickUrlData:IsEquip() and split[2] then
        itemClickUrlData.equipInfo:SetRefine(tonumber(split[2]))
    end
    self.cells[2]:SetData(itemClickUrlData)
    self.cells[2]:HideGetPath()
    self.cells[3]:SetData()
    self:Reposition(pivot)
    self:RestrictInViewByBounds()
    self.closecomp:ReCalculateBound()
end

function ItemFloatTip:ClickBufferUrl(id)
    self:CloseGetPath()
    self:CloseFashionPreview()
    self:CloseGotouseBord()
    self:CloseGiftDetail()
    self.foldButton:SetActive(false)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.EnchantInfoPopup, viewdata = { attriMenuType = 4, advCostID = id } })
    local layer = UIManagerProxy.Instance:GetLayerByType(UIViewType.Lv4PopUpLayer)
    if not layer then
        return
    end
    do
        local panelCtrl = layer:FindNodeByName("EnchantInfoPopup")
        if panelCtrl then
            self:AddIgnoreBounds(panelCtrl.gameObject)
        else
            self.closecomp:ReCalculateBound()
        end
    end
end

function ItemFloatTip:_DestroyHelpTip()
    if self.helpTip then
        self.helpTip:DestroySelf()
        self.helpTip = nil
    end
end

function ItemFloatTip:FramePreviewCloseCall()
    self.closecomp:ReCalculateBound()
    self.sfp = nil
    self:Refresh()
end

function ItemFloatTip:CloseFramePreview()
    if self.sfp then
        self.sfp:OnExit()
        self.sfp = nil
    end
end

function ItemFloatTip:RestrictInView()
    local rsSizeX = (UIManagerProxy.Instance:GetUIRootSize()[1] - 400) / 2
    local offsetX = 0
    local go1 = self.cells[1] and self.cells[1].gameObject
    if not Slua.IsNull(go1) and go1.activeInHierarchy then
        local x = NGUIUtil.GetUIPositionXYZ(go1)
        if x < -rsSizeX then
            offsetX = -rsSizeX - x
        end
    end
    local rightOverflow = 0
    local go2 = self.cells[2] and self.cells[2].gameObject
    if not Slua.IsNull(go2) and go2.activeInHierarchy then
        local x = NGUIUtil.GetUIPositionXYZ(go2)
        if rsSizeX < x then
            rightOverflow = math.max(rightOverflow, x - rsSizeX)
        end
    end
    local go3 = self.cells[3] and self.cells[3].gameObject
    if not Slua.IsNull(go3) and go3.activeInHierarchy then
        local x = NGUIUtil.GetUIPositionXYZ(go3)
        if rsSizeX < x then
            rightOverflow = math.max(rightOverflow, x - rsSizeX)
        end
    end
    if 0 < rightOverflow then
        offsetX = offsetX - rightOverflow
    end
    if offsetX ~= 0 then
        local tx, ty, tz = LuaGameObject.GetLocalPositionGO(self.gameObject)
        LuaGameObject.SetLocalPositionGO(self.gameObject, tx + offsetX, ty, tz)
    end
end

function ItemFloatTip:RestrictInViewByBounds()
    local screenWidth = UIManagerProxy.Instance:GetUIRootSize()[1]
    local halfScreen = screenWidth / 2
    local margin = 0
    local leftLimit = -halfScreen + margin
    local rightLimit = halfScreen - margin
    local minX, maxX = nil
    local cellHalfWidth = 197
    for i = 1, 3 do
        local cell = self.cells[i]
        if cell
            and cell.data
            and not Slua.IsNull(cell.gameObject)
            and cell.gameObject.activeInHierarchy then
            local x = NGUIUtil.GetUIPositionXYZ(cell.gameObject)
            local cellLeft = x - cellHalfWidth
            local cellRight = x + cellHalfWidth
            if minX == nil or cellLeft < minX then
                minX = cellLeft
            end
            if maxX == nil or maxX < cellRight then
                maxX = cellRight
            end
        end
    end
    if minX == nil or maxX == nil then
        return
    end
    local offsetX = 0
    if minX < leftLimit then
        offsetX = leftLimit - minX
    end
    local adjustedMaxX = maxX + offsetX
    if rightLimit < adjustedMaxX then
        local rightOverflow = adjustedMaxX - rightLimit
        local finalOffset = offsetX - rightOverflow
        local finalMinX = minX + finalOffset
        if finalMinX < leftLimit then
            offsetX = leftLimit - minX
        else
            offsetX = finalOffset
        end
    end
    if offsetX ~= 0 then
        local tx, ty, tz = LuaGameObject.GetLocalPositionGO(self.gameObject)
        LuaGameObject.SetLocalPositionGO(self.gameObject, tx + offsetX, ty, tz)
    end
end

function ItemFloatTip:ShowAncientRandom(cell)
    FunctionNpcFunc.RandomProperty(nil, { OnClickChooseBordCell_data = cell.data }, nil, true)
    self:CloseSelf()
end

function ItemFloatTip:ShowGiftDetail(cell)
    if not cell or not cell.data then
        return
    end
    if self.giftDetailTip then
        self:CloseGiftDetail()
    else
        local _, y, z = LuaGameObject.GetLocalPositionGO(self.gpContainer)
        LuaGameObject.SetLocalPositionGO(self.gpContainer, 230, y, z)
        local depth = cell.beforePanel:GetComponent(UIPanel).depth
        self.giftDetailTip = GiftDetailTip.new("GiftDetailTip", self.gpContainer, depth + 1)
        self.giftDetailTip:SetData(cell.data.staticData.id)
        self.giftDetailTip:AddEventListener(GiftDetailTip.Close, self.CloseGiftDetail, self)
        self.giftDetailTip:AddIgnoreBounds(self.gameObject)
        self:AddIgnoreBounds(self.giftDetailTip.gameObject)
        self.giftDetailTip:SetPos(LuaGeometry.Const_V3_zero)
    end
end

function ItemFloatTip:CloseGiftDetail()
    if self.giftDetailTip then
        self.giftDetailTip:OnExit()
        self.giftDetailTip = nil
    end
end
