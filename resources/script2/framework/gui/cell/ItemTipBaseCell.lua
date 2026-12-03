-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ItemTipBaseCell.txt

local BaseCell = autoImport("BaseCell")
ItemTipBaseCell = class("ItemTipBaseCell", BaseCell)
autoImport("TipLabelCell")
autoImport("SkillItemData")
ItemTipAttriType = {
    MIN_INDEX = -3,
    OwnCount = -2,
    BuyPrice = -1,
    NoPile = 0,
    Level = 1,
    EquipDecomposeTip = 2,
    MonsterLevel = 3,
    ItemType = 4,
    FurnitureInfo = 5,
    EquipCollectionLv = 6,
    UseLimit = 7,
    RecommendReason = 8,
    ConditionForbid = 9,
    MountSpeedUp = 14,
    EquipBaseAttri = 15,
    SnowCrownAttri = 16,
    SnowGemAttr = 17,
    SnowGemAdvAttr = 18,
    NextEquipLotteryAttri = 19,
    EquipQuench = 22,
    EquipStrengthRefine = 23,
    EquipSpecial = 24,
    Pvp_EquipBaseAttri = 25,
    EquipRandomAttri = 26,
    EquipRandomAttri2 = 27,
    EquipEnchant = 28,
    EquipUpInfo = 29,
    EquipUpMaterial = 30,
    EquipCards = 31,
    EquipSuit = 32,
    EquipColor = 33,
    ComposeProductAttri = 34,
    ComposeInfo = 35,
    CardInfo = 36,
    SpecialTip = 37,
    EquipMemory = 38,
    UnLockInfo = 40,
    NoStorage = 41,
    NoMakeCard = 42,
    ShadowCardEffectTip = 44,
    EquipCanInfo = 43,
    FoodInfo = 47,
    FoodAdvInfo = 48,
    FoodLvInfo = 49,
    PetEggInfo_Brief = 52,
    PetEggInfo_Equip = 54,
    EquipJobs = 55,
    NoEffectTip = 56,
    ObsidianSoulCrystalTip = 57,
    Code = 58,
    UseTime = 59,
    Desc = 60,
    PetEggInfo_Skill = 61,
    TradePrice = 62,
    SellPrice = 63,
    GetWay = 64,
    MAX_INDEX = 65
}
local ExtractionItemTipAttrTypes = {
    ItemTipAttriType.EquipCards, ItemTipAttriType.EquipJobs, ItemTipAttriType.Code,
    ItemTipAttriType.Desc, ItemTipAttriType.TradePrice
}
ItemTipPropIcon = {
    Atk = "tips_icon_07",
    Def = "tips_icon_08",
    MAtk = "tips_icon_10x",
    MDef = "tips_icon_09"
}
ItemTipDefaultUiIconPrefix = "{uiicon=new-com_icon_tips}"
ItemTipInactiveColorStr = "[717782]"
ItemTipEquipAttriActiveColorStr = "[4b7cff]"
ItemTipEquipAttriVStrColorStr = "2d2c47"
ItemTipEquipAttriVStrColorStr_ = "717782"
ItemTipEquipPreviewColorStr = "38C300"
ItemTipMaterialEnoughColorStr = "[149b81]"
ItemTipMaterialNotEnoughColorStr = "[fb725f]"
ItemTipBanRedColorStr = "[ff6021]"
ItemTipProfessionPrefixColorStr = "[4a5a7d]"
ItemTipSpriteNormalColor = LuaColor.New(0.2901960784313726, 0.35294117647058826, 0.49019607843137253,
    1)
ItemTipSpriteActivatedColor = LuaColor.New(0.984313725490196, 0.7098039215686275,
    0.41568627450980394, 1)
ItemTipSpriteInvalidColor = LuaColor.New(0.6980392156862745, 0.7176470588235294, 0.7411764705882353,
    1)
ItemTipSpriteGreenColor = LuaColor.New(0.4392156862745098, 0.7333333333333333, 0.12549019607843137,
    1)
local ItemDisplayText = GameConfig.Item.ItemDisplay
local AllTradeType = BoothProxy.TradeType.All
local MaxRefine = 15
local LimitCheckCfg = GameConfig.TechTree.LimitCheck
local SpeedUpBuff = 6788
local _Separator = "[Quench]"
local DefaultSellPriceHighlightThreshold = 100000
local SellPriceHighlightFlag = "highlight"
local SellPriceButtonFlag = "sell"
local SellPriceButtonBagTypes = { 1, 8, 10, 11, 12, 17 }

local function IsSellPriceHighlight(price)
    if not BranchMgr.IsNOKR() then
        return false
    end
    local cfg = GameConfig.ItemTipSellPriceHighlight
    local threshold = type(cfg) == "table" and cfg.Threshold or cfg
    if not threshold and GameConfig.Item then
        threshold = GameConfig.Item.sell_price_highlight_threshold
    end
    if not threshold then
        threshold = DefaultSellPriceHighlightThreshold
    end
    return price and threshold and 0 < threshold and threshold <= price
end

function ItemTipBaseCell.MergeAttrsByValue(attrData)
    if not attrData then
        return {}
    end
    local propMap = Game.Config_PropName
    local valueGroups = {}
    for attrName, attrValue in pairs(attrData) do
        local propConfig = propMap and propMap[attrName]
        local isPercent = propConfig
            and (propConfig.IsPercent == 1 or propConfig.IsClientPercent == 1)
        local propId = propConfig and propConfig.id or 9999
        local displayName = propConfig
            and OverSea.LangManager.Instance():GetLangByKey(propConfig.PropName)
            or attrName
        if attrName == "MaxHp" and ZhString.EquipMemory_MaxHp then
            displayName = ZhString.EquipMemory_MaxHp
        end
        if isPercent and string.sub(attrName, -3) == "Per" then
            local baseAttrName = string.sub(attrName, 1, -4)
            local basePropConfig = propMap and propMap[baseAttrName]
            if basePropConfig and basePropConfig.PropName then
                local langByKey = OverSea.LangManager.Instance():GetLangByKey(basePropConfig.PropName)
                if langByKey then
                    displayName = langByKey
                end
            end
        end
        local valueKey = tostring(attrValue)
        valueKey = valueKey .. "_" .. (isPercent and "1" or "0")
        if not valueGroups[valueKey] then
            valueGroups[valueKey] = {
                names = {},
                value = attrValue,
                isPercent = isPercent,
                minId = propId
            }
        end
        table.insert(valueGroups[valueKey].names, { name = displayName, id = propId })
        if propId < valueGroups[valueKey].minId then
            valueGroups[valueKey].minId = propId
        end
    end
    local result = {}
    for _, group in pairs(valueGroups) do
        table.sort(group.names,
            function(a, b)
                return a.id < b.id
            end)
        table.insert(result, group)
    end
    table.sort(result,
        function(a, b)
            return a.minId < b.minId
        end)
    return result
end

function ItemTipBaseCell.FormatMergedAttrText(mergedGroup)
    if not mergedGroup or not mergedGroup.names or #mergedGroup.names == 0 then
        return ""
    end
    local nameList = {}
    for _, nameData in ipairs(mergedGroup.names) do
        table.insert(nameList, nameData.name)
    end
    local namesStr = table.concat(nameList, "、")
    local valueText = nil
    if mergedGroup.isPercent then
        local percentValue = mergedGroup.value * 100
        if percentValue == math.floor(percentValue) then
            valueText = string.format("+%d%%", percentValue)
        else
            valueText = string.format("+%.1f%%", percentValue)
        end
    elseif mergedGroup.value == math.floor(mergedGroup.value) then
        valueText = string.format("+%d", mergedGroup.value)
    else
        valueText = string.format("+%.1f", mergedGroup.value)
    end
    return namesStr .. valueText
end

local function IsOwnedBagItemForSellButton(itemData)
    if not itemData or not itemData.id or not BagProxy or not BagProxy.Instance then
        return false
    end
    return nil ~= BagProxy.Instance:GetItemByGuid(itemData.id, SellPriceButtonBagTypes)
end

function ItemTipBaseCell:CanShowSellPriceButton(itemData)
    return BranchMgr.IsNOKR() and IsOwnedBagItemForSellButton(itemData)
end

function ItemTipBaseCell:Init()
    self.main = self:FindComponent("Main", UIWidget)
    self.cellContainer = self:FindGO("CellContainer")
    self:InitItemCell(self.cellContainer)
    self.typesprite = self:FindComponent("TypeSprite", UISprite)
    self.typeLabel = self:FindComponent("ItemType", UILabel)
    self.equipTip = self:FindGO("EquipEd")
    self.scrollview = self:FindComponent("ScrollView", UIScrollView)
    self.replaceInfo = self:FindGO("ReplaceInfo")
    self.replaceLab = self:FindComponent("Label", UILabel, self.replaceInfo)
    self.centerTop = self:FindGO("CenterTop")
    self.centerBottom = self:FindGO("CenterBottom")
    self.getPathBtn = self:FindGO("GetPathBtn")
    if self.getPathBtn then
        self:AddClickEvent(self.getPathBtn,
            function(go)
                self:PassEvent(ItemTipEvent.ShowGetPath, self)
            end)
    end
    self:InitAttriContext()
    self:InitEvent()
    self:InitCountChooseBord()
    self:InitCardPreview()
end

function ItemTipBaseCell:InitItemCell(container)
    self:TryInitItemCell(container, "ItemCell", ItemCell)
end

function ItemTipBaseCell:TryInitItemCell(container, pfbName, control)
    if not container then
        return
    end
    do
        local cellObj = self:LoadPreferb("cell/" .. pfbName, container)
        if not cellObj then
            return
        end
        cellObj.transform:SetParent(container.transform, true)
        cellObj.transform.localPosition = LuaGeometry.Const_V3_zero
        if not control then
            control = _G[pfbName]
        end
        self.itemcell = control.new(container)
        self.itemcell:HideNum()
    end
end

function ItemTipBaseCell:AdjustTipPanelDepth()
    local upPanel = Game.GameObjectUtil:FindCompInParents(self.gameObject, UIPanel)
    local panels = self:FindComponents(UIPanel)
    for i = 1, #panels do
        panels[i].depth = upPanel.depth + panels[i].depth
    end
end

function ItemTipBaseCell:InitAttriContext()
    self:AdjustTipPanelDepth()
    self.table = self:FindComponent("AttriTable", UITable)
    self.attriCtl = UIGridListCtrl.new(self.table, TipLabelCell, "TipLabelCell")
    self.contextDatas = {}
end

function ItemTipBaseCell:HideItemIcon()
    if not self.itemcell then
        return
    end
    self.itemcell:HideIcon()
    do
        local sData = self.data and self.data.staticData
        if sData == nil then
            return
        end
        local lockDesc = Table_ItemAdvManual[sData.id] and Table_ItemAdvManual[sData.id].LockDesc
        if not lockDesc then
            self.contextDatas[ItemTipAttriType.Desc] = desc
            self:ResetAttriDatas()
            return
        end
        local desc2 = self.contextDatas[ItemTipAttriType.Desc]
        if desc2 then
            desc2.label = ZhString.ItemTip_Desc .. lockDesc
            self.contextDatas[ItemTipAttriType.Desc] = desc
            self:ResetAttriDatas()
            return
        end
        desc2 = {}
        desc2.label = ZhString.ItemTip_Desc .. lockDesc
        self.contextDatas[ItemTipAttriType.Desc] = desc
        self:ResetAttriDatas()
    end
end

function ItemTipBaseCell:InitCountChooseBord()
    self.countChooseBord = self:FindGO("CountChooseBord")
    if self.countChooseBord == nil then
        return
    end
    local countChoose_AddButton = self:FindGO("AddButton", self.countChooseBord)
    self.countChoose_AddButton = countChoose_AddButton
    self.countChoose_AddButton_Sp = countChoose_AddButton:GetComponent(UISprite)
    self.countChoose_AddButton_Collider = countChoose_AddButton:GetComponent(BoxCollider)
    self:AddClickEvent(countChoose_AddButton,
        function(go)
            self:DoAddUseCount()
        end)
    local longPress = countChoose_AddButton:GetComponent(UILongPress)

    function longPress.pressEvent(obj, state)
        self:QuickDoAddUseCount(state)
    end

    local countChoose_MinusButton = self:FindGO("MinusButton", self.countChooseBord)
    self.countChoose_MinusButton_Sp = countChoose_MinusButton:GetComponent(UISprite)
    self.countChoose_MinusButton_Collider = countChoose_MinusButton:GetComponent(BoxCollider)
    self:AddClickEvent(countChoose_MinusButton,
        function(go)
            self:DoMinusUseCount()
        end)
    longPress = countChoose_MinusButton:GetComponent(UILongPress)

    function longPress.pressEvent(obj, state)
        self:QuickMinusAddUseCount(state)
    end

    self.countChoose_CountInput = self:FindComponent("CountInput", UIInput, self.countChooseBord)
    EventDelegate.Set(self.countChoose_CountInput.onChange,
        function()
            local chooseCount = tonumber(self.countChoose_CountInput.value) or 0
            self.chooseCount = chooseCount
            self:UpdateCountChooseBordButton()
        end)
    self.countChoose_Count = self:FindComponent("Count", UILabel, self.countChooseBord)
    self.chooseCount = 1
    self.countChoose_Title = self:FindComponent("Title", UILabel, self.countChooseBord)
end

function ItemTipBaseCell:DoAddUseCount()
    if self.data == nil then
        return
    end
    self.chooseCount = self.chooseCount + 1
    self.countChoose_CountInput.value = self.chooseCount
    self:UpdateCountChooseBordButton(true)
end

function ItemTipBaseCell:QuickDoAddUseCount(open)
    if open then
        TimeTickManager.Me():CreateTick(0, 100, self.DoAddUseCount, self, 11)
    else
        TimeTickManager.Me():ClearTick(self, 11)
    end
end

function ItemTipBaseCell:DoMinusUseCount()
    if self.data == nil then
        return
    end
    self.chooseCount = self.chooseCount - 1
    self.countChoose_CountInput.value = self.chooseCount
    self:UpdateCountChooseBordButton()
end

function ItemTipBaseCell:SetChooseCount(count)
    if count == nil then
        count = 1
    end
    self.chooseCount = count
    if self.countChooseBord == nil then
        return
    end
    self.countChoose_CountInput.value = self.chooseCount
    self:UpdateCountChooseBordButton()
end

function ItemTipBaseCell:UpdateCountChooseBordButton(showMultipleMsg)
    if self.countChooseBord == nil then
        return
    end
    if self.data == nil then
        return
    end
    local sid = self.data.staticData.id
    if sid == nil then
        return
    end
    local useMax = nil
    if self.countChoose_maxCount == nil then
        local typeData = Table_ItemType[self.data.staticData.Type]
        if not typeData or not typeData.UseNumber then
            useMax = self.data.staticData.MaxNum
        else
            useMax = typeData.UseNumber
        end
    else
        useMax = self.countChoose_maxCount
    end
    local itemNum = self.data.num
    if itemNum == nil then
        itemNum = 1
    end
    if useMax == nil then
        useMax = itemNum
    elseif not self.countChooseIgnoreItemNumLimit then
        useMax = math.min(itemNum, useMax)
    end
    if showMultipleMsg
        and self.countChoose_maxCount
        and self.chooseCount == self.countChoose_maxCount then
        MsgManager.ShowMsgByIDTable(1281)
    end
    if useMax < self.chooseCount or self.chooseCount < 1 then
        self.chooseCount = math.clamp(self.chooseCount, 1, useMax)
        self.countChoose_CountInput.value = self.chooseCount
    end
    if self.itemcell and not self.dontUpdateCellCount then
        self.itemcell:UpdateNumLabel(self.chooseCount)
    end
    self:_helpActiveButton(self.chooseCount < useMax, self.countChoose_AddButton_Sp,
        self.countChoose_AddButton_Collider)
    self:_helpActiveButton(1 < self.chooseCount, self.countChoose_MinusButton_Sp,
        self.countChoose_MinusButton_Collider)
end

function ItemTipBaseCell:QuickMinusAddUseCount(open)
    if open then
        TimeTickManager.Me():CreateTick(0, 100, self.DoMinusUseCount, self, 12)
    else
        TimeTickManager.Me():ClearTick(self, 12)
    end
end

function ItemTipBaseCell.IsFreeFire(guid)
    local from_me = guid ~= nil and nil ~= BagProxy.Instance:GetItemByGuid(guid)
    return PvpProxy.Instance:IsFreeFire() and from_me
end

function ItemTipBaseCell:_helpActiveButton(b, sp, collider)
    sp.alpha = b and 1 or 0.5
    collider.enabled = b and true or false
end

local _SHOWBTN_ = false

function ItemTipBaseCell:SetData(data)
    self.hasMonthVIP = ServiceUserEventProxy.Instance:AmIMonthlyVIP()
    self.showFullAttr = data and data.showFullAttr or false
    self.equipBuffUpSource = data and data.equipBuffUpSource or nil
    self.data = data
    self:UpdateTopInfo()
    self:UpdateAttriContext()
end

function ItemTipBaseCell:UpdateTopInfo(data)
    if not data then
        data = self.data
    end
    if not data then
        return
    end
    do
        local typeConfig = Table_ItemType[data.staticData.Type]
        if self.typesprite then
            if not typeConfig or not typeConfig.icon or typeConfig.icon == "" then
                self.typesprite.gameObject:SetActive(false)
            else
                self.typesprite.gameObject:SetActive(true)
                IconManager:SetUIIcon(Table_ItemType[data.staticData.Type].icon, self.typesprite)
                self.typesprite:MakePixelPerfect()
            end
        end
        if self.typeLabel then
            if data:IsExtraction() then
                self.typeLabel.text = ZhString.ItemTip_ItemType_Extraction
            else
                self.typeLabel.text = typeConfig and ItemUtil.GetItemTypeName(data.staticData) or ""
            end
        end
        if self.equipTip then
            self.equipTip:SetActive(data.equiped == 1)
        end
        if self.itemcell then
            if data.staticData.Type == 610 and not self.dontUpdateCellCount then
                self.itemcell:ShowNum()
            end
            self.itemcell:SetData(data)
            if self.equipBuffUpSource and data.equipInfo then
                local withLimitBuffUpLv, withoutLimitBuffUpLv = data:GetStrengthBuffUpLevel(self.equipBuffUpSource)
                if not withoutLimitBuffUpLv then
                    withoutLimitBuffUpLv = 0
                end
                local player = self.equipBuffUpSource
                    and SceneCreatureProxy.FindCreature(self.equipBuffUpSource)
                    or Game.Myself
                local strengthLv = BlackSmithProxy.CalculateBuffUpLevel(data.equipInfo.strengthlv,
                    player.data.userdata:Get(UDEnum.ROLELEVEL), withLimitBuffUpLv,
                    withoutLimitBuffUpLv)
                self.itemcell:UpdateStrengthLevel(strengthLv,
                    0 < withLimitBuffUpLv + withoutLimitBuffUpLv)
                local withExtraLimitBuffUpLv = nil
                withLimitBuffUpLv, withoutLimitBuffUpLv, withExtraLimitBuffUpLv = data:GetRefineBuffUpLevel(self.equipBuffUpSource)
                local siteConfig = GameConfig.EquipType[data.equipInfo.equipData.EquipType]
                local pos = siteConfig and siteConfig.site[1]
                local capLv = BlackSmithProxy.Instance:GetEquipCapLevel(pos, playerId)
                local refineLv = BlackSmithProxy.CalculateBuffUpLevel(data.equipInfo.refinelv,
                    BlackSmithProxy.Instance:MaxRefineLevelByData(data.staticData),
                    withLimitBuffUpLv, withoutLimitBuffUpLv, capLv, withExtraLimitBuffUpLv)
                self.itemcell:UpdateRefineLevel(refineLv,
                    0 < withLimitBuffUpLv + withoutLimitBuffUpLv + withExtraLimitBuffUpLv)
                if self.itemcell.nameLab then
                    self.itemcell.nameLab.text = data:GetName(nil, nil, self.equipBuffUpSource)
                end
            end
        end
        if data.equipInfo then
            local replaceValue = data.equipInfo:GetReplaceValues()
            if 0 < replaceValue then
                self:SetReplaceInfo(ZhString.Itemtip_EquipScore .. replaceValue)
            else
                self:SetReplaceInfo()
            end
        else
            self:SetReplaceInfo()
        end
        if data.equiped == 1 and data.equipInfo and self.showFullAttr then
            local replaceEquipInfo = data:Clone().equipInfo
            replaceEquipInfo.refinelv = MaxRefine
            self.itemcell:UpdateEquipInfo(data, replaceEquipInfo)
        end
        self:UpdateGetPathBtn(data)
    end
end

function ItemTipBaseCell:UpdateGetPathBtn(data)
    if not self.getPathBtn or not data.staticData then
        return
    end
    do
        local staticId = data.staticData.id
        local gainData = GainWayTipProxy.Instance:GetDataByStaticID(staticId)
        if data and data:IsExtraction() then
            gainData = nil
        end
        if data.IsCollectorCard and data:IsCollectorCard() then
            gainData = nil
        end
        if GainWayTipProxy.V1 then
            self.getPathBtn:SetActive(gainData ~= nil)
        else
            self.getPathBtn:SetActive(gainData ~= nil
                and 0 < #gainData.datas
                and GameConfig.MoneyId.Zeny ~= staticId)
        end
    end
end

function ItemTipBaseCell:SetReplaceInfo(text)
    local y = 148
    if self.replaceInfo then
        local isEmpty = StringUtil.IsEmpty(text)
        self.replaceInfo:SetActive(not isEmpty)
        if not isEmpty then
            y = 125
            self.replaceLab.text = text
        end
    end
    if not self.centerTop then
        return
    end
    self.centerTop.transform.localPosition = LuaGeometry.GetTempVector3(0, y, 0)
    if self.main then
        self.main:UpdateAnchors()
    end
end

function ItemTipBaseCell:ActiveText(text, active)
    return active and text or string.format("[c]%s%s[-][/c]", ItemTipInactiveColorStr, text)
end

function ItemTipBaseCell:UpdateAttriContext()
    TableUtility.TableClear(self.contextDatas)
    _SHOWBTN_ = self.data and (self.data.showButton == "bag" or self.data.showButton == "equip")
    if self.data then
        self:UpdateItemCountInfo(self.data)
        self:UpdateNoPileItemInfo(self.data)
        self:UpdateNormalItemInfo(self.data)
        self:UpdateEquipAttriInfo(self.data)
        self:UpdateComposeInfo(self.data)
        self:UpdateCardAttriInfo(self.data)
        self:UpdateShadowCardEffectTip(self.data)
        self:UpdateFoodInfo(self.data)
        self:UpdatePetEggInfo(self.data)
        self:UpdateCodeInfo(self.data)
        self:UpdateSecretLandGemInfo(self.data)
        self:UpdateMemoryAttrInfo(self.data)
    end
    self:ResetAttriDatas()
end

function ItemTipBaseCell:UpdateShadowCardEffectTip(data)
    if data and data.IsShadowCard and data:IsShadowCard() then
        self.contextDatas[ItemTipAttriType.ShadowCardEffectTip] = {
            label = string.format("ExtraDesc:%s", ZhString.ItemTip_ShadowCardNoStackTip),
            hideline = true
        }
    end
end

function ItemTipBaseCell:_bHairType(type)
    local hairConfig = GameConfig.HairType
    if nil == hairConfig then
        return false
    end
    for _, v in pairs(hairConfig) do
        if type == v then
            return true
        end
    end
    return false
end

function ItemTipBaseCell:UpdateItemCountInfo(data)
    if not data then
        return
    end
    if not data.showCount then
        return
    end
    local count = data.num or 0
    self.contextDatas[ItemTipAttriType.OwnCount] = {
        label = string.format(ZhString.FoodScoreTip_CurNumFormat, count),
        hideline = false
    }
end

function ItemTipBaseCell:UpdateNoPileItemInfo(data)
    if not data then
        return
    end
    if data:IsNoPileSlot() then
        local labels = { ZhString.ItemTip_NoPile }
        if data.IsCollectorCard and data:IsCollectorCard() then
            table.insert(labels, ZhString.ItemTip_CollectorCardSpecial)
        end
        self.contextDatas[ItemTipAttriType.NoPile] = { label = labels, hideline = false }
    else
        self.contextDatas[ItemTipAttriType.NoPile] = nil
    end
end

function ItemTipBaseCell:PreUpdateNormalItemInfo(data)

end

local NOSHOW_GETLIMIT_IDMAP = { [5503] = 1 }
local bagTypeStorageTipMap = nil

