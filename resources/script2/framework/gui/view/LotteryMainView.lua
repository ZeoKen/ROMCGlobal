-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/LotteryMainView.txt

autoImport("LotteryMixed")
autoImport("LotteryMagic")
autoImport("LotterySpaceTime")
autoImport("LotteryCardNew")
autoImport("LotteryCard")
autoImport("LotteryHeadwear")
autoImport("LotteryDailyRewardBord")
autoImport("LotteryModel")
autoImport("LotteryPrayMulti")
autoImport("LotteryPray")
autoImport("LotteryRecoverCombineCell")
autoImport("LotteryRecoverReadyCell")
autoImport("UIAutoScrollCtrl")
local _Ten = 10
local _Eleven = 11
local _FreeCostStr = "0"
local _AEDiscountCoinTypeCoin = AELotteryDiscountData.CoinType.Coin
local _AEDiscountCoinTypeTicket = AELotteryDiscountData.CoinType.Ticket
local serverItems = {}
local _PictureMgr, _LotteryProxy, _FunctionLottery = nil
local _SetLocalPositionGO = LuaGameObject.SetLocalPositionGO
local bgTextureName = "mall_twistedegg_bg_bottom"
local _ArrayClear = TableUtility.ArrayClear
local SkipStatus = {
    noSkip = {
        color = Color(0.5529411764705883, 0.49411764705882355, 0.3803921568627451, 1),
        sprite = "mall_twistedegg_bg_10"
    },
    skip = { color = ColorUtil.NGUIWhite, sprite = "mall_twistedegg_bg_04" }
}
local extraBonusProgressGridMap = {
    [3] = {
        cellHeight = 130,
        sliderHeight = 380,
        progressNode = { 0.177, 0.583, 1 },
        progressGridLocalYPos = 170
    },
    [4] = {
        cellHeight = 130,
        sliderHeight = 475,
        progressNode = { 0.138, 0.423, 0.72, 1 },
        progressGridLocalYPos = 170
    },
    [5] = {
        cellHeight = 130,
        sliderHeight = 590,
        progressNode = { 0.136, 0.349, 0.569, 0.783, 1 },
        progressGridLocalYPos = 170
    },
    [6] = {
        cellHeight = 130,
        sliderHeight = 736,
        progressNode = { 0.136, 0.32, 0.5, 0.67, 0.87, 1 },
        progressGridLocalYPos = 170
    },
    [7] = {
        cellHeight = 130,
        sliderHeight = 860,
        progressNode = { 0.1, 0.25, 0.42, 0.56, 0.72, 0.88, 1 },
        progressGridLocalYPos = 170
    }
}
local spaceTimeExtraBonusConfig = {
    cellHeight = 125,
    sliderHeight = 435,
    progressNode = { 0, 0.269, 0.57, 1 },
    progressGridLocalYPos = 235
}

local function _ReUniteCellData(datas, perRowNum)
    local newData = {}
    if datas == nil or not (0 < #datas) then
        return newData
    end
    for i = 1, #datas do
        local i1 = math.floor((i - 1) / perRowNum) + 1
        local i2 = math.floor((i - 1) % perRowNum) + 1
        newData[i1] = newData[i1] or {}
        if datas[i] == nil then
            newData[i1][i2] = nil
        else
            newData[i1][i2] = datas[i]
        end
    end
    return newData
end

local function LoadCellPfb(cName, obj)
    local pfb = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UICell(cName))
    if nil == pfb then
        error("can not find pfb" .. cName)
    end
    pfb.transform:SetParent(obj.transform, false)
    pfb.transform.localPosition = LuaGeometry.Const_V3_zero
    return pfb
end

local _RedTip_LOTTERY_ACTIVITY = SceneTip_pb.EREDSYS_LOTTERY_ACTIVITY
local _TicketPackageCheck = GameConfig.PackageMaterialCheck.quench
LotteryMainView = class("LotteryMainView", ContainerView)
LotteryMainView.ViewType = UIViewType.BuildingLayer

function LotteryMainView:IsRecoverType()
    if self.lotteryType then
        return LotteryProxy.IsRecoverType(self.lotteryType)
    else
        return
    end
end

function LotteryMainView:LoadTexture()
    _PictureMgr:SetUI(bgTextureName, self.bgTexture)
end

function LotteryMainView:UnloadTexture()
    _PictureMgr:UnLoadUI(bgTextureName, self.bgTexture)
    self:unLoadLotteryTexture()
end

function LotteryMainView:loadLotteryTexture()
    if self.lotteryTextureName then
        _PictureMgr:SetUI(self.lotteryTextureName, self.lottery2DTexture)
    end
end

function LotteryMainView:unLoadLotteryTexture()
    if self.lotteryTextureName then
        _PictureMgr:UnLoadUI(self.lotteryTextureName, self.lottery2DTexture)
    end
end

function LotteryMainView:OnEnter()
    self:LoadTexture()
    LotteryMainView.super.OnEnter(self)
    _LotteryProxy:CallQueryLotteryInfo(self.lotteryType)
    _LotteryProxy:SetIsOpenView(true)
    self:QueryLotteryExtraBonus()
    self:sendNotification(LotteryEvent.LotteryViewEnter)
    self.curSubView:Show()
    self:UpdateHelpBtn()
    self:UpdateSkip()
    self.toRecoverBtn:SetActive(self:IsRecoverType() and not self.isShowRecover)
    CameraFilterProxy.Instance:Pause()
end

function LotteryMainView:OnShow()
    Game.Myself:UpdateEpNodeDisplay(true)
end

function LotteryMainView:OnExit()
    CameraFilterProxy.Instance:Resume()
    self:UnloadTexture()
    LotteryProxy.Instance:SetIsOpenView(false)
    self.recoverHelper:Destroy()
    LotteryMainView.super.OnExit(self)
    TimeLimitShopProxy.Instance:viewPopUp()
    self:ClearLT()
    self:clearSkipTick()
    self.buyCell:Exit()
    _ArrayClear(serverItems)
    _ArrayClear(self.recoverSelectItemIDs)
    self.dailyRewardBord:DestroyEff()
    self:DestroyVipLabCtl()
    TimeTickManager.Me():ClearTick(self)
    self.tick = nil
    self.effectAnimationStart = nil
end

function LotteryMainView:SetBuyItemCell(cell)
    local shopItemData = cell.data
    if not shopItemData then
        return
    end
    do
        local id = shopItemData.id
        HappyShopProxy.Instance:SetSelectId(id)
        local itemType = shopItemData.itemtype
        if not itemType or itemType == 2 then
            self.buyCell.gameObject:SetActive(false)
        else
            self.buyCell:SetData(shopItemData)
            self.buyCell.gameObject:SetActive(true);
            ((TipsView.Me())):HideCurrent()
        end
    end
end

function LotteryMainView:Init()
    _PictureMgr = PictureManager.Instance
    _LotteryProxy = LotteryProxy.Instance
    _FunctionLottery = FunctionLottery.Me()
    self.recoverSelectItemIDs = {}
    self.readyRecoverSelect = {}
    self.tipData = { funcConfig = {} }
    self.cardPrayCtl = {}
    self:FindObjs()
    self:InitLotteryType()
    self:InitMoney()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

local LOTTERY_SUBVIEW_CONFIG = {
    {
        checkFunc = LotteryProxy.IsMixLottery,
        viewKey = "mixLottery",
        viewName = "LotteryMixed",
        viewClass = LotteryMixed
    },
    {
        checkFunc = LotteryProxy.IsMagicLottery,
        viewKey = "magicLottery",
        viewName = "LotteryMagic",
        viewClass = LotteryMagic
    },
    {
        checkFunc = LotteryProxy.IsNewCardLottery,
        viewKey = "cardLottery",
        viewName = "LotteryCardNew",
        viewClass = LotteryCardNew
    },
    {
        checkFunc = LotteryProxy.IsOldCardLottery,
        viewKey = "oldCardLottery",
        viewName = "LotteryCard",
        viewClass = LotteryCard
    },
    {
        checkFunc = LotteryProxy.IsHeadLottery,
        viewKey = "headwearLottery",
        viewName = "LotteryHeadwear",
        viewClass = LotteryHeadwear
    },
    {
        checkFunc = LotteryProxy.IsSpaceTimeLottery,
        viewKey = "spaceTimeLottery",
        viewName = "LotterySpaceTime",
        viewClass = LotterySpaceTime
    }
}

function LotteryMainView:SetLotterySubView()
    if not self.lotteryType then
        return
    end
    for _, config in ipairs(LOTTERY_SUBVIEW_CONFIG) do
        if config.checkFunc(self.lotteryType) then
            if not self[config.viewKey] then
                self[config.viewKey] = self:AddSubView(config.viewName, config.viewClass)
            end
            self.curSubView = self[config.viewKey]
            break
        end
    end
    self.skipType = LotteryProxy.Instance:GetSkipType(self.lotteryType)
end

function LotteryMainView:InitLotteryType()
    local t = self.viewdata and self.viewdata.viewdata and self.viewdata.viewdata.lotteryType
    if t then
        helplog("-------------------------------------LotteryMainView:InitLotteryType t : ", t)
        self:SetLotteryType(t)
        _LotteryProxy:SetCurNewLottery(t)
        self.tick = TimeTickManager.Me():CreateTick(0, 1000, self.OnTick, self)
        self.modelCtl = self:AddSubView("LotteryModel", LotteryModel, t)
        self:UpdateInfo()
        self:ResetModelTexture()
        self:SetLotterySubView()
        return
    end
    redlog("未指定新版扭蛋机扭蛋类型")
end

local _Hour = 259200

function LotteryMainView:OnTick()
    if not self.activityData then
        return
    end
    if not self.activityData:CheckTimeValid() then
        TimeTickManager.Me():ClearTick(self)
        self.tick = nil
        MsgManager.ShowMsgByID(41346)
        self:CloseSelf()
        return
    end
    if not LotteryProxy.IsCardLottery(self.lotteryType) then
        return
    end
    local _, endTime = LotteryProxy.Instance:GetUpDuration(self.lotteryType)
    if not endTime then
        return
    end
    if not self.debug then
        self.debug = true
    end
    local time = endTime - ServerTime.CurServerTime() / 1000
    if time < _Hour then
        local hour, min, sec = ClientTimeUtil.GetHourMinSec(time)
        self.CardPrayCDTimeLab.text = string.format(ZhString.Lottery_Pray_CD, hour, min, sec)
    else
        self.CardPrayCDTimeLab.text = ""
    end
end

