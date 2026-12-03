-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/SnowCrownAttrTip.txt

autoImport("BaseTip")
autoImport("SnowCrownCostItemCell")
SnowCrownAttrTip = class("SnowCrownAttrTip", BaseTip)
local NextGap = 34
local TextFormatNormal = "%s/%s"
local TextFormatRed = "[c][FF3B35]%s[-][/c]/%s"
local num = -107
local LongBottomBgY = -253
local UnlockLabelFallback = "解锁"

local function FormatCostNum(num, needNum, isLack)
    local format = isLack and TextFormatRed or TextFormatNormal
    return string.format(format, num, needNum)
end

function SnowCrownAttrTip:Init()
    self:FindObjs()
    self.lackMats = {}
end

function SnowCrownAttrTip:FindObjs()
    self.callbackWhenClickOtherPlace = self:FindComponent("Bg", CallBackWhenClickOtherPlace)

    function self.callbackWhenClickOtherPlace.call()
        self:CloseTip()
    end

    self.iconBg = self:FindGO("IconBg")
    self.icon = self:FindComponent("Icon", UISprite)
    self.name = self:FindComponent("Name", UILabel)
    self.level = self:FindComponent("Level", UILabel)
    self.desc = self:FindComponent("Desc", UILabel)
    self.next = self:FindGO("Next")
    self.nextDesc = self:FindComponent("NextDesc", UILabel)
    self.descTrans = self.desc.gameObject.transform
    self.nextTrans = self.next.transform
    if self.descTrans and self.nextTrans then
        local dx, dy, dz = LuaGameObject.GetLocalPosition(self.descTrans)
        local nx, ny, nz = LuaGameObject.GetLocalPosition(self.nextTrans)
        self.descPos = { x = dx, y = dy, z = dz }
        self.nextPos = { x = nx, y = ny, z = nz }
    end
    local grid = self:FindComponent("Grid", UIGrid)
    self.costListCtrl = UIGridListCtrl.new(grid, SnowCrownCostItemCell, "ItemCell")
    self.upgradeBtn = self:FindGO("UpgradeBtn")
    self:AddClickEvent(self.upgradeBtn,
        function()
            self:OnUpgradeBtnClick()
        end)
    self.upgradeLabel = self:FindComponent("UpgradeLabel", UILabel)
    self.maxLv = self:FindGO("MaxLv")
    self.costPart = self:FindGO("CostPart")
    self.bottomBg = self:FindGO("BottomBg")
    local checkBtnGO = self:FindGO("CheckBtn")
    if checkBtnGO then
        self.checkBtn = checkBtnGO:GetComponent(UIToggle)
        self:AddClickEvent(checkBtnGO,
            function()
                self:RefreshCost()
            end)
    end
end

function SnowCrownAttrTip:ClearLegacyIconItemCell()
    if self.iconCellCleared or not self.iconBg then
        return
    end
    self.iconCellCleared = true
    local iconBgTrans = self.iconBg.transform
    for i = iconBgTrans.childCount - 1, 0, -1 do
        local childGO = iconBgTrans:GetChild(i).gameObject
        if childGO.name == "SnowCrownIconItemCell" or childGO.name == "ItemCell" then
            GameObject.DestroyImmediate(childGO)
        end
    end
end

