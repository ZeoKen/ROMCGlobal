-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/PropTypeTip.txt

autoImport("BaseTip")
autoImport("PropTypeCell")
PropTypeTip = class("PropTypeTip", BaseTip)
local tempVector3 = LuaVector3.Zero()

function PropTypeTip:Init()
    PropTypeTip.super.Init(self)
    self.propDatas = {}
    self.customProps = {}
    self.qualityProps = {}
    self:initView()
end

function PropTypeTip:initView()
    self:initPropGrid()
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    self:AddButtonEvent("ConfirmBtn",
        function()
            self:CloseSelf()
        end)
    self:AddButtonEvent("ResetBtn",
        function()
            self:OnResetBtnClick()
        end)
    self.firstContent = self:FindGO("firstContent")
    self.secondContent = self:FindGO("secondContent")
    self.leftSliderWidget = self:FindComponent("leftSliderCt", UIWidget)
    local ResetBtnLabel = self:FindComponent("ResetBtnLabel", UILabel)
    ResetBtnLabel.text = ZhString.SetViewSecurityPage_SecurityResetBtnText
    self.ConfirmBtnLabel = self:FindComponent("ConfirmBtnLabel", UILabel)
    self.ConfirmBtnLabel.text = ZhString.CommonZhString_Close
    local firstContentTitle = self:FindComponent("firstContentTitle", UILabel)
    firstContentTitle.text = ZhString.AdventureHomePage_PropTitle
    local secondContentTitle = self:FindComponent("secondContentTitle", UILabel)
    secondContentTitle.text = ZhString.AdventureHomePage_PropKeyworkTitle
    self.ConfirmBtnBg = self:FindComponent("ConfirmBtnbg", UISprite)
    self.emptyCt = self:FindGO("emptyCt")
    local emptyDes = self:FindComponent("emptyDes", UILabel)
    emptyDes.text = ZhString.AdventureHomePage_PropKeyEmptyTitle
    self:Show(self.emptyCt)
end

function PropTypeTip:initPropGrid()
    self.customContent = self:FindGO("customContent")
    self.customContentLabel = self:FindComponent("title", UILabel, self.customContent)
    local grid = self:FindComponent("customPropGrid", UIGrid)
    self.customPropGrid = UIGridListCtrl.new(grid, PropTypeCell, "PropTypeCell")
    self.customPropGrid:AddEventListener(MouseEvent.MouseClick, self.CustomPropClick, self)
    grid = self:FindComponent("PropTypeGrid", UIGrid)
    self.propGrid = UIGridListCtrl.new(grid, PropTypeCell, "PropTypeCell")
    self.propGrid:AddEventListener(MouseEvent.MouseClick, self.PropClick, self)
    grid = self:FindComponent("KeywordGrid", UIGrid)
    self.keyworkGrid = UIGridListCtrl.new(grid, PropTypeCell, "PropTypeCell")
    self.keyworkGrid:AddEventListener(MouseEvent.MouseClick, self.KeyworkClick, self)
end

function PropTypeTip:InitQualityContent()
    if self.qualityContent then
        return
    end
    self.qualityContent = self:FindGO("qualityContent")
    self.qualityContentLabel = self:FindComponent("title", UILabel, self.qualityContent)
    local grid = self:FindComponent("qualityPropGrid", UIGrid, self.qualityContent)
    self.qualityPropGrid = UIGridListCtrl.new(grid, PropTypeCell, "PropTypeCell")
    self.qualityPropGrid:AddEventListener(MouseEvent.MouseClick, self.QualityPropClick, self)
end

function PropTypeTip:RefreshCloseBounds()
    self.closecomp:ReCalculateBound()
    TimeTickManager.Me():CreateOnceDelayTick(16,
        function(owner)
            if not owner.gameObject
                or Slua.IsNull(owner.gameObject)
                or not owner.gameObject.activeInHierarchy then
                return
            end
            if owner.leftSliderWidget then
                owner.leftSliderWidget:ResetAndUpdateAnchors()
            end
            owner.closecomp:ReCalculateBound()
        end,
        self)
end

