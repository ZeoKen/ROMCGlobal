-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ItemTipComCell.txt

autoImport("ItemTipBaseCell")
autoImport("TicketPreview")
autoImport("ItemNewCell")
autoImport("ItemTipFuncCell")
autoImport("ItemSecendFuncBord")
autoImport("UICycledScrollCtrl")
ItemTipComCell = class("ItemTipComCell", ItemTipBaseCell)
local BottomY = -194
local BottomY_Long = -264
local NOKRGiftProbabilityUrl = "https://game.naver.com/lounge/Ragnarok_M_Classic/board/16"
local isNil = LuaGameObject.ObjectIsNull

local function IsNOKRItemShowRate(itemId)
    if not BranchMgr.IsNOKR() or not itemId or not GameConfig.ItemShowRate then
        return false
    end
    local itemShowRate = GameConfig.ItemShowRate
    if itemShowRate[itemId] ~= nil then
        return true
    end
    for i = 1, #itemShowRate do
        if itemShowRate[i] == itemId then
            return true
        end
    end
    return false
end

function ItemTipComCell:ctor(obj, index)
    ItemTipComCell.super.ctor(self, obj)
    self.index = index
end

function ItemTipComCell:Init()
    ItemTipComCell.super.Init(self)
    self.bg = self:FindComponent("Bg", UISprite)
    self.tips = self:FindComponent("Tips", UILabel)
    self.refreshTip_GO = self:FindGO("RefreshTip")
    if self.refreshTip_GO then
        self.refreshTip = self:FindComponent("Label", UILabel, self.refreshTip_GO)
    end
    self.beforePanel = self:FindGO("BeforePanel")
    self.bottomBtns = self:FindGO("BottomButtons")
    if self.bottomBtns then
        self.func = {}
        local style1 = {}
        local style2 = {}
        local style3 = {}
        style1.obj = self:FindGO("Style1", self.bottomBtns)
        style2.obj = self:FindGO("Style2", self.bottomBtns)
        style3.obj = self:FindGO("Style3", self.bottomBtns)
        self:AddButtonEvent("FuncBtnMore")
        self:InitFuncBtnStyle(1, style1)
        self:InitFuncBtnStyle(2, style2)
        self:InitFuncBtnStyle(5, style3)
        self.func.style = { style1, style2, style3 }
    end
    self.LockRoot = self:FindGO("LockRoot")
    self.LockDes = self:FindComponent("LockMenuDes", UILabel)
    self.btnGrid = self:FindComponent("BtnGrid", UIGrid)
    self.showfpButton = self:FindGO("ShowFPreviewButton")
    if self.showfpButton then
        self:AddClickEvent(self.showfpButton,
            function(go)
                if self.data.equipInfo and self.data.equipInfo:IsMyDisplayForbid() then
                    MsgManager.ShowMsgByID(40310)
                    return
                end
                if self.data:IsPortraitFrame()
                    or self.data:IsBackground()
                    or self.data:IsChatframe() then
                    self:PassEvent(ItemTipEvent.ShowPortraitFramePreview, self)
                else
                    self:PassEvent(ItemTipEvent.ShowFashionPreview, self)
                end
            end)
    end
    self.showTpBtn = self:FindGO("ShowTPreviewButton")
    if self.showTpBtn then
        self:AddClickEvent(self.showTpBtn,
            function()
                self:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.TicketPreview, viewdata = self.data });
                ((TipsView.Me())):HideCurrent()
            end)
    end
    self.showUpButton = self:FindGO("ShowUpgradeButton")
    if self.showUpButton then
        self.showUpButton_Symbol = self.showUpButton:GetComponent(UISprite)
        self:AddClickEvent(self.showUpButton,
            function()
                self:PassEvent(ItemTipEvent.ShowEquipUpgrade, self)
            end)
    end
    self.favoriteButton = self:FindGO("Favorite")
    if self.favoriteButton then
        self.favoriteSp = self.favoriteButton:GetComponent(UISprite)
        self.favoriteButton:SetActive(false)
        self:AddClickEvent(self.favoriteButton,
            function()
                self:OnFavoriteClick()
            end)
    end
    self.storeButton = self:FindGO("StoreButton")
    if self.storeButton then
        self.storeButtonSp = self.storeButton:GetComponent(UISprite)
        self:AddClickEvent(self.storeButton,
            function(go)
                if self.isStoreButtonAvailable then
                    self:PassEvent(ItemTipEvent.StoreToAdvManual, self)
                    return
                else
                    return
                end
            end)
    end
    self.fashionStarBtn = self:FindGO("FashionStarBtn")
    if self.fashionStarBtn then
        self:AddClickEvent(self.fashionStarBtn,
            function()
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.FashionStarView,
                        viewdata = { batchid = self.fashionBatch_id }
                    })
            end)
    end
    self.helpInfoButton = self:FindGO("HelpInfoButton")
    if self.helpInfoButton then
        self:AddClickEvent(self.helpInfoButton,
            function()
                if not self.data or not self.data.staticData then
                    return
                end
                local itemId = self.data.staticData.id
                OverseaHostHelper:ShowGiftProbability(itemId)
            end)
    end
    self.showRateBtn = self:FindGO("ShowRateBtn")
    if self.showRateBtn then
        self.showRateBtn:SetActive(false)
        self:AddClickEvent(self.showRateBtn,
            function()
                local itemId = self.data and self.data.staticData and self.data.staticData.id
                if IsNOKRItemShowRate(itemId) then
                    Application.OpenURL(NOKRGiftProbabilityUrl)
                end
            end)
    end
    if self.bg then
        self:AddClickEvent(self.bg.gameObject,
            function()
                if not self.funcClickBg == nil then
                    self.funcClickBg()
                    return
                else
                    return
                end
            end)
    end
    self.closeBtn = self:FindGO("CloseBtn")
    if self.closeBtn then
        self:AddClickEvent(self.closeBtn,
            function()
                self:PassEvent(ItemTipEvent.ClickTipFuncEvent, self)
            end)
    end
    self.giftDetailBtn = self:FindGO("GiftDetailButton")
    if self.giftDetailBtn then
        self:AddClickEvent(self.giftDetailBtn,
            function()
                self:PassEvent(ItemTipEvent.ShowGiftDetail, self)
            end)
    end
    self:AddListener()