function LotteryMainView:SetLotteryType(t)
    self.lotteryType = t
    self.dailyRewardBord:UpdateByLotteryType(t)
    self:UpdateLotteryPray()
    self:UpdateFreeInfo()
end

function LotteryMainView:UpdateSkip()
    local skip = self:getSkip()
    local skipconfig = skip and SkipStatus.skip or SkipStatus.noSkip
    self.skipBtn.spriteName = skipconfig.sprite
    self.skipBtnSp.color = skipconfig.color
    self.skipValue = skip
end

function LotteryMainView:FindObjs()
    self.colliderMaskObj = self:FindGO("ColliderMaskObj")
    self.colliderMaskObj:SetActive(false)
    self.helpBtn = self:FindGO("LotteryHelpButton")
    self.bgTexture = self:FindComponent("BgTexture", UITexture)
    self.cardBgMask = self:FindGO("Mask", self.bgTexture.gameObject)
    self.successEffectContainer = self:FindGO("SuccessEffectContainer")
    self.lotteryInfoRoot = self:FindGO("LotteryInfoRoot")
    self.skipBtn = self:FindComponent("SkipBtn", UISprite, self.lotteryInfoRoot)
    self.skipBtnSp = self:FindComponent("Sprite", UISprite, self.skipBtn.gameObject)
    self.skipedLab = self:FindComponent("SkipedLab", UILabel, self.skipBtn.gameObject)
    self.skipedLab.alpha = 0
    self.lottery2DTexture = self:FindComponent("Lottery2DTexture", UITexture, self.lotteryInfoRoot)
    self.lotteryName = self:FindComponent("LotteryName", UILabel, self.lotteryInfoRoot)
    self.lotteryTime = self:FindComponent("LotteryTime", UILabel, self.lotteryInfoRoot)
    self.toggleGird = self:FindComponent("ToggleGrid", UIGrid, self.lotteryInfoRoot)
    self.lotteryAD = self:FindComponent("LotteryAD", UILabel, self.lotteryInfoRoot)
    self.adScroll = self:FindComponent("ADPanel", UIScrollView)
    self.adScrollCtrl = UIAutoScrollCtrl.new(self.adScroll, self.lotteryAD)
    self.oneToggle = self:FindComponent("LotteryOneToggle", UISprite, self.toggleGird.gameObject)
    self.oneToggleSp = self:FindGO("Sp", self.oneToggle.gameObject)
    self.isOneTime = true
    self:AddClickEvent(self.oneToggle.gameObject,
        function()
            if self.isOneTime then
                return
            end
            self.isOneTime = true
            self:UpdateLimit()
            self:UpdateCost()
            self:UpdateTicketCost()
            self:Show(self.oneToggleSp)
            self:Hide(self.tenToggleSp)
        end)
    self.oneToggleDesc = self:FindComponent("OneToggleDesc", UILabel, self.oneToggle.gameObject)
    self.oneToggleDesc.text = ZhString.Lottery_One
    self.tenToggle = self:FindComponent("LotteryTenToggle", UISprite, self.toggleGird.gameObject)
    self.tenToggleSp = self:FindGO("Sp", self.tenToggle.gameObject)
    self:Hide(self.tenToggleSp)
    self:AddClickEvent(self.tenToggle.gameObject,
        function()
            if not BranchMgr.IsJapan() then
                self.isOneTime = not self.isOneTime
                self.tenToggleSp:SetActive(not self.isOneTime)
                self:UpdateLimit()
                self:UpdateCost()
                self:UpdateTicketCost()
                return
            end
            if self.isOneTime then
                self.isOneTime = false
                self:Hide(self.oneToggleSp)
                self:Show(self.tenToggleSp)
                self:UpdateLimit()
                self:UpdateCost()
                self:UpdateTicketCost()
                return
            else
                return
            end
        end)
    self.tenToggleDesc = self:FindComponent("TenToggleDesc", UILabel, self.tenToggle.gameObject)
    self.tenToggleDesc.text = ZhString.Lottery_Ten
    self.btnGrid = self:FindComponent("BtnGrid", UIGrid, self.lotteryInfoRoot)
    self.lotteryBtn = self:FindGO("LotteryBtn", self.btnGrid.gameObject)
    self.lotteryBtn_Icon = self:FindComponent("LotteryIcon", UISprite, self.lotteryBtn)
    self.lotteryCost = self:FindComponent("Cost", UILabel, self.lotteryBtn)
    self.freeTip = self:FindComponent("FreeTip", UISprite, self.lotteryBtn)
    self.lotterySaleIcon = self:FindGO("saleIcon", self.lotteryBtn)
    self.lotterySaleIcon:SetActive(false)
    self.freeCntLab = self:FindComponent("VIPFreeCnt", UILabel, self.lotteryBtn)
    self.vipSp = self:FindGO("VipSp", self.lotteryBtn)
    self:Hide(self.vipSp)
    self.lotteryDiscountLab = self:FindComponent("LotteryDiscount", UILabel, self.lotteryBtn)
    self.lotteryLimit = self:FindComponent("LotteryLimitedLab", UILabel)
    self.lotteryLimitBg = self:FindGO("Bg1", self.lotteryLimit.gameObject):GetComponent(UISprite)
    self.ticketBtn = self:FindGO("TicketBtn", self.btnGrid.gameObject)
    self.ticketBtn_Icon = self:FindComponent("TicketIcon", UISprite, self.ticketBtn)
    self.ticketCost = self:FindComponent("Cost", UILabel, self.ticketBtn)
    self.ticketDiscountLab = self:FindComponent("TicketDiscount", UILabel, self.ticketBtn)
    self.ticketLimitLab = self:FindComponent("TicketLimit", UILabel, self.ticketBtn)
    self.changeLotteryRoot = self:FindGO("ChangeLotteryRoot", self.lotteryInfoRoot)
    self:Show(self.changeLotteryRoot)
    self.preLotteryBtn = self:FindGO("PreBtn", self.changeLotteryRoot)
    self.nextLotteryBtn = self:FindGO("NextBtn", self.changeLotteryRoot)
    self.nextLotteryName = self:FindComponent("NextLotteryName", UILabel, self.changeLotteryRoot)
    self.previousLotteryName = self:FindComponent("PreviousLotteryName", UILabel,
        self.changeLotteryRoot)
    self.recoverRoot = self:FindGO("RecoverRoot")
    self.toRecoverBtn = self:FindGO("ToRecoverBtn")
    self.toRecoverBtnLab = self:FindComponent("Lab", UILabel, self.toRecoverBtn)
    self.toRecoverBtnLab.text = ZhString.Lottery_Recover
    self.recoverReturnBtn = self:FindGO("RecoverReturnBtn", self.recoverRoot)
    self.recoverEmpty = self:FindGO("RecoverEmpty", self.recoverRoot)
    local recoverEmptyLab = self:FindComponent("EmptyLabel", UILabel, self.recoverEmpty)
    recoverEmptyLab.text = ZhString.Lottery_RecoverEmptyLab
    self.recoverDesc = self:FindComponent("RecoverDesc", UILabel, self.recoverRoot)
    self.recoverRichLabel = SpriteLabel.new(self:FindGO("RecoverTotalLabel"), nil, nil, nil, true)
    self.recoverBtn = self:FindComponent("RecoverBtn", UIMultiSprite, self.recoverRoot)
    self.recoverLabel = self:FindComponent("RecoverLabel", UILabel, self.recoverBtn.gameObject)
    self.recoverLabel.text = ZhString.UniqueConfirmView_Confirm
    self.recoverTipDesc = self:FindComponent("RecoverTipDesc", UILabel, self.recoverRoot)
    self.recoverTipDesc.text = ZhString.Lottery_RecoverTipDesc
    local container = self:FindGO("RecoverContainer", self.recoverRoot)
    local wrapConfig = {}
    wrapConfig.wrapObj = container
    wrapConfig.pfbNum = 3
    wrapConfig.cellName = "LotteryRecoverCombineCell"
    wrapConfig.control = LotteryRecoverCombineCell
    self.recoverHelper = WrapCellHelper.new(wrapConfig)
    self.recoverHelper:AddEventListener(MouseEvent.MouseClick, self.ClickPlusRecover, self)
    local readyContainer = self:FindGO("ReadyContainer", self.recoverRoot)
    self.readyRecoverHelper = WrapListCtrl.new(readyContainer, LotteryRecoverReadyCell,
        "LotteryRecoverReadyCell", 2, 1)
    self.readyRecoverHelper:AddEventListener(LotteryEvent.Select, self.ClickMinusRecover, self)
    self:ShowRecover(false)
    self.extraBonusRoot = self:FindGO("ExtraBonusRoot")
    if self.extraBonusRoot then
        self.bonusTitle = self:FindComponent("bonusTitle", UILabel, self.extraBonusRoot)
        self.bonusTitle.text = ZhString.Lottery_Bonus
        self.progressSlider = self:FindComponent("ProgressSlider", UISlider, self.extraBonusRoot)
        self.progressSliderSp = self:FindComponent("ProgressSlider", UISprite, self.extraBonusRoot)
        self.progressBackground = self:FindComponent("ProgressBackground", UISprite,
            self.progressSlider.gameObject)
        self.progressGrid = self:FindComponent("progressGrid", UIGrid, self.extraBonusRoot)
        self.progressScrollView = self:FindComponent("ProgressScrollView", UIScrollView,
            self.extraBonusRoot)
        self.centerOnChild = self:FindComponent("ProgressScrollView", MyUICenterOnChild,
            self.extraBonusRoot)
    end
    self.rewardTip = self:FindGO("RewardTip")
    if self.rewardTip then
        self.rewardTipLabel = self:FindComponent("TipLabel", UILabel, self.rewardTip)
        self.rewardTipGrid = self:FindComponent("RewardGrid", UIGrid, self.rewardTip)
    end
    self.rewardDetailBoard = self:FindGO("RewardDetailBoard")
    if self.rewardDetailBoard then
        self.rewardDetailGrid = self:FindComponent("RewardDetailGrid", UIGrid,
            self.rewardDetailBoard)
        self.rewardDetailBgCollider = self:FindGO("BgCollider", self.rewardDetailBoard)
        self.rewardDetailConfirmBtn = self:FindGO("RewardDetailConfirmBtn", self.rewardDetailBoard)
        self.rewardDetailFakeConfirmBtn = self:FindGO("RewardDetailFakeConfirmBtn",
            self.rewardDetailBoard)
        self.rewardDetailFakeConfirmLabel = self:FindComponent("Label", UILabel,
            self.rewardDetailFakeConfirmBtn)
        self.rewardDetailCancelBtn = self:FindGO("RewardDetailCancelBtn", self.rewardDetailBoard)
    end
    local happyShopRoot = self:FindGO("HappyShopRoot")
    local go = LoadCellPfb("HappyShopBuyItemCell", happyShopRoot)
    self.buyCell = HappyShopBuyItemCell.new(go)
    self.buyCell.gameObject:SetActive(false)
    local extrahelp = self:FindGO("ExtraHelpButton")
    self:AddClickEvent(extrahelp,
        function()
            local extraHelpid = GameConfig.Lottery.activity[self.lotteryType].extraHelpID
            if extraHelpid then
                TipsView.Me():ShowGeneralHelpByHelpId(extraHelpid)
                return
            end
            redlog("GameConfig.Lottery.activity 未配置扭蛋额外奖励HelpID，扭蛋类型： ",
                self.lotteryType)
            if LotteryProxy.IsMagicLottery(self.lotteryType) then
                extraHelpid = 35021
            elseif LotteryProxy.IsHeadLottery(self.lotteryType) then
                extraHelpid = 35211
            end
            TipsView.Me():ShowGeneralHelpByHelpId(extraHelpid)
        end)
    self.dailyRewardRoot = self:FindGO("DailyRewardRoot")
    self.dailyRewardBord = LotteryDailyRewardBord.new(self.dailyRewardRoot)
    self.tipAnchor = self:FindComponent("TipAnchor", UIWidget)
    self.currentLotteryNew = self:FindGO("CurrentLotteryNew")
    self.currentLottery_TweenAlpha = self.currentLotteryNew:GetComponent(TweenAlpha)
    if self.currentLottery_TweenAlpha then
        self.currentLottery_TweenAlpha.enabled = false
    end
    self.nextLotteryNew = self:FindGO("NextLotteryNew")
    self.preLotteryNew = self:FindGO("PreLotteryNew")
    self.vipRoot = self:FindGO("VIP_Root")
