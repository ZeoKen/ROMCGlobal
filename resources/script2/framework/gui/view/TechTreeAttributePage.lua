-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/TechTreeAttributePage.txt

autoImport("TechTreeAttributeCombineCell")
autoImport("TechTreeToyPage")
TechTreeAttributePage = class("TechTreeAttributePage", SubView)
TechTreeAttributePage.ColumnNum = 3
TechTreeAttributePage.MapToggle = { [102] = 1, [105] = 2 }

function TechTreeAttributePage:Init()
    self:ReLoadPerferb("view/TechTreeAttributePage")
    self.trans:SetParent(self.container.pageContainer.transform, false)
    self:FindObjs()
    self:InitData()
    self:InitPage()
    self:AddEvents()
end

function TechTreeAttributePage:FindObjs()
    self.noneTip = self:FindGO("NoneTip")
    self.catTex = self:FindComponent("Cat", UITexture)
    self.grid = self:FindComponent("Grid", UIGrid)
    self.scrollView = self:FindComponent("ScrollView", UIScrollView)
    self.panel = self.scrollView.panel
    self.toggles = self:FindGO("Toggles")
    self.toggles:SetActive(false)
end

function TechTreeAttributePage:InitData()
    self.treeId = self.container.treeId or 3
    self.mapHeaderData = { header = ZhString.TechTree_AttributeMapTab }
    self.fieldHeaderData = { header = ZhString.TechTree_FieldBuff }
    self.personalHeaderData = { header = ZhString.TechTree_AttributePersonalTab }
end

function TechTreeAttributePage:InitPage()
    self.catTexName = "pic_jiali"
    self.attrCtl = UIGridListCtrl.new(self.grid, TechTreeAttributeCombineCell,
        "TechTreePageCombineCell")
    self.attrCtl:AddEventListener(MouseEvent.MouseClick, self.OnMouseClick, self)
    local _, h = UIManagerProxy.Instance:GetMyMobileScreenSize()
    local tmpClipRegion = self.panel.baseClipRegion
    tmpClipRegion.w = h - 100
    self.panel.baseClipRegion = tmpClipRegion
    local tempV3 = LuaGeometry.GetTempVector3(LuaGameObject.GetLocalPosition(self.grid.transform))
    tempV3.y = h / 2 - 43
    self.grid.transform.localPosition = tempV3
    self.hideMapAttr = false
    self.hideFieldAttr = false
    self.hidePersonalAttr = false
end

function TechTreeAttributePage:AddEvents()
    self:AddListenEvt(ServiceEvent.TechTreeCmdTechTreeUnlockLeafCmd, self.UpdatePage)
end

local function getAttributeState(staticData)
    if 0 < TableUtility.ArrayFindIndex(TechTreeMapEffectTypes, staticData.Type)
        or 0 < TableUtility.ArrayFindIndex(TechTreeFieldEffectType, staticData.Type) then
        return TechTreeAttributeCellState.Map
    end
    if 0 < TableUtility.ArrayFindIndex(TechTreePersonalEffectTypes, staticData.Type) then
        return TechTreeAttributeCellState.Personal
    end
    if staticData.Type == 4 then
        return TechTreeAttributeCellState.Personal
    end
    LogUtility.WarningFormat("Cannot get TechTreeAttributeCellState of TechTreeEffect id:{0}",
        staticData.id)
end

local function getAttributeValue(staticData, state)
    if not state then
        state = getAttributeState(staticData)
    end
    if not state then
        return
    end
    local prop, value, isfakevalue = nil
    if state == TechTreeAttributeCellState.Map then
        local ratio = staticData.Params.ratio
        if ratio then
            value = ratio
        else
            local Param
            if staticData.Params[1] then
                local ratio2 = staticData.Params[1].ratio
                if ratio2 then
                    value = ratio2
                else
                    Param = staticData.Params[1]
                    value = Param and staticData.Params[1].extra_ratio
                end
            else
                Param = staticData.Params[1]
                value = Param and staticData.Params[1].extra_ratio
            end
        end
        if value then
            return value, true
        end
        if staticData.Type == "map_buff" then
            if not GameConfig.TechTree.MapBuffTexture
                or not GameConfig.TechTree.MapBuffTexture[staticData.id] then
                local buffIds = staticData.Params.buffid
                if type(buffIds) == "table" then
                    for k, v in pairs(Table_Buffer[ buffIds[1] ].BuffEffect) do
                        if type(v) == "number" then
                            prop, value = k, v
                            break
                        end
                    end
                end
            else
                isfakevalue = GameConfig.TechTree.MapBuffTexture[staticData.id].IsPercent
                value = GameConfig.TechTree.MapBuffTexture[staticData.id].Value
            end
        else
            if staticData.Type == "produce_speed" then
                return staticData.Params.speed, false
            end
            if staticData.Type == "produce_upperlimit" then
                return staticData.Params.num, false
            end
        end
    elseif state == TechTreeAttributeCellState.Personal then
        prop, value = next(staticData.Params)
    end
    local propData = prop and Game.Config_PropName[prop]
    if propData then
        return value, propData.IsPercent == 1 or false
    end
    if not isfakevalue then
        LogUtility.WarningFormat("Cannot get RoleData with VarName:{0} of TechTreeEffect id:{1}",
            prop, staticData.id)
        return
    end
    return value, isfakevalue == 1 or false