end

function ItemTipComCell:ActiveCountChooseBord(b, countChoose_maxCount)
    self.super.ActiveCountChooseBord(self, b, countChoose_maxCount)
    if isNil(self.cardScrollPanel) then
        return
    end
    if b then
        self.cardScrollPanel:SetRect(0, 27.5, 370, 275)
    else
        self.cardScrollPanel:SetRect(0, 0, 370, 330)
    end
end

function ItemTipComCell:InitItemCell(container)
    self:TryInitItemCell(container, "ItemNewCellForTips", ItemNewCellForTips)
end

function ItemTipComCell:AddListener()
    self:AddEventListener(ServiceEvent.NUserBattleTimelenUserCmd, self.HandleBattleTime)
end

function ItemTipComCell:InitFuncBtnStyle(num, container)
    container.button = {}
    for i = 1, num do
        local obj = self:FindGO("FuncBtn" .. i, container.obj)
        if obj then
            container.button[i] = ItemTipFuncCell.new(obj)
            container.button[i]:AddEventListener(MouseEvent.MouseClick, self.ClickTipFunc, self)
            if i == 1 then
                self:AddOrRemoveGuideId(obj, 202)
            elseif i == 2 then
                self:AddOrRemoveGuideId(obj, 564)
            end
        end
    end
end

function ItemTipComCell:UpdateGuideIds()
    local itemId = self.data and self.data.staticData and self.data.staticData.id
    local active = itemId == 114
    if not self.countChoose_AddButton then
        return
    end
    self:AddOrRemoveGuideId(self.countChoose_AddButton, active and 1107 or nil)
end

function ItemTipComCell:ClickTipFunc(cellCtl)
    local data = cellCtl.data
    if not data then
        return
    end
    local childFunction = data.childFunction
    if childFunction and self.beforePanel then
        self:ShowSecendFunc(childFunction, data.childFunction_Tip, self.beforePanel, cellCtl.bg)
        return
    end
    if data.type == "GotoUse" then
        self:PassEvent(ItemTipEvent.ShowGotoUse, self)
        return
    end
    local count = self.chooseCount or 1
    self.data.chooseCount = count
    local callback = data.callback
    if callback then
        self:UpdateCountChooseBordButton()
        callback(data.callbackParam, count)
    else
        MsgManager.FloatMsgTableParam(nil, data.type .. " Not Implement")
    end
    if data == nil or self.data == nil then
        return
    end
    if self.applyClose or data.type ~= "Apply" or not (count < self.data.num) then
        self:PassEvent(ItemTipEvent.ClickTipFuncEvent, cellCtl)
        return
    end
    if not self.data.staticData.UseMode or self.data.staticData.UseMode == 0 then
        return
    end
    self:PassEvent(ItemTipEvent.ClickTipFuncEvent, cellCtl)
end

function ItemTipComCell:SetApplyClose(b)
    self.applyClose = b
end