function PropTypeTip:ChooseEvent()
    local cells = self.customPropGrid:GetCells()
    local customs = {}
    for i = 1, #cells do
        local cell = cells[i]
        if cell.isSelected then
            customs[#customs + 1] = cell.id
        end
    end
    local qualities = {}
    if self.qualityPropGrid then
        cells = self.qualityPropGrid:GetCells()
        for i = 1, #cells do
            local cell = cells[i]
            if cell.isSelected then
                qualities[#qualities + 1] = cell.id
            end
        end
    end
    cells = self.keyworkGrid:GetCells()
    local tb = {}
    for i = 1, #cells do
        local single = cells[i]
        if single.isSelected then
            tb[#tb + 1] = single.data
        end
    end
    if self.callback then
        self.callback(self.callbackParam, customs, self.PropData, tb, qualities)
    end
end

function PropTypeTip:PropClick(ctr)
    if not ctr or not ctr.data then
        self:Show(self.emptyCt)
        return
    end
    if ctr.isSelected then
        ctr:SetIsSelect(false)
        self:SetKeyWords(nil)
    else
        ctr:SetIsSelect(true)
        local cells = self.propGrid:GetCells()
        for i = 1, #cells do
            if cells[i] ~= ctr then
                cells[i]:SetIsSelect(false)
            end
        end
        self:SetKeyWords(ctr.data)
    end
    self:ChooseEvent()
end

local keyWordDatas = {}

function PropTypeTip:SetKeyWords(propData)
    TableUtility.ArrayClear(keyWordDatas)
    local datas = propData and AdventureDataProxy.Instance:getKeywords(propData.id, propData)
    if datas and datas.subTable then
        for k, v in pairs(datas.subTable) do
            for k1, v1 in pairs(v) do
                keyWordDatas[#keyWordDatas + 1] = v1
            end
        end
    end
    self.keyworkGrid:ResetDatas(keyWordDatas)
    local cells = self.keyworkGrid:GetCells()
    for i = 1, #cells do
        cells[i]:SetIsSelect(false)
    end
    self.emptyCt:SetActive(#keyWordDatas == 0)
    self.PropData = datas
end

function PropTypeTip:CustomPropClick(cell)
    if cell and cell.data then
        cell:SetIsSelect(not cell.isSelected)
    end
    self:ChooseEvent()
end

function PropTypeTip:QualityPropClick(cell)
    if cell and cell.data then
        cell:SetIsSelect(not cell.isSelected)
    end
    self:ChooseEvent()
end

function PropTypeTip:KeyworkClick(ctr)
    if ctr and ctr.data then
        ctr:SetIsSelect(not ctr.isSelected)
        self:ChooseEvent()
    end
end

function PropTypeTip:SetPos(pos)
    if self.gameObject == nil then
        self.pos = pos
    else
        local p = self.gameObject.transform.position
        pos.z = p.z
        self.gameObject.transform.position = pos
    end
end

function PropTypeTip:SetData(data)
    TableUtility.ArrayClear(self.customProps)
    TableUtility.ArrayClear(self.qualityProps)
    self.callback = data.callback
    self.callbackParam = data.param
    self.customContentLabel.text = data.customTitle or ""
    local pairs2 = pairs
    local value = data.customProps or {}
    for id, name in pairs2(value) do
        self.customProps[#self.customProps + 1] = { id = id, name = name }
    end
    if data.qualityProps then
        self:InitQualityContent()
        self.qualityContentLabel.text = data.qualityTitle or ""
    end
    local pairs3 = pairs
    local value2 = data.qualityProps or {}
    for id, name in pairs3(value2) do
        self.qualityProps[#self.qualityProps + 1] = { id = id, name = name }
    end
    table.sort(self.qualityProps,
        function(l, r)
            return l.id < r.id
        end)
    self.type = data.type
    self.tabID = data.tabID
    self:initData()
    self:SelectProps(data.curCustomProps, data.curPropData, data.curKeys, data.curQualityProps)
    self:RefreshCloseBounds()
end

function PropTypeTip:initData()
    if not self.customProps or not (0 < #self.customProps) then
        self.customContent:SetActive(false)
        self.customPropGrid:ResetDatas({})
    else
        self.customContent:SetActive(true)
        self.customPropGrid:ResetDatas(self.customProps)
    end
    if not self.qualityContent or not self.qualityProps or not (0 < #self.qualityProps) then
        if self.qualityContent then
            self.qualityContent:SetActive(false)
            self.qualityPropGrid:ResetDatas({})
        end
    else
        self.qualityContent:SetActive(true)
        self.qualityPropGrid:ResetDatas(self.qualityProps)
    end
    local bd = NGUIMath.CalculateRelativeWidgetBounds(self.customContent.transform)
    local height = bd.size.y
    local x, y, z = LuaGameObject.GetLocalPosition(self.customContent.transform)
    y = y - height - 30
    if self.qualityContent and self.qualityContent.activeSelf then
        local x1, y1, z1 = LuaGameObject.GetLocalPosition(self.qualityContent.transform)
        LuaVector3.Better_Set(tempVector3, x1, y, z1)
        self.qualityContent.transform.localPosition = tempVector3
        bd = NGUIMath.CalculateRelativeWidgetBounds(self.qualityContent.transform)
        height = bd.size.y
        local localPosition, localPosition2, localPosition3 = LuaGameObject.GetLocalPosition(self.qualityContent.transform)
        y = localPosition2
        y = y - height - 30
    end
    do
        local x1, y1, z1 = LuaGameObject.GetLocalPosition(self.firstContent.transform)
        LuaVector3.Better_Set(tempVector3, x1, y, z1)
        self.firstContent.transform.localPosition = tempVector3
        TableUtility.ArrayClear(self.propDatas)
        local config = GameConfig.AdventurePropClassify
        local single, typeLimitMatch, tabLimitMatch = nil
        for i = 1, #config do
            single = config[i]
            typeLimitMatch = true
            if single.TypeLimit then
                if type(single.TypeLimit) == "table" then
                    typeLimitMatch = 0 < TableUtility.ArrayFindIndex(single.TypeLimit, self.type)
                else
                    typeLimitMatch = single.TypeLimit == self.type
                end
            end
            tabLimitMatch = true
            if single.TabLimit then
                if type(single.TabLimit) == "table" then
                    tabLimitMatch = 0 < TableUtility.ArrayFindIndex(single.TabLimit, self.tabID)
                else
                    tabLimitMatch = single.TabLimit == self.tabID
                end
            end
            if typeLimitMatch and tabLimitMatch then
                self.propDatas[#self.propDatas + 1] = single
            end
        end
        self.propGrid:ResetDatas(self.propDatas)
        bd = NGUIMath.CalculateRelativeWidgetBounds(self.firstContent.transform)
        height = bd.size.y
        local localPosition, localPosition2, localPosition3 = LuaGameObject.GetLocalPosition(self.firstContent.transform)
        y = localPosition2
        y = y - height - 30
        local localPosition4, localPosition5, localPosition6 = LuaGameObject.GetLocalPosition(self.secondContent.transform)
        z1 = localPosition6
        x1 = localPosition4
        LuaVector3.Better_Set(tempVector3, x1, y, z1)
        self.secondContent.transform.localPosition = tempVector3
    end
end

function PropTypeTip:SelectValues(propData, keys)
    if not propData then
        return
    end
    local cells = self.propGrid:GetCells()
    if not cells then
        return
    end
    for i = 1, #cells do
        if cells[i].data.id == propData.propId then
            cells[i]:SetIsSelect(true)
            self:SetKeyWords(cells[i].data)
            if not keys then
                break
            end
            local keyCells = self.keyworkGrid:GetCells()
            if not keyCells then
                break
            end
            for j = 1, #keys do
                for x = 1, #keyCells do
                    if keyCells[x].data == keys[j] then
                        keyCells[x]:SetIsSelect(true)
                    end
                end
            end
            break
        end
    end
end

function PropTypeTip:AddIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function PropTypeTip:CloseSelf(data)
    if not self.callback or not data then
        self.PropData = nil;
        ((TipsView.Me())):HideCurrent()
        return
    end
    do
        local cells = self.keyworkGrid:GetCells()
        local tb = {}
        for i = 1, #cells do
            local single = cells[i]
            if single.isSelected then
                tb[#tb + 1] = single.data
            end
        end
        self.callback(self.callbackParam, data, tb)
        self.PropData = nil;
        ((TipsView.Me())):HideCurrent()
    end
end

function PropTypeTip:DestroySelf()
    if not Slua.IsNull(self.gameObject) then
        GameObject.Destroy(self.gameObject)
    end
end

function PropTypeTip:SelectProps(curCustomProps, props, keys, curQualityProps)
    if curCustomProps then
        local cells = self.customPropGrid:GetCells()
        for i = 1, #cells do
            local cell = cells[i]
            if 0 < TableUtility.ArrayFindIndex(curCustomProps, cell.id) then
                cell:SetIsSelect(true)
            end
        end
    end
    if not curQualityProps or not self.qualityPropGrid then
        self:SelectValues(props, keys)
        return
    end
    do
        local cells = self.qualityPropGrid:GetCells()
        for i = 1, #cells do
            local cell = cells[i]
            if 0 < TableUtility.ArrayFindIndex(curQualityProps, cell.id) then
                cell:SetIsSelect(true)
            end
        end
        self:SelectValues(props, keys)
    end
end

function PropTypeTip:OnResetBtnClick()
    local cells = self.customPropGrid:GetCells()
    for i = 1, #cells do
        cells[i]:SetIsSelect(false)
    end
    if self.qualityPropGrid then
        cells = self.qualityPropGrid:GetCells()
        for i = 1, #cells do
            cells[i]:SetIsSelect(false)
        end
    end
    cells = self.propGrid:GetCells()
    for i = 1, #cells do
        cells[i]:SetIsSelect(false)
    end
    self.keyworkGrid:ResetDatas({})
    self:Show(self.emptyCt)
    if self.callback then
        self.callback(self.callbackParam)
    end
    self.PropData = nil
end