function ItemTipBaseCell:UpdateNormalItemInfo(data)
    local sData = data and data.staticData
    if not sData then
        return
    end
    self:PreUpdateNormalItemInfo(data)
    local isExtraction = data.IsExtraction and data:IsExtraction()
    local itemid = sData.id
    if sData.Level and 0 < sData.Level then
        local tbl = { hideline = true }
        local label = ZhString.ItemTip_LimitLv .. sData.Level
        if MyselfProxy.Instance:RoleLevel() < sData.Level then
            label = string.format("[c]%s%s[-][/c]", ItemTipBanRedColorStr, label)
        end
        tbl.label = label
        self.contextDatas[ItemTipAttriType.MonsterLevel] = tbl
    end
    local iscollection = AdventureDataProxy.Instance:CheckItemIsCollection(data)
    if iscollection then
        local tipMap = GameConfig.ItemQualityDesc
        if tipMap and tipMap[sData.Quality] then
            self.contextDatas[ItemTipAttriType.EquipCollectionLv] = {
                hideline = true,
                label = string.format(ZhString.ItemTip_EquipCollectionLv, tipMap[sData.Quality])
            }
        end
    end
    if nil == data.equipInfo then
        if sData.Type == 48 or sData.Type == 49 then
            local proInfo = {}
            local proban = true
            local prostr = ""
            local pros = Table_UseItem[sData.id] and Table_UseItem[sData.id].Class
            local myPro = MyselfProxy.Instance:GetMyProfession()
            local myTypeBranch = ProfessionProxy.GetTypeBranchFromProf(myPro)
            if nil == pros or #pros <= 0 or data:IsExtraction() then
                proban = false
                prostr = ZhString.ItemTip_AllPro
            else
                for i = 1, #pros do
                    if myTypeBranch == ProfessionProxy.GetTypeBranchFromProf(pros[i])
                        and pros[i] <= myPro then
                        proban = false
                    end
                    if Table_Class[ pros[i] ] then
                        prostr = prostr
                            .. ProfessionProxy.GetProfessionName(pros[i],
                                MyselfProxy.Instance:GetMySex())
                    end
                    if i ~= #pros then
                        prostr = prostr .. "/"
                    end
                end
            end
            if proban then
                proInfo.label = string.format("[c]%s%s%s[-][/c]", ItemTipBanRedColorStr,
                    ZhString.ItemTip_Profession, prostr)
            else
                proInfo.label = string.format("[c]%s%s[-][/c]%s", ItemTipProfessionPrefixColorStr,
                    ZhString.ItemTip_Profession, prostr)
            end
            self.contextDatas[ItemTipAttriType.EquipJobs] = proInfo
        end
    end
    local bHairType = self._bHairType(sData.Type)
    if not bHairType then
        local tradeSell = { hideline = true }
        if not data.CanTrade or not data:CanTrade() or data:IsExtraction() then
            tradeSell.label = string.format("[c]%s%s%s[-][/c]", ItemTipInactiveColorStr,
                ZhString.ItemTip_TradePrice, ZhString.ItemTip_NoTradeTip)
        else
            local isOverTime = FunctionItemTrade.Me():IsRequireOverTime(self.data)
            if isOverTime then
                tradeSell.label = ZhString.ItemTip_TradePrice .. ZhString.ItemTip_TradePriceWait
                TimeTickManager.Me():CreateOnceDelayTick(1000,
                    function(self)
                        FunctionItemTrade.Me():GetTradePrice(self.data, nil, nil, AllTradeType)
                    end,
                    self, 100001)
            else
                local price = FunctionItemTrade.Me():GetTradePrice(self.data, nil, nil, AllTradeType)
                if price == 0 then
                    tradeSell.label = ZhString.ItemTip_TradePrice .. ZhString.ItemTip_TradePriceWait
                else
                    tradeSell.label = string.format("%s{priceicon=100,%s}",
                        ZhString.ItemTip_TradePrice, price)
                end
            end
        end
        self.contextDatas[ItemTipAttriType.TradePrice] = tradeSell
    end
    if data:IsExtraction() then
        self.contextDatas[ItemTipAttriType.TradePrice] = {
            hideline = true,
            label = string.format("[c]%s%s%s[-][/c]", ItemTipInactiveColorStr,
                ZhString.ItemTip_TradePrice, ZhString.ItemTip_NoTradeTip)
        }
    end
    if not bHairType then
        local price = sData.SellPrice or 0
        if 0 < price and sData.NoSale ~= 1 then
            local highLightFlag = IsSellPriceHighlight(price) and SellPriceHighlightFlag or ""
            local sellBtnFlag = self:CanShowSellPriceButton(data) and SellPriceButtonFlag or ""
            self.contextDatas[ItemTipAttriType.SellPrice] = {
                label = string.format("%s{priceicon=100,%s,%s,%s}", ZhString.ItemTip_SellPrice,
                    price, highLightFlag, sellBtnFlag),
                hideline = true,
                priceIndicatorBtnCb = function(btnFlag)
                    if btnFlag == SellPriceButtonFlag then
                        FunctionNpcFunc.Sell(nil, 1)
                    end
                end
            }
        end
    end
    local hidePath = data.hidePath
    local isCollectorCard = data.IsCollectorCard and data:IsCollectorCard()
    if self.getPathBtn ~= nil
        and not isExtraction
        and not isCollectorCard
        and GameConfig.MoneyId.Zeny ~= itemid
        and not hidePath then
        local getWayData = GainWayTipProxy.Instance:GetDataByStaticID(itemid)
        if getWayData and 0 < #getWayData.datas then
            self.contextDatas[ItemTipAttriType.GetWay] = {
                hideline = true,
                singleButton = {
                    text = ZhString.TipLabelCell_GetWay,
                    onClicked = function()
                        if self.ShowGainWayTip then
                            self:ShowGainWayTip()
                        else
                            self:PassEvent(ItemTipEvent.ShowGetPath, self)
                        end
                    end
                }
            }
            local lastCell = self.contextDatas[ItemTipAttriType.SellPrice]
                or self.contextDatas[ItemTipAttriType.TradePrice]
            if lastCell then
                lastCell.hideline = false
            end
        end
    end
    if not sData.Desc or sData.Desc == "" then
        local desc = {}
        local descStr = ""
        if data:IsSelectRewardPackage() then
            local rewards = ItemUtil.GetRewardSelectContent(data.staticData.id)
            descStr = StringUtil.ParseItemsToClickUrl(rewards)

            function desc.clickurlcallback(url)
                if string.sub(url, 1, 6) == "itemid" then
                    self:PassEvent(ItemTipEvent.ClickItemUrl, string.sub(url, 8))
                    return
                else
                    return
                end
            end
        end
        if descStr and descStr ~= "" then
            desc.label = ZhString.ItemTip_Desc .. descStr
            self.contextDatas[ItemTipAttriType.Desc] = desc
        end
    else
        local desc = {}
        local descStr = sData.Desc

        local function handleItemIdClick(desc, descStr)
            descStr = StringUtil.AdaptItemIdClickUrl(descStr)

            function desc.clickurlcallback(url)
                if string.sub(url, 1, 6) ~= "itemid" then
                    return
                end
                if string.find(url, "+") then
                    self:PassEvent(ItemTipEvent.ClickItemUrl, string.sub(url, 8))
                else
                    self:PassEvent(ItemTipEvent.ClickItemUrl, tonumber(string.sub(url, 8)))
                end
            end

            return descStr
        end

        if not data.IsLoveLetter or not data:IsLoveLetter() then
            if data:IsMarryInviteLetter() then
                local weddingData = data.weddingData
                local timeStr = os.date(ZhString.ItemTip_WeddingCememony_TimeFormat,
                    weddingData.starttime)
                descStr = string.format(descStr, weddingData.myname, weddingData.partnername,
                    timeStr)
            elseif data:IsSelectRewardPackage() then
                local rewards = ItemUtil.GetRewardSelectContent(data.staticData.id)
                descStr = StringUtil.ParseItemsToClickUrl(rewards)

                function desc.clickurlcallback(url)
                    if string.sub(url, 1, 6) == "itemid" then
                        self:PassEvent(ItemTipEvent.ClickItemUrl, string.sub(url, 8))
                        return
                    else
                        return
                    end
                end
            elseif StringUtil.HasItemIdToClick(descStr) then
                descStr = handleItemIdClick(desc, descStr)
            elseif data.cup_name == nil then
                if StringUtil.HasPreviewToClick(descStr) then
                    descStr = StringUtil.AdaptItemPreviewClickUrl(descStr)

                    function desc.clickurlcallback(url)
                        if self.OnClickPreview then
                            self:OnClickPreview()
                        end
                    end
                elseif StringUtil.HasBufferIdToClick(descStr) then
                    descStr = StringUtil.AdaptBuffIdClickUrl(descStr)

                    function desc.clickurlcallback(url)
                        if string.sub(url, 1, 11) == "enchantbuff" then
                            self:PassEvent(ItemTipEvent.ClickBufferUrl, sData.id)
                            return
                        else
                            return
                        end
                    end
                elseif data:IsRedPacket() then
                    local sData2 = Table_RedPacket[data.staticData.id]
                    if sData2 and sData2.source == "gvg_new" then
                        if data.redPacketData then
                            local config = GvgProxy.GetStrongHoldStaticData(data.redPacketData.gvg_cityid)
                            local cityType = config and config.CityType or 0
                            local cityData = GameConfig.GvgNewConfig.citytype_data[cityType]
                            local maxBlessNum = cityData and cityData.praise_red_packet_cnt or 0
                            local maxRedPacketNum = RedPacketProxy.Instance:GetGVGNewMaxRedPacketNum()
                            local gvgPlayerNum = data.redPacketData.gvg_charids
                                and #data.redPacketData.gvg_charids
                                or 0
                            maxBlessNum = math.min(maxBlessNum, gvgPlayerNum)
                            if sData2.multi_item then
                                local descSubStr = ZhString.RedPacket_SubDesc
                                local count = #sData2.multi_item
                                for i = 1, count do
                                    local data2 = sData2.multi_item[i]
                                    local rawNum = RedPacketProxy.Instance:GetGVGNewRedPacketMultiItemRawNum(gvgPlayerNum,
                                        maxBlessNum, maxRedPacketNum, data2.item_count,
                                        data2.group_count)
                                    if 0 < rawNum then
                                        descSubStr = descSubStr
                                            .. string.format("[itemid]%s[/itemid]*%s", data2.itemid,
                                                rawNum)
                                        if i < count then
                                            descSubStr = descSubStr .. "、"
                                        end
                                    end
                                end
                                descStr = string.format(descStr, descSubStr)
                                descStr = handleItemIdClick(desc, descStr)
                            end
                        else
                            descStr = string.format(descStr, "")
                        end
                    end
                end
            else
                descStr = string.format(descStr, data.cup_name)
            end
        else
            local time = os.date("*t", data.createtime)
            descStr = string.format(descStr, data.loveLetter.name, time.year, time.month, time.day)
        end
        desc.label = ZhString.ItemTip_Desc .. descStr
        self.contextDatas[ItemTipAttriType.Desc] = desc
    end
    local itemRefConfig = Table_ItemRef[itemid]
    if itemRefConfig then
        local forbid = false
        if itemRefConfig.Menu_ID and not FunctionUnLockFunc.Me():CheckCanOpen(itemRefConfig.Menu_ID) then
            forbid = true
        end
        if itemRefConfig.Time_ID
            and not FunctionUnLockFunc.checkFuncTimeValid(itemRefConfig.Time_ID) then
            forbid = true
        end
        if forbid then
            local lockDesc = {
                hideline = true,
                label = string.format("[c]%s%s%s[-][/c]", ItemTipBanRedColorStr,
                    ZhString.ItemTip_ConditionForbid, itemRefConfig.LockDesc)
            }
            self.contextDatas[ItemTipAttriType.ConditionForbid] = lockDesc
        end
    end
    local limitCfg = sData.GetLimit
    if NOSHOW_GETLIMIT_IDMAP[sData.id] == nil and limitCfg and limitCfg.type ~= nil then
        local getLimitData = {}
        local limitCount = ItemData.Get_GetLimitCount(sData.id)
        if LimitCheckCfg and LimitCheckCfg[sData.id] then
            local effectID = nil
            local effectConfig = LimitCheckCfg[sData.id]
            for i = 1, #effectConfig do
                local lv = TechTreeProxy.Instance:GetCurLevelOfLeaf(effectConfig[i].leafid)
                effectID = effectConfig[i].effectIDs[lv]
                if lv and effectID then
                    local params = Table_TechTreeEffect[effectID]
                        and Table_TechTreeEffect[effectID].Params
                        or {}
                    for j = 1, #params do
                        if params[j].extra_count then
                            limitCount = limitCount + params[j].extra_count
                        end
                    end
                end
            end
        end
        getLimitData.label = string.format("%s%s 0/%s", ItemData.GetLimitPrefixFromCfg(limitCfg),
            ZhString.ItemTip_GetLimit, limitCount)
        self.contextDatas[ItemTipAttriType.UseLimit] = getLimitData
        local source = limitCfg.source
        if limitCfg.uniform_source == 1 then
            source = { source[1] }
        end
        ServiceItemProxy.Instance:CallGetCountItemCmd(itemid, nil, source)
    end
    local group = GameConfig.AbyssDragon.SharedRewardGroup
    if group then
        for k, v in pairs(group) do
            local itemIds = v.ItemIds
            if itemIds and 0 < #itemIds and 0 < TableUtility.ArrayFindIndex(itemIds, sData.id) then
                local getLimitData = {}
                local limitCount = v.Max
                local count = 0
                if k == "JoinReward" then
                    local accVarValueByType = MyselfProxy.Instance:GetAccVarValueByType(Var_pb.EACCVARTYPE_ABYSS_DRAGON_PASS_REWARD)
                    count = accVarValueByType or 0
                elseif k == "MvpReward" then
                    local accVarValueByType = MyselfProxy.Instance:GetAccVarValueByType(Var_pb.EACCVARTYPE_ABYSS_DRAGON_MVP)
                    count = accVarValueByType or 0
                end
                getLimitData.label = string.format("%s%s %s/%s", ZhString.ItemTip_GetLimit_Week,
                    ZhString.ItemTip_GetLimit, count, limitCount)
                self.contextDatas[ItemTipAttriType.UseLimit] = getLimitData
                break
            end
        end
    end
    local needManualShow = false
    local inManualStr, inManualRefineStrs, unlockManualStr = nil
    local inManual = false
    local unlockManual = false
    if data:IsFashion() then
        local groupId = Table_Equip[sData.id] and Table_Equip[sData.id].GroupID
        if groupId then
            local fakeItemData = Table_Item[groupId]
            needManualShow = type(fakeItemData.AdventureValue) == "number"
                and fakeItemData.AdventureValue ~= 0
            inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(fakeItemData,
                ZhString.ItemTip_ChAnd)
            unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(fakeItemData,
                ZhString.ItemTip_ChAnd)
            inManual = AdventureDataProxy.Instance:IsFashionStored(groupId)
            unlockManual = AdventureDataProxy.Instance:IsFashionUnlock(groupId)
        else
            needManualShow = type(sData.AdventureValue) == "number" and sData.AdventureValue ~= 0
            inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(sData,
                ZhString.ItemTip_ChAnd)
            unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(sData,
                ZhString.ItemTip_ChAnd)
            inManual = AdventureDataProxy.Instance:IsFashionStored(sData.id)
            unlockManual = AdventureDataProxy.Instance:IsFashionUnlock(sData.id)
            local advData = AdventureDataProxy.Instance:GetItemByStaticIDFromBag(sData.id,
                SceneManual_pb.EMANUALTYPE_FASHION)
            local savedItem = advData and advData.savedItemDatas and advData.savedItemDatas[1]
            inManualRefineStrs = AdventureDataProxy.Instance:getIntoPackageRefineRewardStr(sData,
                ZhString.ItemTip_ChAnd, inManual, savedItem and savedItem.equipInfo.refinelv)
        end
    elseif data:IsPic() then
        local pCData = sData.ComposeID and Table_Compose[sData.ComposeID]
        if pCData then
            local picToId = pCData.Product.id
            local psData = Table_Item[picToId]
            local groupId = Table_Equip[psData.id] and Table_Equip[psData.id].GroupID
            if groupId then
                local fakeItemData = Table_Item[groupId]
                needManualShow = type(fakeItemData.AdventureValue) == "number"
                    and fakeItemData.AdventureValue ~= 0
                inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(fakeItemData,
                    ZhString.ItemTip_ChAnd)
                unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(fakeItemData,
                    ZhString.ItemTip_ChAnd)
                inManual = AdventureDataProxy.Instance:IsFashionStored(groupId)
                unlockManual = AdventureDataProxy.Instance:IsFashionUnlock(groupId)
            else
                needManualShow = type(psData.AdventureValue) == "number"
                    and psData.AdventureValue ~= 0
                inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(Table_Item[picToId],
                    ZhString.ItemTip_ChAnd)
                unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(Table_Item[picToId],
                    ZhString.ItemTip_ChAnd)
                inManual = AdventureDataProxy.Instance:IsFashionStored(picToId)
                unlockManual = AdventureDataProxy.Instance:IsFashionUnlock(picToId)
                local advData = AdventureDataProxy.Instance:GetItemByStaticIDFromBag(picToId,
                    SceneManual_pb.EMANUALTYPE_FASHION)
                local savedItem = advData and advData.savedItemDatas and advData.savedItemDatas[1]
                inManualRefineStrs = AdventureDataProxy.Instance:getIntoPackageRefineRewardStr(psData,
                    ZhString.ItemTip_ChAnd, inManual, savedItem and savedItem.equipInfo.refinelv)
            end
        end
    elseif data:IsHomePic() then
        local pCData = sData.ComposeID and Table_Compose[sData.ComposeID]
        if pCData then
            local picToId = pCData.Product.id
            needManualShow = true
            inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(Table_Item[picToId],
                ZhString.ItemTip_ChAnd)
            unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(Table_Item[picToId],
                ZhString.ItemTip_ChAnd)
            inManual = AdventureDataProxy.Instance:IsFurnitureStored(picToId)
            unlockManual = AdventureDataProxy.Instance:IsFurnitureUnlock(picToId)
        end
    elseif data:IsCard() then
        needManualShow = true
        inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        inManual = AdventureDataProxy.Instance:IsCardStored(sData.id)
        unlockManual = AdventureDataProxy.Instance:IsCardUnlock(sData.id)
    elseif data:IsFurniture() or data:IsHomeMatetial() then
        needManualShow = true
        inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        inManual = AdventureDataProxy.Instance:IsFurnitureStored(sData.id)
        unlockManual = AdventureDataProxy.Instance:IsFurnitureUnlock(sData.id)
    elseif data:IsMount() or data:IsMountPet() then
        needManualShow = true
        local groupId = Table_Equip[sData.id] and Table_Equip[sData.id].GroupID
        local staticData = groupId and Table_Item[groupId] or sData
        inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(staticData,
            ZhString.ItemTip_ChAnd)
        unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(staticData,
            ZhString.ItemTip_ChAnd)
        inManual = AdventureDataProxy.Instance:IsMountStored(staticData.id)
        unlockManual = AdventureDataProxy.Instance:IsMountUnlock(staticData.id)
    elseif data:IsToy() then
        needManualShow = true
        inManualStr = AdventureDataProxy.Instance:getIntoPackageRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        unlockManualStr = AdventureDataProxy.Instance:getUnlockRewardStr(sData,
            ZhString.ItemTip_ChAnd)
        inManual = AdventureDataProxy.Instance:IsToyStored(sData.id)
        unlockManual = AdventureDataProxy.Instance:IsToyUnlock(sData.id)
    end
    if needManualShow then
        local manual = { label = {} }
        if inManualStr == nil or inManualStr == "" then
            inManualStr = ZhString.ItemTip_None
        end
        if not data:IsHomePic() and not data:IsFurniture() and not data:IsHomeMatetial() or inManual then
            table.insert(manual.label,
                self:ActiveText(ZhString.ItemTip_ManualInTip .. inManualStr, inManual))
        end
        if (data:IsFashion() or data:IsPic()) and inManualRefineStrs then
            for i = 1, #inManualRefineStrs do
                table.insert(manual.label, inManualRefineStrs[i])
            end
        end
        if unlockManualStr == nil or unlockManualStr == "" then
            unlockManualStr = ZhString.ItemTip_None
        end
        table.insert(manual.label,
            self:ActiveText(ZhString.ItemTip_ManualUnlockTip .. unlockManualStr, unlockManual))
        self.contextDatas[ItemTipAttriType.UnLockInfo] = manual
    end
    local weddingData = self.data.weddingData
    if (data:IsMarriageCertificate() or data:IsMarriageRing()) and weddingData then
        local contextDatas = self.contextDatas
        local Desc = ItemTipAttriType.Desc
        local tbl = {}
        local Desc2 = sData.Desc
        local format = string.format
        local ItemTip_WeddingTip = ZhString.ItemTip_WeddingTip
        local myname = weddingData.myname
        local value = weddingData.partnername or ""
        local date = os.date
        local str = "%Y/%m/%d"
        local value2 = weddingData.weddingtime or 0
        local label = { Desc2, format(ItemTip_WeddingTip, myname, value, date(str, value2)) }
        tbl.label = label
        contextDatas[Desc] = tbl
    end
    if sData.NoStorage and 0 < sData.NoStorage then
        if sData.NoStorage ~= 1 or not BranchMgr.IsJapan() then
            if not bagTypeStorageTipMap then
                bagTypeStorageTipMap = {
                    [BagProxy.BagType.Storage] = ZhString.ItemTip_CommonStorage,
                    [BagProxy.BagType.PersonalStorage] = ZhString.ItemTip_PersonStorage,
                    [BagProxy.BagType.Barrow] = ZhString.ItemTip_BarrowStorage,
                    [BagProxy.BagType.Home] = ZhString.ItemTip_HomeStorage
                }
            end
            local noStroage = {}
            local asTable = LuaStringBuilder.CreateAsTable()
            local index = 0

            local function addStorageDesc(d, bagType)
                if d:CanStorage(bagType) then
                    return
                end
                if 0 < index then
                    asTable:Append("/")
                end
                asTable:Append(bagTypeStorageTipMap[bagType])
                index = index + 1
            end

            addStorageDesc(data, BagProxy.BagType.Storage)
            addStorageDesc(data, BagProxy.BagType.PersonalStorage)
            addStorageDesc(data, BagProxy.BagType.Barrow)
            addStorageDesc(data, BagProxy.BagType.Home)
            noStroage.label = string.format(ZhString.ItemTip_NoStorage, asTable:ToString())
            self.contextDatas[ItemTipAttriType.NoStorage] = noStroage
            asTable:Destroy()
        end
    end
    local useItemData = Table_UseItem[itemid]
    if useItemData then
        if useItemData.WeekLimit or useItemData.DailyLimit then
            local str = nil
            if useItemData.WeekLimit then
                str = string.format(ZhString.ItemTip_UseTimeWeekLimit, 0, useItemData.WeekLimit)
            elseif useItemData.DailyLimit then
                str = string.format(ZhString.ItemTip_UseTimeDayLimit, 0, useItemData.DailyLimit)
            end
            self.contextDatas[ItemTipAttriType.UseLimit] = { label = str }
            local str2 = "CallUseCountItemCmd"
            local Instance = ServiceItemProxy.Instance
            Instance[str2](Instance, self.data.staticData.id)
        end
        local tipInfo = useItemData.TipsInfo
        if tipInfo then
            for i = 1, #tipInfo do
                if tipInfo[i] == 1 then
                    local catchMap = Game.Myself
                    if catchMap then
                        local str = "Get"
                        local userdata = Game.Myself.data.userdata
                        catchMap = userdata[str](userdata, UDEnum.SAVEMAP)
                    end
                    local catchData = Table_Map[catchMap]
                    if catchMap and catchData then
                        self.contextDatas[ItemTipAttriType.SpecialTip] = {
                            label = { ZhString.ItemTip_Position .. catchData.NameZh }
                        }
                    end
                end
            end
        end
        if useItemData.UseLimitTimes then
            local contextDatas = self.contextDatas
            local UseTime = ItemTipAttriType.UseTime
            local tbl = { hideline = true }
            tbl.label = string.format(ZhString.ItemTip_UseTime, data.usedtimes or 0,
                useItemData.UseLimitTimes)
            contextDatas[UseTime] = tbl
        end
    end
    if itemid == 5650 then
        local contextDatas = self.contextDatas
        local ObsidianSoulCrystalTip = ItemTipAttriType.ObsidianSoulCrystalTip
        local tbl = {}
        local format = string.format
        local ItemTip_DeadLv = ZhString.ItemTip_DeadLv
        local str = "Get"
        local userdata = Game.Myself.data.userdata
        local result = format(ItemTip_DeadLv, userdata[str](userdata, UDEnum.DEADLV))
        local format2 = string.format
        local ItemTip_DeadCoinNum = ZhString.ItemTip_DeadCoinNum
        local str2 = "Get"
        local userdata2 = Game.Myself.data.userdata
        local result2 = format2(ItemTip_DeadCoinNum, userdata2[str2](userdata2, UDEnum.DEADCOIN),
            GameConfig.Dead.max_deadcoin)
        local format3 = string.format
        local ItemTip_TodayGet = ZhString.ItemTip_TodayGet
        local str3 = "getVarValueByType"
        local Instance = MyselfProxy.Instance
        local value = Instance[str3](Instance, Var_pb.EVARTYPE_DEAD_COIN) or 0
        local label = { result, result2, format3(ItemTip_TodayGet, value) }
        tbl.label = label
        contextDatas[ObsidianSoulCrystalTip] = tbl
    end
    if data:IsFurniture() then
        local furnitureSData = Table_HomeFurniture[itemid]
        if furnitureSData then
            local str = "GetAreaLimitStr"
            local Instance = HomeProxy.Instance
            local limitStr = Instance[str](Instance,
                furnitureSData.AreaForceLimit or furnitureSData.AreaLimit)
            local contextDatas = self.contextDatas
            local FurnitureInfo = ItemTipAttriType.FurnitureInfo
            local tbl = {}
            local format = string.format(ZhString.HomeBuilding_Score, furnitureSData.HomeScore or 0)
            local format2 = string.format
            local HomeBuilding_GridSize = ZhString.HomeBuilding_GridSize
            local value = furnitureSData.Col or 0
            local value2 = furnitureSData.Row or 0
            local label = {
                format, format2(HomeBuilding_GridSize, value, value2),
                string.format(ZhString.HomeBuilding_PlaceLimit, limitStr)
            }
            tbl.label = label
            contextDatas[FurnitureInfo] = tbl
        end
    elseif data:IsHomeMatetial() then
        local homeMatSData = Table_HomeFurnitureMaterial[itemid]
        if homeMatSData then
            local str = "GetAreaLimitStr"
            local Instance = HomeProxy.Instance
            local limitStr = Instance[str](Instance,
                homeMatSData.AreaForceLimit or homeMatSData.AreaLimit)
            local contextDatas = self.contextDatas
            local FurnitureInfo = ItemTipAttriType.FurnitureInfo
            local tbl = {}
            local format = string.format
            local HomeBuilding_Score = ZhString.HomeBuilding_Score
            local value = homeMatSData.HomeScore or 0
            local label = {
                format(HomeBuilding_Score, value),
                string.format(ZhString.HomeBuilding_PlaceLimit, limitStr)
            }
            tbl.label = label
            contextDatas[FurnitureInfo] = tbl
        end
    end
    if not data:IsSnowGem() then
        return
    end
    do
        local snowGemAttrData = ItemTipBaseCell.GetSnowGemAttrByItemData(data, self)
        if snowGemAttrData then
            if snowGemAttrData.basicAttr then
                self.contextDatas[ItemTipAttriType.SnowGemAttr] = snowGemAttrData.basicAttr
            end
            if snowGemAttrData.advAttr then
                self.contextDatas[ItemTipAttriType.SnowGemAdvAttr] = snowGemAttrData.advAttr
            end
        end
        local snowGemProfession = ItemTipBaseCell.GetSnowGemProfession(data)
        if snowGemProfession then
            self.contextDatas[ItemTipAttriType.EquipJobs] = snowGemProfession
        end
    end
end