function SnowCrownAttrTip:SetData(data)
    self.data = data
    if not data or not data.staticData then
        return
    end
    self:SetIcon(data.staticData.Icon)
    self.name.text = data.staticData.Name
    do
        local maxLevel = Game.SnowCrownGroupMaxLevel[data.id // 100]
        local isMax = maxLevel ~= nil and maxLevel <= data.level
        self.level.text = isMax and ZhString.SnowCrown_MaxLevel or "Lv." .. data.level
        self:SetDesc(data, isMax)
        self.nextStatic = self:GetNextStatic(data.id)
        self.isMax = isMax
        self.isGlobal = data.tab == 2
        if self.checkBtn then
            if not self.keepCheckState then
                self.checkBtn.value = false
            end
            local gameObject = self.checkBtn.gameObject
            local SetActive = gameObject.SetActive
            local ok
            if isMax or self.nextStatic == nil then
                ok = false
            else
                ok = not self.isGlobal
            end
            SetActive(gameObject, ok)
        end
        self.maxLv:SetActive(isMax)
        self.costPart:SetActive(not isMax)
        self.upgradeBtn:SetActive(not isMax)
        self:RefreshCost()
        local x, y, z = LuaGameObject.GetLocalPositionGO(self.bottomBg)
        y = isMax and LongBottomBgY or num
        LuaGameObject.SetLocalPositionGO(self.bottomBg, x, y, z)
    end
end

function SnowCrownAttrTip:SetIcon(iconName)
    if not self.icon then
        return
    end
    self:ClearLegacyIconItemCell()
    self.icon.gameObject:SetActive(true)
    if iconName then
        self.icon.spriteName = iconName
        self.icon:MakePixelPerfect()
    end
end

function SnowCrownAttrTip:RefreshData(data)
    self.keepCheckState = true
    self:SetData(data)
    self.keepCheckState = nil
end

function SnowCrownAttrTip:RefreshCost()
    if not self.costListCtrl then
        return
    end
    local datas = {}
    self.lack = false
    TableUtility.ArrayClear(self.lackMats)
    if self.isMax then
        self.costListCtrl:ResetDatas(datas)
        return
    end
    if self.nextStatic and self.nextStatic.ItemCost then
        local checkPackage = GameConfig.PackageMaterialCheck.snow_levelup
        local costs = {}
        for i = 1, #self.nextStatic.ItemCost do
            local cost = self.nextStatic.ItemCost[i]
            costs[#costs + 1] = { id = cost[1], num = cost[2] }
        end
        if self.checkBtn and self.checkBtn.value and 0 < #costs and not self.isGlobal then
            local has = false
            local result, result2, result3 = BlackSmithProxy.Instance:UpdateMaterialListUsingDeduction(costs,
                checkPackage)
            has = result3
            local use = result2
            costs = result
            if not use then
                if has then
                    MsgManager.ShowMsgByID(28118)
                else
                    MsgManager.ShowMsgByID(28117)
                end
                self.checkBtn.value = false
                self:RefreshCost()
                return
            end
        end
        for i = 1, #costs do
            local cost = costs[i]
            local itemData = ItemData.new(cost.id, cost.id)
            local bagNum = BagProxy.Instance:GetItemNumByStaticID(cost.id, checkPackage)
            local needNum = cost.num
            local displayNum = bagNum
            local displayNeedNum = needNum
            if cost.deduction then
                displayNum = bagNum + cost.ori_num - cost.num
                displayNeedNum = cost.ori_num
                itemData.deduction = cost.deduction
            end
            local isLack = bagNum < needNum
            if isLack then
                table.insert(self.lackMats, { id = cost.id, count = needNum - bagNum })
            end
            itemData.num = FormatCostNum(displayNum, displayNeedNum, isLack)
            datas[#datas + 1] = itemData
        end
        self.lack = 0 < #self.lackMats
    end
    self.costListCtrl:ResetDatas(datas)
    if self.lack then
        self.upgradeLabel.text = ZhString.EquipUpgradePopUp_QuickBuy
    else
        if self.isGlobal and self.data then
            if (self.data.level or 0) <= 0 then
                self.upgradeLabel.text = ZhString.SnowCrown_GlobalUnlock or UnlockLabelFallback
                return
            end
        end
        self.upgradeLabel.text = ZhString.EquipUpgradePopUp_Upgrade
    end
end

function SnowCrownAttrTip:OnUpgradeBtnClick()
    if not self.data then
        return
    end
    if self.lack then
        QuickBuyProxy.Instance:TryOpenView(self.lackMats)
        self:CloseTip()
        return
    end
    do
        local nextStatic = self:GetNextStatic(self.data.id)
        if not nextStatic then
            return
        end
        if self.isGlobal then
            SnowCrownProxy.Instance:RequestGlobalActive(nextStatic.id)
        else
            ServiceSnowCmdProxy.Instance:CallSnowCrownActiveSnowCmd(nextStatic.id,
                self.checkBtn and self.checkBtn.value or false)
        end
    end
end

function SnowCrownAttrTip:SetDesc(data, isMax)
    if not data or not data.staticData then
        return
    end
    self.desc.text = 0 < data.level and data.staticData.Desc or ""
    self.next:SetActive(not isMax)
    do
        local nextStatic = nil
        if not isMax then
            nextStatic = self:GetNextStatic(data.id)
        end
        self.nextDesc.text = nextStatic and nextStatic.Desc or ""
        if not self.descTrans or not self.nextTrans then
            return
        end
        local posY = self.descPos and self.descPos.y or 0
        posY = posY - self.desc.height - NextGap
        local posX = self.nextPos and self.nextPos.x or 0
        local posZ = self.nextPos and self.nextPos.z or 0
        self.nextTrans.localPosition = LuaGeometry.GetTempVector3(posX, posY, posZ)
    end
end

function SnowCrownAttrTip:GetNextStatic(id)
    local nextStatic = Table_SnowCrown[id + 1]
    if not nextStatic then
        return nil
    end
    if not nextStatic.PreID or nextStatic.PreID == id then
        return nextStatic
    else
        return nil
    end
end

function SnowCrownAttrTip:OnEnter()
    SnowCrownAttrTip.super.OnEnter(self)
    EventManager.Me():AddEventListener(ItemEvent.ItemUpdate, self.HandleItemUpdate, self)
end

function SnowCrownAttrTip:HandleItemUpdate()
    if self.data then
        self:RefreshCost()
        return
    else
        return
    end
end

function SnowCrownAttrTip:CloseTip()
    self:PassEvent(UIEvent.CloseUI)
end

function SnowCrownAttrTip:OnExit()
    EventManager.Me():RemoveEventListener(ItemEvent.ItemUpdate, self.HandleItemUpdate, self)
    if self.callbackWhenClickOtherPlace then
        self.callbackWhenClickOtherPlace.call = nil
        self.callbackWhenClickOtherPlace = nil
    end
    self.costListCtrl:RemoveAll()
    self.costListCtrl = nil
    return SnowCrownAttrTip.super.OnExit(self)
end