end

function LotteryMainView:InitVIP(vip_freeCnt)
    if self.vipInited then
        return
    end
    self.vipInited = true
    self.vipLab = self:FindComponent("VIPLab", UILabel, self.vipRoot)
    self.vipLab.text = ZhString.Lottery_MonthlyVIP
    self.vipScroll = self:FindComponent("LabelPanel", UIScrollView)
    self.viplabelCtrl = UIAutoScrollCtrl.new(self.vipScroll, self.vipLab, 2, 40)
    self:AddClickEvent(self.vipLab.gameObject,
        function()
            FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TCard)
        end)
    self.vipDescLab = self:FindComponent("VIPDescLab", UILabel, self.vipRoot)
    self.vipDescLab.text = ZhString.Lottery_MonthlyVIP_FreeCnt
    local freeCnt = self:FindGO("FreeCnt")
    self.vipFreeTotalCnt = self:FindComponent("Lab", UILabel, freeCnt)
    self.vipFreeTotalCnt.text = "+" .. tostring(vip_freeCnt)
end

function LotteryMainView:StartAutoVipLabScrollView()
    if self.viplabelCtrl then
        self.viplabelCtrl:Start(true, true)
    end
end

function LotteryMainView:StopAutoVipLabScrollView()
    if self.viplabelCtrl then
        self.viplabelCtrl:Stop(true)
    end
end

function LotteryMainView:DestroyVipLabCtl()
    if self.viplabelCtrl then
        self.viplabelCtrl:Destroy()
    end
end

function LotteryMainView:UpdateFreeInfo()
    local hasFreeCnt, dailyFreeCnt = LotteryProxy.Instance:HasFreeCnt(self.lotteryType)
    local total, used = LotteryProxy.Instance:GetVipFreeCnt(self.lotteryType)
    local costFreeCnt = LotteryProxy.Instance:GetConfigVipFreeCnt(self.lotteryType)
    self.hasLeftVipFreeCnt = LotteryProxy.Instance:HasVipFreeCnt(self.lotteryType)
    if nil == costFreeCnt then
        self:Hide(self.vipRoot)
        self:StopAutoVipLabScrollView()
    else
        self:InitVIP(costFreeCnt)
        self:Show(self.vipRoot)
        self:StartAutoVipLabScrollView()
    end
    if hasFreeCnt then
        self:Show(self.freeCntLab)
        self:Hide(self.lotteryCost)
        self:Hide(self.lotteryBtn_Icon)
        self:Hide(self.vipSp)
        self.freeCntLab.text = string.format(ZhString.Lottery_MonthlyVIP_FreeCnt_Format, 0,
            dailyFreeCnt)
        UIUtil.CenterLabelLine(self.freeCntLab)
        LuaGameObject.SetLocalPositionGO(self.freeCntLab.gameObject, 0, 2, 0)
        self.freeCntLab.width = 190
    elseif self.hasLeftVipFreeCnt then
        self:Show(self.freeCntLab)
        self:Hide(self.lotteryBtn_Icon)
        self:Hide(self.lotteryCost)
        self:Show(self.vipSp)
        self.freeCntLab.text = string.format(ZhString.Lottery_MonthlyVIP_FreeCnt_Format, used, total)
        self.freeCntLab.pivot = UIWidget.Pivot.Left
        LuaGameObject.SetLocalPositionGO(self.freeCntLab.gameObject, -40, 2, 0)
        self.freeCntLab.width = 145
    else
        self:Hide(self.freeCntLab)
        self:Show(self.lotteryBtn_Icon)
        self:Show(self.lotteryCost)
        self:Hide(self.vipSp)
    end
end

function LotteryMainView:InitCardPray()
    if self.cardPrayInited then
        return
    end
    self.cardPrayInited = true
    self.cardPrayRoot = self:FindGO("CardPrayRoot")
    self.pray_cardContainer = self:FindGO("PrayCardContainer")
    self.curPrayCard = self:FindComponent("CurPrayCard", UISprite)
    self.CardPrayCDTimeLab = self:FindComponent("CardPrayCDTimeLab", UILabel, self.cardPrayRoot)
    self.cardPrayBtn = self:FindComponent("CardPrayBtn", UISprite, self.cardPrayRoot)
    self.cardPrayColider = self.cardPrayBtn.gameObject:GetComponent(BoxCollider)
    self:AddClickEvent(self.cardPrayBtn.gameObject,
        function()
            if self.effectAnimationStart then
                return
            end
            self:OpenLotteryPray()
        end)
    self.cardPrayBtnLab = self:FindComponent("Label", UILabel, self.cardPrayBtn.gameObject)
    self.cardPrayBord = self:FindGO("CardPrayBord", self.cardPrayRoot)
    self.effectContainer = self:FindGO("EffectContainer", self.cardPrayRoot)
    self:Hide(self.cardPrayRoot)
end

function LotteryMainView:UpdateLotteryPray()
    local open = LotteryProxy.Instance:CheckCardLotteryPrayOpen(self.lotteryType)
    self:InitCardPray()
    if open then
        self:Show(self.cardPrayRoot)
        local card_id, cur, max, data = LotteryProxy.Instance:GetPrayInfo(self.lotteryType)
        if 0 == card_id then
            self:Hide(self.effectContainer)
            if self.pray_card then
                self:Hide(self.pray_card)
            end
            LuaGameObject.SetLocalPositionGO(self.cardPrayBtn.gameObject, -460, -310, 0)
            LuaGameObject.SetLocalPositionGO(self.CardPrayCDTimeLab.gameObject, -460, -260, 0)
            self.cardPrayBtn.spriteName = "new-com_btn_c"
            self.cardPrayBtnLab.text = ZhString.Lottery_Pray
            self.cardPrayBtnLab.effectColor = LuaGeometry.GetTempVector4(0.7686274509803922,
                0.5254901960784314, 0, 1)
        else
            if not self.pray_card then
                self.pray_card = ItemCell.new(self.pray_cardContainer)
            end
            self:Show(self.pray_card)
            self.pray_card:SetData(data)
            if max <= cur then
                if not self.cardPrayEffect then
                    self.cardPrayEffect = self:PlayUIEffect(EffectMap.UI.LotteryPray,
                        self.effectContainer)
                end
                self:Show(self.effectContainer)
            elseif nil ~= self.cardPrayEffect then
                self:Hide(self.effectContainer)
            end
            LuaGameObject.SetLocalPositionGO(self.cardPrayBtn.gameObject, -402, -310, 0)
            LuaGameObject.SetLocalPositionGO(self.CardPrayCDTimeLab.gameObject, -406, -260, 0)
            self.cardPrayBtn.spriteName = "new-com_btn_a"
            local cardPrayData = _LotteryProxy:GetCardPrayData(self.lotteryType)
            local leftPrayCount = cardPrayData:GetLeftPrayCount() or -1
            if leftPrayCount == 0 then
                self.cardPrayBtnLab.text = ZhString.Lottery_Pray_NoLeftPrayCount
            else
                self.cardPrayBtnLab.text = string.format(ZhString.Lottery_Pray_Progress, cur, max)
            end
            self.cardPrayBtnLab.effectColor = LuaGeometry.GetTempColor(0.27058823529411763,
                0.37254901960784315, 0.6823529411764706)
        end
    else
        self:Hide(self.cardPrayRoot)
    end
    local class = self:GetLotteryPrayCtrlClass()
    if self.cardPrayCtl[class] then
        self.cardPrayCtl[class]:HandleUpdateLotteryPray()
    end
    if self.curSubView and self.curSubView.UpdateLotteryPray then
        self.curSubView:UpdateLotteryPray()
    end
end

function LotteryMainView:GetLotteryPrayCtrlClass()
    local cardUpData = _LotteryProxy:GetCardUpData(self.lotteryType)
    local class = cardUpData
        and 3 < #cardUpData
        and not GameConfig.SystemForbid.MultiPrayLottery
        and LotteryPrayMulti
        or LotteryPray
    return class
end

function LotteryMainView:OpenLotteryPray()
    local class = self:GetLotteryPrayCtrlClass()
    if not self.cardPrayCtl[class] then
        self.cardPrayCtl[class] = class.new(self.cardPrayBord)
    end
    self.cardPrayCtl[class]:UpdateByLotteryType(self.lotteryType)
end

function LotteryMainView:UpdateNewTip(lottery_type, obj)
    local isNew = RedTipProxy.Instance:IsNew(_RedTip_LOTTERY_ACTIVITY, lottery_type)
    obj:SetActive(isNew)
end