function ItemTipComCell:SetData(data, showFrom, showFullAttr, equipBuffUpSource, showButton,
    notResetPos)
    self.data = data
    if self.data then
        self.data.showFrom = showFrom
        self.data.showButton = showButton
        self.data.showFullAttr = showFullAttr
        self.data.equipBuffUpSource = equipBuffUpSource
    end
    if data then
        self.gameObject:SetActive(true)
        self:ProcessPveCard()
        ItemTipComCell.super.SetData(self, data, not notResetPos)
        if not notResetPos then
            self.scrollview:ResetPosition()
            self.scrollview.gameObject:SetActive(false)
            self.scrollview.gameObject:SetActive(true)
        end
        self:UpdateShowFpButton()
        self:UpdateShowUpButton()
        self:UpdateFavorite()
        self:UpdateStoreButton()
        self:UpdateFashionStarBtn()
        self:UpdateCardPreviewBtn()
        self:UpdateShowTpBtn()
        self:UpdateHelpInfoButton()
        self:UpdateShowRateBtn()
        self:UpdateGiftDetailButton()
        self:UpdateGuideIds()
    else
        self.gameObject:SetActive(false)
        self:UpdateGuideIds()
    end
end

function ItemTipComCell:ProcessPveCard()
    self:Show(self.scrollview)
    if not self.cardPreviewInited then
        self:InitCardPreview()
    end
    if self.cardPreviewPos then
        self:Hide(self.cardPreviewPos)
    end
end

function ItemTipComCell:GetStoreType()
    return AdventureDataProxy.Instance:GetStoreType(self.data)
end

function ItemTipComCell:UpdateStoreButton()
    local canStore = AdventureDataProxy.Instance:CheckCanStore(self.data)
    if not self.storeButtonSp then
        return
    end
    self.isStoreButtonAvailable = canStore
    self.storeButtonSp.color = canStore and ItemTipSpriteNormalColor or ItemTipSpriteInvalidColor
    self.storeButtonSp.spriteName = canStore and "tips_icon_02" or "tips_icon_03"
end

function ItemTipComCell:UpdateFashionStarBtn()
    self.fashionBatch_id = nil
    if not self.fashionStarBtn then
        return
    end
    self.fashionBatch_id = FashionStarProxy.Instance:GetFashionStarBatchByEquip(self.data.staticData.id)
    if not self.fashionBatch_id or not (0 < self.fashionBatch_id) then
        self:Hide(self.fashionStarBtn)
    else
        self:Show(self.fashionStarBtn)
    end
end

function ItemTipComCell:UpdateShowFpButton()
    local data = self.data
    if not self.showfpButton then
        self:TryResetBtnGrid()
        return
    end
    if data:IsExtraction() then
        self.showfpButton:SetActive(false)
    elseif data:IsPic() then
        local composeId = data.staticData.ComposeID
        local productId = composeId
            and Table_Compose[composeId]
            and Table_Compose[composeId].Product.id
        local product = productId and ItemData.new("Product", productId)
        self.showfpButton:SetActive(product and product:CanEquip() and true or false)
    elseif data:IsHomePic() then
        self.showfpButton:SetActive(not data:IsHomeMaterialPic())
    elseif data:EyeCanEquip() then
        self.showfpButton:SetActive(true)
    elseif data:HairCanEquip() then
        self.showfpButton:SetActive(true)
    elseif data:IsMountPet() then
        self.showfpButton:SetActive(true)
    elseif data:IsFurniture() then
        self.showfpButton:SetActive(true)
    elseif self.data:IsPortraitFrame() or self.data:IsBackground() or self.data:IsChatframe() then
        self.showfpButton:SetActive(true)
    else
        local myselfData, showfpButton, SetActive, ok
        if data:IsFashion() then
            if not data:CanEquip(data.equipInfo:IsMount()) or data:IsTrolley() then
                self.showfpButton:SetActive(false)
            else
                myselfData = Game.Myself and Game.Myself.data
                if myselfData then
                    showfpButton = self.showfpButton
                    SetActive = showfpButton.SetActive
                    if myselfData:IsInMagicMachine() then
                        ok = false
                    else
                        ok = not myselfData:IsEatBeing()
                    end
                    SetActive(showfpButton, ok)
                else
                    self.showfpButton:SetActive(false)
                end
            end
        else
            local cfgShowShield, showfpButton2
            if data.equipInfo then
                if data.equipInfo:IsWeapon() or data.equipInfo:IsMount() then
                    if not data:CanEquip(data.equipInfo:IsMount()) or data:IsTrolley() then
                        self.showfpButton:SetActive(false)
                    else
                        myselfData = Game.Myself and Game.Myself.data
                        if myselfData then
                            showfpButton = self.showfpButton
                            SetActive = showfpButton.SetActive
                            if myselfData:IsInMagicMachine() then
                                ok = false
                            else
                                ok = not myselfData:IsEatBeing()
                            end
                            SetActive(showfpButton, ok)
                        else
                            self.showfpButton:SetActive(false)
                        end
                    end
                elseif not data.equipInfo or data.equipInfo:GetEquipType() ~= EquipTypeEnum.Shield then
                    if not GameConfig.BattlePass.EquipPreview
                        or not GameConfig.BattlePass.EquipPreview[data.staticData.id] then
                        if data:GetComposeFashionTarget() == nil then
                            self.showfpButton:SetActive(false)
                        else
                            self.showfpButton:SetActive(true)
                        end
                    else
                        self.showfpButton:SetActive(true)
                    end
                else
                    cfgShowShield = GameConfig.Profession.show_shield_typeBranches
                    showfpButton2 = self.showfpButton
                    showfpButton2:SetActive(cfgShowShield ~= nil
                        and 0
                            < TableUtility.ArrayFindIndex(cfgShowShield,
                                MyselfProxy.Instance:GetMyProfessionTypeBranch()))
                end
            elseif not data.equipInfo or data.equipInfo:GetEquipType() ~= EquipTypeEnum.Shield then
                if not GameConfig.BattlePass.EquipPreview
                    or not GameConfig.BattlePass.EquipPreview[data.staticData.id] then
                    if data:GetComposeFashionTarget() == nil then
                        self.showfpButton:SetActive(false)
                    else
                        self.showfpButton:SetActive(true)
                    end
                else
                    self.showfpButton:SetActive(true)
                end
            else
                cfgShowShield = GameConfig.Profession.show_shield_typeBranches
                showfpButton2 = self.showfpButton
                showfpButton2:SetActive(cfgShowShield ~= nil
                    and 0
                        < TableUtility.ArrayFindIndex(cfgShowShield,
                            MyselfProxy.Instance:GetMyProfessionTypeBranch()))
            end
        end
    end
    self:TryResetBtnGrid()
