-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Adventure/AdventureSceneList.txt

autoImport("AdventureNormalList")
AdventureSceneList = class("AdventureSceneList", AdventureNormalList)
autoImport("WrapCellHelper")
autoImport("AdventureIndicatorCell")
autoImport("AdventureSceneCell")
AdventureSceneList.ViewPageDrag = "AdventureSceneList_ViewPageDrag"

function AdventureSceneList:ctor(go, control, isAddMouseClickEvent)
    if go then
        self.gameObject = go
        self.ItemTabLst = {}
        self.NewTagLst = {}
        self:Init()
        self:addViewEventListener()
    else
        error("can not find itemListObj")
    end
    self.toBeUnlock = nil
    self.delta = 0
end

local tempArray = {}

function AdventureSceneList:Init()
    local itemBord = self:FindGO("ItemBord"):GetComponent(UIGrid)
    self.itemBord = UIGridListCtrl.new(itemBord, AdventureSceneCell, "AdventureSceneCell")
    self.itemBord:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
    self.itemBord:AddEventListener(PersonalPicturePanel.GetPersonPicThumbnail,
        self.GetPersonPicThumbnail, self)
    self.sceneryZhName = self:FindGO("sceneryZhName"):GetComponent(UILabel)
    self.sceneryEnName = self:FindGO("sceneryEnName"):GetComponent(UILabel)
    self.rightAction = self:FindGO("rightAction")
    self.leftAction = self:FindGO("leftAction")
    self.indicatorGrid = self:FindGO("indicatorGrid"):GetComponent(UIGrid)
    self.indicatorGrid = UIGridListCtrl.new(self.indicatorGrid, AdventureIndicatorCell,
        "AdventureIndicatorCell")
    self.indicatorGridObj = self:FindGO("curStateCt")
    self.curStateBg = self:FindGO("curStateBg"):GetComponent(UISprite)
    local dragCollider = self:FindGO("dragCollider")
    self:AddDragEvent(dragCollider,
        function(obj, delta)
            if 20 < math.abs(delta.x) then
                self.delta = delta.x
            end
        end)
    UIEventListener.Get(dragCollider).onDragEnd = function(obj)
        if 20 < math.abs(self.delta) then
            self:handDrag(self.delta)
        end
    end
    if BranchMgr.IsEU() then
        self.sceneryEnName.gameObject:SetActive(false)
        self.sceneryZhName.transform.localPosition = LuaGeometry.GetTempVector3(-15, 10, 0)
    end
end

function AdventureSceneList:SetPropData(propData, keys, customProps)
    self.propData = propData
    self.keys = keys
    self.customProps = customProps
end

function AdventureSceneList:GetPersonPicThumbnail(cellCtl)
    self:PassEvent(PersonalPicturePanel.GetPersonPicThumbnail, cellCtl)
end

function AdventureSceneList:removeTip()

end

function AdventureSceneList:getStartIndexByQuestId()
    if not self.toBeUnlock or not self.itemDatas then
        if self.startIndex then
            return self.startIndex
        end
    else
        for i = 1, #self.itemDatas do
            local single = self.itemDatas[i]
            if single.staticId == self.toBeUnlock.staticId then
                return i
            end
        end
    end
    return 1
end