end

local function createTempAttribute(staticData)
    local a = {}
    a.state = getAttributeState(staticData)
    local value, isPercent = getAttributeValue(staticData, a.state)
    a.isPercent = isPercent
    a.value = value
    a.desc = staticData.Desc
    return a
end

local tbl = {}
local tbl2 = {}
local tempAttributes = {}

function TechTreeAttributePage:AddUnlockedEffects(cacheArr, effectGetFuncKey, headerData,
    hideAttrKey)
    local Instance = TechTreeProxy.Instance
    local oldCacheEffCount = #cacheArr
    local effects, reunited, group = Instance[effectGetFuncKey](Instance, self.treeId)
    if not effects or not (0 < #effects) then
        return #cacheArr - oldCacheEffCount
    end
    headerData.hide = self[hideAttrKey]
    TableUtility.ArrayPushBack(cacheArr, headerData)
    TableUtility.ArrayClear(tbl)
    TableUtility.TableClear(tbl2)
    TableUtility.TableClear(tempAttributes)
    if self[hideAttrKey] then
        return #cacheArr - oldCacheEffCount
    end
    for i = 1, #effects do
        group = effects[i].GroupId
        if group then
            if tbl2[group] then
                tbl2[group].value = tbl2[group].value + getAttributeValue(effects[i]) or 0
            else
                tbl2[group] = createTempAttribute(effects[i])
                TableUtility.ArrayPushBack(tbl, group)
            end
        else
            TableUtility.ArrayPushBack(tempAttributes, createTempAttribute(effects[i]))
        end
    end
    table.sort(tbl)
    for i = 1, #tbl do
        TableUtility.ArrayPushBack(tempAttributes, tbl2[ tbl[i] ])
    end
    reunited = self:ReUnitData(tempAttributes)
    for i = 1, #reunited do
        TableUtility.ArrayPushBack(cacheArr, reunited[i])
    end
    return #cacheArr - oldCacheEffCount
end

function TechTreeAttributePage:UpdatePage()
    local array = ReusableTable.CreateArray()
    local effectCount = 0
        + self:AddUnlockedEffects(array, "GetUnlockedMapEffects", self.mapHeaderData, "hideMapAttr")
        + self:AddUnlockedEffects(array, "GetUnlockedFieldEffects", self.fieldHeaderData,
            "hideFieldAttr")
        + self:AddUnlockedEffects(array, "GetUnlockedPersonalEffects", self.personalHeaderData,
            "hidePersonalAttr")
    self.noneTip:SetActive(effectCount == 0)
    local gameObject = self.scrollView.gameObject
    gameObject:SetActive(0 < effectCount)
    if 0 < effectCount then
        self.attrCtl:ResetDatas(array)
    end
    ReusableTable.DestroyAndClearArray(array)
    self.scrollView:ResetPosition()
end

local reunited = {}

function TechTreeAttributePage:ReUnitData(datas)
    TableUtility.TableClear(reunited)
    local i1, i2 = nil
    if not datas or not (0 < #datas) then
        return reunited
    end
    for i = 1, #datas do
        i1 = math.floor((i - 1) / TechTreeAttributePage.ColumnNum) + 1
        i2 = math.floor((i - 1) % TechTreeAttributePage.ColumnNum) + 1
        local value = reunited[i1] or {}
        reunited[i1] = value
        reunited[i1][i2] = datas[i]
    end
    return reunited
end

function TechTreeAttributePage:OnEnter()
    TechTreeAttributePage.super.OnEnter(self)
    PictureManager.Instance:SetUI(self.catTexName, self.catTex)
end

function TechTreeAttributePage:OnActivate()
    self:UpdatePage()
end

function TechTreeAttributePage:OnExit()
    PictureManager.Instance:UnLoadUI(self.catTexName, self.catTex)
    TechTreeAttributePage.super.OnExit(self)
end

function TechTreeAttributePage:OnMouseClick(str)
    if str == ZhString.TechTree_AttributeMapTab then
        self.hideMapAttr = not self.hideMapAttr
    elseif str == ZhString.TechTree_AttributePersonalTab then
        self.hidePersonalAttr = not self.hidePersonalAttr
    elseif str == ZhString.TechTree_FieldBuff then
        self.hideFieldAttr = not self.hideFieldAttr
    end
    self:UpdatePage()
end
