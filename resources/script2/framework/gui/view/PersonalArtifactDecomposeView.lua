-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/PersonalArtifactDecomposeView.txt

autoImport("DeComposeView")
PersonalArtifactDecomposeView = class("PersonalArtifactDecomposeView", DeComposeView)
PersonalArtifactDecomposeView.ViewType = UIViewType.NormalLayer

function PersonalArtifactDecomposeView:InitUI()
    PersonalArtifactDecomposeView.super.InitUI(self)
    self.topCostSprite = self:FindComponent("symbol", UISprite, self.userRob)
    self.costSprite = self:FindComponent("Sprite", UISprite, self.cost.gameObject)
    self:SetBusinessTip(false)
    GameObject.Destroy(self.waittingSymbol)
    self.waittingSymbol = nil
    local cfg = GameConfig.PersonalArtifact
    self.costItemId, self.perCost = cfg.DecomposeCostItemId, cfg.DecomposeCostItemCount
    self.productId, self.productCfg = cfg.DecomposeProduceItemId, cfg.DecomposeProduceItemCout
end

function PersonalArtifactDecomposeView:InitTipLabels()
    local titleLabel = self:FindComponent("Title", UILabel)
    titleLabel.text = Table_NpcFunction[11003].NameZh
    local addTipLab = self:FindComponent("TipLabel", UILabel, self.addbord)
    addTipLab.text = ZhString.PersonalArtifact_DecomposeAddTip
    local resultTipLab = self:FindComponent("TIPLabel", UILabel, self.decomposeBord)
    resultTipLab.text = ZhString.PersonalArtifact_DecomposeAddTip2
end

function PersonalArtifactDecomposeView:MapEvent()
    PersonalArtifactDecomposeView.super.MapEvent(self)
    self:AddListenEvt(ItemEvent.PersonalArtifactUpdate, self.HandlePersonalArtifactDecompose)
    self:AddListenEvt(ItemEvent.ItemUpdate, self.UpdateCoins)
    self:AddListenEvt(PersonalArtifactDecomposeEvent.PutIn, self.OnPutIn)
end

function PersonalArtifactDecomposeView:OnPutIn(note)
    TipManager.CloseTip()
    local data = note and note.body
    if data then
        self:_PutIn(data.data, data.count)
        return
    else
        return
    end
end

function PersonalArtifactDecomposeView:_PutIn(item, count)
    local guid = item.id
    if self.chooseEquips[guid] then
        self.chooseEquips[guid].num = self.chooseEquips[guid].num + count
    else
        self.chooseEquips[guid] = item:Clone()
        self.chooseEquips[guid].num = count
    end
    self:Update()
end

function PersonalArtifactDecomposeView:StartDeCompose()
    if not self:CheckCoins(true) then
        return
    end
    if BagProxy.Instance:CheckBagIsFull(BagProxy.BagType.MainBag) then
        MsgManager.ShowMsgByID(989)
        return
    end
    MsgManager.ConfirmMsgByID(41335,
        function()
            PersonalArtifactProxy.CallDecompose(self.chooseEquips)
        end)
end

function PersonalArtifactDecomposeView:HandleChooseItem(cellCtl)
    local data = cellCtl and cellCtl.data
    if not data then
        return
    end
    if self.chooseEquips[data.id] then
        self.chooseEquips[data.id] = nil
        self:Update()
    end
end

local function comparer(l, r)
    local Type = l.staticData.Type
    local id = l.staticData.id
    local Type2 = r.staticData.Type
    local rs = r.staticData.id
    if Type == Type2 then
        if id == rs then
            return l.id < r.id
        else
            return id < rs
        end
    else
        return Type < Type2
    end
end

local function addDecomposeEquips(target, chooseMap, bagIns, bagType)
    local bag, item, chosen, clone = bagIns:GetBagByType(bagType)
    local source = bag and bag:GetItems()
    if not source then
        return
    end
    for i = 1, #source do
        item = source[i]
        if not bagIns:CheckIsFavorite(item, bagType) then
            chosen, clone = chooseMap[item.id], item:Clone()
            if chosen then
                clone.num = clone.num - chosen.num
            end
            if 0 < clone.num then
                if item.personalArtifactData then
                    clone.personalArtifactData = item.personalArtifactData:Clone()
                end
                TableUtility.ArrayPushBack(target, clone)
            end
        end
    end