end

function ItemTipComCell:UpdateShowUpButton(data)
    local data2 = data or self.data
    if not self.showUpButton then
        self:TryResetBtnGrid()
        return
    end
    do
        local isActive = false
        local showBtn = self.data
            and (self.data.showButton == "bag" or self.data.showButton == "equip")
        if showBtn then
            if not data2 or not data2.equipInfo then
                isActive = false
            else
                local result = data2.equipInfo:CanUpgrade()
                isActive = result or false
            end
        end
        if data2 and data2:IsExtraction() then
            isActive = false
        end
        if FunctionUnLockFunc.CheckForbiddenByFuncState("equip_compose_forbidden") then
            isActive = false
        end
        self.showUpButton:SetActive(isActive)
        if not isActive then
            self:TryResetBtnGrid()
            return
        end
        local canUpgrade = data2.equipInfo and data2.equipInfo:CheckCanUpgradeSuccess(true)
        self.showUpButton_Symbol.color = canUpgrade and ItemTipSpriteGreenColor
            or ItemTipSpriteNormalColor
        self:TryResetBtnGrid()
    end
end

function ItemTipComCell:TrySetShowUpBtnActive(isActive)
    if not self.showUpButton then
        return
    end
    self.showUpButton:SetActive(isActive and true or false)
    self:TryResetBtnGrid()
end

function ItemTipComCell:UpdateShowTpBtn()
    local id = self.data and self.data.staticData.id
    self:TrySetShowTpBtnActive(TicketPreview.IsTicket(id))
end

function ItemTipComCell:TrySetShowTpBtnActive(isActive)
    if not self.showTpBtn then
        return
    end
    self.showTpBtn:SetActive(isActive and true or false)
    self:TryResetBtnGrid()
end

function ItemTipComCell:SetDownTipText(tips)
    if not self.tips then
        self:UpdateTipFunc()
        return
    end
    if not tips or tips == "" then
        self.tips.gameObject:SetActive(false)
    else
        self.tips.gameObject:SetActive(true)
        self.tips.text = tips
    end
    self:UpdateTipFunc()
end

function ItemTipComCell:HideGetPath()
    self:ActiveGetPath(false)
end

function ItemTipComCell:ActiveGetPath(b)
    if self.getPathBtn then
        self.getPathBtn.gameObject:SetActive(b)
    end
    self:TryResetBtnGrid()
end

function ItemTipComCell:UpdateGetPathBtn(data)
    ItemTipComCell.super.UpdateGetPathBtn(self, data)
    self:TryResetBtnGrid()
end

function ItemTipComCell:HidePreviewButton()
    if self.showfpButton then
        self.showfpButton.gameObject:SetActive(false)
    end
    self:TryResetBtnGrid()
end

function ItemTipComCell:ActiveBtns(bool)
    self.btnGrid.gameObject:SetActive(bool)
end

function ItemTipComCell:TryResetBtnGrid()
    if self.btnGrid then
        self.btnGrid:Reposition()
    end
end

local UseFuncKey = { Apply = 1, UseEffectItem = 1, PutFood = 1, CombineTip = 1, CouponExchange = 1 }
local StoreFuncKey = {
    WthdrawnRepository = 1,
    PersonalWthdrawnRepository = 1,
    PutBackBarrow = 1,
    DepositRepository = 1,
    PersonalDepositRepository = 1,
    PutInBarrow = 1,
    HomeCompose = 1,
    HomeStoreIn = 1,
    HomeStoreOut = 1,
    PersonalArtifactIdentify = 1,
    PersonalArtifactPutIn = 1
}
local CombineFuncKey = { CombineTip = 1 }
local itemTypeUseMaxNumberMap = {
    [55] = 20,
    [553] = GameConfig.PersonalArtifact.AppraisalItemCountMax
}