function LotteryMainView:UpdateFreeRedTip()
    local isNew = RedTipProxy.Instance:IsNew(SceneTip_pb.EREDSYS_LOTTERY_FREE, self.lotteryType)
    self.freeTip.enabled = isNew
end

function LotteryMainView:OnServerUpdateRedTip()
    self:UpdateFreeRedTip()
    self:UpdateNewTip(self.lotteryType, self.currentLotteryNew)
end

function LotteryMainView:ResetModelTexture()
    self.modelLoadSuccess = self.modelCtl:NeedShowModel()
    self.bgTexture.enabled = not self.modelLoadSuccess
    self.lottery2DTexture.gameObject:SetActive(not self.modelLoadSuccess)
end

function LotteryMainView:UpdateHelpBtn()
    if self.curSubView and self.curSubView.UpdateHelpBtn then
        self.curSubView:UpdateHelpBtn()
    end
end

function LotteryMainView:HandleItemUpdate()
    if self.curSubView and self.curSubView.HandleItemUpdate then
        self.curSubView:HandleItemUpdate()
    end
end

function LotteryMainView:ActiveHelpBtn(var)
    self.helpBtn:SetActive(var)
end

function LotteryMainView:TenToggleEnabled()
    local result
    if self.tenToggle.gameObject.activeSelf ~= true or self.isOneTime then
        result = false
    else
        result = LotteryProxy.Instance:CheckTenLottery(self.lotteryType)
    end
    return result
end

function LotteryMainView:ClickDressID(dressID)
    local partIndex = ItemUtil.getItemRolePartIndex(dressID)
    if 0 == partIndex then
        return
    end
    if Asset_Role.PartIndex.Body ~= partIndex then
        self.modelCtl:UpdateModel(partIndex, dressID)
        return
    end
    do
        local myRace = MyselfProxy.Instance:GetMyRace()
        local equipData = Table_Equip[dressID]
        dressID = equipData.Body[myRace]
        if dressID or not equipData.Body.female or not equipData.Body.male then
            self.modelCtl:UpdateModel(partIndex, dressID)
            return
        end
        local mySex = MyselfProxy.Instance:GetMySex()
        if mySex == 1 then
            local male = equipData.Body.male[myRace]
            dressID = male or equipData.Body.female[myRace]
        else
            dressID = equipData.Body.female[myRace]
        end
        self.modelCtl:UpdateModel(partIndex, dressID)
    end
end

function LotteryMainView:ClickCell(cell)
    local itemData = cell.data:GetItemData()
    local dressID = itemData.staticData.id
    self:ClickDressID(dressID)
end

function LotteryMainView:ShowModel()
    if self.modelCtl then
        self.modelCtl:ShowModel()
    end
end

function LotteryMainView:UpdateNextPrevLotteryName()
    local nextActData = _LotteryProxy:GetNextLottery(true)
    local preActData = _LotteryProxy:GetNextLottery(false)
    if nextActData then
        self.nextLotteryName.text = nextActData.name
        self:UpdateNewTip(nextActData.lotteryType, self.nextLotteryNew)
    else
        self.nextLotteryName.text = ""
    end
    if preActData then
        self.previousLotteryName.text = preActData.name
        self:UpdateNewTip(preActData.lotteryType, self.preLotteryNew)
    else
        self.previousLotteryName.text = ""
    end
end

function LotteryMainView:UpdateInfo()
    self.activityData = LotteryProxy.Instance:GetActivityLotteryData()
    if not self.activityData then
        return
    end
    self.lotteryName.text = self.activityData.name
    self.lotteryTextureName = self.activityData.texture
    local cur_lotteryType = self.activityData.lotteryType
    if self.cardBgMask then
        self.cardBgMask:SetActive(LotteryProxy.IsCardLottery(cur_lotteryType))
    end
    self:UpdateNewTip(cur_lotteryType, self.currentLotteryNew)
    self:UpdateFreeRedTip()
    self:loadLotteryTexture()
    self.maunalTimeDesc = self.activityData.maunalTimeDesc
    self:SetLotteryTime(self.maunalTimeDesc or self.activityData.time)
    self:UpdateNextPrevLotteryName()
    if RedTipProxy.Instance:IsNew(_RedTip_LOTTERY_ACTIVITY, cur_lotteryType) then
        RedTipProxy.Instance:SeenNew(_RedTip_LOTTERY_ACTIVITY, cur_lotteryType)
    end
    local adText = GameConfig.Lottery.activity[self.lotteryType].ADText or ""
    self.lotteryAD.text = adText
    if adText == "" then
        self.adScrollCtrl:Stop()
    else
        self.adScrollCtrl:Start(true, true)
    end
end

function LotteryMainView:ActiveLotteryTime(var)
    self.lotteryTime.gameObject:SetActive(var)
end

function LotteryMainView:SetLotteryTime(t)
    self.lotteryTime.text = t
end

function LotteryMainView:ChangeLottery(isPre)
    local actData = _LotteryProxy:GetNextLottery(isPre)
    if actData then
        self.isUpdateRecover = true
        self:ShowRecover(false);
        ((TipsView.Me())):HideCurrent()
        self.curSubView:Hide()
        self:SetLotteryType(actData.lotteryType)
        self.extraBonusShown = nil
        _LotteryProxy:SetCurNewLottery(self.lotteryType)
        self:unLoadLotteryTexture()
        self:UpdateInfo()
        self:SetLotterySubView()
        self:InitMoney()
        _LotteryProxy:CallQueryLotteryInfo(self.lotteryType)
        self:QueryLotteryExtraBonus()
        self.modelCtl:ResetType(self.lotteryType)
        self.curSubView:Show()
        self:ResetModelTexture()
        self:UpdateHelpBtn()
        self.toRecoverBtn:SetActive(self:IsRecoverType())
        self:UpdateSkip()
        self:UpdateDiscount()
        self:UpdateLimit()
        self.isOneTime = true
        self:Hide(self.tenToggleSp)
        self:UpdateCost()
        return
    else
        return
    end
end

function LotteryMainView:OnClickLotteryHelp()
    if self.curSubView and self.curSubView.OnClickLotteryHelp then
        self.curSubView:OnClickLotteryHelp()
    end
end

function LotteryMainView:AddEvts()
    self:AddClickEvent(self.helpBtn,
        function()
            self:OnClickLotteryHelp()
        end)
    self:AddClickEvent(self.addMoneyBtn,
        function()
            self:JumpZenyShop()
        end)
    self:AddClickEvent(self.skipBtn.gameObject,
        function()
            self:OnClickSkip()
        end)
    self:AddClickEvent(self.lotteryBtn,
        function()
            local hasFreeCnt = LotteryProxy.Instance:CheckHasFree(self.lotteryType)
            if self:TenToggleEnabled() then
                if hasFreeCnt then
                    self:LotteryTen()
                else
                    local count = LotteryProxy.IsNewCardLottery(self.lotteryType)
                        and self.lotteryCostValue
                        or self.lotteryCostValue * 10
                    OverseaHostHelper:GachaUseComfirm(count,
                        function()
                            self:LotteryTen()
                        end)
                end
            elseif hasFreeCnt then
                self:Lottery()
            else
                OverseaHostHelper:GachaUseComfirm(self.lotteryCostValue,
                    function()
                        self:Lottery()
                    end)
            end
        end)
    self:AddClickEvent(self.ticketBtn,
        function()
            if self:TenToggleEnabled() then
                self:TicketTen()
            else
                self:Ticket()
            end
        end)
    self:AddClickEvent(self.toRecoverBtn,
        function()
            self:ToRecover()
        end)
    if self.rewardDetailConfirmBtn then
        self:AddClickEvent(self.rewardDetailConfirmBtn,
            function()
                local stage = LotteryProxy.Instance:GetCurrentExtraStageByType(self.lotteryType)
                if stage then
                    ServiceItemProxy.Instance:CallGetLotteryExtraBonusItemCmd(self.lotteryType,
                        stage, nil, self.rewardDetailRewardIndex)
                    return
                else
                    return
                end
            end)
    end
    if self.rewardDetailCancelBtn then
        self:AddClickEvent(self.rewardDetailCancelBtn,
            function()
                self.rewardDetailBoard:SetActive(false)
            end)
    end
    if self.rewardDetailBgCollider then
        self:AddClickEvent(self.rewardDetailBgCollider,
            function()
                self.rewardDetailBoard:SetActive(false)
            end)
    end
    self:AddClickEvent(self.preLotteryBtn,
        function()
            self:ChangeLottery(false)
        end)
    self:AddClickEvent(self.nextLotteryBtn,
        function()
            self:ChangeLottery(true)
        end)
    self:AddClickEvent(self.recoverReturnBtn,
        function()
            self:ShowRecover(false)
        end)
    self:AddClickEvent(self.recoverBtn.gameObject,
        function()
            self:Recover()
        end)
end

function LotteryMainView:AddViewEvts()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleItemUpdate)
    self:AddListenEvt(ServiceEvent.ItemLotteryRateQueryCmd, self.HandleLotteryRateQuery)
    self:AddListenEvt(MyselfEvent.LotteryChange, self.UpdateLottery)
    self:AddListenEvt(ServiceEvent.ItemQueryLotteryInfo, self.UpdateViewByLotteryType)
    self:AddListenEvt(LotteryEvent.NewLotteryAnimationStart, self.HandleEffectStart)
    self:AddListenEvt(LotteryEvent.NewLotteryAnimationEnd, self.HandleEffectEnd)
    self:AddListenEvt(LotteryEvent.RefreshCost, self.HandleRefreshCost)
    self:AddListenEvt(ServiceEvent.ItemLotteryCmd, self.UpdateLimit)
    self:AddListenEvt(ServiceEvent.ActivityEventActivityEventNtf, self.HandleActivityEventNtf)
    self:AddListenEvt(ServiceEvent.ActivityEventActivityEventNtfEventCntCmd,
        self.HandleActivityEventNtfEventCnt)
    self:AddListenEvt(ServiceEvent.PlayerMapChange, self.CloseSelf)
    self:AddListenEvt(LoadSceneEvent.BeginLoadScene, self.CloseSelf)
    self:AddListenEvt(XDEUIEvent.LotteryAnimationEnd, self.lotteryAnimationEnd)
    self:AddListenEvt(ServiceEvent.ItemQueryLotteryExtraBonusItemCmd, self.OnRecvExtraBonusItemCmd)
    self:AddListenEvt(ServiceEvent.ItemQueryLotteryExtraBonusCfgCmd, self.OnRecvExtraBonusCfgCmd)
    self:AddListenEvt(ServiceEvent.ItemMixLotteryArchiveCmd, self.HandleMixLotteryArchive)
    self:AddListenEvt(ServiceEvent.ItemLotteryDailyRewardSyncItemCmd,
        self.HandleLotteryDailyRewardSyncItemCmd)
    self:AddListenEvt(RedTipProxy.UpdateRedTipEvent, self.OnServerUpdateRedTip)
    self:AddListenEvt(RedTipProxy.UpdateParamEvent, self.OnServerUpdateRedTip)
    self:AddListenEvt(RedTipProxy.RemoveRedTipEvent, self.OnServerUpdateRedTip)
    self:AddListenEvt(ServiceEvent.ItemSyncCardLotteryPrayItemCmd, self.UpdateLotteryPray)
