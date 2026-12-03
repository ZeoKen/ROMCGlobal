-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GemContainerView.txt

autoImport("GemCell")
GemContainerView = class("GemContainerView", ContainerView)
GemContainerView.ViewType = UIViewType.NormalLayer
GemContainerView.TogglePageNameMap = {
    EmbedTab = "GemEmbedPage",
    AppraiseTab = "GemAppraisePage",
    UpgradeTab = "GemUpgradePage",
    FunctionTab = "GemFunctionPage",
    SecretLandTab = "SecretLandGemOptionalPage"
}
local _TabNamePrefix = "GemContainer_TabName_"
local _Single_Tab_Width = 160
local _GemPageUnlockConfig = {
    SecretLandGemOptionalPage = {
        MenuId = GameConfig.Gem.SecretlandGemMenuID,
        GemType = SceneItem_pb.EPACKTYPE_GEM_SECRETLAND
    },
    GemFunctionPage = { GemType = SceneItem_pb.EPACKTYPE_GEM_SKILL },
    GemUpgradePage = { GemType = SceneItem_pb.EPACKTYPE_GEM_ATTR }
}

function GemContainerView:Init()
    GemProxy.Instance:InitSkillProfessionFilter()
    self.pageContainer = self:FindGO("PageContainer")
    if not self.pageContainer then
        LogUtility.Error("Cannot find PageContainer!")
        return
    end
    self.tabLineBg = self:FindComponent("TabLineBg", UISprite)
    self.tabGrid = self:FindComponent("Tabs", UIGrid)
    self.gem_forbidden_count = 0
    self.gem_tab_count = 0
    for tabName, pageName in pairs(self.TogglePageNameMap) do
        self[tabName] = self:FindGO(tabName, self.tabGrid.gameObject)
        if self[tabName] then
            self:Hide(self[tabName])
        end
    end
    local viewConf = self.viewdata.view
    if viewConf and viewConf.id == PanelConfig.GemSecretLandLvUpView.id then
        self.viewdata.viewdata = self.viewdata.viewdata or {}
        self.viewdata.viewdata.page = "SecretLandGemOptionalPage"
        self.viewdata.viewdata.secretLandLvUpOnly = true
    end
    self.npc_entrance = self.viewdata.viewdata and self.viewdata.viewdata.fromNpc or false
    self.secretLandLvUpOnly = self.viewdata.viewdata and self.viewdata.viewdata.secretLandLvUpOnly
        or false
    local togglePageNameMap = nil
    togglePageNameMap = self.secretLandLvUpOnly and { SecretLandTab = "SecretLandGemOptionalPage" }
        or self.npc_entrance and { FunctionTab = "GemFunctionPage" }
        or self.TogglePageNameMap
    for toggleName, pageName in pairs(togglePageNameMap) do
        self:FindAndAddToggle(toggleName, pageName)
    end
    self.tabGrid:Reposition()
    if self.tabLineBg then
        self.tabLineBg.width = (self.gem_tab_count - self.gem_forbidden_count) * _Single_Tab_Width
    end
    if self.secretLandLvUpOnly then
        self:InitSecretLandLvUpOnly()
    end
    self:AddEvents()
end

local _LvUpOnlyViewportBgAddHeight = 20

function GemContainerView:InitSecretLandLvUpOnly()
    local tabsGO = self.tabGrid.gameObject
    local tabLab = self.SecretLandTab and self:FindComponent("Label2", UILabel, self.SecretLandTab)
    local viewportBg = self:FindComponent("ViewportBg", UIWidget)
    if tabLab then
        local titleGO = GameObject.Instantiate(tabLab.gameObject)
        titleGO.name = "LvUpOnlyTitle"
        titleGO.transform:SetParent(tabsGO.transform.parent, false)
        local title = titleGO:GetComponent(UILabel)
        title.text = ZhString[_TabNamePrefix .. "SecretLandTab"]
        title.pivot = UIWidget.Pivot.Center
        title.alpha = 1
        local tabPos = tabLab.transform.position
        local x = viewportBg and viewportBg.worldCenter.x or tabPos.x
        titleGO.transform.position = LuaGeometry.GetTempVector3(x, tabPos.y, tabPos.z)
        titleGO:SetActive(true)
        local titleTrans = titleGO.transform
        for i = 0, titleTrans.childCount - 1 do
            titleTrans:GetChild(i).gameObject:SetActive(false)
        end
    end
    self.pageContainer.transform.localPosition = LuaGeometry.GetTempVector3(0, 10, 0)
    self:Hide(tabsGO)
    if self.tabLineBg then
        self:Hide(self.tabLineBg)
    end
    if viewportBg then
        local pivotY = viewportBg.pivotOffset.y
        viewportBg.height = viewportBg.height + _LvUpOnlyViewportBgAddHeight
        local pos = viewportBg.transform.localPosition
        viewportBg.transform.localPosition = LuaGeometry.GetTempVector3(pos.x,
            pos.y + _LvUpOnlyViewportBgAddHeight * pivotY, pos.z)
    end
