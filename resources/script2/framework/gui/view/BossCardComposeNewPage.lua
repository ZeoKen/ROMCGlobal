-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/BossCardComposeNewPage.txt

autoImport("BossComposeCardCell")
autoImport("BossCardComposeMaterialCell")
autoImport("PetWorkSpaceEmoji")
BossCardComposeNewPage = class("BossCardComposeNewPage", SubView)
local maxCount = GameConfig.Card.exchangecard_boss
local maxComposeNum = 100
local skipType = SKIPTYPE.BossCardCompose
local Prefab_Path = ResourcePathHelper.UIView("BossCardComposeNewPage")
local BgName = "preview_bg_figure_03"
local tipData = {}
tipData.funcConfig = {}

function BossCardComposeNewPage:Init(initParam)
    local chooseData = CardMakeData.new(2000)
    CardMakeProxy.Instance:SetChoose(chooseData)
    self.tipData = {}
    self.tipData.funcConfig = {}
    local npcId = self.viewdata.viewdata
    if not npcId then
        self.npcId = npcId
        self.tabIndex = initParam
        self.skipType = skipType
        self.composeNum = 1
        self:LoadPrefab()
        self:FindObjs()
        self:InitTitle()
        self:InitFilter()
        self:InitMaterial()
        self:UpdateRemainInfo()
        self:UpdateComposeNum()
        self:InitCardList()
        return
    end
    self.npcId = self.viewdata.viewdata.npcdata and self.viewdata.viewdata.npcdata.data.id
    self.tabIndex = initParam
    self.skipType = skipType
    self.composeNum = 1
    self:LoadPrefab()
    self:FindObjs()
    self:InitTitle()
    self:InitFilter()
    self:InitMaterial()
    self:UpdateRemainInfo()
    self:UpdateComposeNum()
    self:InitCardList()
end

function BossCardComposeNewPage:LoadPrefab()
    local obj = self:LoadPreferb_ByFullPath(Prefab_Path, self.container.container, true)
    obj.name = "BossCardComposeNewPage"
    self.gameObject = obj
end

function BossCardComposeNewPage:FindObjs()
    self.bgTex = self:FindComponent("TargetCardBg", UITexture)
    self.titleLabel = self:FindComponent("Title", UILabel)
    self.filterBtn = self:FindGO("filterBtn")
    self.filterBtnSp = self.filterBtn:GetComponent(UISprite)
    local container = self:FindGO("CardContainer")
    self.cardListCtl = WrapListCtrl.new(container, BossComposeCardCell, "BagCardCell",
        WrapListCtrl_Dir.Vertical, 5, 95)
    self.cardListCtl:AddEventListener(MouseEvent.LongPress, self.OnSelectLongPress, self)
    local materialGrid = self:FindComponent("MaterialGrid", UIGrid)
    self.materialCtl = UIGridListCtrl.new(materialGrid, BossCardComposeMaterialCell,
        "CardMakeMaterialCell")
    self.materialCtl:AddEventListener(MouseEvent.MouseClick, self.HandleMaterialTip, self)
    self.remainLabel = self:FindComponent("remainNum", UILabel)
    self.confirmBtn = self:FindComponent("ConfirmButton", UIMultiSprite)
    self:AddClickEvent(self.confirmBtn.gameObject,
        function()
            self:Confirm()
        end)
    self.confirmLabel = self:FindComponent("Label", UILabel, self.confirmBtn.gameObject)
    self.addBtn = self:FindGO("addBtn")
    self:AddClickEvent(self.addBtn,
        function()
            self:OnAddBtnClick()
        end)
    self.reduceBtn = self:FindGO("reduceBtn")
    self:AddClickEvent(self.reduceBtn,
        function()
            self:OnReduceBtnClick()
        end)
    self.composeNumLabel = self:FindComponent("composeNum", UILabel)
    local helpBtn = self:FindGO("HelpBtn")
    self:AddClickEvent(helpBtn,
        function()
            self:OnHelpBtnClick()
        end)
    self.extraReward = self:FindGO("ExtraReward")
    if not self.extraReward then
        self.extraRewardTip = self:FindComponent("Tip", UILabel, self.extraReward)
        return
    end
    self.extraReward:SetActive(GameConfig.Card.BossCardComposeExtra ~= nil)
    self.extraRewardTip = self:FindComponent("Tip", UILabel, self.extraReward)
end