end

function LotteryMainView:HandleLotteryDailyRewardSyncItemCmd()
    self.dailyRewardBord:HandleSyncDailyItem()
end

function LotteryMainView:HandleLotteryRateQuery(note)
    local data = note.body
    if not data then
        return
    end
    if self.curSubView
        and self.curSubView.HandleLotteryRateQuery
        and self.curSubView.lotteryType == data.type then
        self.curSubView:HandleLotteryRateQuery(data)
    end
end

function LotteryMainView:HandleMixLotteryArchive()
    if self.curSubView.HandleMixLotteryArchive then
        self.curSubView:HandleMixLotteryArchive()
    end
end

function LotteryMainView:CloseSelf()
    LotteryProxy.Instance:SetCurNewLottery(nil)
    LotteryMainView.super.CloseSelf(self)
end

function LotteryMainView:PlaySuccessUIEffect()
    self:PlayUIEffect(EffectMap.UI.LotteryCard_New, self.successEffectContainer, true)
end

function LotteryMainView:InitShow()
    if self.extraBonusRoot then
        self.extraBonusRoot:SetActive(false)
        autoImport("ExtraBonusCell")
        self.progressCtrl = UIGridListCtrl.new(self.progressGrid, ExtraBonusCell, "ExtraBonusCell")
        self.progressCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickExtraBonus, self)
    end
    if self.rewardTip then
        autoImport("MaterialItemCell")
        self.rewardTipItemCtrl = UIGridListCtrl.new(self.rewardTipGrid, MaterialItemCell,
            "MaterialItemCell")
        self.rewardTipItemCtrl:AddEventListener(MouseEvent.MouseClick, self.OnClickRewardTipCell,
            self)
    end
    if self.rewardDetailBoard then
        autoImport("MaterialSelectItemCell")
        self.rewardDetailItemCtrl = UIGridListCtrl.new(self.rewardDetailGrid, MaterialSelectItemCell,
            "MaterialSelectItemCell")
        self.rewardDetailItemCtrl:AddEventListener(MouseEvent.LongPress,
            self.OnLongPressRewardDetailItem, self)
    end
    if BranchMgr.IsJapan() then
        self:Show(self.oneToggle)
        self.tenToggleDesc.text = ZhString.Lottery_Eleven
        local bg = self:FindGO("Bg1", self.tenToggle.gameObject)
        bg:SetActive(false)
    end
    self:UpdateDiscount()
    self:UpdateLimit()
end

function LotteryMainView:UpdateViewByLotteryType()
    if self.curSubView and self.curSubView.HandleQueryLotteryInfo then
        self.curSubView:HandleQueryLotteryInfo()
    end
    self.toRecoverBtn:SetActive(self:IsRecoverType() and not self.isShowRecover)
    self:UpdateHelpBtn()
    self:UpdateSkip()
    self:UpdateDiscount()
    self:UpdateLimit()
    self:UpdateCost()
    self:UpdateTicketCost()
    self:UpdateFreeInfo()
    if self.modelCtl and self.modelCtl:TryResetNeedShowModel() then
        self:ResetModelTexture()
        self:ShowModel()
    end
end

function LotteryMainView:JumpZenyShop()
    FunctionNewRecharge.Instance():OpenUI(PanelConfig.NewRecharge_TDeposit)
end

function LotteryMainView:OnClickSkip()
    LocalSaveProxy.Instance:SetSkipAnimation(self.skipType, not self:getSkip())
    self:UpdateSkip()
    self:_playSkipAnimation()
end

function LotteryMainView:_playSkipAnimation()
    self:clearSkipTick()
    self.skipedLab.alpha = 1
    self.skipedLab.text = self.skipValue and ZhString.Lottery_SkipAnimation
        or ZhString.Lottery_Animation
    self.skipLabTick = TimeTickManager.Me():CreateOnceDelayTick(1500,
        function(owner, deltaTime)
            self.lt = LeanTween.alphaNGUI(self.skipedLab, 1, 0, 1.5)
        end,
        self, 2)
end

function LotteryMainView:Lottery()
    if self.curSubView and self.curSubView.Lottery then
        self.curSubView:Lottery()
        return
    end
    local data = LotteryProxy.Instance:GetInfo(self.lotteryType)
    if data then
        self:CallLottery(data.price, nil, nil, 1, data.freeCount)
    end
end

function LotteryMainView:LotteryTen()
    if self.curSubView and self.curSubView.LotteryTen then
        self.curSubView:LotteryTen()
        return
    end
    local data = LotteryProxy.Instance:GetInfo(self.lotteryType)
    if data then
        self:CallLottery(data.price, nil, nil, _Ten, 0)
    end
end

function LotteryMainView:Ticket()
    if self.curSubView and self.curSubView.Ticket then
        self.curSubView:Ticket()
    end
end

function LotteryMainView:TicketTen()
    if self.curSubView and self.curSubView.TicketTen then
        self.curSubView:TicketTen()
    end
end

function LotteryMainView:ToRecover()
    self:ShowRecover(true)
    if self.isUpdateRecover then
        self:UpdateRecover()
        self.isUpdateRecover = false
    end
end

function LotteryMainView:Recover()
    local ticketName = self.ticketName
    local Ticket = GameConfig.Lottery.Ticket[self.lotteryType]
    local rItemId = Ticket.recoverItemId ~= nil and Ticket.recoverItemId or Ticket.itemid
    ticketName = Table_Item[rItemId].NameZh
    if not self.canRecover then
        return
    end
    if self.lotteryType == LotteryType.Head then
        local isExist, ticketCount = LotteryProxy.Instance:GetSpecialHeadwearEquipCount(self.recoverSelectItemIDs)
        if isExist then
            MsgManager.DontAgainConfirmMsgByID(3556,
                function()
                    self:CheckRecover()
                    helplog("CallLotteryHeadwearExchange")
                    ServiceItemProxy.Instance:CallLotteryHeadwearExchange(self:_GetRecoverList(),
                        nil, self.lotteryType)
                end,
                nil, nil,
                LotteryProxy.Instance:GetHeadwearRecoverTotalPrice(self.recoverSelectItemIDs,
                    self.lotteryType),
                ticketName, ticketCount, ticketName)
        else
            MsgManager.ConfirmMsgByID(43457,
                function()
                    self:CheckRecover()
                    helplog("CallLotteryHeadwearExchange")
                    ServiceItemProxy.Instance:CallLotteryHeadwearExchange(self:_GetRecoverList(),
                        nil, self.lotteryType)
                end,
                nil, nil, nil, nil)
        end
    else
        local isExist, ticketCount = LotteryProxy.Instance:GetSpecialEquipCount(self.recoverSelectItemIDs,
            self.lotteryType)
        if isExist then
            MsgManager.DontAgainConfirmMsgByID(3556,
                function()
                    self:CheckRecover()
                    helplog("CallLotteryRecoveryCmd")
                    ServiceItemProxy.Instance:CallLotteryHeadwearExchange(self:_GetRecoverList(),
                        nil, self.lotteryType)
                end,
                nil, nil,
                LotteryProxy.Instance:GetRecoverTotalPrice(self.recoverSelectItemIDs,
                    self.lotteryType),
                ticketName, ticketCount, ticketName)
        else
            MsgManager.ConfirmMsgByID(43457,
                function()
                    self:CheckRecover()
                    helplog("CallLotteryRecoveryCmd")
                    ServiceItemProxy.Instance:CallLotteryHeadwearExchange(self:_GetRecoverList(),
                        nil, self.lotteryType)
                end,
                nil, nil, nil, nil)
        end
    end
end

function LotteryMainView:CheckRecover()
    local bagData = BagProxy.Instance.bagData
    if not bagData:IsFull() then
        self.isRecover = true
    end
end