function ItemTipComCell:UpdateTipFunc(config)
    if not config then
        config = _EmptyTable
    end
    if self.tips and 0 < #config then
        self.tips.gameObject:SetActive(false)
    end
    local funcDatas = ReusableTable.CreateArray()
    self.hasUseFunc = false
    self.hasStoreFunc = false
    self.hasCombineFunc = false
    self.hasCouponExchangeFunc = false
    self.funcConfig = config
    for i = 1, #config do
        local cfgid = config[i]
        local cfgdata = GameConfig.ItemFunction[cfgid]
        if cfgdata then
            local state = FunctionItemFunc.Me():CheckFuncState(cfgdata.type, self.data)
            if state == ItemFuncState.Active or state == ItemFuncState.Grey then
                if UseFuncKey[cfgdata.type] then
                    local sid = self.data and self.data.staticData.id
                    local useItemData = sid and Table_UseItem[sid]
                    if useItemData == nil
                        or useItemData.UseInterval == nil
                            and useItemData.UseEffect.type ~= "selectreward" then
                        self.hasUseFunc = true
                    end
                elseif StoreFuncKey[cfgdata.type] then
                    self.hasStoreFunc = true
                end
                if CombineFuncKey[cfgdata.type] then
                    self.hasCombineFunc = true
                end
                if cfgdata.type == "CouponExchange" then
                    self.hasCouponExchangeFunc = true
                end
                local _btnStyle = nil
                if state == ItemFuncState.Grey then
                    _btnStyle = ItemTipFuncCell.EBtnStyle.Grey
                else
                    _btnStyle = cfgdata.btnStyle or ItemTipFuncCell.EBtnStyle.Yellow
                end
                local data = {
                    itemData = self.data,
                    name = cfgdata.name,
                    type = cfgdata.type,
                    callback = FunctionItemFunc.Me():GetFuncById(cfgid),
                    callbackParam = self.data,
                    childFunction = cfgdata.childFunction,
                    childFunction_Tip = cfgdata.childFunction_Tip,
                    btnStyle = _btnStyle
                }
                table.insert(funcDatas, data)
            end
        end
    end
    self:UpdateTipButtons(funcDatas)
    ReusableTable.DestroyAndClearArray(funcDatas)
    local d = self.data
    if self.hasStoreFunc then
        local useMaxNumber = itemTypeUseMaxNumberMap[d.staticData.Type]
        self:UpdateCountChooseBord(useMaxNumber or d.staticData.MaxNum)
        self:SetChooseCount(d.num)
    else
        local couponMaxNum = self.hasCouponExchangeFunc and d.num or nil
        self:UpdateCountChooseBord(couponMaxNum, self.hasCombineFunc)
        self:SetChooseCount(1)
    end
    self.LockRoot:SetActive(false)
    self.LockDes.gameObject:SetActive(false)
end

function ItemTipComCell:UpdateCustomTipFunc(customCfg)
    if not customCfg then
        return
    end
    self.funcDatas = nil
    local needCountChoose, hasStoreFunc = nil

    local function insertData(cfg)
        self:AddTipFunc(cfg.name, cfg.callback, cfg.callbackParam, cfg.inactive, cfg.btnStyle)
        if cfg.needCountChoose then
            needCountChoose = true
        end
        if cfg.hasStoreFunc then
            hasStoreFunc = true
        end
    end

    if customCfg[1] then
        for i = 1, #customCfg do
            insertData(customCfg[i])
        end
    else
        insertData(customCfg)
    end
    local d = self.data
    self.hasUseFunc = needCountChoose or false
    self.hasStoreFunc = hasStoreFunc or false
    if needCountChoose or hasStoreFunc then
        local useMaxNumber = itemTypeUseMaxNumberMap[d.staticData.Type]
        self:UpdateCountChooseBord(useMaxNumber or customCfg.customCount or d.staticData.MaxNum)
        self:SetChooseCount(hasStoreFunc and d.num or 1)
    else
        self:UpdateCountChooseBord()
    end
end

function ItemTipComCell:UpdateTipButtons(funcDatas)
    self.funcDatas = funcDatas
    local n = #funcDatas
    self.hasFunc = 0 < n
    if not self.func then
        self:UpdateBgHeight()
        self:UpdateGuideIds()
        return
    end
    if self.hasFunc then
        local style = nil
        if n == 1 then
            style = self.func.style[1]
        elseif n == 2 then
            style = self.func.style[2]
        elseif 2 < n then
            style = self.func.style[3]
        end
        for i = 1, 3 do
            local obj = self.func.style[i].obj
            obj:SetActive(style == self.func.style[i])
        end
        for i = 1, #style.button do
            style.button[i]:SetData(funcDatas[i])
        end
    else
        for i = 1, 3 do
            self.func.style[i].obj:SetActive(false)
        end
    end
    self:UpdateBgHeight()
    self:UpdateGuideIds()