function ItemTipBaseCell.EffectSort(a, b)
    return a[1] < b[1]
end

function ItemTipBaseCell:UpdateEquipAttriInfo(data)
    local equipInfo = data.equipInfo
    local propMap = Game.Config_PropName
    if equipInfo then
        local singleData = ItemTipBaseCell.GetEquipDecomposeTip(equipInfo)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipDecomposeTip] = singleData
        end
        if data:IsMount() or data:IsMountPet() then
            local speed = ItemTipBaseCell.GetSpeedUp()
            if 0 < speed then
                self.contextDatas[ItemTipAttriType.MountSpeedUp] = {
                    label = string.format(ZhString.ItemTip_MountSpeedUp, speed * 100)
                }
            end
        elseif not data:IsFashion() then
            if data:IsRarePersonalArtifact() then
                singleData = ItemTipBaseCell.GetPersonalArtifactAttriByItemData(data)
                if singleData then
                    self.contextDatas[ItemTipAttriType.EquipSpecial] = singleData
                end
            else
                local attrColorStr = data.snowStoreMode and ItemTipEquipAttriVStrColorStr_
                    or ItemTipEquipAttriVStrColorStr
                singleData = ItemTipBaseCell.GetEquipBaseAttriByItemData(data, nil, attrColorStr)
                if singleData then
                    self.contextDatas[ItemTipAttriType.EquipBaseAttri] = singleData
                end
                singleData = ItemTipBaseCell.GetEquipPvpBaseAttri(equipInfo, nil, attrColorStr)
                if singleData then
                    self.contextDatas[ItemTipAttriType.Pvp_EquipBaseAttri] = singleData
                end
                local lotterData, nextlotteryData = LotteryProxy.Instance:GetEquipLotteryShowDatas(data.staticData.id)
                if nextlotteryData then
                    local nlotteryEffect = {}
                    for k, v in pairs(nextlotteryData.Attr) do
                        if propMap[k] then
                            local vstr = propMap[k].IsPercent == 1 and v * 100 .. "%" or v
                            vstr = string.format("[c][%s]+%s[-][/c]", attrColorStr, vstr)
                            local templab = string.format("%s%s%s", ItemTipDefaultUiIconPrefix,
                                propMap[k].PropName, vstr)
                            table.insert(nlotteryEffect, { propMap[k].id, templab })
                        end
                    end
                    if 0 < #nlotteryEffect then
                        table.sort(nlotteryEffect, ItemTipBaseCell.EffectSort)
                        local nextlottery = {
                            label = {
                                string.format(ZhString.ItemTip_EquipLotteryTip,
                                    nextlotteryData.Level[1])
                            }
                        }
                        local sb, effStr = LuaStringBuilder.CreateAsTable()
                        for i = 1, #nlotteryEffect do
                            effStr = nlotteryEffect[i][2]
                            if i < #nlotteryEffect then
                                sb:AppendLine(effStr)
                            else
                                sb:Append(effStr)
                            end
                        end
                        if 0 < sb:GetCount() then
                            nextlottery.label[2] = sb:ToString()
                        end
                        sb:Destroy()
                        self.contextDatas[ItemTipAttriType.NextEquipLotteryAttri] = nextlottery
                    end
                elseif lotterData then
                    self.contextDatas[ItemTipAttriType.NextEquipLotteryAttri] = {
                        label = ZhString.ItemTip_LotteryMaxTip
                    }
                end
            end
        end
        if data.staticData and data.staticData.Type == 4301 then
            singleData = ItemTipBaseCell.GetSnowCrownAttriByItemData(data, self.equipBuffUpSource)
            if singleData then
                self.contextDatas[ItemTipAttriType.SnowCrownAttri] = singleData
            end
        end
        singleData = ItemTipBaseCell.GetEquipQuenchByItemData(data)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipQuench] = singleData
        end
        singleData = ItemTipBaseCell.GetEquipStrengthRefineByItemData(data, nil,
            self.equipBuffUpSource, data.snowStoreMode)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipStrengthRefine] = singleData
        end
        singleData = ItemTipBaseCell.GetEquipSpecial(equipInfo, nil, data:GetAttrPercentByQuench(),
            data.snowStoreMode)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipSpecial] = singleData
        end
        singleData = ItemTipBaseCell.GetEquipRandomAttri(equipInfo, nil, data, self)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipRandomAttri] = singleData
        end
        singleData = ItemTipBaseCell.GetEquipEnchant(data, self.showFullAttr, self.equipBuffUpSource)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipEnchant] = singleData
        end
        local cardSlotNum = data.cardSlotNum
        local replaceCount = data.replaceCount or 0
        local flag_InRoleEquip, flag_InMainBag, CAN_cardSlot_Inlay, CAN_cardSlot_NewEquipReplace, SHOWBTN_cardSlot_Inlay, SHOWBTN_cardSlot_NewEquipReplace, tbl, equipCards, isShadowEquip, snowStoreMode, sb, isShadowCard, useInactiveColor, quality, cardLv, bufferIds, str, hasNormalCardInShadowEquip, str2, hasEquipedShadowCard, str3, isExtraction, str4
        if not cardSlotNum or not (0 < cardSlotNum) then
            if replaceCount and 0 < replaceCount then
                flag_InRoleEquip = data.equiped == 1
                flag_InMainBag = BagProxy.Instance:GetItemByGuid(data.id, BagProxy.BagType.MainBag)
                    ~= nil
                if flag_InRoleEquip or flag_InMainBag then
                    CAN_cardSlot_Inlay = FunctionItemFunc.CheckInlay(data) == ItemFuncState.Active
                else
                    CAN_cardSlot_Inlay = flag_InMainBag
                end
                CAN_cardSlot_NewEquipReplace = flag_InRoleEquip or flag_InMainBag
                SHOWBTN_cardSlot_Inlay = _SHOWBTN_ and CAN_cardSlot_Inlay
                SHOWBTN_cardSlot_NewEquipReplace = _SHOWBTN_ and CAN_cardSlot_NewEquipReplace
                tbl = { label = {} }
                equipCards = data.equipedCardInfo or _EmptyTable
                isShadowEquip = data:IsShadowEquip()
                snowStoreMode = data.snowStoreMode
                for i = 1, cardSlotNum do
                    sb = LuaStringBuilder.CreateAsTable()
                    if equipCards[i] then
                        isShadowCard = equipCards[i].IsShadowCard and equipCards[i]:IsShadowCard()
                            or false
                        useInactiveColor = snowStoreMode or isShadowEquip and not isShadowCard
                        if useInactiveColor then
                            table.insert(sb.content, 1, "[c]")
                            table.insert(sb.content, 2, ItemTipInactiveColorStr)
                        end
                        quality = equipCards[i].staticData.Quality
                        cardLv = equipCards[i].cardLv
                        if cardLv and 5 <= cardLv then
                            quality = 5
                        end
                        sb:Append(string.format("{equipcardicon=%d} ", quality))
                        if cardLv and 0 < cardLv then
                            sb:Append(string.format("+%s ", cardLv))
                        end
                        sb:Append(equipCards[i].staticData.NameZh)
                        if equipCards[i].IsCollectorCard and equipCards[i]:IsCollectorCard() then
                            sb:Append(ZhString.ItemData_CollectorCardSuffix)
                        end
                        sb:Append("\n")
                        bufferIds = equipCards[i]:GetCardBufferIds()
                        for j = 1, #bufferIds do
                            if not ItemUtil.CheckBuffNeedShow(bufferIds[j]) then
                                sb:Append(ItemTipBaseCell.FormatBufferStr(bufferIds[j]))
                                if j == #bufferIds and useInactiveColor then
                                    sb:Append("[-][/c]")
                                end
                                sb:Append("\n")
                            end
                        end
                        if sb.content[sb:GetCount()] == "\n" then
                            sb:RemoveLast()
                        end
                    else
                        sb:Append("{equipcardicon=0} [c]")
                        sb:Append(ItemTipInactiveColorStr)
                        sb:Append(ZhString.ItemTip_EmptyCardSlot)
                        sb:Append("[-][/c]")
                        if SHOWBTN_cardSlot_Inlay then
                            sb:Append(string.format("{inlinebutton=tab_icon_insert_s,empty-%d}", i))
                        end
                    end
                    table.insert(tbl.label, sb:ToString())
                    sb:Destroy()
                end
                for i2 = 1, replaceCount do
                    str = string.format("{equipcardicon=nil} [c]%s%s[-][/c]",
                        ItemTipInactiveColorStr, ZhString.ItemTip_LockCardSlot)
                    if SHOWBTN_cardSlot_NewEquipReplace then
                        str = str .. string.format("{inlinebutton=tab_icon_tapping_s,lock-%d}", i2)
                    end
                    table.insert(tbl.label, str)
                end
                hasNormalCardInShadowEquip = false
                if isShadowEquip then
                    for _, equipCard in pairs(equipCards) do
                        if equipCard and equipCard.IsShadowCard and not equipCard:IsShadowCard() then
                            hasNormalCardInShadowEquip = true
                            break
                        end
                    end
                end
                if hasNormalCardInShadowEquip then
                    str2 = string.format("ExtraDesc:%s", ZhString.ItemTip_QuenchCardNoEffect)
                    table.insert(tbl.label, str2)
                end
                hasEquipedShadowCard = false
                for _, equipCard2 in pairs(equipCards) do
                    if equipCard2 and equipCard2.IsShadowCard and equipCard2:IsShadowCard() then
                        hasEquipedShadowCard = true
                        break
                    end
                end
                if hasEquipedShadowCard then
                    str3 = string.format("ExtraDesc:%s", ZhString.ItemTip_ShadowCardNoStackTip)
                    table.insert(tbl.label, str3)
                end
                isExtraction = data.IsExtraction and data:IsExtraction()
                if not isExtraction and hasEquipedShadowCard then
                    str4 = string.format("ExtraDesc:%s", ZhString.ItemTip_ShadowCardEffectTip)
                    table.insert(tbl.label, str4)
                end
                tbl.labelConfig = { iconWidth = 36, iconheight = 36, width = -36 }
                tbl.inlineBtnExtraOffset = { 0, 0 }

                function tbl.inlineBtnCb(mixed_info)
                    redlog(mixed_info)
                    local infos = string.split(mixed_info, "-")
                    if #infos ~= 2 then
                        return
                    end
                    local slot_status = infos[1]
                    local slot_idx = tonumber(infos[2])
                    redlog(slot_status, slot_idx)
                    if slot_status == "empty" then
                        if CAN_cardSlot_Inlay then
                            if FunctionItemFunc.InlayEvt(data) then
                                self:PassEvent(ItemTipEvent.ClickTipFuncEvent)
                            end
                        else
                            Table_Sysmsg[999999] = {
                                id = 2,
                                Type = 536870912,
                                Text = "尚未开启插卡"
                            }
                            MsgManager.ShowMsgByID(999999)
                        end
                    elseif slot_status == "lock" then
                        if CAN_cardSlot_NewEquipReplace then
                            if equipInfo.damage then
                                MsgManager.ShowMsgByID(43387)
                            else
                                FunctionNpcFunc.JumpPanel(PanelConfig.EquipReplaceNewView,
                                    { OnClickChooseBordCell_data = data })
                                MsgManager.ShowMsgByID(999999)
                            end
                        else
                            Table_Sysmsg[999999] = {
                                id = 2,
                                Type = 536870912,
                                Text = "尚未开启打洞"
                            }
                            MsgManager.ShowMsgByID(999999)
                        end
                    end
                end

                self.contextDatas[ItemTipAttriType.EquipCards] = tbl
            end
        else
            flag_InRoleEquip = data.equiped == 1
            flag_InMainBag = BagProxy.Instance:GetItemByGuid(data.id, BagProxy.BagType.MainBag)
                ~= nil
            if flag_InRoleEquip or flag_InMainBag then
                CAN_cardSlot_Inlay = FunctionItemFunc.CheckInlay(data) == ItemFuncState.Active
            else
                CAN_cardSlot_Inlay = flag_InMainBag
            end
            CAN_cardSlot_NewEquipReplace = flag_InRoleEquip or flag_InMainBag
            SHOWBTN_cardSlot_Inlay = _SHOWBTN_ and CAN_cardSlot_Inlay
            SHOWBTN_cardSlot_NewEquipReplace = _SHOWBTN_ and CAN_cardSlot_NewEquipReplace
            tbl = { label = {} }
            equipCards = data.equipedCardInfo or _EmptyTable
            isShadowEquip = data:IsShadowEquip()
            snowStoreMode = data.snowStoreMode
            for i = 1, cardSlotNum do
                sb = LuaStringBuilder.CreateAsTable()
                if equipCards[i] then
                    isShadowCard = equipCards[i].IsShadowCard and equipCards[i]:IsShadowCard()
                        or false
                    useInactiveColor = snowStoreMode or isShadowEquip and not isShadowCard
                    if useInactiveColor then
                        table.insert(sb.content, 1, "[c]")
                        table.insert(sb.content, 2, ItemTipInactiveColorStr)
                    end
                    quality = equipCards[i].staticData.Quality
                    cardLv = equipCards[i].cardLv
                    if cardLv and 5 <= cardLv then
                        quality = 5
                    end
                    sb:Append(string.format("{equipcardicon=%d} ", quality))
                    if cardLv and 0 < cardLv then
                        sb:Append(string.format("+%s ", cardLv))
                    end
                    sb:Append(equipCards[i].staticData.NameZh)
                    if equipCards[i].IsCollectorCard and equipCards[i]:IsCollectorCard() then
                        sb:Append(ZhString.ItemData_CollectorCardSuffix)
                    end
                    sb:Append("\n")
                    bufferIds = equipCards[i]:GetCardBufferIds()
                    for j = 1, #bufferIds do
                        if not ItemUtil.CheckBuffNeedShow(bufferIds[j]) then
                            sb:Append(ItemTipBaseCell.FormatBufferStr(bufferIds[j]))
                            if j == #bufferIds and useInactiveColor then
                                sb:Append("[-][/c]")
                            end
                            sb:Append("\n")
                        end
                    end
                    if sb.content[sb:GetCount()] == "\n" then
                        sb:RemoveLast()
                    end
                else
                    sb:Append("{equipcardicon=0} [c]")
                    sb:Append(ItemTipInactiveColorStr)
                    sb:Append(ZhString.ItemTip_EmptyCardSlot)
                    sb:Append("[-][/c]")
                    if SHOWBTN_cardSlot_Inlay then
                        sb:Append(string.format("{inlinebutton=tab_icon_insert_s,empty-%d}", i))
                    end
                end
                table.insert(tbl.label, sb:ToString())
                sb:Destroy()
            end
            for i2 = 1, replaceCount do
                str = string.format("{equipcardicon=nil} [c]%s%s[-][/c]", ItemTipInactiveColorStr,
                    ZhString.ItemTip_LockCardSlot)
                if SHOWBTN_cardSlot_NewEquipReplace then
                    str = str .. string.format("{inlinebutton=tab_icon_tapping_s,lock-%d}", i2)
                end
                table.insert(tbl.label, str)
            end
            hasNormalCardInShadowEquip = false
            if isShadowEquip then
                for _, equipCard in pairs(equipCards) do
                    if equipCard and equipCard.IsShadowCard and not equipCard:IsShadowCard() then
                        hasNormalCardInShadowEquip = true
                        break
                    end
                end
            end
            if hasNormalCardInShadowEquip then
                str2 = string.format("ExtraDesc:%s", ZhString.ItemTip_QuenchCardNoEffect)
                table.insert(tbl.label, str2)
            end
            hasEquipedShadowCard = false
            for _, equipCard2 in pairs(equipCards) do
                if equipCard2 and equipCard2.IsShadowCard and equipCard2:IsShadowCard() then
                    hasEquipedShadowCard = true
                    break
                end
            end
            if hasEquipedShadowCard then
                str3 = string.format("ExtraDesc:%s", ZhString.ItemTip_ShadowCardNoStackTip)
                table.insert(tbl.label, str3)
            end
            isExtraction = data.IsExtraction and data:IsExtraction()
            if not isExtraction and hasEquipedShadowCard then
                str4 = string.format("ExtraDesc:%s", ZhString.ItemTip_ShadowCardEffectTip)
                table.insert(tbl.label, str4)
            end
            tbl.labelConfig = { iconWidth = 36, iconheight = 36, width = -36 }
            tbl.inlineBtnExtraOffset = { 0, 0 }

            function tbl.inlineBtnCb(mixed_info)
                redlog(mixed_info)
                local infos = string.split(mixed_info, "-")
                if #infos ~= 2 then
                    return
                end
                local slot_status = infos[1]
                local slot_idx = tonumber(infos[2])
                redlog(slot_status, slot_idx)
                if slot_status == "empty" then
                    if CAN_cardSlot_Inlay then
                        if FunctionItemFunc.InlayEvt(data) then
                            self:PassEvent(ItemTipEvent.ClickTipFuncEvent)
                        end
                    else
                        Table_Sysmsg[999999] = { id = 2, Type = 536870912, Text = "尚未开启插卡" }
                        MsgManager.ShowMsgByID(999999)
                    end
                elseif slot_status == "lock" then
                    if CAN_cardSlot_NewEquipReplace then
                        if equipInfo.damage then
                            MsgManager.ShowMsgByID(43387)
                        else
                            FunctionNpcFunc.JumpPanel(PanelConfig.EquipReplaceNewView,
                                { OnClickChooseBordCell_data = data })
                            MsgManager.ShowMsgByID(999999)
                        end
                    else
                        Table_Sysmsg[999999] = { id = 2, Type = 536870912, Text = "尚未开启打洞" }
                        MsgManager.ShowMsgByID(999999)
                    end
                end
            end

            self.contextDatas[ItemTipAttriType.EquipCards] = tbl
        end
        singleData = ItemTipBaseCell.GetEquipProfession(equipInfo)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipJobs] = singleData
        end
        singleData = ItemTipBaseCell.GetEquipUpgrade(equipInfo, data, self)
        if singleData then
            self.contextDatas[ItemTipAttriType.EquipUpInfo] = singleData
        end
        local upgradeData = data.equipInfo.upgradeData
        if upgradeData then
            local equiplv = data.equipInfo.equiplv
            local maxUplv = data.equipInfo.upgrade_MaxLv
            if 0 < maxUplv then
                local upgradeMaterial, shortcutID, shortData, mapid, npcid, mapName, npcName, bagtype, materials, material, msdata, nownum, neednum, celllab, colorStr, itemNumByStaticID, ItemTipMaterialNotEnoughColorStr2
                if equiplv < maxUplv then
                    upgradeMaterial = { label = {} }
                    shortcutID = upgradeData.ShortcutID
                    if shortcutID then
                        shortData = Table_ShortcutPower[shortcutID]
                        mapid = shortData.Event.mapid
                        npcid = shortData.Event.npcid
                        mapName = mapid and Table_Map[mapid] and Table_Map[mapid].CallZh
                        npcName = npcid and Table_Npc[npcid] and Table_Npc[npcid].NameZh
                        table.insert(upgradeMaterial.label,
                            string.format(ZhString.ItemTip_UpgradeNpcTip, mapName, npcName))
                    end
                    table.insert(upgradeMaterial.label,
                        string.format(ZhString.ItemTip_UpMaterialTip))
                    bagtype = BagProxy.Instance:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.Upgrade)
                    materials, material, msdata, nownum, neednum, celllab, colorStr = equipInfo:GetUpgradeMaterialsByEquipLv(equiplv
                        + 1)
                    for i = 1, #materials do
                        material = materials[i]
                        msdata = Table_Item[material.id]
                        if material.id ~= 100 and msdata then
                            itemNumByStaticID = BagProxy.Instance:GetItemNumByStaticID(material.id,
                                bagtype)
                            neednum = material.num
                            nownum = itemNumByStaticID
                            if data:IsEquip()
                                and data.equiped == 0
                                and material.id == data.staticData.id
                                and 1 <= nownum then
                                nownum = nownum - 1
                            end
                            if nownum < neednum then
                                ItemTipMaterialNotEnoughColorStr2 = ItemTipMaterialNotEnoughColorStr
                                colorStr = ItemTipMaterialNotEnoughColorStr2
                                    or ItemTipMaterialEnoughColorStr
                            else
                                colorStr = ItemTipMaterialEnoughColorStr
                            end
                            celllab = string.format("[c]%s%s%s%s/%s[-][/c]", colorStr, msdata.NameZh,
                                ZhString.ItemTip_CHSpace, nownum, neednum)
                            table.insert(upgradeMaterial.label, celllab)
                        end
                    end
                    self.contextDatas[ItemTipAttriType.EquipUpMaterial] = upgradeMaterial
                elseif equiplv == maxUplv and upgradeData.Product then
                    upgradeMaterial = { label = {} }
                    shortcutID = upgradeData.ShortcutID
                    if shortcutID then
                        shortData = Table_ShortcutPower[shortcutID]
                        mapid = shortData.Event.mapid
                        npcid = shortData.Event.npcid
                        mapName = mapid and Table_Map[mapid] and Table_Map[mapid].CallZh
                        npcName = npcid and Table_Npc[npcid] and Table_Npc[npcid].NameZh
                        table.insert(upgradeMaterial.label,
                            string.format(ZhString.ItemTip_UpgradeNpcTip, mapName, npcName))
                    end
                    table.insert(upgradeMaterial.label,
                        string.format(ZhString.ItemTip_UpMaterialTip))
                    bagtype = BagProxy.Instance:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.Upgrade)
                    materials, material, msdata, nownum, neednum, celllab, colorStr = equipInfo:GetUpgradeMaterialsByEquipLv(equiplv
                        + 1)
                    for i = 1, #materials do
                        material = materials[i]
                        msdata = Table_Item[material.id]
                        if material.id ~= 100 and msdata then
                            itemNumByStaticID = BagProxy.Instance:GetItemNumByStaticID(material.id,
                                bagtype)
                            neednum = material.num
                            nownum = itemNumByStaticID
                            if data:IsEquip()
                                and data.equiped == 0
                                and material.id == data.staticData.id
                                and 1 <= nownum then
                                nownum = nownum - 1
                            end
                            if nownum < neednum then
                                ItemTipMaterialNotEnoughColorStr2 = ItemTipMaterialNotEnoughColorStr
                                colorStr = ItemTipMaterialNotEnoughColorStr2
                                    or ItemTipMaterialEnoughColorStr
                            else
                                colorStr = ItemTipMaterialEnoughColorStr
                            end
                            celllab = string.format("[c]%s%s%s%s/%s[-][/c]", colorStr, msdata.NameZh,
                                ZhString.ItemTip_CHSpace, nownum, neednum)
                            table.insert(upgradeMaterial.label, celllab)
                        end
                    end
                    self.contextDatas[ItemTipAttriType.EquipUpMaterial] = upgradeMaterial
                end
            end
        end
        local result = equipInfo:CanStrength()
        local result2 = equipInfo:CanRefine()
        local canEnchant = equipInfo:CanEnchant()
        local sb2 = LuaStringBuilder.CreateAsTable()
        if not result then
            sb2:Append(ZhString.ItemTip_NoStrength)
        end
        if not result2 then
            if 0 < sb2:GetCount() then
                sb2:Append("/")
            end
            sb2:Append(ZhString.ItemTip_NoRefine)
        end
        if not canEnchant then
            if 0 < sb2:GetCount() then
                sb2:Append("/")
            end
            sb2:Append(ZhString.ItemTip_NoEnchant)
        end
        if data.exchangeForbid then
            if 0 < sb2:GetCount() then
                sb2:Append("/")
            end
            sb2:Append(ZhString.ItemTip_NoTradeTip)
        end
        if data.IsEnchantTransferForbid and data:IsEnchantTransferForbid() then
            if 0 < sb2:GetCount() then
                sb2:Append("/")
            end
            sb2:Append(ZhString.ItemTip_NoEnchantTransfer)
        end
        if 0 < sb2:GetCount() then
            table.insert(sb2.content, 1, "[c]")
            table.insert(sb2.content, 2, ItemTipBanRedColorStr)
            table.insert(sb2.content, 3, ZhString.ItemTip_EquipCanTip)
            sb2:Append("[-][/c]")
            self.contextDatas[ItemTipAttriType.EquipCanInfo] = { label = sb2:ToString() }
        end
        sb2:Destroy()
    end
    local suitInfo = data.suitInfo
    if not suitInfo then
        return
    end
    do
        local equipSuitDatas = suitInfo:GetEquipSuitDatas()
        if not (0 < #equipSuitDatas) then
            return
        end
        local tbl = { label = {} }
        local i = 0
        local equipSuitData, buffIds = nil
        for j = 1, #equipSuitDatas do
            equipSuitData = equipSuitDatas[j]
            buffIds = equipSuitData:GetSuitAddBuffIds()
            if next(buffIds) then
                i = i + 1
                table.insert(tbl.label, string.format(ZhString.ItemTip_SuitInfo, i))
                table.insert(tbl.label,
                    string.format("[c]%s%s[-][/c]", ItemTipEquipAttriActiveColorStr,
                        equipSuitData:GetSuitName()))
                local effectStr = nil
                if data.equiped ~= 1 or not equipSuitData:CheckIsActive() then
                    effectStr = string.format("[c]%s%s%s[-][/c]", ItemTipInactiveColorStr,
                        string.format(ZhString.ItemTip_SuitInfoTip, equipSuitData:GetSuitNum()),
                        tostring(equipSuitData:GetEffectDesc()))
                else
                    effectStr = string.format(ZhString.ItemTip_SuitInfoTip,
                            equipSuitData:GetSuitNum())
                        .. tostring(equipSuitData:GetEffectDesc())
                end
                table.insert(tbl.label, effectStr)
            end
        end
        self.contextDatas[ItemTipAttriType.EquipSuit] = tbl
    end
end

function ItemTipBaseCell:UpdateComposeInfo(data)
    local sData = data.staticData
    if not sData then
        return
    end
    local composeData = Table_Compose[sData.ComposeID]
    local productId = composeData and composeData.Product.id
    if not productId then
        return
    end
    do
        local isPic = data:IsPic()
        if isPic then
            local itemData = ItemData.new("Fashion", productId)
            local uniqueEffect = itemData.equipInfo:GetUniqueEffect()
            if uniqueEffect and 0 < #uniqueEffect then
                local picSpecial = { label = {} }
                local sb, id = LuaStringBuilder.CreateAsTable()
                for i = 1, #uniqueEffect do
                    id = uniqueEffect[i].id
                    sb:Append(ItemTipBaseCell.FormatBufferStr(id))
                    if i < #uniqueEffect then
                        sb:Append("\n")
                    end
                end
                if 0 < sb:GetCount() then
                    table.insert(picSpecial.label, sb:ToString())
                    self.contextDatas[ItemTipAttriType.ComposeProductAttri] = picSpecial
                end
                sb:Destroy()
            end
        end
        if productId == sData.id then
            return
        end
        local compose = { label = {} }
        if isPic then
            compose.tiplabel = ZhString.ItemTip_PicMake
        else
            compose.tiplabel = string.format(ZhString.ItemTip_Compose,
                Table_Item[composeData.Product.id].NameZh)
        end
        local failIndexMap = {}
        if composeData.FailStayItem then
            for i = 1, #composeData.FailStayItem do
                local index = composeData.FailStayItem[i]
                if index then
                    failIndexMap[index] = 1
                end
            end
        end
        local bagtype = BagProxy.Instance:Get_PackageMaterialCheck_BagTypes(BagProxy.MaterialCheckBag_Type.Produce)
        for i = 1, #composeData.BeCostItem do
            if not failIndexMap[i] then
                local material = composeData.BeCostItem[i]
                local msdata = Table_Item[material.id]
                if msdata then
                    local nownum = BagProxy.Instance:GetItemNumByStaticID(material.id, bagtype)
                    local neednum = material.num
                    local colorStr = nownum < neednum and ItemTipMaterialNotEnoughColorStr
                        or ItemTipMaterialEnoughColorStr
                    local celllab = string.format("[c]%s%s    %d/%d[-][/c]", colorStr, msdata.NameZh,
                        nownum, neednum)
                    table.insert(compose.label, celllab)
                end
            end
        end
        self.contextDatas[ItemTipAttriType.ComposeInfo] = compose
    end
end

function ItemTipBaseCell:UpdateCardAttriInfo(data)
    if not data.cardInfo then
        return
    end
    do
        local bufferIds = data.cardInfo.BuffEffect.buff
        if data.cardLv
            and 0 < data.cardLv
            and Game.CardUpgradeMap
            and Game.CardUpgradeMap[data.cardInfo.id] then
            local cfg = Game.CardUpgradeMap[data.cardInfo.id][data.cardLv]
            if cfg and cfg.BuffEffect then
                bufferIds = cfg.BuffEffect
            end
        end
        self:UpdateCardContextByBufferIds(bufferIds)
        if data:CheckItemCardType(Item_CardType.Raffle) then
            self.contextDatas[ItemTipAttriType.NoMakeCard] = {
                label = ZhString.ItemTip_NoMakeCard,
                hideline = true
            }
        end
    end
end

function ItemTipBaseCell:UpdateCardContextByBufferIds(bufferIds)
    if not bufferIds then
        return
    end
    local special = { label = {} }
    for i = 1, #bufferIds do
        local str = ItemUtil.getBufferDescById(bufferIds[i])
        if not StringUtil.IsEmpty(str) then
            local bufferStrs = string.split(str, "\n")
            for j = 1, #bufferStrs do
                table.insert(special.label, ItemTipDefaultUiIconPrefix .. bufferStrs[j])
            end
        end
    end
    self.contextDatas[ItemTipAttriType.CardInfo] = special
end

function ItemTipBaseCell:UpdateFoodInfo(data)
    if not data:IsFood() then
        return
    end
    do
        local tipFoodInfo = { label = {} }
        local food_Sdata = data:GetFoodSData()
        local desc = nil
        desc = data:GetFoodEffectDesc()
        if desc ~= nil then
            table.insert(tipFoodInfo.label, ZhString.ItemTip_Food_EffectTip .. desc)
        end
        if food_Sdata.Duration then
            desc = string.format(ZhString.ItemTip_Food_FullProgressTip,
                math.floor(food_Sdata.Duration / 60))
            table.insert(tipFoodInfo.label, desc)
        end
        local hpStr = nil
        local spStr = nil
        if food_Sdata.SaveHP then
            hpStr = string.format(ZhString.ItemTip_SavePower_Desc, "Hp", food_Sdata.SaveHP)
        end
        if food_Sdata.SaveSP then
            spStr = string.format(ZhString.ItemTip_SavePower_Desc, "Sp", food_Sdata.SaveSP)
        end
        if not hpStr or not spStr then
            desc = hpStr and hpStr or spStr
        else
            desc = hpStr .. ZhString.ItemTip_SavePower_And .. spStr
        end
        if desc ~= nil then
            table.insert(tipFoodInfo.label,
                ZhString.Itemtip_SavePower .. ZhString.ItemTip_SavePower_Add .. desc)
        end
        local cookHard = food_Sdata.CookHard
        if cookHard then
            desc = ""
            local starNum = math.floor(cookHard / 2)
            for i = 1, starNum do
                desc = desc .. "{uiicon=food_icon_08}"
            end
            if cookHard % 2 == 1 then
                desc = desc .. "{uiicon=food_icon_09}"
            end
            if desc ~= "" then
                table.insert(tipFoodInfo.label, ZhString.ItemTip_Food_CookHardTip .. desc)
            end
        end
        local height = food_Sdata.Height
        if height then
            desc = nil
            if 0 < height then
                desc = ZhString.ItemTip_Food_HeightTip_Add
            elseif height < 0 then
                desc = ZhString.ItemTip_Food_HeightTip_Minus
            end
            if desc then
                for i = 1, math.abs(height) do
                    desc = desc .. "{uiicon=food_icon_10}"
                end
            end
            table.insert(tipFoodInfo.label, desc)
        end
        local weight = food_Sdata.Weight
        if weight then
            desc = nil
            if 0 < weight then
                desc = ZhString.ItemTip_Food_WeightTip_Add
            elseif weight < 0 then
                desc = ZhString.ItemTip_Food_WeightTip_Minus
            end
            if desc then
                for i = 1, math.abs(weight) do
                    desc = desc .. "{uiicon=food_icon_10}"
                end
            end
            table.insert(tipFoodInfo.label, desc)
        end
        self.contextDatas[ItemTipAttriType.FoodInfo] = tipFoodInfo
        local foodAdvInfo = { label = {} }
        local maxCooklv = GameConfig.Food.MaxCookFoodLv
        local cookInfo = FoodProxy.Instance:Get_FoodCookExpInfo(data.staticData.id)
        local cookerlv = cookInfo and cookInfo.level or 0
        local CookLvAttr = food_Sdata.CookLvAttr
        local str = nil
        for k, v in pairs(CookLvAttr) do
            str = string.format(ZhString.ItemTip_FoodCookTip, maxCooklv,
                Game.Config_PropName[k].PropName, v)
            table.insert(foodAdvInfo.label, self:ActiveText(str, maxCooklv <= cookerlv))
        end
        local tasterlvAttr = food_Sdata.TasteLvAttr
        local maxTasterlv = GameConfig.Food.MaxTasterFoodLv
        local tasteInfo = FoodProxy.Instance:Get_FoodEatExpInfo(data.staticData.id)
        local tasterlv = tasteInfo and tasteInfo.level or 0
        for k, v in pairs(tasterlvAttr) do
            str = string.format(ZhString.ItemTip_FoodTasteTip, maxTasterlv,
                Game.Config_PropName[k].PropName, v)
            table.insert(foodAdvInfo.label, self:ActiveText(str, maxTasterlv <= tasterlv))
        end
        self.contextDatas[ItemTipAttriType.FoodAdvInfo] = foodAdvInfo
        local recipeInfo = { label = {} }
        cookInfo = FoodProxy.Instance:Get_FoodCookExpInfo(data.staticData.id)
        if cookInfo and 0 < cookInfo.level and 0 < food_Sdata.CookerExp then
            local level = cookInfo.level
            local exp = ""
            if level < 10 then
                exp = cookInfo.exp * 10 .. "%"
            end
            table.insert(recipeInfo.label,
                string.format(ZhString.FoodRecipeTip_Cook_Proficiency, data.staticData.NameZh, level,
                    exp))
        end
        tasteInfo = FoodProxy.Instance:Get_FoodEatExpInfo(data.staticData.id)
        if tasteInfo and 0 < tasteInfo.level and 0 < food_Sdata.TasterExp then
            local level = tasteInfo.level
            local exp = ""
            if level < 10 then
                exp = tasteInfo.exp * 10 .. "%"
            end
            table.insert(recipeInfo.label,
                string.format(ZhString.FoodRecipeTip_Eat_Proficiency, data.staticData.NameZh, level,
                    exp))
        end
        if #recipeInfo.label == 0 then
            self.contextDatas[ItemTipAttriType.FoodAdvInfo] = nil
        else
            self.contextDatas[ItemTipAttriType.FoodAdvInfo] = recipeInfo
        end
    end
end

local function GetPetEggSkillsForItemTip(petEggInfo, cfg)
    if petEggInfo then
        local skills = petEggInfo.GetSkillDisplayDatasForUI
            and petEggInfo:GetSkillDisplayDatasForUI()
            or petEggInfo.skillids
        if skills and 0 < #skills then
            local petData = petEggInfo:IsFightingByMyself()
                and PetProxy.Instance:GetMyPetInfoData(petEggInfo.petid)
                or nil
            for i = 1, #skills do
                local skillData = skills[i]
                if type(skillData) == "table" and skillData.isContract then
                    skillData.canUpgradeContract = petData ~= nil
                        and 0 < skillData.maxLevel
                        and skillData.level < skillData.maxLevel
                end
            end
            return skills, false
        end
    end
    local result = {}
    if not cfg then
        return result, false
    end
    local petid = petEggInfo and petEggInfo.petid or cfg.id
    local sortedIndex = { "Skill_1", "ContractSkill", "Skill_3", "Skill_4", "Skill_2", "Skill_5" }
    local relatedSkillIds = {}
    for i = 1, #sortedIndex do
        local key = sortedIndex[i]
        local skillCfg = cfg[key]
        if skillCfg and skillCfg[1] and skillCfg[2] then
            local maxLevel = skillCfg[2]
            local skillId = skillCfg[1] - skillCfg[1] % 1000 + maxLevel
            if Table_Skill[skillId] then
                local isContract = key == "ContractSkill"
                local skillData = {
                    skillId = skillId,
                    petid = petid,
                    inactive = false,
                    isContract = isContract,
                    canUpgradeContract = false
                }
                if isContract then
                    skillData.level = maxLevel
                    skillData.maxLevel = maxLevel
                end
                table.insert(result, skillData)
                table.insert(relatedSkillIds, skillId)
            end
        end
    end
    for i = 1, #result do
        result[i].relatedSkillIds = relatedSkillIds
    end
    return result, true
end

function ItemTipBaseCell:UpdatePetEggInfo(data)
    local petEggInfo = data.petEggInfo
    local colorFormat = "[c][514f7b]%s[-][/c]"
    local petCfg = nil
    if petEggInfo then
        petCfg = Table_Pet[petEggInfo.petid]
    elseif data.staticData then
        petCfg = Game.Config_EggPet[data.staticData.id]
    end
    if not petEggInfo and not petCfg then
        return
    end
    do
        local briefInfo = nil
        if petEggInfo then
            briefInfo = { label = {} }
            if petEggInfo.petid then
                local monsterName = Table_Monster[petEggInfo.petid]
                    and Table_Monster[petEggInfo.petid].NameZh
                    or "UnKnown"
                table.insert(briefInfo.label,
                    string.format(ZhString.ItemTip_PetEgg_MonsterName,
                        string.format(colorFormat, monsterName)))
            end
            if petEggInfo.lv then
                table.insert(briefInfo.label,
                    string.format(ZhString.ItemTip_PetEgg_Level,
                        string.format(colorFormat, petEggInfo.lv)))
            end
            if petEggInfo.friendlv then
                table.insert(briefInfo.label,
                    string.format(ZhString.ItemTip_PetEgg_Friendly,
                        string.format(colorFormat, petEggInfo.friendlv)))
            end
        end
        local skillInfo = nil
        local skillids, isMaxLevelPreview = GetPetEggSkillsForItemTip(petEggInfo, petCfg)
        if skillids and 0 < #skillids then
            local tbl = {}
            local label = {}
            label[1] = isMaxLevelPreview and ZhString.ItemTip_PetEgg_MaxLevelSkillPreview
                or ZhString.ItemTip_PetEgg_Skill
            tbl.label = label
            tbl.petSkills = skillids

            function tbl.petSkillClick(skillCell)
                self:ShowPetEggSkillTip(skillCell)
            end

            skillInfo = tbl
        end
        local equipInfo = nil
        local equips = petEggInfo and petEggInfo.equips
        if equips and 0 < #equips then
            equipInfo = { label = { ZhString.ItemTip_PetEgg_Equip } }
            for i = 1, #equips do
                table.insert(equipInfo.label, equips[i].staticData.NameZh)
            end
        end
        if briefInfo then
            self.contextDatas[ItemTipAttriType.PetEggInfo_Brief] = briefInfo
        end
        if skillInfo ~= nil then
            self.contextDatas[ItemTipAttriType.PetEggInfo_Skill] = skillInfo
        end
        if equipInfo == nil then
            return
        end
        if briefInfo ~= nil then
            briefInfo.hideline = true
        end
        self.contextDatas[ItemTipAttriType.PetEggInfo_Equip] = equipInfo
    end
end

function ItemTipBaseCell:ShowPetEggSkillTip(skillCell)
    local skillData = skillCell and skillCell.data
    local skillId = type(skillData) == "table" and skillData.skillId or skillData
    if type(skillId) ~= "number" or not Table_Skill[skillId] then
        return
    end
    local tipData = SkillItemData.new(skillId)
    if type(skillData) == "table" then
        tipData.petSkillData = skillData
    end
    self:PassEvent(ItemTipEvent.ShowPetSkillTip,
        { data = tipData, skillCell = skillCell, skillGrid = skillCell.gameObject.transform.parent })
end

function ItemTipBaseCell:UpdateCodeInfo(data)
    if not data then
        return
    end
    local codeData = data.CodeData
    if not codeData or not codeData.code or codeData.code == "" then
        if ItemUtil.CheckIfNeedRequestUseCode(data) then
            ServiceItemProxy.Instance:CallUseCodItemCmd(data.id)
        end
    else
        self:UpdateGetCodItem(codeData)
    end
end

function ItemTipBaseCell:UpdateRecommendReasonInfo(data)
    if nil == data then
        return
    end
    if not data.forceShowRecommendReason then
        if Game.Myself and 0 < Game.Myself.data:GetEquipedItemNum(data.staticData.id) then
            return
        end
        if Game.Myself and 0 < BagProxy.Instance:GetAllItemNumByStaticID(data.staticData.id) then
            return
        end
    end
    local recommendDesc = {}
    local recommendReasonData = Table_recommend_reason[data.staticData.id]
    if recommendReasonData then
        recommendDesc.label = string.format(ZhString.ItemTip_Recommend, recommendReasonData.reason)
        self.contextDatas[ItemTipAttriType.RecommendReason] = recommendDesc
    end
end

function ItemTipBaseCell:UpdateAttributeGemInfo(data)
    if not GemProxy.CheckContainsGemAttrData(data) then
        return
    end
    local attrData = data.gemAttrData
    local result = self:UpdateAttrGemSpecialTip(attrData)
    local rslt2 = self:UpdateGemExpSlider(attrData)
    return result or rslt2
end

function ItemTipBaseCell:UpdateSkillGemInfo(data)
    if not GemProxy.CheckContainsGemSkillData(data) then
        return
    end
    local skillData = data.gemSkillData
    local result = self:UpdateSkillGemSpecialTip(skillData)
    local result2 = self:UpdateSkillGemProfession(skillData)
    local rslt3 = self:UpdateSkillGemDesc(skillData)
    return result or result2 or rslt3
end

function ItemTipBaseCell:UpdateSecretLandGemInfo(data)
    if not data or not data.staticData then
        return
    end
    local id = GemProxy.Instance:GetSecretLandID(data.staticData.id)
    if not id then
        return
    end
    local secretLandData = data.secretLandDatas
    if not secretLandData then
        local id2 = GemProxy.Instance:GetSecretLandID(data.staticData.id)
        secretLandData = GemSecretLandData.new(id2)
    end
    local result = self:UpdateSecretLandGemTip(secretLandData)
    local rslt2 = self:UpdateGemExpSlider(secretLandData)
    return result or rslt2
end

function ItemTipBaseCell:UpdateSkillGemStaticInfo(data)
    local effectStaticDatas = GemProxy.Instance:GetEffectStaticDatasOfSkillGem(tonumber(data.id))
    if not effectStaticDatas or not next(effectStaticDatas) then
        return false
    end
    local label = {}
    local paramArr = ReusableTable.CreateArray()
    local sData, paramId, paramStaticData, paramDescFormat, paramDesc = nil
    for i = 1, #effectStaticDatas do
        sData = effectStaticDatas[i]
        if next(sData.ParamsID) then
            TableUtility.ArrayClear(paramArr)
            for j = 1, #sData.ParamsID do
                paramId = sData.ParamsID[j]
                paramStaticData = GemProxy.Instance:GetStaticDataOfSkillGemParam(paramId)
                if paramStaticData then
                    paramDescFormat = paramStaticData.isPercent
                        and ZhString.Gem_SkillEffectParamWithPercentFormat
                        or ZhString.Gem_SkillEffectParamFormat
                    paramDesc = string.format(paramDescFormat, "", paramStaticData.min,
                        paramStaticData.max)
                else
                    paramDesc = nil
                end
                if paramDesc then
                    paramDesc = string.gsub(paramDesc, "%]%%", "]")
                    TableUtility.ArrayPushBack(paramArr, paramDesc)
                end
            end
            TableUtility.ArrayPushBack(label,
                ItemTipDefaultUiIconPrefix .. string.format(sData.Desc, unpack(paramArr)))
        else
            local probText = ""
            if sData.NormalRate < 100 then
                probText = string.format(ZhString.Gem_SkillEffectProbabilityFormat, sData.NormalRate)
            end
            TableUtility.ArrayPushBack(label, ItemTipDefaultUiIconPrefix .. sData.Desc .. probText)
        end
    end
    ReusableTable.DestroyAndClearArray(paramArr)
    self.contextDatas[ItemTipAttriType.SpecialTip] = { label = label }
    return true
end

function ItemTipBaseCell:UpdateMemoryAttrInfo(data)
    if data and data:IsShadowEquip() then
        return
    end
    local memoryData = data and data.equipMemoryData
    local fullfire = PvpProxy.Instance:IsFreeFire()
    if not memoryData then
        if self.equipBuffUpSource and self.equipBuffUpSource ~= Game.Myself.data.id then
            return
        end
        local sitePos = data.equiped == 1 and ItemUtil.EquipPosConfig[data.index] and data.index
            or nil
        if not sitePos then
            return
        end
        memoryData = EquipMemoryProxy.Instance:GetPosData(sitePos, fullfire)
        if not memoryData then
            return
        end
    end
    local itemId = memoryData.staticId
    local staticData = Table_ItemMemory[itemId]
    if not staticData then
        redlog("ItemMemory valid", itemId)
        return
    end
    local memory = { tiplabel = ZhString.EquipMemory_MemoryAttr, namevaluepair = {} }
    local memoryLv = memoryData.level
    local quality = Table_Item[itemId].Quality

    local function getAvailableMaxLevel(memoryInfo, quality)
        local curLv = memoryInfo.level or 0
        local excessLv = memoryInfo.excess_lv or 0
        local lastReachable = curLv
        for i = curLv + 1, #Table_ItemMemoryLevel do
            local lvCfg = Table_ItemMemoryLevel[i]
            if not lvCfg or not lvCfg.Attr or not lvCfg.Attr[quality] then
                break
            end
            lastReachable = i
            local excessCfg = GameConfig
                and GameConfig.EquipMemory
                and GameConfig.EquipMemory.Excess
            local nextExcessLv = excessLv + 1
            local effectLevelUpCfg = excessCfg
                and excessCfg.EffectLevelUp
                and excessCfg.EffectLevelUp[nextExcessLv]
            if effectLevelUpCfg then
                local memoryLvLimit = effectLevelUpCfg.MemoryLvLimit or 0
                if curLv < memoryLvLimit then
                    break
                end
            end
        end
        return lastReachable
    end

    local maxLv = getAvailableMaxLevel(memoryData, quality)
    local lvConfig = Table_ItemMemoryLevel[memoryLv]
    if not lvConfig then
        redlog("等级数据缺失", memoryLv)
        return
    end
    local baseAttrs = lvConfig.Attr and lvConfig.Attr[quality]
    if baseAttrs then
        local mergableAttrs = {}
        local separateAttrs = {}
        local orderList = {}
        local order = 0

        local function getAttrDisplayName(propName)
            return propName == "MaxHp" and ZhString.EquipMemory_MaxHp or propName
        end

        local function isHpAttr(propName)
            return propName == "MaxHp" or propName == "BaseHp"
        end

        local function createAttrData(name, value, order)
            return { name = name .. "+" .. value, isMemory = true, order = order }
        end

        for attrId, value in pairs(baseAttrs) do
            order = order + 1
            local attrConfig = Game.Config_PropName[attrId]
            if attrConfig then
                local propName = attrConfig.PropName
                local displayName = getAttrDisplayName(propName)
                if isHpAttr(attrConfig.VarName) then
                    local hpOrder = attrConfig.VarName == "MaxHp" and 998 or 999
                    table.insert(separateAttrs, createAttrData(displayName, value, hpOrder))
                else
                    mergableAttrs[value] = mergableAttrs[value] or {}
                    table.insert(mergableAttrs[value], propName)
                    orderList[propName] = order
                end
            end
        end
        for value, nameList in pairs(mergableAttrs) do
            local combinedName = table.concat(nameList, ZhString.ItemTip_ChAnd)
            local attrOrder = orderList[ nameList[1] ] or 999
            xdlog("attrOrder", nameList[1], attrOrder)
            table.insert(memory.namevaluepair, createAttrData(combinedName, value, attrOrder))
        end
        for _, attrData in ipairs(separateAttrs) do
            table.insert(memory.namevaluepair, attrData)
        end
        table.sort(memory.namevaluepair,
            function(a, b)
                return a.order < b.order
            end)
        local namevaluepair = memory.namevaluepair[1]
        namevaluepair.value = memoryLv == maxLv and "Lv." .. memoryLv
            or string.format("[c][4D7CFF]Lv.%s/%s[-][/c]", memoryLv, maxLv)
    end
    local maxAttrCount = memoryData.maxAttrCount or 1
    local attrs = memoryData.memoryAttrs
    for i = 1, maxAttrCount do
        if attrs[i] then
            local attrConfig = Game.ItemMemoryEffect[attrs[i].id]
            if attrConfig then
                local level = 1
                local staticId = attrConfig.level and attrConfig.level[level]
                local staticData2 = staticId and Table_ItemMemoryEffect[staticId]

                local function getBuffDescByStage(buffIds, stageIndex)
                    if not buffIds then
                        return nil
                    end
                    local targetBuffIds = nil
                    if type(buffIds) == "table" then
                        if buffIds[stageIndex] == nil then
                            if buffIds[0] == nil then
                                targetBuffIds = buffIds[1]
                            else
                                targetBuffIds = buffIds[0]
                            end
                        else
                            targetBuffIds = buffIds[stageIndex]
                        end
                    end
                    local buffId = nil
                    if type(targetBuffIds) == "table" then
                        local result = next(targetBuffIds)
                        buffId = result and targetBuffIds[next(targetBuffIds)]
                    else
                        buffId = targetBuffIds
                    end
                    local buffData = buffId and Table_Buffer[buffId]
                    local desc = buffData
                        and buffData.Dsc
                        and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                    if type(desc) == "string" then
                        desc = string.gsub(desc, "%[AttrValue%]", "")
                    end
                    return desc
                end

                local stageIndexCurrent = attrs[i].excess_level or 0
                local buffIds = staticData2 and staticData2.BuffID or {}
                local waxBuffIds = staticData2 and staticData2.WaxBuffID or {}
                local excessWaxBuffIds = staticData2 and staticData2.ExcessWaxBuffID or {}
                local isSpecialAttr
                if buffIds then
                    if type(buffIds) ~= "table" or next(buffIds) ~= nil then
                        isSpecialAttr = false
                    else
                        isSpecialAttr = waxBuffIds
                            and type(waxBuffIds) == "table"
                            and next(waxBuffIds) ~= nil
                    end
                else
                    isSpecialAttr = waxBuffIds
                        and type(waxBuffIds) == "table"
                        and next(waxBuffIds) ~= nil
                end
                local buffDesc = nil
                if isSpecialAttr then
                    local waxDescKey = staticData2 and staticData2.WaxDesc or ""
                    local baseDesc = OverSea.LangManager.Instance():GetLangByKey(waxDescKey)
                        or waxDescKey

                    local function getExcessWaxBuffDesc(excessWaxBuffIds, stageIndex)
                        if not excessWaxBuffIds then
                            return nil
                        end
                        local targetBuffIds = nil
                        if type(excessWaxBuffIds) == "table" then
                            if excessWaxBuffIds[stageIndex] == nil then
                                if excessWaxBuffIds[0] == nil then
                                    targetBuffIds = excessWaxBuffIds[1]
                                else
                                    targetBuffIds = excessWaxBuffIds[0]
                                end
                            else
                                targetBuffIds = excessWaxBuffIds[stageIndex]
                            end
                        end
                        local buffId = nil
                        if type(targetBuffIds) == "table" then
                            local result = next(targetBuffIds)
                            buffId = result and targetBuffIds[next(targetBuffIds)]
                        else
                            buffId = targetBuffIds
                        end
                        local buffData = buffId and Table_Buffer[buffId]
                        local desc = buffData
                            and buffData.Dsc
                            and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                        if type(desc) == "string" then
                            desc = string.gsub(desc, "%[AttrValue%]", "")
                        end
                        return desc
                    end

                    if 0 < stageIndexCurrent then
                        local excessDesc = getExcessWaxBuffDesc(excessWaxBuffIds, stageIndexCurrent)
                        if not baseDesc or baseDesc == "" then
                            buffDesc = excessDesc or ""
                        elseif not excessDesc or excessDesc == "" then
                            buffDesc = baseDesc
                        else
                            buffDesc = baseDesc .. "\n" .. excessDesc
                        end
                    else
                        buffDesc = baseDesc or ""
                    end
                else
                    buffDesc = staticData2
                        and getBuffDescByStage(staticData2.BuffID, stageIndexCurrent)
                    if (not buffDesc or buffDesc == "") and staticData2 then
                        local fallbackWaxDesc = staticData2.WaxDesc or ""
                        local langByKey = OverSea.LangManager.Instance():GetLangByKey(fallbackWaxDesc)
                        buffDesc = langByKey or fallbackWaxDesc
                    end
                end
                local insert = table.insert
                local namevaluepair = memory.namevaluepair
                local tbl = { isMemory = true }
                tbl.name = buffDesc or ""
                tbl.value = level
                tbl.color = attrConfig.Color
                insert(namevaluepair, tbl)
            end
        elseif i ~= 4 and i <= maxAttrCount then
            table.insert(memory.namevaluepair,
                {
                    isMemory = true,
                    name = string.format(ZhString.EquipMemory_AttrResetUnlockTip, i * 10),
                    empty = true
                })
        end
    end
    if fullfire then
        memory.singleButton = {
            text = ZhString.ItemTip_FullFireSet,
            iconName = "tips_icon_06",
            onClicked = function()
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.CharactorPvpTalentSkill, viewdata = { subtab = 2 } })
            end
        }
    end
    if _SHOWBTN_ then
        memory.aTipInlineButton = {
            sprite = "memory_icon_1_s",
            spriteScale = { 0.75, 0.75 },
            showSubMark = true,
            action = function()
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    {
                        view = PanelConfig.EquipMemoryCombineView,
                        viewdata = {
                            itemdata = data,
                            index = 1,
                            tabs = {
                                PanelConfig.EquipMemoryUpgradeView,
                                PanelConfig.EquipMemoryDecomposeView,
                                PanelConfig.EquipMemoryAttrResetView,
                                PanelConfig.EquipMemoryAdvanceView
                            }
                        }
                    })
            end
        }
    end
    self.contextDatas[ItemTipAttriType.EquipMemory] = memory
