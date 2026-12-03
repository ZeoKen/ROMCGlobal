-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ShopMall/ShopMallExchangeSearchView.txt

autoImport("ShopMallExchangeSearchCombineCell")
autoImport("ExchangePriceServerDetail")
ShopMallExchangeSearchView = class("ShopMallExchangeSearchView", ContainerView)
ShopMallExchangeSearchView.ViewType = UIViewType.PopUpLayer

function ShopMallExchangeSearchView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

function ShopMallExchangeSearchView:FindObjs()
    self.contentInput = self:FindGO("ContentInput"):GetComponent(UIInput)
    self.searchButton = self:FindGO("SearchButton")
    self.contentBg = self:FindGO("ContentBg")
    self.historyContainer = self:FindGO("HistoryContainer")
    self.contentBg1 = self:FindGO("ContentBg1")
    self.contentContainer = self:FindGO("ContentContainer")
    self.deleteHistoryBtn = self:FindGO("DeleteHistoryBtn")
    self.allDeleteBtn = self:FindGO("AllDeleteBtn")
    self.completeBtn = self:FindGO("CompleteBtn")
    UIUtil.LimitInputCharacter(self.contentInput, 20)
    self:InitMerge()
end

function ShopMallExchangeSearchView:AddEvts()
    self:AddClickEvent(self.searchButton,
        function(g)
            self:ClickSearchBtn()
        end)
    self:AddClickEvent(self.deleteHistoryBtn,
        function(g)
            self:ClickDeleteHistoryBtn()
        end)
    self:AddClickEvent(self.allDeleteBtn,
        function(g)
            self:ClickAllDeleteBtn()
        end)
    self:AddClickEvent(self.completeBtn,
        function(g)
            self:ClickCompleteBtn()
        end)
    EventDelegate.Set(self.contentInput.onSubmit,
        function()
            self:InputOnSubmit()
        end)
    EventDelegate.Set(self.contentInput.onChange,
        function()
            self:InputOnChange()
        end)
end

function ShopMallExchangeSearchView:AddViewEvts()
    self:AddListenEvt(ServiceEvent.RecordTradeQueryMergePriceRecordTradeCmd, self.UpdateMergePrice)
end

function ShopMallExchangeSearchView:InitShow()
    self.isDeletingHistory = false
    self.contentBg:SetActive(false)
    self.mergeContainer:SetActive(false)
    local wrapConfig = {
        wrapObj = self.historyContainer,
        pfbNum = 6,
        cellName = "ShopMallExchangeSearchCombineCell",
        control = ShopMallExchangeSearchCombineCell,
        dir = 1
    }
    self.historyWrapHelper = WrapCellHelper.new(wrapConfig)
    self.historyWrapHelper:AddEventListener(MouseEvent.MouseClick, self.ClickHistory, self)
    self.historyWrapHelper:AddEventListener(ShopMallExchangeSearchCell.DeleteHistoryEvent,
        self.DeleteHistory, self)
    TableUtility.TableClear(wrapConfig)
    wrapConfig.wrapObj = self.contentContainer
    wrapConfig.pfbNum = 6
    wrapConfig.cellName = "ShopMallExchangeSearchCombineCell"
    wrapConfig.control = ShopMallExchangeSearchCombineCell
    wrapConfig.dir = 1
    self.contentWrapHelper = WrapCellHelper.new(wrapConfig)
    self.contentWrapHelper:AddEventListener(MouseEvent.MouseClick, self.ClickContent, self)
    if self.viewdata and self.viewdata.viewdata then
        self.isQueryPrice = self.viewdata.viewdata.isQueryPrice
    end
    if self.viewdata and self.viewdata.viewdata then
        self.isPreording = self.viewdata.viewdata.isPreording
    end
    self:UpdateHistory()
end

function ShopMallExchangeSearchView:UpdateHistory()
    local data = nil
    if self.isQueryPrice then
        data = ShopMallProxy.Instance:GetQueryPriceHistory()
    else
        data = ShopMallProxy.Instance:GetExchangeSearchHistory()
    end
    local newData = self:ReUniteCellData(data, 2)
    self.historyWrapHelper:UpdateInfo(newData, true)
    local hasHistory = 0 < #data
    if not hasHistory then
        self.isDeletingHistory = false
    end
    self:SetDeleteBtnActive(self.historyWrapHelper, self.isDeletingHistory)
    self:UpdateHistoryBtns(hasHistory)
    self:SetHistoryContainerActive(true)
    self.contentContainer:SetActive(false)
    self.mergeContainer:SetActive(false)
end

function ShopMallExchangeSearchView:SetHistoryContainerActive(active)
    self.historyContainer:SetActive(active)
    self.contentBg1:SetActive(active)
end

function ShopMallExchangeSearchView:UpdateHistoryBtns(hasHistory)
    local deleting = self.isDeletingHistory and hasHistory
    self:SetBtnActive(self.deleteHistoryBtn, hasHistory and not deleting)
    self:SetBtnActive(self.allDeleteBtn, deleting)
    self:SetBtnActive(self.completeBtn, deleting)
end

function ShopMallExchangeSearchView:SetBtnActive(btn, active)
    if not btn then
        return
    end
    if not active then
        btn:SetActive(active)
        return
    end
    do
        local trans = btn.transform.parent
        while trans do
            trans.gameObject:SetActive(true)
            trans = trans.parent
        end
        btn:SetActive(active)
    end
end

