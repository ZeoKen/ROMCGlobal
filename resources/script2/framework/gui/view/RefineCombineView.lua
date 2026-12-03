-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RefineCombineView.txt

autoImport("EnchantCombineView")
RefineCombineView = class("RefineCombineView", EnchantCombineView)
RefineCombineView.ViewType = UIViewType.NormalLayer

function RefineCombineView:InitConfig()
    self.TabGOName = { "RefineTab", "BatchTab", "TransferTab" }
    self.TabIconMap = {
        RefineTab = "tab_icon_86",
        BatchTab = "tab_icon_87",
        TransferTab = "tab_icon_Refinery-transfer"
    }
    self.TabName = {
        ZhString.RefineCombineView_RefineTab, ZhString.RefineCombineView_RefineBatchTab,
        ZhString.RefineCombineView_RefineTransferTab
    }
    self.TabViewList = {
        PanelConfig.NpcRefinePanel, PanelConfig.NpcRefineBatchPanel, PanelConfig.RefineTransferView
    }
    if not FunctionUnLockFunc.CheckForbiddenByFuncState("refine_transfer_forbidden") then
        return
    end
    do
        local tabObj = self:FindGO(self.TabGOName[3])
        if tabObj then
            self:Hide(tabObj)
        end
        self.TabGOName[3] = nil
        self.TabIconMap[3] = nil
        self.TabName[3] = nil
        self.TabViewList[3] = nil
    end
end

function RefineCombineView:InitView()
    RefineCombineView.super.InitView(self)
    local isfashion = self.viewdata.viewdata and self.viewdata.viewdata.isfashion
    self.isfashion = isfashion
    local isFromBag = self.viewdata.viewdata and self.viewdata.viewdata.isFromBag
    self.isFromBag = isFromBag
    local isCombine = self.viewdata.viewdata and self.viewdata.viewdata.isCombine
    self.isCombine = isCombine
    self.closeBtn = self:FindGO("CloseButton")
    self.closeBtn:SetActive(not self.isCombine)
    if self.isfashion then
        if self.cells[3] then
            self.cells[3]:Hide()
        end
        if self.isFromBag and self.cells[2] then
            self.cells[2]:Hide()
        end
    end
    self.grid:Reposition()
    if not self.shopEnterBtn then
        return
    end
    if not self.isfashion or not self.isFromBag then
        self.shopEnterBtn:SetActive(true)
        self:AddClickEvent(self.shopEnterBtn,
            function()
                self:JumpPanel(4)
            end)
    else
        self.shopEnterBtn:SetActive(false)
    end
end

function RefineCombineView:JumpPanel(tabIndex)
    local viewdata = self.viewdata.viewdata
    if tabIndex == 1 then
        self:SetStackViewIndex(1)
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "NpcRefinePanel"
        local tbl = { npcdata = self.npcData, isCombine = true }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.OnClickChooseBordCell_data = viewdata and viewdata.OnClickChooseBordCell_data
        tbl.selectTicket = viewdata and viewdata.selectTicket
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 2 then
        self:SetStackViewIndex(2)
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "NpcRefinePanel"
        local tbl = { npcdata = self.npcData }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.isCombine = true
        tbl.isOneClick = true
        tbl.OnClickChooseBordCell_data = viewdata and viewdata.OnClickChooseBordCell_data
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 3 then
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "RefineTransferView"
        local tbl = { npcdata = self.npcData }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.isCombine = true
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 4 then
        GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.NormalLayer)
        local callbackList = {
            {
                func = function()
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        { viewname = "EquipIntegrateView" })
                end
            }
        }
        HappyShopProxy.Instance:InitShop(self.npcData, 1, 850)
        FunctionNpcFunc.JumpPanel(PanelConfig.HappyShop,
            { npcdata = self.npcData, callbackList = callbackList })
    end
end

function RefineCombineView:OnExit()
    RefineCombineView.super.OnExit(self)
    self:sendNotification(UIEvent.CloseUI, { className = "NpcRefinePanel", needRollBack = false })
    self:sendNotification(UIEvent.CloseUI,
        { className = "RefineTransferView", needRollBack = false })
end

RefineIntegerCombineView = class("RefineIntegerCombineView", RefineCombineView)

function RefineIntegerCombineView:JumpPanel(tabIndex)
    local viewdata = self.viewdata.viewdata
    if tabIndex == 1 then
        self:SetStackViewIndex(1)
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "NpcRefineSubView"
        local tbl = { npcdata = self.npcData, isCombine = true }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.OnClickChooseBordCell_data = viewdata and viewdata.OnClickChooseBordCell_data
        tbl.selectTicket = viewdata and viewdata.selectTicket
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 2 then
        self:SetStackViewIndex(2)
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "NpcRefineSubView"
        local tbl = { npcdata = self.npcData }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.isCombine = true
        tbl.isOneClick = true
        tbl.OnClickChooseBordCell_data = viewdata and viewdata.OnClickChooseBordCell_data
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 3 then
        local value = self
        local _JumpPanel = value._JumpPanel
        local str = "RefineTransferSubView"
        local tbl = { npcdata = self.npcData }
        tbl.isfashion = viewdata and viewdata.isfashion
        tbl.isFromBag = viewdata and viewdata.isFromBag
        tbl.isCombine = true
        _JumpPanel(value, str, tbl)
    elseif tabIndex == 4 then
        GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.NormalLayer)
        local callbackList = {
            {
                func = function()
                    GameFacade.Instance:sendNotification(UIEvent.ShowUI,
                        { viewname = "EquipIntegrateView" })
                end
            }
        }
        HappyShopProxy.Instance:InitShop(self.npcData, 1, 850)
        FunctionNpcFunc.JumpPanel(PanelConfig.HappyShop,
            { npcdata = self.npcData, callbackList = callbackList })
    end
end

function RefineIntegerCombineView:OnExit()
    RefineIntegerCombineView.super.OnExit(self)
    self:sendNotification(UIEvent.CloseUI,
        { className = "RefineTransferSubView", needRollBack = false })
    self:sendNotification(UIEvent.CloseUI, { className = "NpcRefineSubView", needRollBack = false })
end