end

function ItemTipComCell:UpdateBgHeight()
    local height = 560
    if self.refreshTip_GO and self.refreshTip_GO.activeInHierarchy then
        height = height + 22
    end
    if self.hasFunc and self.bottomBtns and self.bottomBtns.activeSelf
        or self.tips and self.tips.gameObject.activeInHierarchy then
        height = height + 74
    end
    self.bg.height = height
end

function ItemTipComCell:SetDelTimeTip(isShow)
    if Slua.IsNull(self.bottomBtns) then
        return
    end
    if self.hasStoreFunc then
        return
    end
    self.bottomBtns:SetActive(true)
    if not Slua.IsNull(self.refreshTip_GO) then
        self.refreshTip_GO.gameObject:SetActive(false)
        TimeTickManager.Me():ClearTick(self, 1)
    end
    local data = self.data
    local cttime = nil
    if data then
        local useItemData = Table_UseItem[data.staticData.id]
        if not useItemData or not useItemData.UseInterval then
            cttime = data.deltime
        else
            local usedtime = data.usedtime or 0
            cttime = usedtime + useItemData.UseInterval
        end
    end
    if not isShow or not cttime or not (cttime * 1000 > ServerTime.CurServerTime()) then
        self.bottomBtns.transform.localPosition = LuaGeometry.GetTempVector3(0, -277, 0)
        if not Slua.IsNull(self.refreshTip_GO) then
            self.refreshTip_GO.gameObject:SetActive(false)
        end
        TimeTickManager.Me():ClearTick(self, 1)
        local existTimeType = self.data
            and self.data.staticData
            and self.data.staticData.ExistTimeType
        if existTimeType == 3 and data.deltime ~= nil and data.deltime ~= 0 then
            if not Slua.IsNull(self.refreshTip_GO) then
                self.refreshTip_GO.gameObject:SetActive(true)
            end
            self.bottomBtns:SetActive(false)
            self.refreshTip.text = ZhString.ItemTip_InvalidTip
        end
    else
        self.bottomBtns.transform.localPosition = LuaGeometry.GetTempVector3(0, -298, 0)
        if not Slua.IsNull(self.refreshTip_GO) then
            self.refreshTip_GO.gameObject:SetActive(true)
        end
        TimeTickManager.Me():CreateTick(0, 1000, self.UpdateDelTimeTip, self, 1)
    end
    self:UpdateBgHeight()
end

function ItemTipComCell:UpdateDelTimeTip()
    local data = self.data
    local tip = nil
    local cttime = 0
    if data then
        local useItemData = Table_UseItem[data.staticData.id]
        if not useItemData or not useItemData.UseInterval then
            cttime = data.deltime
        else
            cttime = data.usedtime + useItemData.UseInterval
            tip = ZhString.ItemTip_IntervalUseTip
        end
    end
    local existTimeType = self.data and self.data.staticData and self.data.staticData.ExistTimeType
    if existTimeType == 3 then
        tip = ZhString.ItemTip_InvalidRefreshTip
    end
    if tip == nil then
        tip = ZhString.ItemTip_DelRefreshTip
    end
    local deltaTime = cttime - ServerTime.CurServerTime() / 1000
    if deltaTime < 0 then
        self:SetDelTimeTip(false)
    elseif data.bagtype == BagProxy.BagType.Temp then
        local leftDay, leftHour, leftMin, leftSec = ClientTimeUtil.FormatTimeBySec(deltaTime)
        local leftTimeStr = string.format("%02d:%02d:%02d", leftDay * 24 + leftHour, leftMin,
            leftSec)
        self.refreshTip.text = string.format(tip, leftTimeStr)
    else
        local leftTimeTip = ""
        local leftDay, leftHour, leftMin, leftSec = ClientTimeUtil.FormatTimeBySec(deltaTime)
        if 86400 < deltaTime then
            leftTimeTip = string.format("%s%s%s%s", leftDay, ZhString.ItemTip_DelRefreshTip_Day,
                leftHour, ZhString.ItemTip_DelRefreshTip_Hour)
        elseif not (3600 < deltaTime) or not (deltaTime <= 86400) then
            if not (60 < deltaTime) or not (deltaTime <= 3600) then
                if deltaTime <= 60 then
                    leftTimeTip = string.format("%s%s", leftSec, ZhString.ItemTip_DelRefreshTip_Sec)
                end
            else
                leftTimeTip = string.format("%s%s%s%s", leftMin, ZhString.ItemTip_DelRefreshTip_Min,
                    leftSec, ZhString.ItemTip_DelRefreshTip_Sec)
            end
        else
            leftTimeTip = string.format("%s%s%s%s", leftHour, ZhString.ItemTip_DelRefreshTip_Hour,
                leftMin, ZhString.ItemTip_DelRefreshTip_Min)
        end
        self.refreshTip.text = string.format(tip, leftTimeTip)
    end