end

function ItemTipBaseCell:UpdateAttrGemSpecialTip(attrData)
    if attrData then
        return self:UpdateGemSpecialTip(attrData:GetExpInfoDescArray())
    else
        return false
    end
end

function ItemTipBaseCell:UpdateSkillGemSpecialTip(skillData)
    if skillData then
        return self:UpdateGemSpecialTip(skillData:GetEffectDescArray(true))
    else
        return false
    end
end

function ItemTipBaseCell:UpdateSecretLandGemTip(secretLandData)
    if secretLandData then
        return self:UpdateGemSpecialTip(secretLandData:GetDesc())
    else
        return false
    end
end

function ItemTipBaseCell:UpdateGemSpecialTip(descArray)
    if type(descArray) ~= "table" then
        return
    end
    for i = 1, #descArray do
        descArray[i] = ItemTipDefaultUiIconPrefix .. descArray[i]
    end
    self.contextDatas[ItemTipAttriType.SpecialTip] = { label = descArray }
    return true
end

function ItemTipBaseCell:UpdateGemExpSlider(gemData)
    self.contextDatas[ItemTipAttriType.Level] = gemData
    return true
end

function ItemTipBaseCell:UpdateSkillGemProfession(skillData)
    local profDesc = GemProxy.GetProfessionDescFromSkillGem(skillData.id)
    if not profDesc or profDesc == "" then
        return false
    end
    self.contextDatas[ItemTipAttriType.EquipJobs] = { label = profDesc }
    return true