function ShopMallExchangeSearchView:UpdateContent()
    local data = ShopMallProxy.Instance:GetExchangeSearchContent(self.contentInput.value)
    if 0 < #data then
        self.contentBg:SetActive(true)
        local newData = self:ReUniteCellData(data, 2)
        self.contentWrapHelper:UpdateInfo(newData, true)
        self:SetDeleteBtnActive(self.contentWrapHelper, false)
    else
        self.contentBg:SetActive(false)
        MsgManager.ShowMsgByID(10252)
    end
    self.isDeletingHistory = false
    self:UpdateHistoryBtns(false)
    self:SetHistoryContainerActive(false)
    self.contentContainer:SetActive(true)
    self.mergeContainer:SetActive(false)
end

function ShopMallExchangeSearchView:SetDeleteBtnActive(wrapHelper, active)
    local cells = wrapHelper:GetCellCtls()
    for i = 1, #cells do
        cells[i]:SetDeleteBtnActive(active)
    end
end

function ShopMallExchangeSearchView:DeleteHistory(cellCtl)
    if not cellCtl.data then
        return
    end
    if self.isQueryPrice then
        LocalSaveProxy.Instance:RemoveQueryPriceHistory(cellCtl.data)
    else
        LocalSaveProxy.Instance:RemoveExchangeSearchHistory(cellCtl.data)
    end
    self:UpdateHistory()
end

function ShopMallExchangeSearchView:ClickDeleteHistoryBtn()
    self.isDeletingHistory = true
    self:UpdateHistory()
end

function ShopMallExchangeSearchView:ClickAllDeleteBtn()
    if self.isQueryPrice then
        LocalSaveProxy.Instance:RemoveAllQueryPriceHistory()
    else
        LocalSaveProxy.Instance:RemoveAllExchangeSearchHistory()
    end
    self:UpdateHistory()
end

function ShopMallExchangeSearchView:ClickCompleteBtn()
    self.isDeletingHistory = false
    self:UpdateHistory()
end

function ShopMallExchangeSearchView:ClickSearchBtn()
    self:InputOnSubmit()
end

function ShopMallExchangeSearchView:InputOnSubmit()
    if 0 < #self.contentInput.value then
        self:UpdateContent()
    end
end

function ShopMallExchangeSearchView:ClickHistory(cellCtl)
    if self.isDeletingHistory then
        return
    end
    if self.isQueryPrice then
        self:ClickQueryPrice(cellCtl)
    else
        self:ClickCell(cellCtl)
    end
end

function ShopMallExchangeSearchView:ClickContent(cellCtl)
    if self.isQueryPrice then
        if cellCtl.data then
            LocalSaveProxy.Instance:AddQueryPriceHistory(cellCtl.data)
        end
        self:ClickQueryPrice(cellCtl)
    else
        if cellCtl.data then
            LocalSaveProxy.Instance:AddExchangeSearchHistory(cellCtl.data)
        end
        self:ClickCell(cellCtl)
    end
end

function ShopMallExchangeSearchView:ClickCell(cellCtl)
    local data = cellCtl.data
    if not data or not ItemData.CheckTradeTime(data) then
        MsgManager.ShowMsgByID(10252)
    else
        cellCtl.isPreording = true
        self:sendNotification(ShopMallEvent.ExchangeSearchOpenDetail, cellCtl)
        self:CloseSelf()
    end
end

local newData = {}

function ShopMallExchangeSearchView:ReUniteCellData(datas, perRowNum)
    TableUtility.TableClear(newData)
    if datas == nil or not (0 < #datas) then
        return newData
    end
    for i = 1, #datas do
        local i1 = math.floor((i - 1) / perRowNum) + 1
        local i2 = math.floor((i - 1) % perRowNum) + 1
        local value = newData[i1] or {}
        newData[i1] = value
        if datas[i] == nil then
            newData[i1][i2] = nil
        else
            newData[i1][i2] = datas[i]
        end
    end
    return newData
end

function ShopMallExchangeSearchView:InitMerge()
    self.mergeContainer = self:FindGO("MergeContainer")
    local CurrentGO = self:FindGO("Current", self.mergeContainer)
    local MergeGO = self:FindGO("Merge", self.mergeContainer)
    self.current = ExchangePriceServerDetail.new(CurrentGO)
    self.merge = ExchangePriceServerDetail.new(MergeGO)
    local currentTitle = self:FindGO("title", CurrentGO):GetComponent(UILabel)
    local mergeTitle = self:FindGO("title", MergeGO):GetComponent(UILabel)
    currentTitle.text = ZhString.ShopMall_CurrentPrice
    mergeTitle.text = ZhString.ShopMall_MergePrice
end

function ShopMallExchangeSearchView:ClickQueryPrice(cellCtl)
    local data = cellCtl.data
    if data and ItemData.CheckTradeTime(data) then
        ServiceRecordTradeProxy.Instance:CallQueryMergePriceRecordTradeCmd(data)
    end
end

function ShopMallExchangeSearchView:UpdateMergePrice(note)
    if note and note.body then
        local data = note.body
        self.contentBg:SetActive(false)
        self.mergeContainer:SetActive(true)
        self.historyWrapHelper:UpdateInfo({})
        self.isDeletingHistory = false
        self:UpdateHistoryBtns(false)
        self:SetHistoryContainerActive(false)
        local single = {}
        single.itemid = data.itemid
        single.price = data.current_price
        self.current:SetData(single)
        single.price = data.merge_price
        self.merge:SetData(single)
    end
end

function ShopMallExchangeSearchView:InputOnChange()
    if self.isQueryPrice then
        self:UpdateHistory()
        self.mergeContainer:SetActive(false)
    end
end