end

function ItemTipComCell:UpdateCountChooseBord(useMaxNumber, isCombine)
    if not self.countChooseBord or not self.data then
        return
    end
    if self.hasStoreFunc == true then
        self:ActiveCountChooseBord(true, useMaxNumber)
        return
    end
    if self.hasUseFunc == false and self.hasCombineFunc == false then
        self:ActiveCountChooseBord(false)
        return
    end
    if not useMaxNumber then
        local typeData = Table_ItemType[self.data.staticData.Type]
        useMaxNumber = typeData and typeData.UseNumber
        if not useMaxNumber then
            local useItemData = Table_UseItem[self.data.staticData.id]
            useMaxNumber = useItemData and useItemData.UseMultiple
        end
    end
    if not useMaxNumber and isCombine then
        self.countChooseIgnoreItemNumLimit = isCombine
        useMaxNumber = FunctionItemFunc._GetCombineMaxNum(self.data.staticData.id)
    end
    if not useMaxNumber or not (1 < useMaxNumber) then
        self:ActiveCountChooseBord(false)
    else
        self:ActiveCountChooseBord(true, useMaxNumber)
        self:UpdateCountChooseBordButton()
    end
end

function ItemTipComCell:UpdateNoneItemTipCountChooseBord(useMaxNumber)
    if not useMaxNumber or not (0 < useMaxNumber) then
        self:ActiveCountChooseBord(false)
    else
        self:ActiveCountChooseBord(true, useMaxNumber)
        self:UpdateCountChooseBordButton()
    end
end

function ItemTipComCell:AddTipFunc(funcname, callback, callbackParam, inactive, btnStyle)
    local data = {
        name = funcname,
        itemData = self.data,
        callback = callback,
        callbackParam = callbackParam,
        inactive = inactive,
        btnStyle = btnStyle
    }
    if self.funcDatas == nil then
        self.funcDatas = {}
    end
    table.insert(self.funcDatas, data)
    self:UpdateTipButtons(self.funcDatas)
end

local pixelDefaultOffset = { -11, 239 }

function ItemTipComCell:ShowSecendFunc(funcConfig, title, parent, widget, side, pixelOffset)
    if self.itemSecendFuncBord == nil then
        self.itemSecendFuncBord = ItemSecendFuncBord.new()
        if not side then
            side = NGUIUtil.AnchorSide.TopRight
        end
        if not pixelOffset then
            pixelOffset = pixelDefaultOffset
        end
        self.itemSecendFuncBord:OnCreate(parent, widget, side, pixelOffset)
        self.itemSecendFuncBord:AddEventListener(MouseEvent.MouseClick, self.ClickSecendFunc, self)
        self.itemSecendFuncBord:AddEventListener(ItemSecendFuncEvent.Close, self.CloseSecendBord,
            self)
    end
    self.itemSecendFuncBord:SetData(funcConfig, self.data)
    if title then
        self.itemSecendFuncBord:SetTitle(title)
    end
end

function ItemTipComCell:ClickSecendFunc(data)
    local tipfunc = FunctionItemFunc.Me():GetFunc(data.type)
    if tipfunc then
        tipfunc(self.data, self.chooseCount)
        self:PassEvent(ItemTipEvent.ClickTipFuncEvent)
    end
end

function ItemTipComCell:CloseSecendBord()
    if self.itemSecendFuncBord then
        self.itemSecendFuncBord:OnDestroy()
        self.itemSecendFuncBord = nil
    end
end

function ItemTipComCell:Exit()
    local funcStyle = self.func and self.func.style
    if funcStyle then
        local buttons = nil
        for i = 1, #funcStyle do
            buttons = funcStyle[i] and funcStyle[i].button
            if buttons then
                for j = 1, #buttons do
                    buttons[j]:OnCellDestroy()
                end
            end
        end
    end
    self:SetClickBgFunc(nil)
    ItemTipComCell.super.Exit(self)
    if self.func then
        TableUtility.TableClear(self.func)
    end
    self:SetDelTimeTip(false)
    self:CloseSecendBord()
end

function ItemTipComCell:OnFavoriteClick()
    if not self.data then
        LogUtility.Error("Cannot find item data while marking item as favorite.")
        return
    end
    local msgId = BagProxy.Instance:CheckIsFavorite(self.data) and 32001 or 32000
    if LocalSaveProxy.Instance:GetDontShowAgain(msgId) then
        self:NegateFavorite()
    else
        self:PassEvent(ItemTipEvent.ConfirmMsgShowing, true)
        MsgManager.DontAgainConfirmMsgByID(msgId,
            function()
                self:NegateFavorite()
                self:PassEvent(ItemTipEvent.ConfirmMsgShowing, false)
            end,
            function()
                self:PassEvent(ItemTipEvent.ConfirmMsgShowing, false)
            end)
    end
