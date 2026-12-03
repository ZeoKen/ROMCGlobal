-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ActivityIntegration10thPreviewSubView.txt

ActivityIntegration10thPreviewSubView = class("ActivityIntegration10thPreviewSubView", SubView)
autoImport("ItemCardCell")
local viewPath = ResourcePathHelper.UIView("ActivityIntegration10thPreviewSubView")
local MaxCellCount = 9
local ThemePrefab = {
    Christmas1 = { max = 6, prefab = "ActivityIntegration10thPreview_Christmas" },
    Christmas2 = { max = 4, prefab = "ActivityIntegration10thPreview_Christmas_s" },
    Anniversary1 = { max = 7, prefab = "ActivityIntegration10thPreview_Anniversary_7act" },
    Anniversary2 = { max = 5, prefab = "ActivityIntegration10thPreview_Anniversary_5act" },
    NewYear = { max = 8, prefab = "ActivityIntegration10thPreview_Anniversary_NewYear" }
}

local function ResolveTheme(pageData)
    local acts = pageData and pageData.Acts or {}
    local chosen = pageData and pageData.Theme
    chosen = ThemePrefab[chosen]
    if chosen then
        local displayCount = math.min(#acts, chosen.max)
        return chosen.prefab, displayCount, acts
    else
        return nil, 0, acts
    end
end

local function FormatRange(duration, withYear)
    if not duration or not duration[1] or not duration[2] then
        return ""
    end
    local pattern = "(%d+)-(%d+)-(%d+)"
    local year1, month1, day1 = tostring(duration[1]):match(pattern)
    local year2, month2, day2 = tostring(duration[2]):match(pattern)
    if not month1 or not month2 then
        return ""
    end
    local left = tonumber(month1) .. "." .. tonumber(day1)
    local right = tonumber(month2) .. "." .. tonumber(day2)
    if withYear then
        left = tonumber(year1) .. "." .. left
        right = tonumber(year2) .. "." .. right
    end
    return left .. " ~ " .. right
end

local function GetLangText(text)
    local manager = OverSea and OverSea.LangManager and OverSea.LangManager.Instance
    if manager then
        return manager():GetLangByKey(text)
    else
        return text
    end
end

local function FormatPageTime(duration)
    if not duration or not duration[1] or not duration[2] then
        return ""
    end
    local pattern = "(%d+)-(%d+)-(%d+)"
    local _, month1, day1 = tostring(duration[1]):match(pattern)
    local _, month2, day2 = tostring(duration[2]):match(pattern)
    if not month1 or not month2 then
        return ""
    end
    local format = GetLangText(ZhString.ActivityHitPolly_ValidDate)
    return string.format(format, tonumber(month1), tonumber(day1), tonumber(month2), tonumber(day2))
end

local function FindWidgetSkipCells(root, name, comp)
    if root then
        local function walk(trans)
            if trans.gameObject ~= root and string.match(trans.name, "^Cell%d+$") then
                return nil
            end
            if trans.gameObject ~= root and trans.name == name then
                return trans:GetComponent(comp)
            end
            for i = 0, trans.childCount - 1 do
                local found = walk(trans:GetChild(i))
                if found then
                    return found
                end
            end
        end

        return walk(root.transform)
    else
        return nil
    end
end

local function GetDuration(staticData)
    if not staticData then
        return nil
    end
    if EnvChannel.IsTFBranch() then
        return staticData.TFDuration
    else
        return staticData.Duration
    end
end

local function GetRangeState(duration)
    if not duration
        or duration == _EmptyTable
        or not duration[1]
        or duration[1] == ""
        or not duration[2]
        or duration[2] == "" then
        return "ongoing"
    end
    if KFCARCameraProxy.Instance:CheckDateValid(duration[1], duration[2]) then
        return "ongoing"
    end
    local startTime = KFCARCameraProxy.Instance:GetSelfCustomDate(duration[1])
    local now = ServerTime.CurServerTime() / 1000
    return (not startTime or not (now < startTime)) and "ended" or "notstart"
end

local function GetActPreviewState(staticData, staticState)
    if not staticData then
        return staticState
    end
    if staticData.Type ~= 10 and staticData.Type ~= "10" then
        return staticState
    end
    local proxy = ActivitySelfChooseProxy and ActivitySelfChooseProxy.Instance
    local activityId = staticData.Params and staticData.Params.ActivityId
    if not proxy or not activityId then
        return staticState
    end
    if proxy:IsActivityAvailable(activityId) then
        return "ongoing"
    end
    return staticState == "notstart" and "notstart" or "ended"
end

local function IsActivityOpenedForAccount(actId)
    local proxy = LoopActIntegrationProxy and LoopActIntegrationProxy.Instance
    if proxy then
        return proxy:CheckActivityValid(actId)
    else
        return false
    end
end

function ActivityIntegration10thPreviewSubView:Init()
    if self.inited then
        return
    end
    self:LoadSubView()
    self.gameObject = self:FindGO("ActivityIntegration10thPreviewSubView")
    self.pageContainer = self:FindGO("PageContainer", self.gameObject)
    local frontPanel = self:FindGO("FrontPanel", self.gameObject)
    local value = self
    local FindComponent = value.FindComponent
    local str = "NodeBG"
    local UISprite2 = UISprite
    local value2 = frontPanel or self.gameObject
    self.nodeBG = FindComponent(value, str, UISprite2, value2)
    local value3 = self
    local FindComponent2 = value3.FindComponent
    local str2 = "Grid"
    local UIGrid2 = UIGrid
    local value4 = frontPanel or self.gameObject
    self.nodeGrid = FindComponent2(value3, str2, UIGrid2, value4)
    local value5 = self
    local FindGO = value5.FindGO
    local str3 = "NodeCell"
    local value6 = self.nodeGrid and self.nodeGrid.gameObject or self.gameObject
    self.nodeCellTemplate = FindGO(value5, str3, value6)
    local value7 = self
    local FindGO2 = value7.FindGO
    local str4 = "Arrow_Left"
    local value8 = frontPanel or self.gameObject
    self.arrowLeft = FindGO2(value7, str4, value8)
    local arrowRight = self:FindGO("Arrow_Right", frontPanel or self.gameObject)
        or self:FindGO("Arrow_RIght", frontPanel or self.gameObject)
    self.arrowRight = arrowRight
    self.nodeCells = {}
    self.pageIndex = 1
    if self.arrowLeft then
        self:AddClickEvent(self.arrowLeft,
            function()
                self:ShowPage(self.pageIndex - 1)
            end)
    end
    if self.arrowRight then
        self:AddClickEvent(self.arrowRight,
            function()
                self:ShowPage(self.pageIndex + 1)
            end)
    end
    self.inited = true
end

function ActivityIntegration10thPreviewSubView:LoadSubView()
    local obj = self:LoadPreferb_ByFullPath(viewPath, self.container, true)
    obj.name = "ActivityIntegration10thPreviewSubView"
end

function ActivityIntegration10thPreviewSubView:OnEnter(id)
    self.staticData = Table_ActivityIntegration[id]
    if not self.staticData then
        redlog("Table_ActivityIntegration缺少配置", id)
        return
    end
    self.pages = self.staticData.Params and self.staticData.Params.Pages or {}
    self.pageIndex = 1
    self:BuildNodeCells(#self.pages)
    self:ShowPage(self:GetDefaultPageIndex())
end

function ActivityIntegration10thPreviewSubView:GetPageTimeRange(pageData)
    if not pageData then
        return nil
    end
    local duration = EnvChannel.IsTFBranch() and pageData.TFDuration or pageData.Duration
    if not duration or not duration[1] or duration[1] == "" or not duration[2] or duration[2] == "" then
        local _, displayCount, acts = ResolveTheme(pageData)
        return self:GetPageDuration(acts, displayCount)
    else
        return duration
    end
end

function ActivityIntegration10thPreviewSubView:GetDefaultPageIndex()
    local bestIndex = 1
    local bestStart = nil
    for i = 1, #self.pages do
        local duration = self:GetPageTimeRange(self.pages[i])
        if GetRangeState(duration) == "ongoing" then
            local startTime = duration
                and duration[1]
                and KFCARCameraProxy.Instance:GetSelfCustomDate(duration[1])
            if not bestStart or startTime and bestStart <= startTime then
                bestIndex = i
                if startTime then
                    bestStart = startTime
                end
            end
        end
    end
    return bestIndex
end

function ActivityIntegration10thPreviewSubView:BuildNodeCells(count)
    if not self.nodeCellTemplate or not self.nodeGrid then
        return
    end
    if self.nodeBuiltCount == count then
        return
    end
    for i = 2, #self.nodeCells do
        if self.nodeCells[i] and self.nodeCells[i].go then
            GameObject.Destroy(self.nodeCells[i].go)
        end
    end
    self.nodeCells = {}
    self.nodeCellTemplate:SetActive(0 < count)
    for i = 1, count do
        local go = nil
        if i == 1 then
            go = self.nodeCellTemplate
        else
            go = GameObject.Instantiate(self.nodeCellTemplate)
            go.transform:SetParent(self.nodeGrid.transform, false)
        end
        go.name = "NodeCell" .. i
        self.nodeCells[i] = {
            go = go,
            base = self:FindGO("Base", go),
            selected = self:FindGO("Selected", go)
        }
        if i ~= 1 or not self.nodeTemplateBound then
            self:AddClickEvent(go,
                function()
                    self:ShowPage(i)
                end)
        end
    end
    self.nodeTemplateBound = true
    self.nodeBuiltCount = count
    self.nodeGrid:Reposition()
    self:UpdateNodeBG(count)
end

function ActivityIntegration10thPreviewSubView:UpdateNodeBG(count)
    if not self.nodeBG then
        return
    end
    if not count then
        count = 0
    end
    if count <= 0 then
        self.nodeBG.width = 0
        return
    end
    self.nodeBG.width = 33 * count + 20
end

function ActivityIntegration10thPreviewSubView:ShowPage(index)
    if not self.pages or #self.pages == 0 then
        return
    end
    if index < 1 then
        index = 1
    elseif #self.pages < index then
        index = #self.pages
    end
    self.pageIndex = index
    for i = 1, #self.nodeCells do
        local cell = self.nodeCells[i]
        local selected = i == index
        if cell.base then
            cell.base:SetActive(not selected)
        end
        if cell.selected then
            cell.selected:SetActive(selected)
        end
    end
    if self.arrowLeft then
        self.arrowLeft:SetActive(1 < index)
    end
    if not self.arrowRight then
        self:LoadPage(self.pages[index])
        return
    end
    self.arrowRight:SetActive(index < #self.pages)
    self:LoadPage(self.pages[index])
end

function ActivityIntegration10thPreviewSubView:ClearCardCells()
    if not self.cardCells then
        return
    end
    for _, cardCell in pairs(self.cardCells) do
        if cardCell then
            cardCell.previewItemId = nil
            if cardCell.SetData then
                cardCell:SetData(nil)
            end
        end
    end
    self.cardCells = {}
    self.cellOriginColors = {}
end

function ActivityIntegration10thPreviewSubView:ClearActCardCell(cellGO)
    local cardCell = self.cardCells and self.cardCells[cellGO]
    if cardCell then
        cardCell.previewItemId = nil
        cardCell:SetData(nil)
    end
    local icon = self:FindComponent("Icon", UISprite, cellGO)
    if icon then
        icon.gameObject:SetActive(true)
    end
end

function ActivityIntegration10thPreviewSubView:LoadPage(pageData)
    self:ClearCardCells()
    if self.pageObj then
        GameObject.Destroy(self.pageObj)
        self.pageObj = nil
    end
    local prefabName, displayCount, acts = ResolveTheme(pageData)
    if not prefabName or not self.pageContainer then
        redlog("十周年预览页Theme无效", pageData and pageData.Theme)
        return
    end
    local obj = self:LoadPreferb_ByFullPath(ResourcePathHelper.UIPart(prefabName),
        self.pageContainer, true)
    if obj then
        obj.name = prefabName
        self.pageObj = obj
        self:RefreshPage(obj, pageData, acts, displayCount)
        return
    end
    redlog("十周年预览页预制缺失", prefabName)
end

function ActivityIntegration10thPreviewSubView:RefreshPage(pageObj, pageData, acts, displayCount)
    local titleLabel = self:FindComponent("TitleLabel", UILabel, pageObj)
    if titleLabel then
        titleLabel.text = pageData.Title or ""
    end
    if not acts then
        acts = {}
    end
    if not displayCount then
        displayCount = #acts
    end
    local pageDuration = pageData.Duration
        or pageData.TFDuration
        or self:GetPageDuration(acts, displayCount)
    local timeLabel = FindWidgetSkipCells(pageObj, "TimeLabel", UILabel)
    if timeLabel then
        timeLabel.text = FormatPageTime(pageDuration)
    end
    for i = 1, MaxCellCount do
        local cellGO = self:FindGO("Cell" .. i, pageObj)
        if cellGO then
            local act = i <= displayCount and acts[i] or nil
            cellGO:SetActive(act ~= nil)
            if act then
                self:RefreshActCell(cellGO, act, pageDuration)
            else
                self:ClearActCardCell(cellGO)
            end
        end
    end
end

function ActivityIntegration10thPreviewSubView:GetActStaticData(actId)
    return Table_ActivityIntegration[actId]
end

function ActivityIntegration10thPreviewSubView:GetActDuration(staticData, pageDuration)
    return GetDuration(staticData)
end

function ActivityIntegration10thPreviewSubView:GetActIntegrationPanel(staticData)
    return ActivityIntegrationProxy.Instance:GetIntegrationPanel(staticData and staticData.Group)
end

function ActivityIntegration10thPreviewSubView:GetPageDuration(acts, displayCount)
    local startTime, endTime = nil
    local count = displayCount or #acts
    for i = 1, count do
        local staticData = self:GetActStaticData(acts[i].id)
        local duration = self:GetActDuration(staticData)
        if duration and duration[1] and duration[2] then
            if not startTime or duration[1] < startTime then
                startTime = duration[1]
            end
            if not endTime or endTime < duration[2] then
                endTime = duration[2]
            end
        end
    end
    if not startTime or not endTime then
        return self:GetActDuration(self.staticData)
    else
        return { startTime, endTime }
    end
end

function ActivityIntegration10thPreviewSubView:GetActDisplayName(staticData)
    if not staticData then
        return ""
    end
    if staticData.TitleName and staticData.TitleName ~= "" then
        return staticData.TitleName
    end
    local misc = staticData.Misc
    if misc and misc.activityName and misc.activityName ~= "" then
        return misc.activityName
    end
    local params = staticData.Params_Inte
    if params and params.ActivityName and params.ActivityName ~= "" then
        return params.ActivityName
    end
    return staticData.TabDesc or ""
end

function ActivityIntegration10thPreviewSubView:RefreshActCell(cellGO, act, pageDuration)
    local staticData = self:GetActStaticData(act.id)
    local duration = self:GetActDuration(staticData, pageDuration)
    local state = GetActPreviewState(staticData, GetRangeState(duration))
    local nameLabel = self:FindComponent("Name", UILabel, cellGO)
    if nameLabel then
        nameLabel.fontSize = 18
        nameLabel.text = self:GetActDisplayName(staticData)
    end
    local cellTime = self:FindComponent("TimeLabel", UILabel, cellGO)
    if cellTime then
        cellTime.depth = 5
        cellTime.text = FormatRange(duration)
    end
    local icon = self:FindComponent("Icon", UISprite, cellGO)
    if icon then
        icon.depth = 2
    end
    local itemId = act.item
    if not itemId then
        itemId = act.Item
    end
    local isCard = itemId and Table_Card and Table_Card[itemId] ~= nil
    local cardCells = self.cardCells or {}
    self.cardCells = cardCells
    local cardCell = self.cardCells[cellGO]
    if isCard then
        if icon then
            icon.gameObject:SetActive(false)
        end
        if not cardCell then
            local parent = icon and icon.transform.parent.gameObject or cellGO
            local cardObj = self:LoadPreferb("cell/ItemCardCell", parent)
            if icon then
                cardObj.transform.localPosition = icon.transform.localPosition
            end
            cardObj.transform.localScale = LuaGeometry.GetTempVector3(0.7, 0.7, 0.7)
            cardCell = ItemCardCell.new(cardObj)
            self.cardCells[cellGO] = cardCell
        end
        cardCell.previewItemId = itemId
        cardCell.previewAsCollector = self:CanShowCollectorCard(itemId, act)
        local cardData = ItemData.new("CardData", itemId)
        if cardCell.previewAsCollector then
            cardData:SetCollector(true)
        end
        cardCell:SetData(cardData)
        local clickTargets = {}
        if cardCell.cardicon then
            table.insert(clickTargets, cardCell.cardicon.gameObject)
        end
        if cardCell.cardQuality then
            table.insert(clickTargets, cardCell.cardQuality.gameObject)
        end
        if cardCell.cardQuality1 then
            table.insert(clickTargets, cardCell.cardQuality1.gameObject)
        end
        if #clickTargets == 0 then
            table.insert(clickTargets, cardCell.gameObject)
        end
        for i = 1, #clickTargets do
            NGUITools.AddWidgetCollider(clickTargets[i])
            if state == "notstart" then
                self:AddClickEvent(clickTargets[i], nil)
            else
                self:AddClickEvent(clickTargets[i],
                    function()
                        self:ShowItemPreviewTip(cardCell.previewItemId, cardCell.cardicon or icon,
                            cardCell.previewAsCollector)
                    end)
            end
        end
    elseif icon and itemId and Table_Item[itemId] then
        self:ClearActCardCell(cellGO)
        local itemData = Table_Item[itemId]
        local setSuc = false
        if itemData.Type == 1200 then
            setSuc = IconManager:SetFaceIcon(itemData.Icon, icon)
            if not setSuc then
                IconManager:SetFaceIcon("boli", icon)
            end
        else
            setSuc = IconManager:SetItemIcon(itemData.Icon, icon)
            if not setSuc then
                IconManager:SetItemIcon("item_45001", icon)
            end
        end
        icon:MakePixelPerfect()
    end
    if icon and itemId and itemId ~= 0 and not isCard then
        NGUITools.AddWidgetCollider(icon.gameObject)
        if state == "notstart" then
            self:AddClickEvent(icon.gameObject, nil)
        else
            self:AddClickEvent(icon.gameObject,
                function()
                    self:ShowItemPreviewTip(itemId, icon)
                end)
        end
    end
    local gotoBtn = self:FindGO("GoToBtn", cellGO)
    local statusInfo = self:FindGO("StatusInfo", cellGO)
    local statusLabel = self:FindComponent("StatusLabel", UILabel, cellGO)
    if statusLabel then
        statusLabel.maxLineCount = 1
    end
    local ongoing = state == "ongoing"
    local showStatus = not ongoing
    if gotoBtn then
        gotoBtn:SetActive(ongoing)
        if ongoing then
            local shortCutPower = act.ShortCutPower
            if not shortCutPower then
                shortCutPower = act.shortcutpower
            end
            local actId = act.id
            local needActPersonalCheck = staticData and staticData.Type == "return_invite"
            self:AddClickEvent(gotoBtn,
                function()
                    if needActPersonalCheck and not IsActivityOpenedForAccount(actId) then
                        MsgManager.ShowMsgByID(43752)
                        return
                    end
                    if shortCutPower then
                        FuncShortCutFunc.Me():CallByID(shortCutPower)
                        if self.container then
                            self.container:CloseSelf()
                        end
                    else
                        self:JumpToActivityTab(actId)
                    end
                end)
        end
    end
    if statusInfo then
        statusInfo:SetActive(showStatus)
    end
    if statusLabel and showStatus then
        statusLabel.text = state == "notstart" and ZhString.ActivityIntegration10thPreview_NotStart
            or ZhString.ActivityIntegration10thPreview_Ended
    end
    local lock = self:FindGO("Lock", cellGO)
    if lock then
        lock:SetActive(state == "notstart")
    end
    self:ApplyExpireStyle(cellGO, nameLabel, state == "ended")
    self:ApplyCellDepth(cellGO)
end

local function SnapshotColor(color)
    return color and { r = color.r, g = color.g, b = color.b, a = color.a } or nil
end

local function ColorFromSnapshot(snapshot)
    if snapshot then
        return Color(snapshot.r, snapshot.g, snapshot.b, snapshot.a)
    else
        return nil
    end
end

local function ColorFromHex(hex)
    local ok, parsed = ColorUtil.TryParseHexString(hex)
    local color = parsed or type(ok) ~= "boolean" and ok or nil
    if color then
        return color
    else
        return Color(tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
            tonumber(hex:sub(5, 6), 16) / 255, 1)
    end
end

local function SetWidgetColor(widget, color)
    if not widget or not color then
        return
    end
    widget.color = color
end

function ActivityIntegration10thPreviewSubView:ApplyExpireStyle(cellGO, nameLabel, ended)
    local timeBgGo = self:FindGO("TimeBg", cellGO)
    local expireMask = self:FindGO("ExpireMask", cellGO)
    self.cellOriginColors = self.cellOriginColors or {}
    local origin = self.cellOriginColors[cellGO]
    if not origin then
        origin = { widgets = {} }
        self.cellOriginColors[cellGO] = origin
    end

    local function remember(widget)
        if not widget or not widget.GetInstanceID then
            return
        end
        local id = widget:GetInstanceID()
        if not origin.widgets[id] then
            origin.widgets[id] = SnapshotColor(widget.color)
        end
        return id
    end

    local function paint(widget, color)
        local id = remember(widget)
        if not widget then
            return
        end
        if not ended or not color then
            if id and origin.widgets[id] then
                SetWidgetColor(widget, ColorFromSnapshot(origin.widgets[id]))
            end
        else
            SetWidgetColor(widget, color)
        end
    end

    local timeColor = ColorFromHex("BBBBBB")
    local nameColor = ColorFromHex("A8A7A7")
    if timeBgGo then
        paint(timeBgGo:GetComponent(UIWidget), timeColor)
    end
    paint(nameLabel, nameColor)
    if not expireMask then
        return
    end
    expireMask:SetActive(ended and true or false)
    do
        local expireWidget = expireMask:GetComponent(UIWidget)
        if expireWidget then
            expireWidget.alpha = 0.5
        end
    end
end

local CellDepths = {
    { name = "Icon", depth = 2 }, { name = "ExpireMask", depth = 3 }, { name = "TimeBg", depth = 4 },
    { name = "TimeLabel", depth = 5 }
}

function ActivityIntegration10thPreviewSubView:ApplyCellDepth(cellGO)
    if not cellGO then
        return
    end
    for i = 1, #CellDepths do
        local info = CellDepths[i]
        local go = self:FindGO(info.name, cellGO)
        if go then
            local widgets = go:GetComponentsInChildren(UIWidget, true)
            if widgets then
                for j = 1, #widgets do
                    widgets[j].depth = info.depth
                end
            end
        end
    end
end

function ActivityIntegration10thPreviewSubView:CanShowCollectorCard(itemId, act)
    if not act then
        return false
    end
    if act.collector ~= 1 and act.Collector ~= 1 then
        return false
    end
    local cardInfo = itemId and Table_Card and Table_Card[itemId]
    if not cardInfo or cardInfo.Collector ~= 1 then
        return false
    end
    local picture = cardInfo.CollectorPicture
    return picture ~= nil and picture ~= ""
end

function ActivityIntegration10thPreviewSubView:ShowItemPreviewTip(itemId, stick, asCollector)
    if not itemId or not Table_Item[itemId] then
        return
    end
    local itemData = ItemData.new("preview", itemId)
    local tipData
    if not asCollector then
        tipData = { itemdata = itemData }
        self:ShowItemTip(tipData, stick, NGUIUtil.AnchorSide.Left, { -200, 0 })
        return
    end
    if self:CanShowCollectorCard(itemId, { collector = 1 }) then
        itemData:SetCollector(true)
    end
    tipData = { itemdata = itemData }
    self:ShowItemTip(tipData, stick, NGUIUtil.AnchorSide.Left, { -200, 0 })
end

function ActivityIntegration10thPreviewSubView:OpenStandaloneActivity(staticData, actId)
    local actType = staticData and staticData.Type
    local view, viewdata = nil
    if actType == 1051 or actType == "1051" then
        view = PanelConfig.BattleFundView
    elseif actType == 1013 or actType == "1013" then
        view = PanelConfig.MiniROView
    elseif actType == 1043 or actType == "1043" then
        if Game.Myself.data.userdata:Get(UDEnum.ROLELEVEL) < 12 then
            MsgManager.ShowMsgByID(3250)
            return true
        end
        view = PanelConfig.DayloginNewbiePanel
        local tbl = {}
        tbl.id = staticData.ID or actId
        viewdata = tbl
    end
    if not view or not self.container then
        return false
    end
    self.container:sendNotification(UIEvent.JumpPanel, { view = view, viewdata = viewdata })
    return true
end

function ActivityIntegration10thPreviewSubView:JumpToActivityTab(actId)
    local parent = self.parentView or self.container
    if parent and parent.tabSelectListCtrl and parent.handleClickTabCell then
        local cells = parent.tabSelectListCtrl:GetCells()
        for i = 1, #cells do
            if cells[i].id == actId then
                parent:handleClickTabCell(cells[i])
                return
            end
        end
    end
    local staticData = self:GetActStaticData(actId)
    if not staticData or not self.container then
        return
    end
    if self:OpenStandaloneActivity(staticData, actId) then
        return
    end
    if staticData.Group then
        local panel = self:GetActIntegrationPanel(staticData)
        self.container:sendNotification(UIEvent.JumpPanel,
            { view = panel, viewdata = { group = staticData.Group, tab = actId } })
        return
    end
    redlog("十周年预览活动没有可跳转的整合页签", actId, staticData.Type)
end

function ActivityIntegration10thPreviewSubView:OnExit()
    self:ClearCardCells()
    if self.pageObj then
        GameObject.Destroy(self.pageObj)
        self.pageObj = nil
    end
    ActivityIntegration10thPreviewSubView.super.OnExit(self)
end