function AdventureSceneList:SetData(datas, noResetPos)
    self.itemDatas = datas
    local index = self:getStartIndexByQuestId()
    if index then
        self.startIndex = math.floor((index - 1) / 4) * 4 + 1
    else
        self.startIndex = 1
    end
    if not noResetPos then
        self.startIndex = 1
    end
    if not self.itemDatas or not (0 < #self.itemDatas) then
        self:sendNotification(AdventurePanel.NoItemStage,
            AdventureDataProxy.NoItemTipStageType.ShowAll)
        self.itemBord:RemoveAll()
    else
        local start = self.startIndex
        local endIndex = math.min(self.startIndex + 3, #self.itemDatas)
        local list = { unpack(self.itemDatas, start, endIndex) }
        self:setItemList(list)
    end
    if not self:ObjIsNil(self.effect) then
        GameObject.DestroyImmediate(self.effect)
        self.effect = nil
    end
    self:checkBtnEnabled()
    self.toBeUnlock = nil
end

function AdventureSceneList:JumpToFirstClickableItem(force)
    if not force and self.startIndex ~= 1 then
        return
    end
    local firstClickableIndex = self:FindFirstClickableItemRowIndex(self.itemDatas)
    if not firstClickableIndex and not force then
        return
    end
    local newIndex = firstClickableIndex and math.floor((firstClickableIndex - 1) / 4) * 4 + 1 or 1
    if self.startIndex ~= newIndex and self.itemDatas and 0 < #self.itemDatas then
        self.startIndex = newIndex
        local endIndex = math.min(self.startIndex + 3, #self.itemDatas)
        local list = { unpack(self.itemDatas, self.startIndex, endIndex) }
        self:setItemList(list)
        self:checkBtnEnabled()
    end
end

function AdventureSceneList:FindFirstClickableItemRowIndex(datas)
    if not datas then
        return
    end
    for i = 1, #datas do
        if datas[i]:canBeClick() then
            return i
        end
    end
end

function AdventureSceneList:setCategoryAndTab(category, tab)
    AdventureSceneList.super.setCategoryAndTab(self, category, tab)
    self.tab = tab
    if not tab or tab.id == AdventureItemNormalListPage.MaxCategory.id then
        self:Hide(self.indicatorGridObj)
        self.sceneryZhName.text = string.format(ZhString.AdventurePanel_AllTab,
            self.category.staticData.Name)
        self.sceneryEnName.text = "All"
    else
        self.sceneryZhName.text = tab.Name
        self.sceneryEnName.text = tab.NameEn
        self:Show(self.indicatorGridObj)
    end
end

function AdventureSceneList:GetItemCells()
    return self.itemBord:GetCells()
end

function AdventureSceneList:HandleClickItem(cellCtl)
    if not cellCtl or not cellCtl.data then
        return
    end
    local data = cellCtl.data
    if data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK_CLIENT then
        ServiceSceneManualProxy.Instance:CallUnlock(data.type, data.staticId)
        self.toBeUnlock = data
        return
    end
    if data.status == SceneManual_pb.EMANUALSTATUS_UNLOCK then
        if cellCtl.occurError then
            MsgManager.ShowMsgByIDTable(555)
            return
        end
        if cellCtl.loadFinish then
            do
                local viewData = { viewname = "ScenerytDetailPanel", scenicSpotData = cellCtl.data }
                self:sendNotification(UIEvent.ShowUI, viewData)
            end
            return
        else
            return
        end
    elseif data:canBeClick() then
        local appendData = data:getCompleteNoRewardAppend()[1]
        self:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.AdventureAppendRewardPanel, viewdata = appendData })
        self.toBeUnlock = data
        return
    else
        return
    end
end

function AdventureSceneList:checkBtnEnabled()
    if not self.itemDatas or not (0 < #self.itemDatas) then
        self:Hide(self.rightAction)
        self:Hide(self.leftAction)
        self:Hide(self.indicatorGridObj)
    else
        if 3 < #self.itemDatas - self.startIndex then
            self:Show(self.rightAction)
        else
            self:Hide(self.rightAction)
        end
        if 4 < self.startIndex then
            self:Show(self.leftAction)
        else
            self:Hide(self.leftAction)
        end
        local count = #self.itemDatas % 4 == 0 and #self.itemDatas / 4
            or math.floor(#self.itemDatas / 4) + 1
        local list = {}
        for i = 1, count do
            local data = {}
            local cur = math.floor(self.startIndex / 4) + 1
            if i == cur then
                data.cur = true
            end
            table.insert(list, data)
        end
        if self.tab and self.tab.id ~= AdventureItemNormalListPage.MaxCategory.id then
            self:Show(self.indicatorGridObj)
        end
        self.indicatorGrid:ResetDatas(list)
        local bound = NGUIMath.CalculateRelativeWidgetBounds(self.indicatorGrid.layoutCtrl.transform,
            true)
        self.curStateBg.width = bound.size.x + 200
    end
end

function AdventureSceneList:addViewEventListener()
    self:AddButtonEvent("rightAction",
        function(obj)
            self:turnRight()
        end)
    self:AddButtonEvent("leftAction",
        function(obj)
            self:turnLeft()
        end)
end

function AdventureSceneList:turnLeft()
    if not self.itemDatas or not (0 < #self.itemDatas) then
        self:checkBtnEnabled()
        return
    end
    do
        local start = self.startIndex - 4
        if 0 < start then
            self.startIndex = start
            local endIndex = math.min(self.startIndex + 3, #self.itemDatas)
            local list = { unpack(self.itemDatas, self.startIndex, endIndex) }
            self:setItemList(list)
        end
        self:checkBtnEnabled()
    end
end

function AdventureSceneList:turnRight()
    if not self.itemDatas or not (0 < #self.itemDatas) then
        self:checkBtnEnabled()
        return
    end
    do
        local start = self.startIndex + 4
        if not (#self.itemDatas < start) then
            self.startIndex = start
            local endIndex = math.min(self.startIndex + 3, #self.itemDatas)
            local list = { unpack(self.itemDatas, self.startIndex, endIndex) }
            self:setItemList(list)
        end
        self:checkBtnEnabled()
    end
end

function AdventureSceneList:handDrag(data)
    if data < 0 then
        self:turnRight()
    else
        self:turnLeft()
    end
end

function AdventureSceneList:setItemList(list)
    if 1 < #list then
        self:sendNotification(AdventurePanel.NoItemStage,
            AdventureDataProxy.NoItemTipStageType.CloseAll)
    else
        self:sendNotification(AdventurePanel.NoItemStage,
            AdventureDataProxy.NoItemTipStageType.ShowRight)
    end
    self.itemBord:ResetDatas(list)
end

function AdventureSceneList:OnExit()
    EventManager.Me():RemoveEventListener(AdventureSceneList.ViewPageDrag, self.handDrag, self)
    AdventureSceneList.super.OnDestroy(self)
end

function AdventureSceneList:OnEnter()
    EventManager.Me():AddEventListener(AdventureSceneList.ViewPageDrag, self.handDrag, self)
end

function AdventureSceneList:GetTabDatas()
    if not self.category then
        printRed("category is nil")
        return
    end
    local type = self.category.staticData.id
    local tab = self.tab and self.tab.id or nil
    local bag = AdventureDataProxy.Instance.bagMap[type]
    if not bag then
        return
    end
    local items = bag:GetItems(tab)
    items = AdventureDataProxy.Instance:getItemsByFilterData(type, items, self.propData, self.keys,
        self.customProps)
    TableUtility.ArrayClear(tempArray)
    for i = 1, #items do
        local single = items[i]
        if 5 ~= single.staticData.Type or SceneManual_pb.EMANUALSTATUS_DISPLAY ~= single.status then
            tempArray[#tempArray + 1] = single
        end
    end
    return tempArray
end

function AdventureSceneList.GetTabDatas4CommonUsage(type, tab, propData, keys, isMyProfession)
    local bag = AdventureDataProxy.Instance.bagMap[type]
    if not bag then
        return
    end
    local items = bag:GetItems(tab)
    items = AdventureDataProxy.Instance:getItemsByFilterData(type, items, propData, keys)
    TableUtility.ArrayClear(tempArray)
    for i = 1, #items do
        local single = items[i]
        if 5 ~= single.staticData.Type or SceneManual_pb.EMANUALSTATUS_DISPLAY ~= single.status then
            tempArray[#tempArray + 1] = single
        end
    end
    return tempArray
end