end

function ItemTipComCell:UpdateFavorite()
    if not self:CheckIfCanActiveFavoriteButton() then
        return
    end
    if not self.favoriteSp then
        return
    end
    self.favoriteSp.color = BagProxy.Instance:CheckIsFavorite(self.data)
        and ItemTipSpriteActivatedColor
        or ItemTipSpriteNormalColor
end

function ItemTipComCell:TrySetFavoriteButtonActive(isActive)
    if not self:CheckIfCanActiveFavoriteButton() then
        return
    end
    self.favoriteButton:SetActive(isActive and true or false)
end

function ItemTipComCell:CheckIfCanActiveFavoriteButton()
    if not self.favoriteButton then
        return false
    end
    if not self.data
        or self.data.isVirtualNokrDiamond
        or not self.data.staticData
        or self.data.staticData.Type == 65 then
        self.favoriteButton:SetActive(false)
        return false
    else
        return true
    end
end

function ItemTipComCell:NegateFavorite()
    if self.data then
        BagProxy.Instance:TryNegateFavoriteOfItem(self.data)
        return
    end
    LogUtility.Error("Cannot negate favorite of item while item data == nil!")
end

local MaxBattletime = GameConfig.Tutor.tutor_vip_max_battletime

function ItemTipComCell:HandleBattleTime(note)
    if not self.data then
        return
    end
    local count = self.chooseCount or 1
    if not note or not note.body or not BagProxy.Instance.callBattletime then
        return
    end
    do
        local data = note.body
        if not data.tutortime then
            return
        end
        if not (self.data:GetUseEffectTime() * count + data.tutortime > MaxBattletime)
            or not (data.tutortime < MaxBattletime) then
            FunctionItemFunc.DoUseItem(self.data, nil, count)
            BagProxy.Instance.callBattletime = false
        else
            MsgManager.ConfirmMsgByID(39012,
                function()
                    FunctionItemFunc.DoUseItem(self.data, nil, count)
                end,
                nil, nil)
            BagProxy.Instance.callBattletime = false
        end
    end
end

function ItemTipComCell:UpdateHelpInfoButton()
    if not self.helpInfoButton then
        return
    end
    do
        local itemId = self.data and self.data.staticData and self.data.staticData.id
        local isActive
        if itemId == nil then
            isActive = false
        else
            isActive = ItemTipBaseCell.ShowHelpInfoPredicate(itemId)
        end
        self.helpInfoButton:SetActive(isActive)
        if not self.typeLabel then
            return
        end
        local rightAnchor = self.typeLabel.rightAnchor
        rightAnchor.absolute = isActive and -40 or 0
    end
end

function ItemTipComCell:UpdateShowRateBtn()
    if not self.showRateBtn then
        return
    end
    do
        local itemId = self.data
        if not itemId then
            self.showRateBtn:SetActive(IsNOKRItemShowRate(itemId))
            return
        end
        itemId = self.data.staticData and self.data.staticData.id
        self.showRateBtn:SetActive(IsNOKRItemShowRate(itemId))
    end
end

function ItemTipComCell:SetClickBgFunc(func)
    self.funcClickBg = func
end

function ItemTipComCell:OnDestroy()
    ItemTipComCell.super.OnDestroy(self)
end

function ItemTipComCell:OnClickItem(cellCtl)
    local d = cellCtl.data
    if d then
        local sdata = { itemdata = d, ignoreBounds = { cellCtl.gameObject }, hideGetPath = true }
        self:ShowItemTip(sdata, cellCtl:GetBgSprite(), NGUIUtil.AnchorSide.Right, { -200, 0 })
    else
        self:ShowItemTip()
    end
end

function ItemTipComCell:TrySetCloseBtn(bool)
    if self.closeBtn then
        self.closeBtn:SetActive(bool)
    end
end

function ItemTipComCell:UpdateGiftDetailButton()
    if not self.giftDetailBtn then
        self:TryResetBtnGrid()
        return
    end
    do
        local itemType = self.data and self.data.staticData and self.data.staticData.Type
        local itemid = self.data and self.data.staticData and self.data.staticData.id
        local monthCardPickMonth = itemid
            and ItemUtil.GetMonthCardPickMonth(Table_UseItem[itemid]
                    and Table_UseItem[itemid].UseEffect,
                itemid)
        local giftDetailBtn = self.giftDetailBtn
        local SetActive = giftDetailBtn.SetActive
        local ok
        if itemType ~= 30 or monthCardPickMonth or self.cardPreviewBtn.gameObject.activeSelf then
            ok = false
        else
            ok = not GameConfig.SystemForbid.GiftDetail
        end
        SetActive(giftDetailBtn, ok)
        self:TryResetBtnGrid()
    end
end