end

function ItemTipBaseCell:UpdateSkillGemDesc(skillData)
    local types = skillData.needAttributeGemTypes
    if not types or not next(types) then
        return true
    end
    local typeDescs = ReusableTable.CreateArray()
    for i = 1, #types do
        typeDescs[i] = ZhString["Gem_SkillDescNeedGemType" .. types[i]]
    end
    if GemProxy.CheckSkillDataIsSculpted(skillData) then
        local sculptData = skillData:GetSculptData()
        typeDescs[sculptData[1].pos] = ZhString.Gem_SkillDescNeedGemTypeSculpted
    end
    self.contextDatas[ItemTipAttriType.Desc] = {
        label = string.format(ZhString.Gem_SkillDescFormat, unpack(typeDescs))
    }
    ReusableTable.DestroyAndClearArray(typeDescs)
    return true
end

function ItemTipBaseCell:ResetAttriDatas(resetPos)
    self.listDatas = self.listDatas or {}
    TableUtility.ArrayClear(self.listDatas)
    if not self.data or not self.data:IsExtraction() then
        for i = ItemTipAttriType.MIN_INDEX + 1, ItemTipAttriType.MAX_INDEX do
            if self.contextDatas[i] then
                table.insert(self.listDatas, self.contextDatas[i])
            end
        end
    else
        local config = Table_EquipExtraction
        config = config[self.data.staticData and self.data.staticData.id]
        if config then
            table.insert(self.listDatas, { label = config.Dsc })
        end
        for _, k in ipairs(ExtractionItemTipAttrTypes) do
            if self.contextDatas[k] then
                table.insert(self.listDatas, self.contextDatas[k])
            end
        end
    end
    if resetPos == nil then
        resetPos = true
    end
    self.attriCtl:ResetDatas(self.listDatas, true, resetPos)
    if self.main and resetPos then
        self.main:UpdateAnchors()
    end
end

function ItemTipBaseCell:HideEquipedSymbol()
    if self.equipTip then
        self.equipTip:SetActive(false)
        return
    else
        return
    end
end

function ItemTipBaseCell:SetNoEffectTip(active)
    local noEffectTip = self.contextDatas[ItemTipAttriType.NoEffectTip]
    if active then
        if noEffectTip == nil then
            self.contextDatas[ItemTipAttriType.NoEffectTip] = {
                label = string.format("[c]%s%s[-][/c]", ItemTipBanRedColorStr,
                    ZhString.ItemTip_NoEffectTip)
            }
            self:ResetAttriDatas()
        end
    else
        self.contextDatas[ItemTipAttriType.NoEffectTip] = nil
        self:ResetAttriDatas()
    end
end

function ItemTipBaseCell:AddOtherTip(index, labels, hideline, refresh)
    local otherTip = {}
    otherTip.label = labels
    otherTip.hideline = hideline
    self.contextDatas[index] = otherTip
    if refresh then
        self:ResetAttriDatas()
    end
end

local centerBottomAdaption = { ItemNewCellForTips = -139 }

function ItemTipBaseCell:ActiveCountChooseBord(b, countChoose_maxCount)
    if self.countChooseBord == nil then
        return
    end
    local itemCellControlName = self.itemcell and self.itemcell.__cname
    local centerBottomLocalY = centerBottomAdaption[itemCellControlName] or -90
    if b then
        self.countChoose_maxCount = countChoose_maxCount
        self.countChooseBord:SetActive(true)
        self.countChoose_CountInput.value = self.chooseCount
    else
        self.countChooseBord:SetActive(false)
        centerBottomLocalY = centerBottomLocalY - 55
    end
    if self.centerBottom then
        self.centerBottom.transform.localPosition = LuaGeometry.GetTempVector3(0, centerBottomLocalY,
            0)
    end
end

function ItemTipBaseCell:Exit()
    self:ClearTimeTick()
end

function ItemTipBaseCell:ClearTimeTick()
    TimeTickManager.Me():ClearTick(self, 11)
    TimeTickManager.Me():ClearTick(self, 12)
end

function ItemTipBaseCell:InitEvent()
    self:AddGameObjectComp()
    if self.isEvent_Add == true then
        return
    end
    self.isEvent_Add = true
    EventManager.Me():AddEventListener(ItemTradeEvent.TradePriceChange, self.UpdateTradePrice, self)
    EventManager.Me():AddEventListener(ServiceEvent.ItemUseCountItemCmd, self.UpdateUseLimit, self)
    EventManager.Me():AddEventListener(ServiceEvent.ItemGetCountItemCmd, self.UpdateGetLimit, self)
    EventManager.Me():AddEventListener(ServiceEvent.ItemUseCodItemCmd, self.UpdateGetCodItem, self)
    EventManager.Me():AddEventListener(ServiceEvent.SessionShopQueryShopConfigCmd,
        self.RecvQueryShopConfig, self)
    EventManager.Me():AddEventListener(ItemEvent.PetUpdate, self.HandlePetItemUpdate, self)
end

function ItemTipBaseCell:HandlePetItemUpdate(evt)
    if not self.data or not self.data.petEggInfo then
        return
    end
    local recordMap = evt and evt.data
    if not recordMap or not self.data.id or recordMap[self.data.id] then
        self:UpdateAttriContext()
        return
    else
        return
    end
end

function ItemTipBaseCell:UpdateTradePrice(evt)
    if Slua.IsNull(self.gameObject) then
        self:Exit()
        return
    end
    local data = evt.data
    if not self.data then
        return
    end
    if self.data:IsExtraction() then
        return
    end
    do
        local key = FunctionItemTrade.Me():CombineItemKey(self.data)
        local id = data.id
        local price = data.price
        if id ~= key then
            return
        end
        local tradeData = self.contextDatas[ItemTipAttriType.TradePrice]
        if not tradeData then
            self:ResetAttriDatas(false)
            return
        end
        if price == 0 then
            tradeData.label = ZhString.ItemTip_TradePrice .. ZhString.ItemTip_TradePriceWait
        else
            tradeData.label = string.format("%s{priceicon=100,%s}", ZhString.ItemTip_TradePrice,
                price)
        end
        self:ResetAttriDatas(false)
    end
end

function ItemTipBaseCell:UpdateUseLimit(evt)
    local data = evt.data
    local itemid = data.itemid
    local count = data.count
    if self.data == nil then
        return
    end
    if self.data and self.data.staticData.id ~= itemid then
        return
    end
    local useData = Table_UseItem[itemid]
    local useLimitData = self.contextDatas[ItemTipAttriType.UseLimit]
    if not useLimitData or not useData then
        return
    end
    if not useData.WeekLimit and not useData.DailyLimit then
        return
    end
    if useData.WeekLimit then
        useLimitData.label = self.hasMonthVIP and ZhString.ItemTip_MonthNoLimit
            or string.format(ZhString.ItemTip_UseTimeWeekLimit, count, useData.WeekLimit)
    elseif useData.DailyLimit then
        useLimitData.label = string.format(ZhString.ItemTip_UseTimeDayLimit, count,
            useData.DailyLimit)
    end
    self:ResetAttriDatas()
end

function ItemTipBaseCell:UpdateGetLimit(evt)
    local data = evt.data
    local itemid = data.itemid
    local count = data.count
    if self.data == nil or self.data.staticData.id ~= itemid then
        return
    end
    local sData = self.data.staticData
    local getLimitData = self.contextDatas[ItemTipAttriType.UseLimit]
    if not getLimitData then
        return
    end
    do
        local limitCount = ItemData.Get_GetLimitCount(sData.id)
        if not LimitCheckCfg or not LimitCheckCfg[sData.id] then
            getLimitData.label = string.format("%s%s %s/%s",
                ItemData.GetLimitPrefixFromCfg(sData.GetLimit), ZhString.ItemTip_GetLimit, count,
                limitCount)
            self:ResetAttriDatas()
            return
        end
        local effectID = nil
        local effectConfig = LimitCheckCfg[sData.id]
        for i = 1, #effectConfig do
            local lv = TechTreeProxy.Instance:GetCurLevelOfLeaf(effectConfig[i].leafid)
            if lv then
                for j = 1, lv do
                    effectID = effectConfig[i].effectIDs[j]
                    local params = Table_TechTreeEffect[effectID].Params
                    for k = 1, #params do
                        if params[k].extra_count then
                            limitCount = limitCount + params[k].extra_count
                        end
                    end
                end
            end
        end
        getLimitData.label = string.format("%s%s %s/%s",
            ItemData.GetLimitPrefixFromCfg(sData.GetLimit), ZhString.ItemTip_GetLimit, count,
            limitCount)
        self:ResetAttriDatas()
    end
end

function ItemTipBaseCell:UpdateGetCodItem(data)
    if self.data == nil then
        return
    end
    self.contextDatas[ItemTipAttriType.Code] = {
        label = string.format(ZhString.ItemTip_Code_Desc, data.code)
    }
    self:ResetAttriDatas()
end

function ItemTipBaseCell:OnDestroy()
    self:Exit()
    if self.attriCtl then
        self.attriCtl:Destroy()
    end
    self:RemoveEvent()
    TableUtility.TableClear(self)
    if self.cardPreviewCtl then
        self.cardPreviewCtl:Destroy()
    end
    if self.itemPreviewCombineCtl then
        self.itemPreviewCombineCtl:Destroy()
    end
    if self.cardbookCombineCtl then
        self.cardbookCombineCtl:Destroy()
    end
end

function ItemTipBaseCell:RemoveEvent()
    if self.isEvent_Add == true then
        self.isEvent_Add = false
        EventManager.Me():RemoveEventListener(ItemTradeEvent.TradePriceChange, self.UpdateTradePrice,
            self)
        EventManager.Me():RemoveEventListener(ServiceEvent.ItemUseCountItemCmd, self.UpdateUseLimit,
            self)
        EventManager.Me():RemoveEventListener(ServiceEvent.ItemGetCountItemCmd, self.UpdateGetLimit,
            self)
        EventManager.Me():RemoveEventListener(ServiceEvent.ItemUseCodItemCmd, self.UpdateGetCodItem,
            self)
        EventManager.Me():RemoveEventListener(ServiceEvent.SessionShopQueryShopConfigCmd,
            self.RecvQueryShopConfig, self)
        EventManager.Me():RemoveEventListener(ItemEvent.PetUpdate, self.HandlePetItemUpdate, self)
        return
    else
        return
    end
end

function ItemTipBaseCell:OnDisable()

end

function ItemTipBaseCell:ShowMonsterlvTip()
    if self.data and self.data.staticData and self.data.staticData.MonsterLevel then
        local data = {}
        data.label = string.format(ZhString.ItemTip_MonsterLVTip, self.data.staticData.MonsterLevel)
        self.contextDatas[ItemTipAttriType.MonsterLevel] = data
        self:ResetAttriDatas()
    end
end

function ItemTipBaseCell.FormatBufferStr(bufferId, hideIcon, quenchper)
    local str = ItemUtil.getBufferDescById(bufferId)
    local sb, result = LuaStringBuilder.CreateAsTable()
    local bufferStrs = string.split(str, "\n")
    for m = 1, #bufferStrs do
        if not hideIcon then
            sb:Append(ItemTipDefaultUiIconPrefix)
            sb:Append(" ")
        end
        sb:Append(ItemUtil.GetBuffDesc(bufferStrs[m], quenchper))
        if m < #bufferStrs then
            sb:Append("\n")
        end
    end
    if 0 < sb:GetCount() then
        result = sb:ToString()
    end
    sb:Destroy()
    return result
end