end

function GemContainerView:FindAndAddToggle(toggleName, pageName)
    local toggleGO = self:FindGO(toggleName)
    self:Show(toggleGO)
    self.gem_tab_count = self.gem_tab_count + 1
    self:SetTogName("Label1", toggleGO, toggleName)
    self:SetTogName("Label2", toggleGO, toggleName)
    self:AddClickEvent(toggleGO,
        function(go)
            self:SwitchToPage(self.TogglePageNameMap[go.name])
        end)
    local toggleMap = self.toggleMap or {}
    self.toggleMap = toggleMap
    local toggle = toggleGO:GetComponent(UIToggle)
    if toggle then
        self.toggleMap[pageName] = toggle
    end
    self:HandleGemUnlock(toggle, pageName)
    return toggle
end

function GemContainerView:SetTogName(compName, toggleGO, toggleName)
    local togName1 = self:FindComponent(compName, UILabel, toggleGO)
    if togName1 and ZhString[_TabNamePrefix .. toggleName] then
        togName1.text = ZhString[_TabNamePrefix .. toggleName]
    end
end

function GemContainerView:HandleGemUnlock(toggle, pageName)
    local unlockConfig = _GemPageUnlockConfig[pageName]
    if not unlockConfig then
        return
    end
    do
        local menuId = unlockConfig.MenuId
        local gemType = unlockConfig.GemType
        if not menuId or FunctionUnLockFunc.Me():CheckCanOpen(menuId) then
            if not gemType or not GemProxy.CheckGemForbidden(gemType) then
                return
            end
        end
        toggle.gameObject:SetActive(false)
        self.gem_forbidden_count = self.gem_forbidden_count + 1
    end
end

function GemContainerView:TryLoadSubview(page_name)
    if self.viewMap and self.viewMap[page_name] then
        return
    end
    autoImport(page_name)
    if page_name == "GemFunctionPage" then
        self:AddSubView(page_name, _G[page_name], self.npc_entrance)
    else
        self:AddSubView(page_name, _G[page_name])
    end
end

function GemContainerView:SwitchToPage(page_name)
    local toggle = self.toggleMap[page_name]
    if toggle then
        toggle.value = true
    end
    self:TryLoadSubview(page_name)
    local isActive = nil
    for pageName, pageClass in pairs(self.viewMap) do
        isActive = pageName == page_name
        pageClass.gameObject:SetActive(isActive)
        if isActive then
            self.activePageName = pageName
            if pageClass.OnActivate then
                pageClass:OnActivate()
            end
        end
        if not isActive and pageClass.OnDeactivate then
            pageClass:OnDeactivate()
        end
    end
end

function GemContainerView:OnEnter()
    GemContainerView.super.OnEnter(self)
    local targetPageName = self.viewdata.viewdata and self.viewdata.viewdata.page
        or self:GetDefaultPageName()
    self:SwitchToPage(targetPageName)
    GemProxy.Instance:SetContainerViewOpen(true)
end

function GemContainerView:GetDefaultPageName()
    return self.TogglePageNameMap.EmbedTab
end

function GemContainerView:OnExit()
    GemProxy.Instance:SetContainerViewOpen(false)
    GemContainerView.super.OnExit(self)
end

function GemContainerView:AddEvents()

end