function BossCardComposeNewPage:OnExtraRewardClick(cellCtl)
    local data = cellCtl.data
    if data then
        tipData.itemdata = data
        self:ShowItemTip(tipData, cellCtl.icon, NGUIUtil.AnchorSide.Left, { -220, 0 })
    end
end

function BossCardComposeNewPage:AddViewEvts()
    self:AddListenEvt(ItemEvent.ItemUpdate, self.HandleItemUpdate)
    self:AddListenEvt(ServiceEvent.ItemExchangeCardItemCmd, self.HandleExchangeCardItem)
    self:AddListenEvt(SceneUserEvent.SceneRemoveNpcs, self.HandleRemoveNpc)
    self:AddListenEvt(LoadSceneEvent.FinishLoad, self.CloseSelf)
    self:AddListenEvt(ServiceEvent.NUserVarUpdate, self.UpdateRemainInfo)
end

function BossCardComposeNewPage:OnEnter()
    PictureManager.Instance:SetUI(BgName, self.bgTex)
end

function BossCardComposeNewPage:OnExit()
    PictureManager.Instance:UnLoadUI(BgName, self.bgTex)
end

function BossCardComposeNewPage:InitTitle()
    local npcFunc = Table_NpcFunction[self.tabIndex]
    if npcFunc then
        self.titleLabel.text = npcFunc.NameZh
    end
end

function BossCardComposeNewPage:InitFilter()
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

function BossCardComposeNewPage:GetFilters()
    return GameConfig.CardMake.MakeFilter
end

function BossCardComposeNewPage:InitCardList()
    self:UpdateCardList()
end

function BossCardComposeNewPage:InitMaterial()
    local beCostItem = GameConfig.Card.BossCardComposeMaterial
    if not beCostItem then
        self:UpdateMaterial()
        return
    end
    self.materialItems = {}
    for i = 1, #beCostItem do
        local costItem = beCostItem[i]
        local data = CardMakeMaterialData.new({ id = costItem[1], num = costItem[2] }, i)
        TableUtility.ArrayPushBack(self.materialItems, data)
    end
    self:UpdateMaterial()
end

function BossCardComposeNewPage:UpdateExtraReward()
    local config = GameConfig.Card.BossCardComposeExtra
    if not config then
        return
    end
    local reward = config[1]
    if not reward then
        return
    end
    local itemId = reward[1]
    local num = reward[2] * self.composeNum
    if not self.extraRewardEmoji then
        local bubble = self:FindGO("Bubble")
        local emoji = self:LoadPreferb_ByFullPath(ResourcePathHelper.UICell("PetWorkSpaceEmoji"),
            bubble)
        self.extraRewardEmoji = PetWorkSpaceEmoji.new(emoji)
        self.extraRewardEmoji:AddEventListener(MouseEvent.MouseClick, self.OnExtraRewardClick, self)
        local itemData = ItemData.new(itemId, itemId)
        itemData.num = num
        self.extraRewardEmoji:SetData(itemData)
        self.extraRewardEmoji:ShowRedPoint(false)
    end
    self.extraRewardEmoji:SetNum(num)
    local itemConfig = Table_Item[itemId]
    local name = itemConfig and itemConfig.NameZh or ""
    self.extraRewardTip.text = string.format(ZhString.CardMake_ExtraRewardTip, name, num)
end

function BossCardComposeNewPage:FilterPropCallback(customProp, propData, keys)
    if self.filterTipData then
        self.filterTipData.curCustomProps = customProp
        self.filterTipData.curPropData = propData
        self.filterTipData.curKeys = keys
    end
    self:UpdateCardList()
end

function BossCardComposeNewPage:OnSelectLongPress(cell)
    local data = cell.data
    if data then
        self.tipData.itemdata = data
        self:ShowItemTip(self.tipData, cell.widget, NGUIUtil.AnchorSide.Right, { 220, 0 })
    end
end

function BossCardComposeNewPage:HandleMaterialTip(cell)
    local data = cell.data
    if data then
        self.tipData.itemdata = data
        self:ShowItemTip(self.tipData, cell.icon, NGUIUtil.AnchorSide.Left, { -220, 0 })
    end
end

function BossCardComposeNewPage:UpdateCardList()
    local items = CardMakeProxy.Instance:FilterBossComposeCardByTypes(self.filterTipData.curCustomProps)
    local data = AdventureDataProxy.Instance:getItemsByFilterData(nil, items,
        self.filterTipData.curPropData, self.filterTipData.curKeys)
    if data and 0 < #data then
        self.cardListCtl:ResetDatas(data)
    end
end