function ItemTipBaseCell.FormatRandomEffectStr(randomEffectId, value, hideIcon, showMaxAttrPrompt)
    local sData = Table_EquipEffect[randomEffectId]
    if not sData then
        return
    end
    local tAttrType, attrType = type(sData.AttrType)
    if tAttrType == "string" then
        attrType = sData.AttrType
    elseif tAttrType == "table" then
        attrType = tostring(sData.AttrType[1])
    end
    local attrConfig = Game.Config_PropName[attrType]
    if attrConfig then
        if value then
            local abs = math.abs(value)
            value = abs or 0
        else
            value = 0
        end
        if attrConfig.IsPercent == 1 then
            local str = value * 100 .. "%"
            if str then
                value = str
            end
        end
        if ItemUtil.manualQuenchValue then
            value = string.format("[c][%s]%s[-][/c]", ItemTipEquipPreviewColorStr, value)
        end
        local str = string.format(OverSea.LangManager.Instance():GetLangByKey(sData.Dsc), value)
        if showMaxAttrPrompt and sData.AttrRate and 0 < #sData.AttrRate then
            local maxValue = sData.AttrRate[#sData.AttrRate][1]
            local value2 = str
            local format = string.format
            local langByKey = OverSea.LangManager.Instance():GetLangByKey(ZhString.ItemTip_MaxRandomAttrValue)
            str = value2
                .. format(langByKey, attrConfig.IsPercent == 1 and maxValue * 100 .. "%" or maxValue)
        end
        return hideIcon and str or string.format("%s %s", ItemTipDefaultUiIconPrefix, str)
    end
    LogUtility.WarningFormat("Cannot find prop data by name = {0} with id = {1}", attrType or "",
        randomEffectId)
end

function ItemTipBaseCell.FormatMaxRandomEffectStr(randomEffectId)
    local sData = Table_EquipEffect[randomEffectId]
    if not sData then
        return
    end
    local tAttrType, attrType = type(sData.AttrType)
    if tAttrType == "string" then
        attrType = sData.AttrType
    elseif tAttrType == "table" then
        attrType = tostring(sData.AttrType[1])
    end
    local attrConfig = Game.Config_PropName[attrType]
    if attrConfig then
        if not sData.AttrRate or not (0 < #sData.AttrRate) then
            return
        end
        local maxValue = sData.AttrRate[#sData.AttrRate][1]
        return attrConfig.IsPercent == 1 and maxValue * 100 .. "%" or maxValue
    end
    LogUtility.WarningFormat("Cannot find prop data by name = {0} with id = {1}", attrType or "",
        randomEffectId)
end

function ItemTipBaseCell.GetMaxRandomEffectValue(randomEffectId)
    local sData = Table_EquipEffect[randomEffectId]
    if not sData then
        return
    end
    if not sData.AttrRate or not (0 < #sData.AttrRate) then
        return
    end
    local maxValue = sData.AttrRate[#sData.AttrRate][1]
    return maxValue
end

function ItemTipBaseCell.GetGenByRandomEffectValue(randomEffectId, value)
    local sData = Table_EquipEffect[randomEffectId]
    if not sData then
        return
    end
    if not sData.AttrRate or not (0 < #sData.AttrRate) then
        return
    end
    for i = 1, #sData.AttrRate do
        local v = sData.AttrRate[i][1]
        if math.abs(v) > math.abs(value) then
            return i - 1
        end
    end
    return #sData.AttrRate
end

function ItemTipBaseCell.GetNextGenRandomEffectValue(randomEffectId, value)
    local sData = Table_EquipEffect[randomEffectId]
    if not sData then
        return
    end
    if not sData.AttrRate or not (0 < #sData.AttrRate) then
        return
    end
    for i = 1, #sData.AttrRate do
        local v = sData.AttrRate[i][1]
        if math.abs(v) > math.abs(value) then
            return v
        end
    end
end

function ItemTipBaseCell.GetEquipDecomposeTip(equipInfo)
    if not equipInfo then
        return
    end
    local decomposeId = equipInfo.equipData.DecomposeID
    if decomposeId then
        return {
            label = string.format(ZhString.ItemTip_DecomposeLv,
                Table_EquipDecompose[decomposeId].NameZh)
        }
    else
        return
    end
end

function ItemTipBaseCell.GetItemType(itemStaticData)
    local typedata = Table_ItemType[itemStaticData.Type]
    if not typedata or not typedata.Name then
        return
    end
    local typeStr = { label = ItemUtil.GetItemTypeName(itemStaticData) }
    if ItemTipBaseCell.ShowHelpInfoPredicate(itemStaticData.id) then
        typeStr.helpInfoItemId = itemStaticData.id
    end
    return typeStr
end

function ItemTipBaseCell.ShowHelpInfoPredicate(id)
    local IsJapan = BranchMgr.IsJapan()
    if not IsJapan then
        return IsJapan
    end
    return Table_Checkrate ~= nil and id ~= nil and Table_Checkrate[id] ~= nil
end

function ItemTipBaseCell.GetPersonalArtifactAttriByItemData(itemData)
    if not itemData:IsPersonalArtifact() then
        return
    end
    local data = itemData.personalArtifactData
    if not data then
        return
    end
    if not data.isInited then
        return
    end
    local s = data:GetAttriDesc()
    if StringUtil.IsEmpty(s) then
        return
    else
        return { label = s }
    end
end

local function Check_CAN_strength(itemData)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    if not flag_InRoleEquip or not equipInfo:CanStrength() then
        return
    else
        return true
    end
end

local miyin_refine_equiptype = { 8, 9, 10, 11, 13 }

local function should_miyin_refine(itemData)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    if 0 < TableUtility.ArrayFindIndex(miyin_refine_equiptype, equipInfo.equipData.EquipType) then
        return true
    else
        return
    end
end

local function Check_CAN_refine(itemData)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    local flag_InMainBag = BagProxy.Instance:GetItemByGuid(itemData.id, BagProxy.BagType.MainBag)
        ~= nil
    local typeMap
    if (flag_InRoleEquip or flag_InMainBag)
        and typeMap[equipInfo.equipData.EquipType] ~= nil
        and equipInfo:CanRefine() then
        return true
    else
        return
    end
end

local function Check_CAN_miyinrefine(itemData)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    local flag_InMainBag = BagProxy.Instance:GetItemByGuid(itemData.id, BagProxy.BagType.MainBag)
        ~= nil
    if (flag_InRoleEquip or flag_InMainBag)
        and 0 < TableUtility.ArrayFindIndex(miyin_refine_equiptype, equipInfo.equipData.EquipType)
        and equipInfo:CanRefine() then
        return true
    else
        return
    end
end

local EquipTypeSite_miyinsewing = {}

local function Check_CAN_miyinsewing(itemData)
    if itemData:IsShadowEquip() then
        return
    end
    if #EquipTypeSite_miyinsewing == 0 then
        for _, v in pairs(Table_GuildBuilding) do
            if v.Type == GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING then
                TableUtility.TableShallowCopy(EquipTypeSite_miyinsewing,
                    v.UnlockParam.equip.strength_pos)
                break
            end
        end
    end
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    if not flag_InRoleEquip then
        return
    end
    local siteConfig = GameConfig.EquipType[equipInfo.equipData.EquipType]
    local pos = siteConfig and siteConfig.site[1]
    if TableUtility.ArrayFindIndex(EquipTypeSite_miyinsewing, pos) == 0 then
        return
    end
    local siteData = StrengthProxy.Instance:GetStrengthenData(SceneItem_pb.ESTRENGTHTYPE_GUILD, pos)
    return siteData ~= nil, siteData
end

local EquipTypeSite_hrefine = {}

local function Check_CAN_hrefine(itemData)
    if itemData:IsShadowEquip() then
        return
    end
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    if not flag_InRoleEquip then
        return
    end
    local siteConfig = GameConfig.EquipType[equipInfo.equipData.EquipType]
    local pos = siteConfig and siteConfig.site[1]
    local data, showlvType = BlackSmithProxy.Instance:GetShowHRefineDatas(pos)
    if not data or not showlvType or showlvType == 0 then
        return
    end
    local lv = BlackSmithProxy.Instance:GetPlayerHRefineLevel(pos, showlvType)
    local max_lv = BlackSmithProxy.Instance:GetMaxHRefineTypeOrLevel(pos, showlvType)
    return true, lv, max_lv
end

function ItemTipBaseCell.GetEquipStrengthRefineByItemData(itemData, vstrColorStr, equipBuffUpSource,
    snowStoreMode)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local tbl = { label = {} }
    local newLineChar = "; "
    local strengthInfo, strengthLv, maxLv = StrengthProxy.Instance:GetEquipStrengthInfoByPlayer(equipBuffUpSource,
        itemData, newLineChar)
    local UNLOCK_strength = FunctionNpcFunc.CheckLv_strengthen()
    local CAN_strength = Check_CAN_strength(itemData)
    local SHOWBTN_strength = false
    local label = nil
    if not itemData:IsShadowEquip() then
        if StringUtil.IsEmpty(strengthInfo) or not (0 < strengthLv) or not CAN_strength then
            if not StringUtil.IsEmpty(strengthInfo) and UNLOCK_strength and CAN_strength then
                SHOWBTN_strength = true
                if BagProxy.Instance:GetItemByGuid(itemData.id) == nil then
                    label = string.format(ZhString.ItemTip_StrengthLv_NoMax, 0,
                        ZhString.ItemTip_NoAttrYet)
                else
                    label = string.format(ZhString.ItemTip_StrengthLv, 0, maxLv,
                        ZhString.ItemTip_NoAttrYet)
                end
            end
        else
            SHOWBTN_strength = true
            if BagProxy.Instance:GetItemByGuid(itemData.id) == nil then
                label = string.format(ZhString.ItemTip_StrengthLv_NoMax, strengthLv, strengthInfo)
            else
                label = string.format(ZhString.ItemTip_StrengthLv, strengthLv, maxLv, strengthInfo)
                SHOWBTN_strength = strengthLv < maxLv
            end
        end
    end
    if label then
        local value = _SHOWBTN_
        if not value then
            SHOWBTN_strength = value
        end
        if SHOWBTN_strength then
            label = label .. "{inlinebutton=tab_icon_18_s,k_strength}"
        end
        TableUtility.ArrayPushBack(tbl.label, label)
    end
    local UNLOCK_miyinsewing = FunctionNpcFunc.CheckSewing()
    local CAN_miyinsewing, siteData = Check_CAN_miyinsewing(itemData)
    local SHOWBTN_miyinsewing = false
    local label2 = nil
    if CAN_miyinsewing then
        local currentLv = siteData.lv
        local levelMax = StrengthProxy.Instance:MaxStrengthLevel(SceneItem_pb.ESTRENGTHTYPE_GUILD)
        local additionalAttrs = ItemFun.calcStrengthAttr(siteData.site, currentLv)
        if next(additionalAttrs) then
            local effects = {}
            for k, v in pairs(additionalAttrs) do
                local data = {}
                data.name = Table_RoleData[k].VarName
                data.value = v
                table.insert(effects, data)
            end
            label2 = string.format(ZhString.ItemTip_StrengthLv2, currentLv,
                PropUtil.FormatEffects(effects, 1, " +", vstrColorStr))
            SHOWBTN_miyinsewing = currentLv < levelMax
        elseif UNLOCK_miyinsewing then
            label2 = string.format(ZhString.ItemTip_StrengthLv2, 0, ZhString.ItemTip_NoAttrYet)
            SHOWBTN_miyinsewing = true
        end
    end
    if label2 then
        local value = _SHOWBTN_
        if not value then
            SHOWBTN_miyinsewing = value
        end
        if SHOWBTN_miyinsewing then
            label2 = label2 .. "{inlinebutton=tab_icon_sewing_s,k_miyinsewing}"
        end
        TableUtility.ArrayPushBack(tbl.label, label2)
    end
    local siteConfig = GameConfig.EquipType[equipInfo.equipData.EquipType]
    local pos = siteConfig and siteConfig.site[1]
    local capLv = BlackSmithProxy.Instance:GetEquipCapLevel(pos, playerId)
    local withLimitRefineUpLv, withoutLimitRefineUpLv, withExtraLimitRefineUpLv = itemData:GetRefineBuffUpLevel(equipBuffUpSource)
    local refineLv, maxRefineLv = BlackSmithProxy.CalculateBuffUpLevel(equipInfo.refinelv,
        BlackSmithProxy.Instance:MaxRefineLevelByData(itemData.staticData), withLimitRefineUpLv,
        withoutLimitRefineUpLv, capLv, withExtraLimitRefineUpLv)
    local should_miyin_refine2 = should_miyin_refine(itemData)
    local extrahp = ItemUtil.GetExtraHp(itemData)
    local UNLOCK_refine = FunctionNpcFunc.CheckLv_Refine()
    local CAN_refine = Check_CAN_refine(itemData)
    local UNLOCK_miyinrefine = FunctionNpcFunc.CheckSewing()
    local CAN_miyinrefine = Check_CAN_miyinrefine(itemData)
    local SHOWBTN_miyinrefine = false
    local SHOWBTN_refine = false
    local attr_quenchper = itemData:GetAttrPercentByQuench()
    local isShadowEquip = itemData:IsShadowEquip()
    if PvpProxy.Instance:IsFreeFire() then
        refineLv = maxRefineLv
    end
    if should_miyin_refine2 then
        if 0 < refineLv or CAN_miyinrefine then
            refineLv = math.max(refineLv, 0)
            local RefineEffect = equipInfo.equipData.RefineEffect
            local refineTxt = ""
            for propKey, v in pairs(RefineEffect) do
                if not StringUtil.IsEmpty(refineTxt) then
                    refineTxt = refineTxt .. "; "
                end
                local strColor = ItemUtil.manualQuenchValue and ItemTipEquipPreviewColorStr
                    or vstrColorStr
                local EquipEffect = GameConfig.EquipEffect[propKey]
                local proV = v * refineLv * attr_quenchper
                local pro = RolePropsContainer.config[propKey]
                if not pro or not pro.isPercent then
                    refineTxt = refineTxt .. EquipProps.MakeStr(EquipEffect, " +", proV, strColor)
                else
                    refineTxt = refineTxt
                        .. EquipProps.MakeStr(EquipEffect, " +", string.format("%s%%", proV * 100),
                            strColor)
                end
            end
            local label3 = nil
            if StringUtil.IsEmpty(refineTxt) or not (0 < refineLv) then
                local noAttrZhString = snowStoreMode and ZhString.ItemTip_RefineLv_GVGSeasonEquip
                    or ZhString.ItemTip_RefineLv
                label3 = string.format(noAttrZhString, refineLv, maxRefineLv,
                    ZhString.ItemTip_NoAttrYet)
            else
                if snowStoreMode then
                    _zhstring = ZhString.ItemTip_RefineLv_GVGSeasonEquip
                elseif ItemUtil.IsGVGSeasonEquip(equipInfo.equipData.id) then
                    maxRefineLv = refineLv
                    if Game.MapManager:IsInGVGRaid() then
                        _zhstring = ZhString.ItemTip_RefineLv
                    else
                        _zhstring = ZhString.ItemTip_RefineLv_GVGSeasonEquip
                    end
                else
                    _zhstring = ZhString.ItemTip_RefineLv
                end
                label3 = string.format(_zhstring, refineLv, maxRefineLv, refineTxt)
            end
            SHOWBTN_refine = refineLv < maxRefineLv
            if label3 then
                SHOWBTN_miyinrefine = _SHOWBTN_ and SHOWBTN_refine
                if SHOWBTN_miyinrefine then
                    label3 = label3 .. "{inlinebutton=tab_icon_86_s,k_miyinrefine}"
                end
                TableUtility.ArrayPushBack(tbl.label, label3)
            end
            local val, maxval = equipInfo:GetSafeRefineValInfo()
            if val then
                TableUtility.ArrayPushBack(tbl.label, string.format("slider:%s,%s", val, maxval))
            end
        end
    elseif 0 < refineLv or CAN_refine then
        refineLv = math.max(refineLv, 0)
        local RefineEffect = equipInfo.equipData.RefineEffect
        local refineTxt = ""
        local shadowEquipInvalidAttr = nil
        for propKey, v in pairs(RefineEffect) do
            if not StringUtil.IsEmpty(refineTxt) then
                refineTxt = refineTxt .. "; "
            end
            local proName = GameConfig.EquipEffect[propKey]
            local proV = v * refineLv * attr_quenchper
            local strColor = nil
            if nil == ShadowBagData.InvalidAttr[propKey] or not (0 < refineLv) or not isShadowEquip then
                shadowEquipInvalidAttr = nil
                strColor = ItemUtil.manualQuenchValue and ItemTipEquipPreviewColorStr
                    or vstrColorStr
            else
                strColor = ItemTipEquipAttriVStrColorStr_
                shadowEquipInvalidAttr = proName
                proName = string.format("[c]%s%s[-][/c]", ItemTipInactiveColorStr, proName)
            end
            local pro = RolePropsContainer.config[propKey]
            if not pro or not pro.isPercent then
                refineTxt = refineTxt .. EquipProps.MakeStr(proName, " +", proV, strColor)
            else
                refineTxt = refineTxt
                    .. EquipProps.MakeStr(proName, " +", string.format("%s%%", proV * 100), strColor)
            end
        end
        local label3 = nil
        if StringUtil.IsEmpty(refineTxt) or not (0 < refineLv) then
            local noAttrZhString = snowStoreMode and ZhString.ItemTip_RefineLv_GVGSeasonEquip
                or ZhString.ItemTip_RefineLv
            label3 = string.format(noAttrZhString, refineLv, maxRefineLv, ZhString.ItemTip_NoAttrYet)
        else
            if snowStoreMode then
                _zhstring = ZhString.ItemTip_RefineLv_GVGSeasonEquip
            elseif ItemUtil.IsGVGSeasonEquip(equipInfo.equipData.id) then
                maxRefineLv = refineLv
                if Game.MapManager:IsInGVGRaid() then
                    _zhstring = ZhString.ItemTip_RefineLv
                else
                    _zhstring = ZhString.ItemTip_RefineLv_GVGSeasonEquip
                end
            else
                _zhstring = ZhString.ItemTip_RefineLv
            end
            label3 = string.format(_zhstring, refineLv, maxRefineLv, refineTxt)
        end
        SHOWBTN_refine = refineLv < maxRefineLv
        if label3 then
            local value = _SHOWBTN_
            if not value then
                SHOWBTN_refine = value
            end
            if SHOWBTN_refine then
                label3 = label3 .. "{inlinebutton=tab_icon_86_s,k_refine}"
            end
            TableUtility.ArrayPushBack(tbl.label, label3)
            local val, maxval = equipInfo:GetSafeRefineValInfo()
            if val then
                TableUtility.ArrayPushBack(tbl.label, string.format("slider:%s,%s", val, maxval))
            end
        end
        if shadowEquipInvalidAttr then
            local str = string.format(ZhString.ItemTip_QuenchNoEffectAttr, shadowEquipInvalidAttr)
            str = string.format("ExtraDesc:%s", str)
            TableUtility.ArrayPushBack(tbl.label, str)
        end
        if extrahp and 0 < extrahp then
            local attr_quenchper2 = itemData:GetAttrPercentByQuench()
            extrahp = extrahp * attr_quenchper2
            if not ItemUtil.manualQuenchValue or not (attr_quenchper2 < 1) then
                extrahp = string.format(ZhString.ItemTip_QuenchTransfer, extrahp)
            else
                extrahp = string.format(ZhString.ItemTip_QuenchTransfer_Manual,
                    ItemTipEquipPreviewColorStr, extrahp)
            end
            extrahp = string.format("ExtraDesc:%s", extrahp)
            TableUtility.ArrayPushBack(tbl.label, extrahp)
        end
    end
    local hrefinesb = LuaStringBuilder.CreateAsTable()
    local UNLOCK_hrefine = FunctionNpcFunc.CheckHighRefine() == NpcFuncState.Active
    local CAN_hrefine, curLv, maxLv2 = Check_CAN_hrefine(itemData)
    local SHOWBTN_hrefine = false
    if itemData.equiped == 1 and CAN_hrefine then
        local equiped_site = BagProxy.Instance:GetRoleBagSite(itemData.id)
        local siteConfig2 = GameConfig.EquipType[equipInfo.equipData.EquipType]
        local hrEffectMap = BlackSmithProxy.Instance:GetMyHRefineEffectMap(siteConfig2
                and siteConfig2.site[1],
            refineLv, equiped_site)
        local PropNameConfig = Game.Config_PropName
        for proKey, proV in pairs(hrEffectMap) do
            if proV ~= 0 then
                if 0 < hrefinesb:GetCount() then
                    hrefinesb:Append("\n")
                end
                hrefinesb:Append(string.format(ZhString.ItemTip_HRefineAddEffect,
                    EquipProps.MakeStr(GameConfig.EquipEffect[proKey] or "", " +",
                        PropNameConfig[proKey].IsPercent == 1 and proV * 100 .. "%" or proV,
                        vstrColorStr)))
            end
        end
        if 0 < hrefinesb:GetCount() then
            SHOWBTN_hrefine = curLv ~= nil and maxLv2 ~= nil and curLv < maxLv2
        elseif UNLOCK_hrefine then
            hrefinesb:Append(string.format(ZhString.ItemTip_HRefineAddEffect,
                ZhString.ItemTip_NoAttrYet, vstrColorStr))
            SHOWBTN_hrefine = curLv ~= nil and maxLv2 ~= nil and curLv < maxLv2
        end
    end
    if SHOWBTN_hrefine then
        local value = _SHOWBTN_
        if not value then
            SHOWBTN_hrefine = value
        end
        if SHOWBTN_hrefine then
            hrefinesb:Append("{inlinebutton=tab_icon_149_s,k_hrefine}")
        end
    end
    if 0 < hrefinesb:GetCount() then
        TableUtility.ArrayPushBack(tbl.label, hrefinesb:ToString())
    end
    hrefinesb:Destroy()
    if SHOWBTN_strength
        or SHOWBTN_miyinsewing
        or SHOWBTN_refine
        or SHOWBTN_miyinrefine
        or SHOWBTN_hrefine then
        tbl.labelConfig = { iconWidth = 36, iconheight = 36, width = -36 }
        tbl.inlineBtnExtraOffset = { 0, 0 }

        function tbl.inlineBtnCb(key)
            local packageViewTab
            if key == "k_strength" then
                if UNLOCK_strength then
                    if CAN_strength then
                        local packageEnter = BagProxy.Instance.packageEnter
                        packageViewTab = BagProxy.Instance.packageTab or 1
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                            {
                                viewname = "EquipIntegrateView",
                                viewdata = { itemdata = itemData, index = 1 }
                            })
                        if packageEnter then
                            local function exitCallback()
                                if packageViewTab then
                                    BagProxy.Instance:SetPackageViewTab(packageViewTab)
                                end
                                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                    { view = PanelConfig.Bag })
                            end

                            EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
                        end
                    else
                        MsgManager.FloatMsgTableParam(nil, "CAN_strength Check ERROR!")
                    end
                else
                    MsgManager.ShowMsgByID(43256)
                end
            elseif key == "k_miyinsewing" then
                if UNLOCK_miyinsewing then
                    if CAN_miyinsewing then
                        FuncShortCutFunc.Me():CallByID(GameConfig.EquipGreenWay.EquipmentReinforcement)
                    else
                        MsgManager.FloatMsgTableParam(nil, "CAN_miyinsewing Check ERROR!")
                    end
                elseif GuildProxy.Instance:IHaveGuild() then
                    MsgManager.ShowMsgByID(43277)
                else
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.GuildInfoView })
                end
            elseif key == "k_refine" then
                if UNLOCK_refine then
                    local d = BagProxy.Instance:GetItemByGuid(itemData.id)
                    local packageEnter = BagProxy.Instance.packageEnter
                    local packageViewTab2 = BagProxy.Instance.packageTab or 1
                    if d then
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                            {
                                viewname = "EquipIntegrateView",
                                viewdata = { itemdata = d, index = 2 }
                            })
                    else
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                            {
                                viewname = "EquipIntegrateView",
                                viewdata = { itemdata = itemData, index = 2 }
                            })
                    end
                    if packageEnter then
                        local function exitCallback()
                            if packageViewTab2 then
                                BagProxy.Instance:SetPackageViewTab(packageViewTab2)
                            end
                            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                { view = PanelConfig.Bag })
                        end

                        EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
                    end
                else
                    MsgManager.ShowMsgByID(43257)
                end
            elseif key == "k_miyinrefine" then
                if UNLOCK_miyinrefine then
                    if CAN_miyinrefine then
                        local packageEnter = BagProxy.Instance.packageEnter
                        packageViewTab = BagProxy.Instance.packageTab or 1
                        GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                            {
                                viewname = "EquipIntegrateView",
                                viewdata = { itemdata = itemData, index = 2 }
                            })
                        if packageEnter then
                            local function exitCallback()
                                if packageViewTab then
                                    BagProxy.Instance:SetPackageViewTab(packageViewTab)
                                end
                                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                    { view = PanelConfig.Bag })
                            end

                            EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
                        end
                    else
                        MsgManager.FloatMsgTableParam(nil, "CAN_miyinrefine Check ERROR!")
                    end
                elseif GuildProxy.Instance:IHaveGuild() then
                    MsgManager.ShowMsgByID(43277)
                else
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.GuildInfoView })
                end
            elseif key == "k_hrefine" then
                if UNLOCK_hrefine then
                    if CAN_hrefine then
                        FuncShortCutFunc.Me():CallByID(GameConfig.EquipGreenWay.IntensiveRefining)
                    else
                        MsgManager.FloatMsgTableParam(nil, "CAN_hrefine Check ERROR!")
                    end
                elseif GuildProxy.Instance:IHaveGuild() then
                    MsgManager.ShowMsgByID(43277)
                else
                    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                        { view = PanelConfig.GuildInfoView })
                end
            end
        end
    end
    if next(tbl.label) then
        return tbl
    else
        return
    end
end

function ItemTipBaseCell.GetEquipQuenchByItemData(itemData)
    local equipInfo = itemData.equipInfo
    local tbl = { label = {} }
    local newLineChar = "; "
    local SHOWBTN_Quench = false
    if equipInfo:CanQuench_ByStaticData() and itemData:HasQuench(true) then
        local quenchPer = itemData:GetAttrPercentByQuench(true)
        quenchPer = quenchPer * 100 .. "%"
        local max_quenchPer = equipInfo:MaxQunenchPer()
        local label = nil
        if ItemUtil.manualQuenchValue then
            quenchPer = string.format("[c][%s]%s（Max%s%%）[-][/c]", ItemTipEquipPreviewColorStr,
                quenchPer, max_quenchPer)
            label = string.format(ZhString.ItemTip_QuenchPerManual, quenchPer)
        else
            if ItemTipBaseCell.IsFreeFire(itemData.id) then
                quenchPer = max_quenchPer .. "%"
            end
            label = string.format(ZhString.ItemTip_QuenchPer, quenchPer, max_quenchPer)
        end
        if not equipInfo.inQuenchPreview then
            SHOWBTN_Quench = true
            label = label .. "{inlinebutton=bag_page_equipment_btn_icon2,k_quench}"
        end
        TableUtility.ArrayPushBack(tbl.label, label)
    end
    local isShadowEquip = itemData:IsShadowEquip()
    if isShadowEquip then
        local quenchPer = itemData:GetAttrPercentByQuench(true)
        local QuenchPerEffect = nil
        if ItemTipBaseCell.IsFreeFire(itemData.id) then
            QuenchPerEffect = equipInfo:MaxQunenchPer()
        else
            QuenchPerEffect = quenchPer * 100
        end
        local str = string.format(ZhString.ItemTip_QuenchPerEffect, QuenchPerEffect .. "%")
        local label = string.format("ExtraDesc:%s", str)
        TableUtility.ArrayPushBack(tbl.label, label)
    end
    if SHOWBTN_Quench then
        tbl.labelConfig = { iconWidth = 36, iconheight = 36, width = -36 }
        tbl.inlineBtnExtraOffset = { 0, 0 }

        function tbl.inlineBtnCb(key)
            if key == "k_quench" then
                ((FuncShortCutFunc.Me())):DoQuench()
            end
        end
    end
    if next(tbl.label) then
        return tbl
    else
        return
    end
end

if GameConfig.GVGConfig then
    local gvgSeasonEquipMap = GameConfig.GVGConfig.season_equip
end

function ItemTipBaseCell.CheckGvgSeasonEquipInvalid(equip_id)
    return ItemUtil.IsGVGSeasonEquip(equip_id) and not Game.MapManager:IsInGVGRaid()
end