function LotteryMainView:_GetRecoverList()
    _ArrayClear(serverItems)
    local id, data = nil
    for i = 1, #self.recoverSelectItemIDs do
        id = self.recoverSelectItemIDs[i]
        data = _LotteryProxy:GetRecoverData(self.lotteryType, id)
        if data ~= nil then
            local sitem = NetConfig.PBC and {} or SceneItem_pb.SItem()
            sitem.guid = id
            sitem.lotteryType = self.lotteryType
            sitem.id = data.itemData.staticData.id
            sitem.count = data.selectCount
            serverItems[#serverItems + 1] = sitem
        end
    end
    return serverItems
end

function LotteryMainView:CallLottery(price, year, month, times, free_count)
    local isfree
    if not free_count or not (0 < free_count) then
        isfree = self.hasLeftVipFreeCnt
    else
        isfree = true
    end
    local couponCost = nil
    if LotteryProxy.IsNewCardLottery(self.lotteryType) then
        couponCost = self.lotteryCostValue
    else
        couponCost = (self.lotteryCostValue or price or 0) * (times or 1)
    end

    local function send(couponGuid)
        FunctionSecurity.Me():OpenLottery(function()
                self:_CallLottery(price, year, month, times, free_count, couponGuid)
            end,
            arg)
    end

    if isfree or couponCost == nil or not (0 < couponCost) then
        send(nil)
    else
        CouponProxy.Instance:ChooseOrSkip(couponCost, send)
    end
end

function LotteryMainView:_CallLottery(price, year, month, times, free_count, couponGuid)
    local isfree = free_count and 0 < free_count or self.hasLeftVipFreeCnt
    _LotteryProxy:CallLottery(self.lotteryType, year, month, nil, price, self.lotteryCostValue,
        self.skipValue, times, isfree, couponGuid)
end

function LotteryMainView:CallTicket(year, month, times)
    FunctionSecurity.Me():OpenLottery(function()
            self:_CallTicket(year, month, times)
        end,
        arg)
end

function LotteryMainView:_CallTicket(year, month, times)
    if not times then
        times = 1
    end
    local Ticket = GameConfig.Lottery.Ticket[self.lotteryType]
    if not Ticket then
        return
    end
    local cost, discount = self:GetDiscountByCoinType(_AEDiscountCoinTypeTicket,
        Ticket.count * times)
    if cost ~= self.ticketCostValue * times and not discount:IsInActivity() then
        MsgManager.ConfirmMsgByID(25314,
            function()
                self:UpdateTicketCost()
                self:UpdateDiscount()
                self:UpdateLimit()
            end)
        return
    end
    local ticket_num = BagProxy.Instance:GetItemNumByStaticID(Ticket.itemid, _TicketPackageCheck)
    local limited_time_ticket_num = LotteryProxy.Instance:GetLimitedTimeTicketNumByLotteryType(self.lotteryType)
    if ticket_num + limited_time_ticket_num < cost then
        MsgManager.ShowMsgByID(3554, self.ticketName)
        return
    end
    ServiceItemProxy.Instance:CallLotteryCmd(year, month, nil, self.skipValue, nil, Ticket.itemid,
        self.lotteryType, times)
end

function LotteryMainView:InitMoney()
    self:_InitMoneyLottery()
    self:_InitMoneyTicket()
    self:_InitMixMoney()
    self.moneyGrid:Reposition()
end

function LotteryMainView:_InitMoneyLottery()
    self.moneyGrid = self:FindComponent("MoneyGrid", UIGrid)
    local moneyRoot = self:FindGO("MoneyRoot", self.moneyGrid.gameObject)
    local staticLottery = Table_Item[GameConfig.MoneyId.Lottery]
    if not staticLottery then
        self.money = self:FindComponent("Money", UILabel, moneyRoot)
        self.addMoneyBtn = self:FindGO("AddMoney", moneyRoot)
        self:UpdateLottery()
        self:UpdateCost()
        return
    end
    do
        local moneyLotteryIcon = self:FindComponent("Money_LotteryIcon", UISprite, moneyRoot)
        local icon = staticLottery.Icon
        if icon then
            IconManager:SetItemIcon(icon, moneyLotteryIcon)
            IconManager:SetItemIcon(icon, self.lotteryBtn_Icon)
        end
        self.money = self:FindComponent("Money", UILabel, moneyRoot)
        self.addMoneyBtn = self:FindGO("AddMoney", moneyRoot)
        self:UpdateLottery()
        self:UpdateCost()
    end
end

function LotteryMainView:_InitMoneyTicket()
    local ticketRoot = self:FindGO("TicketRoot", self.moneyGrid.gameObject)
    self.ticket = self:FindComponent("Money", UILabel, ticketRoot)
    local Ticket = GameConfig.Lottery.Ticket[self.lotteryType]
    if Ticket then
        ticketRoot:SetActive(true)
        self.ticketBtn:SetActive(true)
        local moneyTicketIcon = self:FindComponent("Money_TicketIcon", UISprite, moneyRoot)
        local ticket = Table_Item[Ticket.itemid]
        if ticket then
            IconManager:SetItemIcon(ticket.Icon, moneyTicketIcon)
            IconManager:SetItemIcon(ticket.Icon, self.ticketBtn_Icon)
            self.ticketName = ticket.NameZh
        end
        self:UpdateTicket()
        self:UpdateTicketCost()
    else
        self.ticketBtn:SetActive(false)
        ticketRoot:SetActive(false)
    end
    self.btnGrid:Reposition()
end

function LotteryMainView:_InitMixMoney()
    local replaceRoot = self:FindGO("ReplaceRoot", self.moneyGrid.gameObject)
    if not LotteryProxy.IsMixLottery(self.lotteryType) then
        replaceRoot:SetActive(false)
        return
    end
    replaceRoot:SetActive(true)
    self.replaceId = _FunctionLottery:GetMixLotteryShopCostID()
    if not self.replaceId then
        return
    end
    local replaceIcon = self:FindGO("Money_ReplaceIcon"):GetComponent(UISprite)
    self.replaceNum = self:FindComponent("Money", UILabel, replaceRoot)
    local item = Table_Item[self.replaceId]
    if item then
        IconManager:SetItemIcon(item.Icon, replaceIcon)
    end
end

function LotteryMainView:ShowRecover(isShow)
    self.isShowRecover = isShow
    self.toRecoverBtn:SetActive(not isShow)
    if self.recoverRoot then
        self.recoverRoot:SetActive(isShow)
    end
    if not self.curSubView then
        return
    end
    if isShow then
        self.curSubView:Hide()
    else
        self.curSubView:Show()
    end
end

function LotteryMainView:UpdateLottery()
    if self.money ~= nil then
        self.money.text = StringUtil.NumThousandFormat(MyselfProxy.Instance:GetLottery())
    end
end

function LotteryMainView:UpdateTicket()
    local TicketConfig = GameConfig.Lottery.Ticket[self.lotteryType]
    if TicketConfig then
        local num = BagProxy.Instance:GetItemNumByStaticID(TicketConfig.itemid, _TicketPackageCheck)
        local limitedTimeNum = LotteryProxy.Instance:GetLimitedTimeTicketNumByLotteryType(self.lotteryType)
        self.ticket.text = StringUtil.NumThousandFormat(num + limitedTimeNum)
    end
end

function LotteryMainView:UpdateReplaceMoney()
    if self.replaceId and self.replaceNum then
        self.replaceNum.text = StringUtil.NumThousandFormat(BagProxy.Instance:GetItemNumByStaticID(self.replaceId))
    end
end

function LotteryMainView:ReUniteCellData(datas, perRowNum)
    local newData = {}
    if datas == nil or not (0 < #datas) then
        return newData
    end
    for i = 1, #datas do
        local i1 = math.floor((i - 1) / perRowNum) + 1
        local i2 = math.floor((i - 1) % perRowNum) + 1
        newData[i1] = newData[i1] or {}
        if datas[i] == nil then
            newData[i1][i2] = nil
        else
            newData[i1][i2] = datas[i]
        end
    end
    return newData
end

function LotteryMainView:UpdateCost()
    if self.curSubView and self.curSubView.UpdateCost then
        self.curSubView:UpdateCost()
        return
    end
    local data = LotteryProxy.Instance:GetInfo(self.lotteryType)
    if data then
        self:UpdateCostValue(data.price, data.onceMaxCount)
    end
end

function LotteryMainView:UpdateCostValue(cost, onceMaxCount)
    self:UpdateFreeInfo()
    self.lotteryCostValue = self:GetDiscountByCoinType(_AEDiscountCoinTypeCoin, cost)
    local hasFreeCnt = LotteryProxy.Instance:CheckHasFree(self.lotteryType)
    if onceMaxCount == _Ten then
        self.tenToggle.gameObject:SetActive(not hasFreeCnt)
        if self:TenToggleEnabled() then
            self.lotteryCost.text = self.lotteryCostValue * _Ten
            self.isOneTime = false
        elseif hasFreeCnt then
            self.lotteryCost.text = _FreeCostStr
            self.isOneTime = true
        else
            self.lotteryCost.text = self.lotteryCostValue
            self.isOneTime = true
        end
    else
        self:Hide(self.tenToggle)
        self:Show(self.oneToggleSp)
        self:Hide(self.tenToggleSp)
        self.isOneTime = true
        self.lotteryCost.text = hasFreeCnt and _FreeCostStr or self.lotteryCostValue
    end
    local value = self
    local UpdateOneTogglePos = value.UpdateOneTogglePos
    local ok
    if onceMaxCount == _Ten then
        ok = not hasFreeCnt
    else
        ok = false
    end
    UpdateOneTogglePos(value, ok)
end

function LotteryMainView:UpdateOneTogglePos(var)
    self.toggleGird:Reposition()
end

function LotteryMainView:UpdateTicketCost()
    if self.curSubView and self.curSubView.UpdateTicketCost then
        self.curSubView:UpdateTicketCost()
        return
    end
    local data = LotteryProxy.Instance:GetInfo(self.lotteryType)
    if data then
        self:UpdateTicketCostValue(data.onceMaxCount)
    end
end

function LotteryMainView:UpdateTicketCostValue(onceMaxCount)
    local Ticket = GameConfig.Lottery.Ticket[self.lotteryType]
    if not Ticket then
        return
    end
    self.ticketCostValue = self:GetDiscountByCoinType(_AEDiscountCoinTypeTicket, Ticket.count)
    if onceMaxCount ~= _Ten or not self:TenToggleEnabled() then
        self.ticketCost.text = self.ticketCostValue
        self.isOneTime = true
        return
    end
    self.ticketCost.text = self.ticketCostValue * _Eleven
    self.isOneTime = false
end

function LotteryMainView:getSkip()
    return _LotteryProxy:IsSkipGetEffect(self.skipType)
end

function LotteryMainView:lotteryAnimationEnd()
    if self.isShowRecover and self:getSkip() == false then
        self:TryUpdateRecover(true)
    end
end

function LotteryMainView:TryUpdateRecover(animationEnd)
    if self.isRecover then
        self:UpdateRecover()
        self.isRecover = false
    elseif self:getSkip() == true or animationEnd or not _LotteryProxy.lotteryAction then
        self:UpdateRecover()
    end
end

function LotteryMainView:UpdateRecover()
    local recoverDataList = LotteryProxy.Instance:GetRecover(self.lotteryType)
    if not recoverDataList then
        _ArrayClear(self.recoverSelectItemIDs)
        self:UpdateRecoverBtn()
        self:UpdateReadyRecover()
        return
    end
    do
        local newData = _ReUniteCellData(recoverDataList, 3)
        self.recoverHelper:UpdateInfo(newData)
        self.recoverHelper:ResetPosition()
        self.recoverEmpty:SetActive(#recoverDataList == 0)
        local gameObject = self.recoverTipDesc.gameObject
        gameObject:SetActive(0 < #recoverDataList)
        self:Show(self.recoverDesc)
        self.recoverDesc.text = 0 < #recoverDataList and ZhString.Lottery_RecoverDesc
            or ZhString.Lottery_RecoverEmptyDesc
        _ArrayClear(self.recoverSelectItemIDs)
        self:UpdateRecoverBtn()
        self:UpdateReadyRecover()
    end
end

local _RichLabelFormat = "{itemicon=%s}   %s    "

function LotteryMainView:UpdateRecoverBtn()
    local priceMap = LotteryProxy.Instance:GetRecoverPriceMap(self.recoverSelectItemIDs,
        self.lotteryType)
    local sb = LuaStringBuilder.CreateAsTable()
    if nil ~= next(priceMap) then
        sb:Append(ZhString.Lottery_RecoverFixed)
        for k, v in pairs(priceMap) do
            sb:Append(string.format(_RichLabelFormat, k, v))
        end
    end
    self.recoverRichLabel:SetText(0 < sb:GetCount() and sb:ToString() or "")
    sb:Destroy()
    self.canRecover = 0 < #self.recoverSelectItemIDs
    if self.canRecover then
        self.recoverBtn.CurrentState = 0
        self.recoverLabel.effectColor = LuaGeometry.GetTempColor(0.7686274509803922,
            0.5254901960784314, 0, 1)
    else
        self.recoverBtn.CurrentState = 1
        self.recoverLabel.effectColor = LuaGeometry.GetTempColor(0.39215686274509803,
            0.40784313725490196, 0.4627450980392157, 1)
    end
end

function LotteryMainView:UpdateDiscount()
    if self.curSubView and self.curSubView.UpdateDiscount then
        self.curSubView:UpdateDiscount()
        return
    end
    local price, coinDiscount, ticketDiscount = nil
    local discountByCoinType, discountByCoinType2 = self:GetDiscountByCoinType(_AEDiscountCoinTypeCoin)
    coinDiscount = discountByCoinType2
    if coinDiscount == nil then
        if self.lotteryDiscountLab ~= nil then
            self.lotteryDiscountLab.gameObject:SetActive(false)
        end
    else
        local discountValue = coinDiscount:GetDiscount()
        local isShow = discountValue ~= 100
        self.lotteryDiscountLab.gameObject:SetActive(isShow)
        if isShow then
            self.lotteryDiscountLab.text = string.format(ZhString.Lottery_Discount,
                100 - discountValue)
        end
    end
    if not self.ticketDiscountLab then
        return
    end
    local discountByCoinType3, discountByCoinType4 = self:GetDiscountByCoinType(_AEDiscountCoinTypeTicket)
    ticketDiscount = discountByCoinType4
    if ticketDiscount == nil then
        self.ticketDiscountLab.gameObject:SetActive(false)
    else
        local discountValue = ticketDiscount:GetDiscount()
        local isShow = discountValue ~= 100
        self.ticketDiscountLab.gameObject:SetActive(isShow)
        if isShow then
            self.ticketDiscountLab.text = string.format(ZhString.Lottery_Discount,
                100 - discountValue)
        end
    end
end

function LotteryMainView:BaseUpdateLimit()
    local sb = LuaStringBuilder.CreateAsTable()
    local data = LotteryProxy.Instance:GetInfo(self.lotteryType)
    if data ~= nil then
        if data.maxCount ~= 0 then
            if self:TenToggleEnabled() then
                sb:Append(string.format(ZhString.Lottery_TodayTenLimit, data.todayTenCount,
                    data.maxTenCount))
            else
                sb:Append(string.format(ZhString.Lottery_TodayLimit, data.todayCount, data.maxCount))
            end
        end
        if LotteryProxy.IsCardLottery(self.lotteryType) then
            local funcStateCFG = Table_FuncState[9]
            local serverTime = ServerTime.CurServerTime() / 1000
            local validtime = Table_FuncTime[funcStateCFG.TimeID]
            if not self:CheckServerID(funcStateCFG.ServerID)
                or serverTime < validtime.StartTimeStamp
                or validtime.EndTimeStamp < serverTime then
                if 0 < #sb.content then
                    sb:Append("\n")
                end
                sb:Append(string.format(ZhString.Lottery_CardLimit, data.todayExtraCount,
                    data.maxExtraCount))
            end
        end
    end
    local price, coinDiscount, ticketDiscount = nil
    local discountByCoinType, discountByCoinType2 = self:GetDiscountByCoinType(_AEDiscountCoinTypeCoin)
    coinDiscount = discountByCoinType2
    if coinDiscount ~= nil then
        local isShow = coinDiscount:IsInActivity() and coinDiscount.count ~= 0
        if isShow then
            if 0 < #sb.content then
                sb:Append("  ")
            end
            sb:Append(string.format(ZhString.Lottery_DiscountLimit, coinDiscount.usedCount,
                coinDiscount.count))
        end
    end
    if self.ticketLimitLab then
        local discountByCoinType3, discountByCoinType4 = self:GetDiscountByCoinType(_AEDiscountCoinTypeTicket)
        ticketDiscount = discountByCoinType4
        local hidelimit = GameConfig.Lottery.ShowTicketLimit == false
        if ticketDiscount == nil or hidelimit then
            self.ticketLimitLab.gameObject:SetActive(false)
        else
            local isShow = ticketDiscount:IsInActivity() and ticketDiscount.count ~= 0
            self.ticketLimitLab.gameObject:SetActive(isShow)
            if isShow then
                self.ticketLimitLab.text = string.format(ZhString.Lottery_DiscountLimit,
                    ticketDiscount.usedCount, ticketDiscount.count)
            end
        end
    end
    do
        local isShow = 0 < #sb.content
        if not self.lotteryLimit or not self.lotteryLimitBg then
            sb:Destroy()
            return
        end
        self.lotteryLimit.gameObject:SetActive(isShow)
        if not isShow then
            sb:Destroy()
            return
        end
        self:SetLotteryLimitLab(sb:ToString())
        self.lotteryLimitBg.width = self.ticketLimitLab.width + 120
        self.lotteryLimitBg.height = sb:GetCount() == 1 and 34 or 54
        sb:Destroy()
    end
end

function LotteryMainView:UpdateLimit()
    if not self.curSubView or not self.curSubView.UpdateLimit then
        self:BaseUpdateLimit()
        return
    end
    self.curSubView:UpdateLimit()
end

function LotteryMainView:SetLotteryLimitLab(var)
    if BranchMgr.IsChina() then
        self:Show(self.lotteryLimit)
        self.lotteryLimit.text = var
    else
        self:Hide(self.lotteryLimit)
    end
end

function LotteryMainView:GetDiscountByCoinType(cointype, price)
    if not self.curSubView or not self.curSubView.GetDiscountByCoinType then
        return LotteryProxy.Instance:GetDiscountByCoinType(self.lotteryType, cointype, price)
    else
        return self.curSubView:GetDiscountByCoinType(cointype, price)
    end
end

function LotteryMainView:ClickPlusRecover(cell)
    local data = cell.data
    if data then
        self:_SelectCount(cell, 1)
    end
end

function LotteryMainView:ClickMinusRecover(cell)
    local data = cell.data
    if data then
        self:_SelectCount(cell, -1)
    end
end

function LotteryMainView:_SelectCount(cell, offset)
    local data = cell.data
    local originalCount = data.selectCount
    cell:SelectCount(offset)
    if offset == -1 then
        local cellCtls = self.recoverHelper:GetCellCtls()
        for i = 1, #cellCtls do
            local cells = cellCtls[i]:GetCells()
            for k = 1, #cells do
                if cells[k].data and cells[k].data.itemData.id == data.itemData.id then
                    cells[k]:UpdateInfo()
                    break
                end
            end
        end
    end
    if originalCount ~= 0 or not (0 < data.selectCount) then
        if 0 < originalCount and data.selectCount == 0 then
            TableUtility.ArrayRemove(self.recoverSelectItemIDs, data.itemData.id)
        end
    else
        TableUtility.ArrayPushBack(self.recoverSelectItemIDs, data.itemData.id)
    end
    self:UpdateReadyRecover()
    self:UpdateRecoverBtn()
end

function LotteryMainView:UpdateReadyRecover()
    local list = self:_GetRecoverList()
    self.readyRecoverHelper:ResetDatas(list)
    local gameObject = self.recoverDesc.gameObject
    gameObject:SetActive(#list == 0)
    local scrollView = self.readyRecoverHelper.scrollView
    scrollView:InvalidateBounds()
    scrollView:RestrictWithinBounds(true)
end

function LotteryMainView:HandleEffectStart()
    self.effectAnimationStart = true
    self.cardPrayColider.enabled = false
    UIManagerProxy.Instance:NeedEnableAndroidKey(false)
    self:PlaySuccessUIEffect()
    self:SetActionBtnsActive(false)
    if self.modelLoadSuccess then
        self.modelCtl:SetRoleInvisible(true)
        self:Show(self.lottery2DTexture)
    end
    self:sendNotification(SystemMsgEvent.NoticeMsgHide, false)
end

function LotteryMainView:HandleEffectEnd()
    self.effectAnimationStart = false
    self.cardPrayColider.enabled = true
    UIManagerProxy.Instance:NeedEnableAndroidKey(true,
        UIManagerProxy.GetDefaultNeedEnableAndroidKeyCallback())
    self:SetActionBtnsActive(true)
    if self.modelLoadSuccess then
        self.modelCtl:SetRoleInvisible(false)
        self:Hide(self.lottery2DTexture)
    end
    self:sendNotification(SystemMsgEvent.NoticeMsgHide, true)
end

function LotteryMainView:HandleRefreshCost()
    self:UpdateCost()
    self:UpdateDiscount()
    self:UpdateLimit()
end

function LotteryMainView:HandleActivityEventNtf(note)
    local data = note.body
    if data then
        self:UpdateDiscount()
        self:UpdateLimit()
        self:UpdateCost()
        self:UpdateTicketCost()
    end
end

function LotteryMainView:HandleActivityEventNtfEventCnt(note)
    local data = note.body
    if data then
        self:UpdateDiscount()
        self:UpdateLimit()
        self:UpdateCost()
        self:UpdateTicketCost()
    end
end

function LotteryMainView:SetLotteryBtnActive(isActive)
    self:ActivePurchaseRoot(isActive)
    self.skipBtn.gameObject:SetActive(isActive)
    self.toggleGird.gameObject:SetActive(isActive)
end

function LotteryMainView:SetActionBtnsActive(isActive)
    self:SetLotteryBtnActive(isActive)
    self.modelCtl:SetRootActive(isActive)
    self.colliderMaskObj:SetActive(not isActive)
end

function LotteryMainView:SetSkipBtnActive(var)
    if var then
        self:Show(self.skipBtn)
    else
        self:Hide(self.skipBtn)
    end
end

function LotteryMainView:ActiveLotteryName(var)
    if var then
        self:Show(self.changeLotteryRoot)
        self:Show(self.lotteryTime)
        self:Show(self.lotteryName)
    else
        self:Hide(self.changeLotteryRoot)
        self:Hide(self.lotteryTime)
        self:Hide(self.lotteryName)
    end
end

function LotteryMainView:ActivePurchaseRoot(var)
    if var then
        self:Show(self.btnGrid)
        self.btnGrid:Reposition()
    else
        self:Hide(self.btnGrid)
    end
end

function LotteryMainView:CheckServerID(ServerIDs)
    if not ServerIDs or #ServerIDs == 0 then
        return false
    end
    local server = ((FunctionLogin.Me())):getCurServerData()
    local linegroup = 0
    if server then
        linegroup = server.linegroup or 1
    end
    if not ServerIDs then
        return false
    end
    for n, m in pairs(ServerIDs) do
        if m == linegroup then
            return true
        end
    end
    return false
end

function LotteryMainView:QueryLotteryExtraBonus()
    ServiceItemProxy.Instance:CallQueryLotteryExtraBonusCfgCmd(self.lotteryType)
    ServiceItemProxy.Instance:CallQueryLotteryExtraBonusItemCmd(self.lotteryType)
end

function LotteryMainView:OnRecvExtraBonusItemCmd()
    if self.extraBonusShown then
        self:UpdateExtraBonus()
    else
        self:DeActiveExtraBonus()
    end
end

function LotteryMainView:OnRecvExtraBonusCfgCmd()
    if self.extraBonusShown then
        self:UpdateExtraBonus()
    else
        self:ShowExtraBonus()
        self.extraBonusShown = true
    end
end

function LotteryMainView:GetExtraBonusProgressGridCfg(index)
    if self.lotteryType == LotteryType.SpaceTime then
        return spaceTimeExtraBonusConfig
    else
        return extraBonusProgressGridMap[index]
    end
end

local maxExtraBonusCount = 4

function LotteryMainView:ShowExtraBonus()
    local extraDatas = LotteryProxy.Instance:GetExtraBonusList(self.lotteryType)
    if not extraDatas or not next(extraDatas) then
        return
    end
    local gridconfig = self:GetExtraBonusProgressGridCfg(#extraDatas)
    if not gridconfig then
        redlog("未配置额外奖励排列方式，额外奖励数量: ", #extraDatas)
        return
    end
    if self.progressGrid then
        self.progressGrid.cellHeight = gridconfig.cellHeight or 0
    end
    if self.progressSliderSp then
        self.progressSliderSp.height = gridconfig.sliderHeight
    end
    if self.progressBackground then
        self.progressBackground.height = gridconfig.sliderHeight
    end
    if self.progressGrid then
        local transform = self.progressGrid.gameObject.transform
        transform.localPosition = LuaGeometry.GetTempVector3(0,
            gridconfig.progressGridLocalYPos or 170, 0)
    end
    local stepMap = self.stepMap or {}
    self.stepMap = stepMap
    TableUtility.TableClear(self.stepMap)
    local keylist = LotteryProxy.Instance:GetKeyList(self.lotteryType)
    local max = LotteryProxy.Instance:GetMaxExtraCount(self.lotteryType)
    for i = 1, #keylist do
        if gridconfig.progressNode then
            local stepMap2 = self.stepMap
            local item = keylist[i]
            local progressNode = gridconfig.progressNode[i]
            progressNode = progressNode - (gridconfig.progressNode[i - 1] or 0)
            stepMap2[item] = progressNode / (keylist[i] - (keylist[i - 1] or 0))
        else
            self.stepMap[ keylist[i] ] = 1 / max
        end
    end
    local stage, index = LotteryProxy.Instance:GetCurrentExtraStageByType(self.lotteryType)
    self:UpdateExtraBonus()
    self:ClearLT()
    self.ltRepos = TimeTickManager.Me():CreateOnceDelayTick(100,
        function(owner, deltaTime)
            if self.progressCtrl then
                self.progressCtrl:Layout()
            end
            if self.progressScrollView then
                self.progressScrollView:ResetPosition()
            end
            if not index
                or not (index > maxExtraBonusCount)
                or self.lotteryType == LotteryType.SpaceTime then
                self.ltRepos = nil
                return
            end
            do
                local curCell = self.progressCtrl:GetCells()[index]
                if curCell then
                    self.centerOnChild:CenterOn(curCell.gameObject.transform)
                end
                self.ltRepos = nil
            end
        end,
        self)
end

function LotteryMainView:ClearLT()
    if self.ltRepos then
        self.ltRepos:Destroy()
        self.ltRepos = nil
    end
end

function LotteryMainView:clearSkipTick()
    if self.lt then
        self.lt:cancel()
        self.lt = nil
    end
    if self.skipLabTick then
        TimeTickManager.Me():ClearTick(self, 2)
        self.skipLabTick = nil
    end
end

function LotteryMainView:UpdateExtraBonus()
    if not self.extraBonusRoot then
        return
    end
    local current = LotteryProxy.Instance:GetCurrentExtraCount(self.lotteryType)
    if not current then
        return
    end
    if not self.stepMap then
        return
    end
    if self.progressSlider then
        local keylist = LotteryProxy.Instance:GetKeyList(self.lotteryType)
        local currentAmount = 0
        if 0 < current then
            for i = 1, #keylist do
                local prevMilestone = keylist[i - 1] or 0
                local curMilestone = keylist[i]
                local stepValue = self.stepMap[curMilestone]
                if not stepValue then
                    break
                end
                if not (curMilestone <= current) then
                    local partialProgress = current - prevMilestone
                    currentAmount = currentAmount + stepValue * partialProgress
                    break
                end
                currentAmount = currentAmount + stepValue * (curMilestone - prevMilestone)
            end
        else
            currentAmount = 0
        end
        self.progressSlider.value = currentAmount
    end
    local extraDatas = LotteryProxy.Instance:GetExtraBonusList(self.lotteryType)
    if not extraDatas or not self.progressCtrl then
        self.extraBonusRoot:SetActive(false)
    else
        self.progressCtrl:ResetDatas(extraDatas)
        local cells = self.progressCtrl:GetCells()
        for i = 1, #cells do
            cells[i]:UpdateStatus(current)
        end
        self.extraBonusRoot:SetActive(true)
    end
    if self.rewardTip then
        self.rewardTip:SetActive(false)
    end
    if self.rewardDetailBoard then
        self.rewardDetailBoard:SetActive(false)
    end
end

function LotteryMainView:DeActiveExtraBonus()
    if self.extraBonusRoot then
        self:Hide(self.extraBonusRoot)
    end
    if self.rewardTip then
        self:Hide(self.rewardTip)
    end
    if self.rewardDetailBoard then
        self:Hide(self.rewardDetailBoard)
    end
end

function LotteryMainView:OnClickExtraBonus(cell)
    if not cell or not cell.data then
        return
    end
    local ins = LotteryProxy.Instance
    local list = cell.data.itemids
    if not list or #list < 1 then
        return
    end
    if #list == 1 then
        local stage = ins:GetCurrentExtraStageByType(self.lotteryType)
        if not stage or not (stage <= ins:GetCurrentExtraCount(self.lotteryType)) then
            self:ShowRewardItemTip(cell.itemid, cell.itemIcon)
        else
            ServiceItemProxy.Instance:CallGetLotteryExtraBonusItemCmd(self.lotteryType, stage, nil,
                1)
        end
    else
        self:ShowExtraRewardTip(cell.key, list)
    end
end

function LotteryMainView:OnClickRewardTipCell(cell)
    if not cell or not cell.data then
        return
    end
    self.rewardDetailRewardIndex = cell.data.rewardIndex or 0
    if self.rewardDetailRewardIndex < 1 then
        return
    end
    self.rewardDetailBoard:SetActive(true)
    self.rewardDetailItemDatas = self.rewardDetailItemDatas or {}
    self.rewardDetailItemDatas[1] = cell.data
    self.rewardDetailItemCtrl:ResetDatas(self.rewardDetailItemDatas)
    local ins = LotteryProxy.Instance
    local stage = ins:GetCurrentExtraStageByType(self.lotteryType)
    local canGet = stage and stage <= ins:GetCurrentExtraCount(self.lotteryType)
    local isReceived = ins:CheckReceive(self.lotteryType, self.rewardTipKey)
    local isShow = canGet and not isReceived
    self.rewardDetailConfirmBtn:SetActive(isShow)
    self.rewardDetailFakeConfirmBtn:SetActive(not isShow)
    self.rewardDetailFakeConfirmLabel.text = isReceived and ZhString.Tutor_TaskTake
        or ZhString.Tutor_ReceiveReward
end

function LotteryMainView:OnLongPressRewardDetailItem(param)
    local item = param[1]
    local cell = param[2]
    self:ShowRewardItemTip(cell.data.staticData.id, cell.icon)
end

function LotteryMainView:ShowTip(data)
    self.tipData.itemdata = data
    self:ShowItemTip(self.tipData, self.tipAnchor, NGUIUtil.AnchorSide.Right, { 150, 0 })
end

function LotteryMainView:ShowExtraRewardTip(key, datas)
    if not datas or #datas <= 1 then
        return
    end
    self.rewardTip:SetActive(true)
    self.rewardTipKey = key
    self.rewardTipItemDatas = self.rewardTipItemDatas or {}
    local rData = nil
    for i = 1, #datas do
        rData = datas[i]
        if rData then
            self.rewardTipItemDatas[i] = self.rewardTipItemDatas[i] or ItemData.new()
            self.rewardTipItemDatas[i]:ResetData(MaterialItemCell.MaterialType.Material,
                rData.itemid)
            self.rewardTipItemDatas[i].num = rData.count
            self.rewardTipItemDatas[i].rewardIndex = i
        end
    end
    for i = #datas + 1, #self.rewardTipItemDatas do
        self.rewardTipItemDatas[i] = nil
    end
    self.rewardTipLabel.text = string.format(ZhString.Lottery_ExtraRewardTipFormat,
        ZhString.ChinaNumber[#datas])
    self.rewardTipItemCtrl:ResetDatas(self.rewardTipItemDatas)
end

local tbl = { funcConfig = _EmptyTable, noSelfClose = false }
local rewardTipOffset = { 210, -220 }

function LotteryMainView:ShowRewardItemTip(itemId, stick)
    if not tbl.itemdata then
        tbl.itemdata = ItemData.new()
    end
    tbl.itemdata:ResetData("Reward", itemId)
    if not GameConfig.TwelvePvpVideo or not GameConfig.TwelvePvpVideo[itemId] then
        tbl.funcConfig = _EmptyTable
    else
        tbl.funcConfig = { 83 }
    end
    self:ShowItemTip(tbl, stick, NGUIUtil.AnchorSide.Right, rewardTipOffset)
end