function BossCardComposeNewPage:UpdateMaterial()
    if not self.materialItems then
        self:UpdateConfirmBtn()
        return
    end
    for i = 1, #self.materialItems do
        local data = self.materialItems[i]
        data.itemData.num = data.costNum * self.composeNum
    end
    self.materialCtl:ResetDatas(self.materialItems)
    self:UpdateConfirmBtn()
end

function BossCardComposeNewPage:UpdateRemainInfo()
    local count = MyselfProxy.Instance:GetAccVarValueByType(Var_pb.EACCVARTYPE_EXCHANGECARD_BOSS)
        or 0
    count = maxCount - count
    if count < 0 then
        count = 0
    end
    redlog("BossCardComposeNewPage:UpdateRemainInfo", count, maxCount)
    self.remainLabel.text = string.format(ZhString.CardMake_RandomRemainTip, count, maxCount)
end

function BossCardComposeNewPage:UpdateConfirmBtn()
    self:SetConfirm(not self:CanMake())
end

function BossCardComposeNewPage:HandleItemUpdate()
    self:UpdateMaterial()
end

function BossCardComposeNewPage:HandleRemoveNpc(note)
    local data = note.body
    if not data or not (0 < #data) then
        return
    end
    for i = 1, #data do
        if self.npcId == data[i] then
            self:CloseSelf()
            break
        end
    end
end

function BossCardComposeNewPage:CanMake()
    if not self.materialItems then
        return true
    end
    for i = 1, #self.materialItems do
        local material = self.materialItems[i]
        local myNum = 0
        if material.id == GameConfig.MoneyId.Zeny then
            myNum = MyselfProxy.Instance:GetROB()
        else
            myNum = CardMakeProxy.Instance:GetItemNumByStaticID(material.id)
        end
        if myNum < material.itemData.num then
            return false
        end
    end
    return true
end

function BossCardComposeNewPage:Confirm()
    if self:CanMake() then
        self:CallExchangeCardItem()
    end
end

function BossCardComposeNewPage:CallExchangeCardItem()
    local skipValue = CardMakeProxy.Instance:IsSkipGetEffect(skipType)
    ServiceItemProxy.Instance:CallExchangeCardItemCmd(CardMakeProxy.MakeType.BossCompose, self.npcId,
        nil, nil, nil, not skipValue, nil, self.composeNum)
end

function BossCardComposeNewPage:SetConfirm(isGray)
    if isGray then
        self.confirmBtn.CurrentState = 1
        self.confirmLabel.effectStyle = UILabel.Effect.None
    else
        self.confirmBtn.CurrentState = 0
        self.confirmLabel.effectStyle = UILabel.Effect.Outline
    end
end

function BossCardComposeNewPage:CloseSelf()
    self.container:CloseSelf()
end

function BossCardComposeNewPage:OnAddBtnClick()
    self.composeNum = self.composeNum + 1
    self:UpdateComposeNum()
    self:UpdateMaterial()
end

function BossCardComposeNewPage:OnReduceBtnClick()
    self.composeNum = self.composeNum - 1
    self:UpdateComposeNum()
    self:UpdateMaterial()
end

function BossCardComposeNewPage:UpdateComposeNum()
    local count = MyselfProxy.Instance:GetAccVarValueByType(Var_pb.EACCVARTYPE_EXCHANGECARD_BOSS)
        or 0
    count = math.max(maxCount - count, 1)
    if not self.materialItems then
        self.composeNum = math.min(count, self.composeNum)
        self.composeNum = math.clamp(self.composeNum, 1, maxComposeNum)
        self.composeNumLabel.text = self.composeNum
        self:UpdateExtraReward()
        return
    end
    for i = 1, #self.materialItems do
        local material = self.materialItems[i]
        local ownNum = 0
        if material.id == GameConfig.MoneyId.Zeny then
            ownNum = MyselfProxy.Instance:GetROB()
        else
            ownNum = CardMakeProxy.Instance:GetItemNumByStaticID(material.id)
        end
        count = math.min(math.floor(ownNum / material.costNum), count)
    end
    self.composeNum = math.min(count, self.composeNum)
    self.composeNum = math.clamp(self.composeNum, 1, maxComposeNum)
    self.composeNumLabel.text = self.composeNum
    self:UpdateExtraReward()
end

function BossCardComposeNewPage:OnHelpBtnClick()
    local helpData = Table_Help[32598]
    if helpData then
        TipsView.Me():ShowGeneralHelp(helpData.Desc, helpData.Title)
    end
end