end

function PersonalArtifactDecomposeView:GetDecomposeEquips()
    local list = {}
    local bagIns = BagProxy.Instance
    addDecomposeEquips(list, self.chooseEquips, bagIns, BagProxy.BagType.PersonalArtifact)
    addDecomposeEquips(list, self.chooseEquips, bagIns, BagProxy.BagType.PersonalArtifactFragment)
    table.sort(list, comparer)
    return list
end

function PersonalArtifactDecomposeView:UpdateChooseBord()
    local equipDatas = self:GetDecomposeEquips()
    local resetPos = #equipDatas < 5
    self.chooseBord:SetBordTitle(ZhString.PersonalArtifact_FormulaChooseTitle)
    self.chooseBord:SetNoneTip(Table_Sysmsg[41334].Text)
    self.chooseBord.chooseCtl.scrollView.disableDragIfFits = resetPos
    self.chooseBord:ResetDatas(equipDatas, resetPos)
    self.chooseBord:Show(false)
end

local funcConfig = { 72 }

function PersonalArtifactDecomposeView:ChooseItem(itemData)
    if not itemData then
        return
    end
    local chooseData = self:GetChooseEquips()
    if #chooseData >= self:GetMaxDeComposeCount() then
        MsgManager.ShowMsgByID(244)
        return
    end
    if 1 < itemData.num then
        self:ShowItemTip(itemData, nil, nil, funcConfig, 180)
    elseif itemData.num == 1 then
        self:_PutIn(itemData, 1)
    else
        LogUtility.WarningFormat("Num of the item is 0. There must be sth wrong.")
    end
end

function PersonalArtifactDecomposeView:GetCoinCost(item)
    if item then
        return self.perCost * item.num
    else
        return 0
    end
end

function PersonalArtifactDecomposeView:Update()
    if not self.resultData then
        self.resultData = { ItemData.new("DecomposeProduct", self.productId) }
    end
    local totalCount = 0
    local t, quality, count = nil
    for _, item in pairs(self.chooseEquips) do
        t, quality = item.staticData.Type, item.staticData.Quality
        if self.productCfg[t] then
            local productCfg = self.productCfg[t][quality]
            count = productCfg or 0
        else
            count = 0
        end
        totalCount = totalCount + count * item.num
    end
    self.resultData[1]:SetItemNum(totalCount)
    local chooseData, totalCost = self:GetChooseEquips()
    self.decomposeBord:SetActive(0 < #chooseData)
    self.resultCtl:ResetDatas(self.resultData)
    self.addbord:SetActive(#chooseData <= 0)
    chooseData = self:ReUnitData(chooseData, 5)
    self.chooseCtl:UpdateInfo(chooseData)
    self:UpdateChooseBord()
    self.cost.text = self:CheckCoins() and tostring(totalCost)
        or string.format("[c]%s%s[-][/c]", CustomStrColor.BanRed, totalCost)
end

function PersonalArtifactDecomposeView:UpdateCoins()
    local iconName = Table_Item[self.costItemId].Icon
    IconManager:SetItemIcon(iconName, self.topCostSprite)
    IconManager:SetItemIcon(iconName, self.costSprite)
    self.robLabel.text = StringUtil.NumThousandFormat(self:GetMyCostItemNumByStaticId())
end

function PersonalArtifactDecomposeView:CheckCoins(showTip)
    local _, totalCost = self:GetChooseEquips()
    if not totalCost or not (self:GetMyCostItemNumByStaticId() < totalCost) then
        return true
    end
    if not showTip then
        return false
    end
    if self.costItemId == GameConfig.MoneyId.Zeny then
        MsgManager.ShowMsgByID(1)
    else
        MsgManager.ShowMsgByIDTable(25418, Table_Item[self.costItemId].NameZh)
    end
    return false
end

function PersonalArtifactDecomposeView:GetMyCostItemNumByStaticId()
    return HappyShopProxy.Instance:GetItemNum(self.costItemId)
end

function PersonalArtifactDecomposeView:HandlePersonalArtifactDecompose()
    self:HandleEquipCompose()
    self:UpdateChooseBord()
end

function PersonalArtifactDecomposeView:GetMaxDeComposeCount()
    return GameConfig.PersonalArtifact.DecomposeCountMax
end