function ItemTipBaseCell.GetEquipBaseAttriByItemData(itemData, hideIcon, vstrColorStr)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local attr_quenchper = itemData:GetAttrPercentByQuench()
    local propMap = Game.Config_PropName
    local Effect = equipInfo.equipData.Effect
    local baseEffect = {}
    for k, v in pairs(Effect) do
        if propMap[k] then
            local vstr = propMap[k].IsPercent == 1 and v * 100 * attr_quenchper .. "%"
                or v * attr_quenchper
            if not ItemUtil.manualQuenchValue or not (attr_quenchper < 1) then
                if vstrColorStr then
                    vstr = string.format("[c][%s]%s[-][/c]", vstrColorStr, vstr)
                end
                vstr = "+" .. vstr
            else
                vstr = string.format("[c][%s]%s[-][/c]", ItemTipEquipPreviewColorStr, vstr)
                vstr = "+" .. vstr
            end
            local propicon = ItemTipPropIcon[propMap[k].VarName]
            local iconname = propicon and string.format("{uiicon=%s}", propicon)
            local templab = string.format("%s%s%s", iconname or ItemTipDefaultUiIconPrefix,
                OverSea.LangManager.Instance():GetLangByKey(propMap[k].PropName), vstr)
            table.insert(baseEffect, { propMap[k].id, templab })
        end
    end
    local lotterData = LotteryProxy.Instance:GetEquipLotteryShowDatas(itemData.staticData.id)
    if lotterData then
        for k, v in pairs(lotterData.Attr) do
            if propMap[k] then
                local vstr = propMap[k].IsPercent == 1 and v * 100 .. "%" or v
                if vstrColorStr then
                    vstr = string.format("[c][%s]+%s[-][/c]", vstrColorStr, vstr)
                else
                    vstr = "+" .. vstr
                end
                local templab = string.format("%s%s%s",
                    hideIcon and "" or ItemTipDefaultUiIconPrefix, propMap[k].PropName, vstr)
                table.insert(baseEffect, { propMap[k].id, templab })
            end
        end
    end
    if not (0 < #baseEffect) then
        return
    end
    table.sort(baseEffect, ItemTipBaseCell.EffectSort)
    local sb, effStr = LuaStringBuilder.CreateAsTable()
    for i = 1, #baseEffect do
        effStr = baseEffect[i][2]
        if i < #baseEffect then
            sb:AppendLine(effStr)
        else
            sb:Append(effStr)
        end
    end
    if 0 < sb:GetCount() then
        local str = sb:ToString()
        sb:Destroy()
        return { label = str }
    end
    sb:Destroy()
end

function ItemTipBaseCell.GetSnowCrownAttriByItemData(itemData, equipBuffUpSource)
    if not itemData or not itemData.staticData or itemData.staticData.Type ~= 4301 then
        return nil
    end
    if equipBuffUpSource
        and Game.Myself
        and Game.Myself.data
        and equipBuffUpSource ~= Game.Myself.data.id then
        return nil
    end
    if not SnowCrownProxy.Instance or not SnowCrownProxy.Instance.snowData then
        return nil
    end
    local currentMode = itemData.snowUseMode or SnowCrownProxy.Instance:GetCurrentUseMode()
    if not currentMode then
        return nil
    end
    local attrList = SnowCrownProxy.Instance:GetTotalAttrsByMode(currentMode)
    if not attrList or #attrList == 0 then
        return nil
    end
    local propMap = Game.Config_PropName
    if not propMap then
        return nil
    end
    local attrEffect = {}
    for i = 1, #attrList do
        local attrData = attrList[i]
        local propConfig = attrData.propConfig
        if propConfig then
            local value = attrData.value or 0
            local vstr = nil
            if propConfig.IsPercent == 1 then
                local percentValue = value * 100
                if percentValue == math.floor(percentValue) then
                    vstr = string.format("%g%%", percentValue)
                else
                    vstr = string.format("%.1f%%", percentValue)
                end
            else
                vstr = tostring(value)
            end
            vstr = string.format("[c][%s]+%s[-][/c]", ItemTipEquipAttriVStrColorStr, vstr)
            local propicon = ItemTipPropIcon[propConfig.VarName]
            local iconname = propicon and string.format("{uiicon=%s}", propicon)
            local templab = string.format("%s%s%s", iconname or ItemTipDefaultUiIconPrefix,
                OverSea.LangManager.Instance():GetLangByKey(propConfig.PropName), vstr)
            table.insert(attrEffect, { propConfig.id, templab })
        end
    end
    if not (0 < #attrEffect) then
        return nil
    end
    table.sort(attrEffect, ItemTipBaseCell.EffectSort)
    local sb = LuaStringBuilder.CreateAsTable()
    for i = 1, #attrEffect do
        local effStr = attrEffect[i][2]
        if i < #attrEffect then
            sb:AppendLine(effStr)
        else
            sb:Append(effStr)
        end
    end
    if 0 < sb:GetCount() then
        local str = sb:ToString()
        sb:Destroy()
        return { label = str }
    end
    sb:Destroy()
    return nil
end

local function GetSnowGemAdvanceProgress(advlv, advexp)
    if not advlv then
        advlv = 0
    end
    if not advexp then
        advexp = 0
    end
    local stoneAdvanceCount = GameConfig.Snow and GameConfig.Snow.StoneAdvanceCount or {}
    local maxCount = stoneAdvanceCount[advlv + 1]
    if not maxCount then
        return 0, true
    end
    local progressValue = advexp / maxCount
    if 1 < progressValue then
        progressValue = 1
    end
    return math.floor(progressValue * 100 + 0.5), false
end

function ItemTipBaseCell.GetSnowGemAttrByItemData(itemData, theCell)
    if not itemData then
        return nil
    end
    if not itemData:IsSnowGem() then
        return nil
    end
    local staticId = itemData.staticData and itemData.staticData.id
    if not staticId then
        return nil
    end
    local stoneConfig = Table_SnowStone and Table_SnowStone[staticId]
    if not stoneConfig then
        return nil
    end
    local level = 0
    local advLevel = 0
    local advexp = 0
    if itemData.snowGemData then
        local level2 = itemData.snowGemData.level
        level = level2 or 0
        local advlv = itemData.snowGemData.advlv
        advLevel = advlv or 0
        local advexp2 = itemData.snowGemData.advexp
        advexp = advexp2 or 0
    elseif SnowCrownProxy and SnowCrownProxy.Instance then
        local stoneData = SnowCrownProxy.Instance:GetStoneBookData(staticId)
        if stoneData then
            level = stoneData.lv or 0
            advLevel = stoneData.advlv or 0
            advexp = stoneData.advexp or 0
        end
    end
    local result = { basicAttr = nil, advAttr = nil }
    local levelConfig = Table_SnowStoneLevel and Table_SnowStoneLevel[level]
    local storeAttr = levelConfig and levelConfig.Attr
    if storeAttr then
        local basicInfo = {
            tiplabel = string.format(ZhString.ItemTip_SnowGemBasicAttr, level),
            label = {}
        }
        local mergedGroups = ItemTipBaseCell.MergeAttrsByValue(storeAttr)
        for _, group in ipairs(mergedGroups) do
            local attrText = ItemTipBaseCell.FormatMergedAttrText(group)
            if attrText and attrText ~= "" then
                local labelText = ItemTipDefaultUiIconPrefix .. attrText
                table.insert(basicInfo.label, labelText)
            end
        end
        if _SHOWBTN_ and theCell then
            basicInfo.aTipInlineButton = {
                sprite = "tips_icon_06",
                color = ItemTipSpriteNormalColor,
                action = function()
                    if theCell then
                        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                            { view = PanelConfig.SnowCrownView })
                    end
                end
            }
        end
        if 0 < #basicInfo.label then
            result.basicAttr = basicInfo
        end
    end
    local romanNumerals = { [0] = "0", [1] = "I", [2] = "II", [3] = "III", [4] = "IV", [5] = "V" }
    local maxAdvLevel = 5

    local function SafeFormatDesc(desc, values)
        if not desc then
            return ""
        end
        local langByKey = OverSea.LangManager.Instance():GetLangByKey(desc)
        if langByKey then
            desc = langByKey
        end
        if not values or #values == 0 then
            return string.gsub(desc, "%%s", "-")
        end
        local _, count = string.gsub(desc, "%%s", "")
        local safeValues = {}
        for i = 1, count do
            safeValues[i] = values[i] or "-"
        end
        if 0 < #safeValues then
            return string.format(desc, unpack(safeValues))
        else
            return desc
        end
    end

    local effectConfig = nil
    if Table_SnowStoneEffect then
        for _, config in pairs(Table_SnowStoneEffect) do
            if config.StoneID == staticId and config.Level == advLevel then
                effectConfig = config
                break
            end
        end
    end
    local advLabels = {}
    if stoneConfig.Desc then
        local descText = nil
        if not effectConfig or not effectConfig.Value then
            descText = SafeFormatDesc(stoneConfig.Desc, nil)
        else
            descText = SafeFormatDesc(stoneConfig.Desc, effectConfig.Value)
        end
        if descText and descText ~= "" then
            local labelText = descText
            table.insert(advLabels, labelText)
        end
    end
    if not (0 < #advLabels) then
        return result
    end
    do
        local displayAdvLevel = advLevel
        if displayAdvLevel < 1 then
            displayAdvLevel = 1
        end
        local currentRoman = romanNumerals[displayAdvLevel] or "I"
        local maxRoman = romanNumerals[maxAdvLevel] or "V"
        local advProgress, isMaxAdvLevel = GetSnowGemAdvanceProgress(advLevel, advexp)
        local progressText = isMaxAdvLevel and ""
            or string.format(ZhString.ItemTip_SnowGemAdvProgress, advProgress)
        local advTitle = string.format(ZhString.ItemTip_SnowGemAdvAttr, currentRoman, maxRoman,
            progressText)
        result.advAttr = { tiplabel = advTitle, label = advLabels }
    end
    return result
end

local function GetSnowGemClassIdsOfTypeBranch(typeBranch)
    local result = {}
    local pairs2 = pairs
    local value = Table_Class or {}
    for id, classData in pairs2(value) do
        if classData.TypeBranch == typeBranch and id ~= typeBranch then
            local lastNum = id % 10
            if 2 <= lastNum and lastNum <= 4 then
                table.insert(result, id)
            end
        end
    end
    table.sort(result)
    return result
end

local function GetSnowGemProfessionNameList(classList, mySex)
    local list = {}
    local tbl = {}
    local tbl2 = {}
    local branchSet = {}
    for i = 1, #classList do
        local classId = classList[i]
        local classData = Table_Class and Table_Class[classId]
        if classData then
            tbl[classId] = true
            tbl2[classId] = true
            if classData.TypeBranch and 0 < classData.TypeBranch then
                branchSet[classData.TypeBranch] = true
            end
        end
    end
    local branches = {}
    for branch in pairs(branchSet) do
        table.insert(branches, branch)
    end
    table.sort(branches)
    local typeBranchNameIdMap = GameConfig.NewClassEquip
        and GameConfig.NewClassEquip.typeBranchNameIdMap
    local addedNameMap = {}
    for i = 1, #branches do
        local branch = branches[i]
        local nameClassId = typeBranchNameIdMap and typeBranchNameIdMap[branch]
        if nameClassId then
            local mergeClassIds = GetSnowGemClassIdsOfTypeBranch(branch)
            local canMerge = 0 < #mergeClassIds
            for j = 1, #mergeClassIds do
                if not tbl[ mergeClassIds[j] ] then
                    canMerge = false
                    break
                end
            end
            if canMerge then
                local professionName = ProfessionProxy.GetProfessionName(nameClassId, mySex)
                if professionName and professionName ~= "" and not addedNameMap[professionName] then
                    table.insert(list, professionName .. ZhString.ItemTip_ProSeriesPrefix)
                    addedNameMap[professionName] = true
                end
                for classId in pairs(tbl) do
                    local classData = Table_Class and Table_Class[classId]
                    if classData and classData.TypeBranch == branch then
                        tbl2[classId] = nil
                    end
                end
            end
        end
    end
    local remainClassIds = {}
    for classId in pairs(tbl2) do
        table.insert(remainClassIds, classId)
    end
    table.sort(remainClassIds)
    for i = 1, #remainClassIds do
        local professionName = ProfessionProxy.GetProfessionName(remainClassIds[i], mySex)
        if professionName and professionName ~= "" and not addedNameMap[professionName] then
            table.insert(list, professionName)
            addedNameMap[professionName] = true
        end
    end
    return list
end

function ItemTipBaseCell.GetSnowGemProfession(itemData)
    if not itemData then
        return nil
    end
    if not itemData:IsSnowGem() then
        return nil
    end
    local staticId = itemData.staticData and itemData.staticData.id
    if not staticId then
        return nil
    end
    local stoneConfig = Table_SnowStone and Table_SnowStone[staticId]
    if not stoneConfig then
        return nil
    end
    local classList = stoneConfig.ClassID
    local proInfo = {}
    local proban = true
    local prostr = ""
    if not classList or #classList == 0 then
        proban = false
        prostr = ZhString.ItemTip_AllPro
    else
        local myPro = MyselfProxy.Instance:GetMyProfession()
        proban = TableUtility.ArrayFindIndex(classList, myPro) == 0
        local professionNames = GetSnowGemProfessionNameList(classList,
            MyselfProxy.Instance:GetMySex())
        prostr = table.concat(professionNames, "/")
    end
    if proban then
        proInfo.label = string.format("[c]%s%s%s[-][/c]", ItemTipBanRedColorStr,
            ZhString.ItemTip_Profession, prostr)
    else
        proInfo.label = string.format("[c]%s%s[-][/c]%s", ItemTipProfessionPrefixColorStr,
            ZhString.ItemTip_Profession, prostr)
    end
    return proInfo
end

function ItemTipBaseCell.GetEquipPvpBaseAttri(equipInfo, hideIcon, vstrColorStr)
    if not equipInfo then
        return
    end
    local propMap = Game.Config_PropName
    local pvpeffect = equipInfo.equipData.PVPEffect
    if not pvpeffect then
        return
    end
    local pvpBaseEffect = {}
    for k, v in pairs(pvpeffect) do
        if propMap[k] then
            local vstr = propMap[k].IsPercent == 1 and v * 100 .. "%" or v
            if vstrColorStr then
                vstr = string.format("[c][%s]+%s[-][/c]", vstrColorStr, vstr)
            else
                vstr = "+" .. vstr
            end
            local propicon = ItemTipPropIcon[propMap[k].VarName]
            local iconprefix = hideIcon and ""
                or propicon and string.format("{uiicon=%s}", propicon)
                or ItemTipDefaultUiIconPrefix
            local templab = string.format("%s%s%s", iconprefix, propMap[k].PropName, vstr)
            table.insert(pvpBaseEffect, { propMap[k].id, templab })
        end
    end
    local pvp_uniqueEffect = equipInfo:GetPvpUniqueEffect()
    if not (0 < #pvpBaseEffect) then
        if not pvp_uniqueEffect or not (0 < #pvp_uniqueEffect) then
            return
        end
    end
    local isActive = Game.MapManager:IsPVPMode() or Game.MapManager:IsPVPMode_GVGDetailed()
    table.sort(pvpBaseEffect, ItemTipBaseCell.EffectSort)
    local pvpBase = { label = { ZhString.ItemTip_PvpEquipTip } }
    local sb, effStr, id = LuaStringBuilder.CreateAsTable()
    for i = 1, #pvpBaseEffect do
        if isActive then
            local item = pvpBaseEffect[i][2]
            effStr = item
                or string.format("[c]%s%s[/c]", ItemTipInactiveColorStr, pvpBaseEffect[i][2])
        else
            effStr = string.format("[c]%s%s[/c]", ItemTipInactiveColorStr, pvpBaseEffect[i][2])
        end
        if i < #pvpBaseEffect then
            sb:AppendLine(effStr)
        else
            sb:Append(effStr)
        end
    end
    table.insert(pvpBase.label, sb:ToString())
    sb:Clear()
    if not pvp_uniqueEffect or not (0 < #pvp_uniqueEffect) then
        sb:Destroy()
        return pvpBase
    end
    for i = 1, #pvp_uniqueEffect do
        id = pvp_uniqueEffect[i].id
        if isActive then
            local FormatBufferStr = ItemTipBaseCell.FormatBufferStr(id, hideIcon)
            effStr = FormatBufferStr
                or string.format("[c]%s%s[/c]", ItemTipInactiveColorStr,
                    ItemTipBaseCell.FormatBufferStr(id, hideIcon))
        else
            effStr = string.format("[c]%s%s[/c]", ItemTipInactiveColorStr,
                ItemTipBaseCell.FormatBufferStr(id, hideIcon))
        end
        if i < #pvp_uniqueEffect then
            sb:AppendLine(effStr)
        else
            sb:Append(effStr)
        end
    end
    if 0 < sb:GetCount() then
        table.insert(pvpBase.label, sb:ToString())
    end
    sb:Destroy()
    return pvpBase
end

function ItemTipBaseCell.GetEquipSpecial(equipInfo, hideIcon, quenchper, snowStoreMode)
    if not equipInfo then
        return
    end
    local uniqueEffect = equipInfo:GetUniqueEffect_UI()
    if not uniqueEffect or not (0 < #uniqueEffect) then
        return
    end
    local special = { label = {} }
    local sb = LuaStringBuilder.CreateAsTable()
    local buffid = nil
    if snowStoreMode then
        local equipId = equipInfo.equipData and equipInfo.equipData.id
        local equipConfig = equipId and Table_Equip[equipId]
        local snowStoreBuff = equipConfig and equipConfig.SnowStoreBuff
        if snowStoreBuff and 0 < #snowStoreBuff then
            local displayBuffs = {}
            local snowStoreBuffMap = {}
            for i = 1, #snowStoreBuff do
                snowStoreBuffMap[ snowStoreBuff[i] ] = true
            end
            local keepCount = #uniqueEffect - #snowStoreBuff
            for i = 1, keepCount do
                table.insert(displayBuffs, { id = uniqueEffect[i].id, isActive = false })
            end
            for i = 1, #snowStoreBuff do
                table.insert(displayBuffs, { id = snowStoreBuff[i], isActive = true })
            end
            for i = 1, #displayBuffs do
                buffid = displayBuffs[i].id
                local buffStr = ItemTipBaseCell.FormatBufferStr(buffid, hideIcon, quenchper)
                if displayBuffs[i].isActive then
                    sb:Append(string.format("[c][%s]%s[-][/c]", ItemTipEquipPreviewColorStr, buffStr))
                else
                    sb:Append(string.format("[c]%s%s[-][/c]", ItemTipInactiveColorStr, buffStr))
                end
                if i < #displayBuffs then
                    sb:Append("\n")
                end
            end
            if 0 < sb:GetCount() then
                table.insert(special.label, sb:ToString())
                sb:Destroy()
                return special
            end
            sb:Destroy()
            return
        end
    end
    for i = 1, #uniqueEffect do
        buffid = uniqueEffect[i].id
        sb:Append(ItemTipBaseCell.FormatBufferStr(buffid, hideIcon, quenchper))
        if i < #uniqueEffect then
            sb:Append("\n")
        end
    end
    if not (0 < sb:GetCount()) then
        sb:Destroy()
        return
    end
    table.insert(special.label, sb:ToString())
    sb:Destroy()
    if ItemTipBaseCell.CheckGvgSeasonEquipInvalid(equipInfo.equipData.id) then
        special.color = ItemTipEquipAttriVStrColorStr_
    end
    return special
end

function ItemTipBaseCell.GetEquipRandomAttri(equipInfo, hideIcon, itemData, theCell)
    if not equipInfo or not equipInfo:IsNextGen() then
        return
    end
    local data = { tiplabel = ZhString.ItemTip_RandomEffect, label = {} }
    if equipInfo.isFromShop then
        data.locked = true
        return data
    end
    if equipInfo.isRandomPreview or equipInfo.isFromShopButRandomPreview then
        data = ItemTipBaseCell.SetEquipRandomAttriPreview(data, equipInfo, hideIcon)
        return data
    end
    local list = equipInfo:GetRandomEffectList()
    if not list or not next(list) then
        return
    end
    local sb = LuaStringBuilder.CreateAsTable()
    local attr_quenchper = itemData:GetAttrPercentByQuench()
    local snowStoreMode = itemData and itemData.snowStoreMode
    for i = 1, #list do
        local effectStr = ItemTipBaseCell.FormatRandomEffectStr(list[i].id,
            list[i].value * attr_quenchper, hideIcon, true)
        if snowStoreMode and effectStr then
            effectStr = string.format("[c]%s%s[-][/c]", ItemTipInactiveColorStr, effectStr)
        end
        sb:Append(effectStr)
        if i < #list then
            sb:Append("\n")
        end
    end
    if not (0 < sb:GetCount()) then
        sb:Destroy()
        return
    end
    table.insert(data.label, sb:ToString())
    sb:Destroy()
    if not _SHOWBTN_ or GameConfig.SystemForbid.RandomAttrRefresh ~= nil then
        return data
    end
    local flag_InRoleEquip = itemData and itemData.equiped == 1
    local flag_InMainBag = itemData
        and BagProxy.Instance:GetItemByGuid(itemData.id, BagProxy.BagType.MainBag) ~= nil
    local CAN_random = flag_InRoleEquip or flag_InMainBag
    if CAN_random and not ISNoviceServerType then
        data.aTipInlineButton = {
            sprite = "tab_icon_random",
            spriteScale = { 0.84, 0.84 },
            showSubMark = true,
            action = function()
                if theCell then
                    theCell:PassEvent(ItemTipEvent.ShowAncientRandom, theCell)
                end
            end
        }
    end
    return data
end

local function selectAbsMaxRate(attrRate)
    local max = 0
    local v = nil
    if not attrRate then
        return max
    end
    for i = 1, #attrRate do
        v = math.abs(attrRate[i][1])
        if max < v then
            max = v
        end
    end
    return max
end

function ItemTipBaseCell.SetEquipRandomAttriPreview(data, equipInfo, hideIcon)
    local effects = BagProxy.Instance:GetStaticEquipRandomEffectData(equipInfo.equipData.id)
    if not effects then
        return
    end
    local list = ReusableTable.CreateArray()
    local sb, eff, value, tAttrType, attrType, attrConfig = LuaStringBuilder.CreateAsTable()
    for i = 1, #effects do
        eff = effects[i]
        if eff.GroupID == 1 then
            sb:Append(ItemTipBaseCell.FormatRandomEffectStr(eff.id, selectAbsMaxRate(eff.AttrRate),
                hideIcon))
            sb:Append("\n")
        else
            table.insert(list, eff)
        end
    end
    if 0 < sb:GetCount() then
        if sb.content[sb:GetCount()] == "\n" then
            sb:RemoveLast()
        end
        table.insert(data.label, sb:ToString())
        sb:Destroy()
        table.insert(data.label, GameConfig.ItemRandomEntry.RandomEntry_1)
    end
    for i = 1, #list do
        eff = list[i]
        tAttrType = type(eff.AttrType)
        if tAttrType == "string" then
            attrType = eff.AttrType
        elseif tAttrType == "table" then
            attrType = tostring(eff.AttrType[1])
        end
        attrConfig = Game.Config_PropName[attrType]
        value = selectAbsMaxRate(eff.AttrRate)
        local insert = table.insert
        local label = data.label
        local format = string.format
        local RandomEntry_2 = GameConfig.ItemRandomEntry.RandomEntry_2
        local format2 = string.format
        local langByKey = OverSea.LangManager.Instance():GetLangByKey(eff.Dsc)
        insert(label,
            format(RandomEntry_2,
                format2(langByKey, attrConfig.IsPercent == 1 and value * 100 .. "%" or value)))
    end
    ReusableTable.DestroyAndClearArray(list)
    return data
end

local function Check_CAN_enchant(itemData)
    local equipInfo = itemData.equipInfo
    if not equipInfo then
        return
    end
    local flag_InRoleEquip = itemData.equiped == 1
    local flag_InMainBag = BagProxy.Instance:GetItemByGuid(itemData.id, BagProxy.BagType.MainBag)
        ~= nil
    if (flag_InRoleEquip or flag_InMainBag) and equipInfo:CanEnchant() then
        return true
    else
        return
    end
end

function ItemTipBaseCell.GetEquipEnchant(data, showFullAttr, equipBuffUpSource)
    local enchantInfo = data and data.enchantInfo
    if not enchantInfo then
        return
    end
    local quenchper = data:GetAttrPercentByQuench()
    local attris, attriData = enchantInfo:GetEnchantAttrs()
    local UNLOCK_enchant = FunctionUnLockFunc.Me():CheckCanOpen(73)
    local CAN_enchant = Check_CAN_enchant(data)
    if #attris == 0 then
        if not UNLOCK_enchant or not CAN_enchant then
            return
        end
    end
    local enchant = { tiplabel = ZhString.ItemTip_Enchant, namevaluepair = {} }
    local attriValue = nil
    local fullfire = ItemTipBaseCell.IsFreeFire(data.id)
    local snowStoreMode = data and data.snowStoreMode
    for i = 1, #attris do
        attriData = attris[i]
        attriValue = attriData.value * quenchper
        if fullfire then
            attriValue = string.format(attriData.propVO.isPercent and "+%s%%" or "+%s",
                attriData.maxAttrValue)
        else
            attriValue = string.format(attriData.propVO.isPercent and "+%s%%" or "+%s", attriValue)
            if ItemUtil.manualQuenchValue and quenchper < 1 then
                attriValue = string.format("[c][%s]%s[-][/c]", ItemTipEquipPreviewColorStr,
                    attriValue)
            end
        end
        if snowStoreMode then
            attriValue = string.format("[c]%s%s[-][/c]", ItemTipInactiveColorStr, attriValue)
        end
        table.insert(enchant.namevaluepair, { name = attriData.name, value = attriValue })
    end
    local buffDesc = nil
    local combineEffects = enchantInfo:GetCombineEffects()
    local sb, combineEffect, buffData, isWork = LuaStringBuilder.CreateAsTable()
    for i = 1, #combineEffects do
        combineEffect = combineEffects[i]
        if fullfire then
            buffData = combineEffect and combineEffect.maxLvBuffData
        else
            buffData = combineEffect and combineEffect.buffData
        end
        if buffData then
            if 0 < sb:GetCount() then
                sb:Append("\n")
            end
            isWork = fullfire or combineEffect.isWork or showFullAttr
            local canshowRefineBuffUpLv = equipBuffUpSource
                and BlackSmithProxy.CheckShowRefineBuffUpLevel(data, equipBuffUpSource)
                or ItemUtil.IsGVGSeasonEquip(enchantInfo.itemId)
            if not isWork and canshowRefineBuffUpLv then
                local withLimitBuffUpLv, withoutLimitBuffUpLv = data:GetRefineBuffUpLevel(equipBuffUpSource)
                isWork = EnchantInfo.CombineEffectWorkPredicate(combineEffect,
                    (BlackSmithProxy.CalculateBuffUpLevel(data.equipInfo.refinelv,
                        BlackSmithProxy.Instance:MaxRefineLevelByData(data.staticData),
                        withLimitBuffUpLv, withoutLimitBuffUpLv)))
            end
            local _quench = nil
            if data:IsShadowEquip() then
                if fullfire then
                    local result = data.equipInfo:MaxQunenchPer()
                    _quench = result or quenchper
                else
                    _quench = quenchper
                end
            else
                _quench = 1
            end
            buffDesc = ItemUtil.GetBuffDesc(buffData.BuffDesc, _quench)
            if not isWork or snowStoreMode then
                sb:Append("[c]")
                sb:Append(ItemTipInactiveColorStr)
                sb:Append(OverSea.LangManager.Instance():GetLangByKey(buffData.BuffName))
                sb:Append(":")
                sb:Append(buffDesc)
                if not snowStoreMode then
                    sb:Append("(")
                    sb:Append(combineEffect.WorkTip)
                    sb:Append(")")
                end
                sb:Append("[-][/c]")
            else
                sb:Append(OverSea.LangManager.Instance():GetLangByKey(buffData.BuffName))
                sb:Append(":")
                sb:Append(buffDesc)
            end
        end
    end
    if 0 < sb:GetCount() then
        table.insert(enchant.namevaluepair, { name = sb:ToString() })
    end
    sb:Destroy()
    if #enchant.namevaluepair == 0 then
        table.insert(enchant.namevaluepair, { locked = ZhString.ItemTip_UnlockAfterEnchant })
    end
    if _SHOWBTN_ then
        enchant.aTipInlineButton = {
            sprite = "tab_icon_enchant_s",
            showSubMark = true,
            action = function()
                if not CAN_enchant then
                    MsgManager.FloatMsgTableParam(nil, "CAN_enchant Check ERROR!")
                    return
                end
                if UNLOCK_enchant then
                    local packageEnter = BagProxy.Instance.packageEnter
                    local packageViewTab = BagProxy.Instance.packageTab or 1
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        {
                            viewname = "EquipIntegrateView",
                            viewdata = { itemdata = data, index = 5 }
                        })
                    if packageEnter then
                        local function exitCallback()
                            if packageViewTab then
                                BagProxy.Instance:SetPackageViewTab(packageViewTab)
                            end
                            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                                { view = PanelConfig.Bag })
                        end

                        EventManager.Me():PassEvent(UIEvent.ExitCallback, exitCallback)
                    end
                elseif FunctionNpcFunc.CheckLv_SeniorEnchant() then
                    FuncShortCutFunc.Me():CallByID(GameConfig.EquipGreenWay.EquipmentEnchantment)
                else
                    MsgManager.ShowMsgByID(43258)
                end
            end
        }
    end
    return enchant
end

function ItemTipBaseCell.GetEquipUpgrade(equipInfo, itemData, theCell)
    if not equipInfo then
        return
    end
    local upgradeData = equipInfo.upgradeData
    if not upgradeData then
        return
    end
    local equiplv = equipInfo.equiplv
    local maxUplv = equipInfo.upgrade_MaxLv
    if maxUplv <= 0 then
        return
    end
    local quenchper = itemData:GetAttrPercentByQuench()
    local myClass = MyselfProxy.Instance:GetMyProfession()
    local classDepth = ProfessionProxy.Instance:GetDepthByClassId(myClass)
    local tbl = { tiplabel = ZhString.ItemTip_UpgradeTip, label = {} }
    local hasUnlocklv, buffids, buffid, text, outputLevel = nil
    local inactiveColorFormat = string.format("[c]%s%%s[-][/c]", ItemTipInactiveColorStr)
    local activeColorFormat = string.format("[c]%s%%s[-][/c]", ItemTipEquipAttriActiveColorStr)
    local quenchPercent = nil
    for i = 1, maxUplv do
        buffids = equipInfo:GetUpgradeBuffIdByEquipLv(i)
        if buffids then
            for j = 1, #buffids do
                buffid = buffids[j]
                if Table_Buffer[buffid] then
                    text = ItemUtil.GetBuffDesc(Table_Buffer[buffid].Dsc, quenchper)
                    quenchPercent = Table_Buffer[buffid].QuenchPercent
                    if quenchPercent and quenchper and quenchper * 100 < quenchPercent then
                        text = string.format(ZhString.ItemTip_QuenchUpgradePercent, text,
                            quenchPercent)
                    end
                else
                    text = buffid .. " No Buff Dsc"
                end
                outputLevel = i
                if equiplv < i then
                    outputLevel = -outputLevel
                    text = string.format(inactiveColorFormat, text)
                    local canUpgrade, lv = equipInfo:CanUpgrade_ByClassDepth(classDepth, i)
                    if not canUpgrade then
                        hasUnlocklv = true
                        table.insert(tbl.label,
                            string.format(ZhString.ItemTip_NoUpgradeTip, "9d9d9d",
                                ZhString.ChinaNumber[lv]))
                        break
                    end
                else
                    if ItemTipBaseCell.CheckGvgSeasonEquipInvalid(equipInfo.equipData.id) then
                        text = string.format(inactiveColorFormat, text)
                    else
                        text = string.format(activeColorFormat, text)
                    end
                    local isEffect, lv = equipInfo:CanUpgrade_ByClassDepth(classDepth, i)
                    if not isEffect then
                        text = text
                            .. string.format(ZhString.ItemTip_NoUpgradeInfoEffectTip,
                                ZhString.ChinaNumber[lv])
                    end
                end
                table.insert(tbl.label, string.format("{equipupgradeicon=%s} %s", outputLevel, text))
            end
            if ISNoviceServerType
                and equipComposeTarget ~= nil
                and equipComposeLv
                and equipComposeLv == i then
                local productName = Table_Item[equipComposeTarget].NameZh
                local colorStr = inactiveColorFormat
                local formatStr = ZhString.ItemTip_UpgradeFinalTip
                table.insert(tbl.label,
                    "{equipupgradeicon=end} "
                        .. string.format(colorStr, string.format(formatStr, productName)))
            end
        end
    end
    if not hasUnlocklv then
        local canUpgrade, lv = equipInfo:CanUpgrade_ByClassDepth(classDepth, maxUplv + 1)
        if not canUpgrade then
            hasUnlocklv = true
            table.insert(tbl.label,
                string.format(ZhString.ItemTip_NoUpgradeTip, "9d9d9d", ZhString.ChinaNumber[lv]))
        end
    end
    if not hasUnlocklv and upgradeData.Product then
        local productName = Table_Item[upgradeData.Product].NameZh
        table.insert(tbl.label,
            "{equipupgradeicon=end} "
                .. string.format(inactiveColorFormat,
                    string.format(ZhString.ItemTip_UpgradeFinalTip, productName)))
        local endBuff = equipInfo:GetUpgradeBuffIdByEquipLv(maxUplv + 1)
        if endBuff then
            for i = 1, #endBuff do
                local ebuff = endBuff[i]
                local endBuffDsc = Table_Buffer[ebuff] and Table_Buffer[ebuff].Dsc
                    or ebuff .. ": No Buff Data"
                table.insert(tbl.label,
                    string.format(inactiveColorFormat,
                        string.format(ZhString.ItemTip_UpEndBuffTip, productName,
                            tostring(endBuffDsc))))
            end
        end
    end
    if not _SHOWBTN_ then
        return tbl
    end
    local flag_InRoleEquip = itemData and itemData.equiped == 1
    local flag_InMainBag = itemData
        and BagProxy.Instance:GetItemByGuid(itemData.id, BagProxy.BagType.MainBag) ~= nil
    local CAN_upgrade
    if flag_InRoleEquip or flag_InMainBag then
        CAN_upgrade = equipInfo:CanUpgrade()
    else
        CAN_upgrade = flag_InMainBag
    end
    if not CAN_upgrade then
        return tbl
    end
    local c = equipInfo:CheckCanUpgradeSuccess(true) and ItemTipSpriteGreenColor
        or ItemTipSpriteNormalColor
    tbl.aTipInlineButton = {
        sprite = "tips_icon_06s",
        color = c,
        action = function()
            if theCell then
                theCell:PassEvent(ItemTipEvent.ShowEquipUpgrade, theCell)
            end
        end
    }
    return tbl
end

local tbl = {}
local canEquipTypeBranchMap = {}

local function isProsAllCanUse(pros, equipInfo, needSelectProId)
    if type(pros) ~= "table" then
        return false
    end
    for _, data in pairs(pros) do
        if not equipInfo:CanUseByProfess(needSelectProId and data.id or data) then
            return false
        end
    end
    return true
end

local function getTypeFromTypeBranch(b)
    return math.floor(b / 10)
end

function ItemTipBaseCell.GetEquipProfession(equipInfo)
    local tbl2 = {}
    local proban = true
    local prostrbuilder = LuaStringBuilder.CreateAsTable()
    local CanEquip = equipInfo.equipData.CanEquip
    local myProfession = MyselfProxy.Instance:GetMyProfession()
    local mySex = MyselfProxy.Instance:GetMySex()
    if not CanEquip or not next(CanEquip) then
        LogUtility.Warning("CanEquip is nil or empty when id = {0}", equipInfo.equipData.id)
        return
    end
    if CanEquip[1] == 0 then
        proban = false
        prostrbuilder:Append(ZhString.ItemTip_AllPro)
    elseif #CanEquip == 1 then
        proban = myProfession ~= CanEquip[1]
        prostrbuilder:Append(ProfessionProxy.GetProfessionName(CanEquip[1], mySex))
    else
        local prostrmodified = false
        local Instance = ProfessionProxy.Instance
        local Instance2 = SkillProxy.Instance
        local bannedPros = ProfessionProxy.GetBannedProfessions()
        local isAllSameRace = true
        local isAllEvo2Plus = true
        local i = 0
        local proSData, race = nil
        equipInfo:RefreshUseByProfess()
        for pid, _ in pairs(equipInfo.professCanUse) do
            proSData = Table_Class[pid]
            if proSData then
                i = i + 1
                if myProfession == pid then
                    proban = false
                end
                prostrbuilder:Append(ProfessionProxy.GetProfessionName(pid, mySex))
                prostrbuilder:Append("/")
                if race then
                    if isAllSameRace then
                        isAllSameRace = proSData.Race == race
                    end
                else
                    race = proSData.Race
                end
                if isAllEvo2Plus then
                    isAllEvo2Plus = 2 <= Instance.GetJobDepth(proSData.id)
                end
            end
        end
        for j = #prostrbuilder.content, 1, -1 do
            if prostrbuilder.content[j] ~= "/" then
                break
            end
            table.remove(prostrbuilder.content, j)
        end
        if not isAllSameRace or race == ECHARRACE.ECHARRACE_HUMAN then
            if isAllEvo2Plus then
                local allEvo2PlusPros = Instance:GetAllDepth2PlusJobs()
                for j = #allEvo2PlusPros, 1, -1 do
                    if nil ~= bannedPros[ allEvo2PlusPros[j] ] then
                        table.remove(allEvo2PlusPros, j)
                    end
                end
                if isProsAllCanUse(allEvo2PlusPros, equipInfo) then
                    prostrbuilder:Clear()
                    prostrbuilder:Append(ZhString.ItemTip_ProAllEvo2Plus)
                    prostrmodified = true
                end
            end
        elseif isProsAllCanUse(Instance:GetAllProfessionDatasOfRace(race), equipInfo, true) then
            if race == ECHARRACE.ECHARRACE_CAT then
                prostrbuilder:Clear()
                prostrbuilder:Append(ZhString.ItemTip_ProDoram)
            end
            prostrmodified = true
        end
        if not prostrmodified then
            local list = ReusableTable.CreateArray()
            local isNoviceAdded = false
            TableUtility.TableClear(tbl)
            TableUtility.TableClear(canEquipTypeBranchMap)
            for pid, _ in pairs(equipInfo.professCanUse) do
                proSData = Table_Class[pid]
                if proSData then
                    if 0 < proSData.Type then
                        tbl[proSData.Type] = true
                    end
                    if 0 < proSData.TypeBranch then
                        canEquipTypeBranchMap[proSData.TypeBranch] = true
                    end
                end
            end
            local typeNameIdMap = GameConfig.NewClassEquip.typeNameIdMap
            local hasAllOfOneType, nameId = nil
            local sameTypeProfessions = {}
            local classIdTypeMap = {}
            local classIdMatch = {}
            for type, classId in pairs(typeNameIdMap) do
                classIdTypeMap[classId] = classIdTypeMap[classId] or {}
                table.insert(classIdTypeMap[classId], type)
            end
            for t, _ in pairs(tbl) do
                local classId = typeNameIdMap[t]
                if Table_Class[classId] and not classIdMatch[classId] then
                    sameTypeProfessions[t] = {}
                    TableUtil.InsertArray(sameTypeProfessions[t], Instance2.sameProfessionType[t])
                    if 1 < #classIdTypeMap[classId] then
                        for i2 = 1, #classIdTypeMap[classId] do
                            local type = classIdTypeMap[classId][i2]
                            if type ~= t then
                                TableUtil.InsertArray(sameTypeProfessions[t],
                                    Instance2.sameProfessionType[type])
                            end
                        end
                    end
                    classIdMatch[classId] = true
                    hasAllOfOneType = isProsAllCanUse(sameTypeProfessions[t], equipInfo, true)
                    if t == 7 and not equipInfo:CanUseByProfess(1) then
                        hasAllOfOneType = false
                    end
                    if hasAllOfOneType then
                        nameId = typeNameIdMap[t]
                        if nameId then
                            local professionName = ProfessionProxy.GetProfessionName(nameId, mySex)
                            if TableUtility.ArrayFindIndex(list, professionName) == 0 then
                                table.insert(list, professionName)
                                table.insert(list, ZhString.ItemTip_ProSeriesPrefix)
                                table.insert(list, "/")
                                prostrmodified = true
                                if t == 7 then
                                    isNoviceAdded = true
                                end
                                for b, _ in pairs(canEquipTypeBranchMap) do
                                    local type = getTypeFromTypeBranch(b)
                                    if 0
                                        < TableUtility.ArrayFindIndex(classIdTypeMap[classId], type) then
                                        canEquipTypeBranchMap[b] = nil
                                    end
                                end
                            end
                            tbl[t] = nil
                            if 1 < #classIdTypeMap[classId] then
                                for i2 = 1, #classIdTypeMap[classId] do
                                    local type = classIdTypeMap[classId][i2]
                                    if type ~= t then
                                        tbl[type] = nil
                                    end
                                end
                            end
                        end
                    end
                end
            end
            local sameBranchProfessions = {}
            local classIdBranchMap = {}
            TableUtility.TableClear(classIdMatch)
            local list2 = ReusableTable.CreateArray()
            local typeBranchNameIdMap = GameConfig.NewClassEquip.typeBranchNameIdMap
            for branch, classId in pairs(typeBranchNameIdMap) do
                classIdBranchMap[classId] = classIdBranchMap[classId] or {}
                table.insert(classIdBranchMap[classId], branch)
            end
            for b, _ in pairs(canEquipTypeBranchMap) do
                local type = getTypeFromTypeBranch(b)
                if tbl[type] then
                    local classId = typeBranchNameIdMap[b]
                    if not classIdMatch[classId] then
                        sameBranchProfessions[b] = {}
                        TableUtil.InsertArray(sameBranchProfessions[b],
                            Instance2.sameProfessionTypeBranch[b])
                        if 1 < #classIdBranchMap[classId] then
                            for i2 = 1, #classIdBranchMap[classId] do
                                local branch = classIdBranchMap[classId][i2]
                                if branch ~= b then
                                    TableUtil.InsertArray(sameBranchProfessions[b],
                                        Instance2.sameProfessionTypeBranch[branch])
                                end
                            end
                        end
                        classIdMatch[classId] = true
                        TableUtility.ArrayClear(list2)
                        for _, data in pairs(sameBranchProfessions[b]) do
                            if 2 <= Instance.GetJobDepth(data.id) then
                                table.insert(list2, data.id)
                            end
                        end
                        if isProsAllCanUse(list2, equipInfo) then
                            nameId = typeBranchNameIdMap[b]
                            if nameId then
                                local professionName = ProfessionProxy.GetProfessionName(nameId,
                                    mySex)
                                if TableUtility.ArrayFindIndex(list, professionName) == 0 then
                                    if Instance.GetJobDepth(b) == 1 and equipInfo:CanUseByProfess(b) then
                                        table.insert(list,
                                            ProfessionProxy.GetProfessionName(b, mySex))
                                        table.insert(list, "/")
                                    end
                                    table.insert(list, professionName)
                                    table.insert(list, ZhString.ItemTip_ProSeriesPrefix)
                                    table.insert(list, "/")
                                    prostrmodified = true
                                end
                                canEquipTypeBranchMap[b] = nil
                                if 1 < #classIdBranchMap[classId] then
                                    for i2 = 1, #classIdBranchMap[classId] do
                                        local branch = classIdBranchMap[classId][i2]
                                        if branch ~= b and canEquipTypeBranchMap[branch] then
                                            canEquipTypeBranchMap[branch] = nil
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            ReusableTable.DestroyAndClearArray(list2)
            if prostrmodified then
                if list[#list] == "/" then
                    table.remove(list)
                end
                if not isNoviceAdded and equipInfo:CanUseByProfess(1) then
                    table.insert(list, 1, Table_Class[1].NameZh)
                    table.insert(list, 2, "/")
                end
                if next(canEquipTypeBranchMap) then
                    for pid, _ in pairs(equipInfo.professCanUse) do
                        if Table_Class[pid] then
                            if canEquipTypeBranchMap[Table_Class[pid].TypeBranch] then
                                table.insert(list, "/")
                                table.insert(list, ProfessionProxy.GetProfessionName(pid, mySex))
                            end
                        else
                            redlog("Class表未配置id： ", pid)
                        end
                    end
                end
                prostrbuilder:Clear()
                for j = 1, #list do
                    prostrbuilder:Append(list[j])
                end
                ReusableTable.DestroyAndClearArray(list)
            end
        end
    end
    if proban then
        table.insert(prostrbuilder.content, 1, "[c]")
        table.insert(prostrbuilder.content, 2, ItemTipBanRedColorStr)
        table.insert(prostrbuilder.content, 3, ZhString.ItemTip_Profession)
    else
        table.insert(prostrbuilder.content, 1, "[c]")
        table.insert(prostrbuilder.content, 2, ItemTipProfessionPrefixColorStr)
        table.insert(prostrbuilder.content, 3, ZhString.ItemTip_Profession)
        table.insert(prostrbuilder.content, 4, "[-][/c]")
    end
    tbl2.label = prostrbuilder:ToString()
    prostrbuilder:Destroy()
    return tbl2
end

function ItemTipBaseCell.GetSpeedUp()
    if not SpeedUpBuff or not Table_Buffer[SpeedUpBuff] then
        return 0
    end
    local data = Table_Buffer[SpeedUpBuff]
    local speed = data and data.BuffEffect and data.BuffEffect.MoveSpdPer
    if type(speed) == "table" then
        return speed.a
    else
        return 0
    end
end

function ItemTipBaseCell:DisableAttrReposition()
    if self.main then
        self.main.updateAnchors = 2
    end
end

local _CardNoPreview = LuaColor.New(0.2901960784313726, 0.35294117647058826, 0.49019607843137253, 1)
local _CardPreview = LuaColor.New(0.9803921568627451, 0.7098039215686275, 0.41568627450980394, 1)

function ItemTipBaseCell:InitCardPreview()
    self.cardPreviewBtn = self:FindComponent("CardPreviewBtn", UISprite, self.gameObject)
    if not self.cardPreviewBtn then
        redlog("return")
        return
    end
    self.cardPreview = false
    self.cardPreviewBtn.color = self.cardPreview and _CardPreview or _CardNoPreview
    self.cardPreviewPos = self:FindGO("CardPreviewPos", self.gameObject)
    self.previewLab = self:FindComponent("Label", UILabel, self.cardPreviewPos)
    self.previewLab.text = ZhString.Pve_CardPreview
    self:AddClickEvent(self.cardPreviewBtn.gameObject,
        function()
            self:OnClickPreview()
        end)
    self.cardScrollPanel = self:FindComponent("CardScrollView", UIPanel, self.cardPreviewPos)
    self.cardScrollView = self:FindComponent("CardScrollView", UIScrollView, self.cardPreviewPos)
    autoImport("PveDropItemCell")
    local cardPreviewGrid = self:FindComponent("Grid", UIGrid, self.cardPreviewPos)
    self.cardPreviewCtl = UIGridListCtrl.new(cardPreviewGrid, PveDropItemCell, "PveDropItemCell")
    self.cardPreviewCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickItem4CardPreview, self)
    self.itemPreviewCombineTable = self:FindComponent("Table", UITable, self.cardPreviewPos)
    autoImport("ItemPreviewCombineCell")
    self.itemPreviewCombineCtl = UIGridListCtrl.new(self.itemPreviewCombineTable,
        ItemPreviewCombineCell, "ItemPreviewCombineCell")
    self.itemPreviewCombineCtl:AddEventListener(ItemPreviewCombineCell.ClickArrow,
        self.OnClickItem4ItemPreviewCombine, self)
    self.itemPreviewCombineCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickItem4CardPreview,
        self)
    autoImport("CardBookPreviewCombineCell")
    local container = self:FindGO("Wrap", self.cardScrollPanel.gameObject)
    local wrapConfig = {
        wrapObj = container,
        pfbNum = 5,
        cellName = "CardBookPreviewCombineCell",
        control = CardBookPreviewCombineCell
    }
    self.bardPreviewTable = self:FindGO("cardTabel"):GetComponent(UITable)
    self.cardbookCombineCtl = UICycledScrollCtrl.new(self.bardPreviewTable,
        CardBookPreviewCombineCell, "CardBookPreviewCombineCell", 7)
    self.cardbookCombineCtl:AddEventListener(CardBookPreviewCombineCell.ClickArrow,
        self.OnClickCardbookCombine, self)
    self.cardbookCombineCtl:AddEventListener(MouseEvent.MouseClick, self.OnClickItem4CardPreview,
        self)
    self.cardPreviewInited = true
end

function ItemTipBaseCell:UpdateCardPreviewBtn()
    if not self.cardPreviewBtn then
        return
    end
    self:Show(self.scrollview)
    self:Hide(self.cardPreviewPos)
    if not self.data then
        self:Hide(self.cardPreviewBtn)
        self:TryResetBtnGrid()
        return
    end
    local itemid = self.data.staticData and self.data.staticData.id
    if not itemid then
        self:Hide(self.cardPreviewBtn)
        self:TryResetBtnGrid()
        return
    end
    self.cardPreview = false
    local CheckCardPreviewValid = ItemUtil.CheckCardPreviewValid(itemid)
    local CheckItemDisplayValid = ItemUtil.CheckItemDisplayValid(itemid)
    local CheckDeductionMaterialValid = ItemUtil.CheckDeductionMaterialValid(itemid)
    local cardbookvalid = ItemUtil.CheckOpenCardBookValid(itemid)
    local gameObject = self.cardPreviewBtn.gameObject
    gameObject:SetActive(CheckCardPreviewValid
        or CheckItemDisplayValid
        or CheckDeductionMaterialValid
        or cardbookvalid)
    self.cardPreview = false
    self.previewLab.text = ZhString.Pve_CardPreview
    if CheckCardPreviewValid then
        self:UpdateCardPreviewDatas()
    elseif CheckItemDisplayValid then
        self:UpdateItemDisplayDatas()
    elseif CheckDeductionMaterialValid then
        self.previewLab.text = ZhString.ItemPreview_DeductionMaterial
        self:UpdateDeductionMaterialDatas()
    elseif cardbookvalid then
        self:UpdateOpenCardBookDatas()
    end
    if not self.data.INIT_cardPreview then
        return
    end
    self.cardPreview = true
    self.previewLab.text = ZhString.Pve_CardPreview
    if CheckCardPreviewValid then
        self:UpdateCardPreviewDatas()
    elseif CheckItemDisplayValid then
        self:UpdateItemDisplayDatas()
    elseif CheckDeductionMaterialValid then
        self.previewLab.text = ZhString.ItemPreview_DeductionMaterial
        self:UpdateDeductionMaterialDatas()
    elseif cardbookvalid then
        self:UpdateOpenCardBookDatas()
    end
    self.data.INIT_cardPreview = false
end

function ItemTipBaseCell:OnClickPreview()
    if not self.cardPreviewBtn or not self.cardPreviewInited then
        return
    end
    local itemid = self.data and self.data.staticData and self.data.staticData.id
    if not itemid then
        return
    end
    local CheckCardPreviewValid = ItemUtil.CheckCardPreviewValid(itemid)
    local displayvalid = ItemUtil.CheckItemDisplayValid(itemid)
    self.cardPreview = not self.cardPreview
    if CheckCardPreviewValid then
        self:UpdateCardPreviewDatas()
    elseif displayvalid then
        self:UpdateItemDisplayDatas()
    elseif ItemUtil.CheckDeductionMaterialValid(itemid) then
        self:UpdateDeductionMaterialDatas()
    elseif ItemUtil.CheckOpenCardBookValid(itemid) then
        self:UpdateOpenCardBookDatas()
    end
end

function ItemTipBaseCell:UpdateCardPreviewDatas()
    self.cardPreviewBtn.color = self.cardPreview and _CardPreview or _CardNoPreview
    if self.cardPreview then
        self:Hide(self.scrollview)
        self:Show(self.cardPreviewPos)
        self.cardbookCombineCtl:ResetDatas(nil, nil)
        self.itemPreviewCombineCtl:ResetDatas(nil, nil, false)
        local itemid = self.data and self.data.staticData and self.data.staticData.id
        local rewardDatas = self:GetCardRewards(itemid)
        self.cardPreviewCtl:ResetDatas(rewardDatas, nil, true)
        self.cardScrollView:ResetPosition()
    else
        self:Show(self.scrollview)
        self:Hide(self.cardPreviewPos)
    end
end

function ItemTipBaseCell:UpdateDeductionMaterialDatas()
    self.cardPreviewBtn.color = self.cardPreview and _CardPreview or _CardNoPreview
    if self.cardPreview then
        self:Hide(self.scrollview)
        self:Show(self.cardPreviewPos)
        self.cardPreviewCtl:ResetDatas(nil, nil, false)
        self.cardbookCombineCtl:ResetDatas(nil, nil)
        local itemid = self.data and self.data.staticData and self.data.staticData.id
        local _Datas = ItemUtil.GetDeductionMaterialDatas(itemid)
        self.itemPreviewCombineCtl:ResetDatas(_Datas, nil, true)
        self.itemPreviewCombineTable.repositionNow = true
        self.cardScrollView:ResetPosition()
    else
        self:Show(self.scrollview)
        self:Hide(self.cardPreviewPos)
    end
end

function ItemTipBaseCell:UpdateOpenCardBookDatas()
    self.cardPreviewBtn.color = self.cardPreview and _CardPreview or _CardNoPreview
    if self.cardPreview then
        self:Hide(self.scrollview)
        self:Show(self.cardPreviewPos)
        self.cardPreviewCtl:ResetDatas(nil, nil, false)
        self.itemPreviewCombineCtl:ResetDatas(nil, nil, false)
        self.cardBookID = self.data and self.data.staticData and self.data.staticData.id
        self.cardBoodData = ItemUtil.GetCardBookData(self.cardBookID, 4)
        self.cardbookCombineCtl:ResetDatas(self.cardBoodData, nil, true)
        self.cardScrollView:ResetPosition()
    else
        self:Show(self.scrollview)
        self:Hide(self.cardPreviewPos)
    end
end

function ItemTipBaseCell:GetCardRewards(itemid)
    if not Table_UseItem[itemid] then
        redlog("卡册未配置useitem", itemid)
        return
    end
    local useEffect = Table_UseItem[itemid].UseEffect
    local itemdatas = {}
    if useEffect.action ~= "randcard" or useEffect.type ~= "additem" then
        if "reward" ~= useEffect.type then
            redlog("卡册未配置reward", itemid)
            return
        end
        local rewardId = useEffect.id
        local rewards = ItemUtil.GetRewardItemIdsByTeamId(tonumber(rewardId))
        if rewards then
            for _, rewardItem in pairs(rewards) do
                local itemdata = ItemData.new("CardRewardPreview", rewardItem.id)
                itemdata:SetItemNum(rewardItem.num)
                if rewardItem.refinelv and itemdata:IsEquip() then
                    itemdata.equipInfo:SetRefine(rewardItem.refinelv)
                end
                itemdatas[#itemdatas + 1] = itemdata
            end
        end
    else
        local cards = Game.weightCards
        if cards then
            for i = 1, #cards do
                local itemdata = ItemData.new("CardRewardPreview", cards[i])
                itemdatas[#itemdatas + 1] = itemdata
            end
        end
    end
    return itemdatas
end

function ItemTipBaseCell:RecvQueryShopConfig()
    local itemid = self.data and self.data.staticData and self.data.staticData.id
    local displaydata = Table_ItemDisplay[itemid]
    if not displaydata then
        return
    end
    local limitIDs = displaydata.NoDisplay
    if self.cardPreview and displaydata.Type == 1 then
        local shopdata = self:GetItemShopData(itemid, limitIDs)
        self.cardPreviewCtl:ResetDatas(shopdata, nil, true)
        self.cardScrollView:ResetPosition()
    end
end

function ItemTipBaseCell:UpdateItemDisplayDatas()
    local itemid = self.data and self.data.staticData and self.data.staticData.id
    local displaydata = Table_ItemDisplay[itemid]
    local limitIDs = displaydata.NoDisplay
    if not displaydata then
        return
    end
    self.previewLab.text = ItemDisplayText[displaydata.Type] or ""
    self.cardPreviewBtn.color = self.cardPreview and _CardPreview or _CardNoPreview
    if self.cardPreview then
        self:Hide(self.scrollview)
        self:Show(self.cardPreviewPos)
        self.itemPreviewCombineCtl:ResetDatas(nil, false)
        if displaydata.Type == 2 or displaydata.Type == 3 then
            local rewardDatas = self:GetCardRewards(itemid)
            self.cardPreviewCtl:ResetDatas(rewardDatas, nil, true)
        elseif displaydata.Type == 1 then
            local shopdata = self:GetItemShopData(itemid, limitIDs)
            self.cardPreviewCtl:ResetDatas(shopdata, nil, true)
        elseif displaydata.Type == 4 then
            local rewardDatas = self:GetRandomRewards(itemid)
            self.cardPreviewCtl:ResetDatas(rewardDatas, nil, true)
        end
        self.cardScrollView:ResetPosition()
    else
        self:Show(self.scrollview)
        self:Hide(self.cardPreviewPos)
    end
end

local goodsNum = 0

local function SortShopItemByOrder(l, r)
    if l.ShopOrder == r.ShopOrder then
        return l.id < r.id
    else
        return l.ShopOrder < r.ShopOrder
    end
end

function ItemTipBaseCell:GetItemShopData(itemid, limitIDs)
    local usemode = self.data and self.data.staticData and self.data.staticData.UseMode
    if not Table_ShortcutPower[usemode] then
        redlog("Table_ShortcutPower nil", itemid, usemode)
        return
    end
    local shortdata = Table_ShortcutPower[usemode]
    local npcfuncid = shortdata.Event.npcfuncid
    local shopid = shortdata.Event.param
    local shopData = ShopProxy.Instance:GetShopDataByTypeId(npcfuncid, shopid)
    if self.shopItems then
        TableUtility.ArrayClear(self.shopItems)
    else
        self.shopItems = {}
    end
    local shopItemDatas = {}
    local findflag = false
    if shopData then
        local config = shopData:GetGoods()
        for k, v in pairs(config) do
            findflag = false
            if limitIDs then
                for i = 1, #limitIDs do
                    if limitIDs[i] == v.goodsID then
                        findflag = true
                        break
                    end
                end
            end
            if not findflag then
                TableUtility.ArrayPushBack(shopItemDatas, v)
            end
        end
        table.sort(shopItemDatas, SortShopItemByOrder)
        for i = 1, #shopItemDatas do
            TableUtility.ArrayPushBack(self.shopItems, shopItemDatas[i]:GetItemData())
        end
    else
        ShopProxy.Instance:CallQueryShopConfig(npcfuncid, shopid)
    end
    return self.shopItems
end

function ItemTipBaseCell:GetRandomRewards(itemid)
    if not Table_UseItem[itemid] then
        redlog("未配置useitem", itemid)
        return
    end
    local useEffect = Table_UseItem[itemid].UseEffect
    local pickMonth = ItemUtil.GetMonthCardPickMonth(useEffect, itemid)
    if pickMonth then
        local itemdatas = {}
        local rewards = ItemUtil.GetMonthCardPickItems(pickMonth)
        for i = 1, #rewards do
            local itemdata = ItemData.new("CardRewardPreview", rewards[i][1])
            itemdata:SetItemNum(1)
            itemdatas[#itemdatas + 1] = itemdata
        end
        return itemdatas
    end
    if "rand_select_reward" ~= useEffect.type then
        redlog("未配置rand_select_reward", itemid)
        return
    end
    local rand_items = useEffect.rand_item
    local itemdatas = {}
    if not rand_items then
        return itemdatas
    end
    for _, rewardItemid in pairs(rand_items) do
        local itemdata = ItemData.new("CardRewardPreview", rewardItemid)
        itemdata:SetItemNum(1)
        itemdatas[#itemdatas + 1] = itemdata
    end
    return itemdatas
end

function ItemTipBaseCell:OnClickItem(cellCtl)
    local d = cellCtl.data
    if d then
        local sdata = { itemdata = d, ignoreBounds = { cellCtl.gameObject }, hideGetPath = true }
        self:ShowItemTip(sdata, cellCtl:GetBgSprite(), NGUIUtil.AnchorSide.Right, { -200, 0 })
    else
        self:ShowItemTip()
    end
end

function ItemTipBaseCell:OnClickItem4CardPreview(cellCtl)
    local d = cellCtl.data
    if d then
        self.data.INIT_cardPreview = true
        local sdata = {
            itemdata = d,
            compdata1 = self.data,
            ignoreBounds = { cellCtl.gameObject },
            hideGetPath = true
        }
        TipManager.Instance:ShowItemFloatTipWAbsPos(sdata,
            self.gameObject.transform.parent.parent.position)
    else
        self:ShowItemTip()
    end
end

function ItemTipBaseCell:OnClickItem4ItemPreviewCombine(cellCtl)
    self.itemPreviewCombineCtl:Layout()
end

function ItemTipBaseCell:OnClickCardbookCombine(cellCtl)
    local data = cellCtl.data
    if not data then
        return
    end
    local class = data.class
    self.foldClass = self.foldClass or {}
    if self.foldClass[class] then
        self.foldClass[class] = nil
    else
        self.foldClass[class] = 1
    end
    local result = {}
    local _class = nil
    for i = 1, #self.cardBoodData do
        _class = self.cardBoodData[i].class
        if self.cardBoodData[i].isTitle or self.foldClass[_class] == nil then
            result[#result + 1] = self.cardBoodData[i]
            self.cardBoodData[i].unfold = self.foldClass[_class] == nil
        end
    end
    self.cardbookCombineCtl:ResetDatas(result)
end

function ItemTipBaseCell:TryResetBtnGrid()

end
