-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WorldMapAreaCell.txt

local baseCell = autoImport("BaseCell")
WorldMapAreaCell = class("WorldMapAreaCell", baseCell)
autoImport("ActivityMapSymbolCell")
local tempTable = {}
local SYMBOL_PATH = ResourcePathHelper.UICell("WorldMapAreaCell_Symbols")

function WorldMapAreaCell:Init()

end

function WorldMapAreaCell:InitCells()
    if self.inited then
        return
    end
    self.inited = true
    self.mask = self:FindGO("Mask")
    self:LoadPreferb_ByFullPath(SYMBOL_PATH, self.gameObject)
    self.mapSymbols = self:FindGO("MapSymbols")
    self.mapName = self:FindComponent("MapName", UILabel, self.mapSymbols)
    self.sealSymbol = self:FindComponent("SealSymbol", UISprite, self.mapSymbols)
    local questSymbolGridGO = self:FindGO("QuestGrid", self.mapSymbols)
    self.questSymbolGrid = questSymbolGridGO:GetComponent(UIGrid)
    self.questSymbol1 = self:FindGO("Symbol1", questSymbolGridGO)
    self.questSymbol2 = self:FindGO("Symbol2", questSymbolGridGO)
    self.questSymbol3 = self:FindGO("Symbol3", questSymbolGridGO)
    self.memberSymbol = self:FindGO("MemberSymbol", self.mapSymbols)
    self.memberNum = self:FindComponent("MemberNum", UILabel, self.mapSymbols)
    self:SetEvent(self.gameObject,
        function()
            if type(self.data) == "table" and self.data.isactive then
                self:PassEvent(MouseEvent.MouseClick, self)
            end
        end)
    local grid = self:FindComponent("ActivityGrid", UIGrid)
    self.activityCtl = UIGridListCtrl.new(grid, ActivityMapSymbolCell, "ActivityMapSymbolCell")
    self.effectContainer = self:FindComponent("EffectContainer", ChangeRqByTex)
    self.lv = self:FindGO("Lv"):GetComponent(UILabel)
end

function WorldMapAreaCell:SetData(data)
    self.data = data
    if type(data) ~= "table" then
        self:SetCellInfoActive(false)
        self:IsExplored(false)
        self:UpdateMapGuide()
        return
    end
    self:InitCells()
    self.index = nil
    self.mNum = 0
    self.memberSymbol:SetActive(false)
    if data.isactive then
        self.index = data.staticData.Position[1] * data.staticData.Position[2]
        self:SetCellInfoActive(true)
        self.mapName.text = data.staticData.NameZh
        self:IsExplored(true)
    else
        self.index = data
        self:SetCellInfoActive(false)
        self:IsExplored(false)
    end
    self:UpdateQuestSymbol()
    self:UpdateSealSymbol()
    self:UpdateMapActivitys()
    self:UpdateLevelRange()
    self:UpdateMapGuide()
end

function WorldMapAreaCell:UpdateQuestSymbol()
    self.questSymbol1:SetActive(false)
end

function WorldMapAreaCell:UpdateLevelRange()
    local minLevel, maxLevel = nil
    local childMaps = self.data.childMaps
    if childMaps then
        for i = 1, #childMaps do
            local mapId = childMaps[i].id
            local mapInfo = Table_Map[mapId]
            if mapInfo then
                local lvRange = mapInfo.LvRange
                if lvRange[1] then
                    if not minLevel or lvRange[1] < minLevel then
                        minLevel = lvRange[1]
                    end
                    if not maxLevel or maxLevel < lvRange[2] then
                        maxLevel = lvRange[2]
                    end
                end
            end
        end
    end
    if not minLevel or not maxLevel then
        self.lv.text = ""
    else
        local formatStr = "Lv%s~%s"
        self.lv.text = string.format(formatStr, minLevel, maxLevel)
    end
end

function WorldMapAreaCell:IsExplored(v)
    if not self.inited then
        return
    end
    if v then
        if self.data then
            self.mapName.text = self.data.staticData.NameZh
        end
        self:Hide(self.mask)
    else
        self.mapName.text = ""
        self:Show(self.mask)
    end
end

local tempV3 = LuaVector3()

function WorldMapAreaCell:AddMapTeamMember()
    if not self.inited then
        return
    end
    self.mNum = self.mNum + 1
    self:Show(self.memberSymbol)
    self.memberNum.text = self.mNum
    if self.sealSymbol.gameObject.activeSelf then
        LuaVector3.Better_Set(tempV3, 42, 0, 0)
        self.sealSymbol.transform.localPosition = tempV3
    end
end

function WorldMapAreaCell:SetCellInfoActive(isVisible)
    if self.inited then
        self.mapSymbols:SetActive(isVisible)
        return
    else
        return
    end
end

function WorldMapAreaCell:UpdateSealSymbol()
    if not self.inited then
        return
    end
    self.sealSymbol.gameObject:SetActive(false)
    LuaVector3.Better_Set(tempV3, 42, 42, 0)
    self.sealSymbol.transform.localPosition = tempV3
    local hasSeal, issealing = self:CheckHasSealByMapId(self.data.mapid)
    if hasSeal then
        self.sealSymbol.gameObject:SetActive(true)
        if issealing then
            self.sealSymbol.spriteName = "seal_icon_02"
            return
        end
        self.sealSymbol.spriteName = "seal_icon_01"
    end
    local childMaps = self.data.childMaps
    if type(childMaps) ~= "table" then
        return
    end
    for i = 1, #childMaps do
        local childid = childMaps[i] and childMaps[i].id
        hasSeal, issealing = self:CheckHasSealByMapId(childid)
        if hasSeal then
            self.sealSymbol.gameObject:SetActive(true)
            if issealing then
                self.sealSymbol.spriteName = "seal_icon_02"
                return
            end
            self.sealSymbol.spriteName = "seal_icon_01"
        end
    end
end

function WorldMapAreaCell:CheckHasSealByMapId(mapid)
    local hasSeal = false
    local issealing = false
    local sealData = SealProxy.Instance:GetSealData(mapid)
    if not sealData then
        return hasSeal, issealing
    end
    for _, item in pairs(sealData.itemMap) do
        hasSeal = true
        if item.issealing then
            issealing = true
            break
        end
    end
    return hasSeal, issealing
end

function WorldMapAreaCell:GetNowAreaActivityDatas()
    if self.activityDatas then
        TableUtility.ArrayClear(self.activityDatas)
    else
        self.activityDatas = {}
    end
    TableUtility.TableClear(tempTable)
    local p_Events = FunctionActivity.Me():GetMapEvents(self.data.mapid)
    for etype, edata in pairs(p_Events) do
        if edata.running and edata:GetMapInfo() then
            tempTable[etype] = edata
        end
    end
    local childMaps = self.data.childMaps
    if childMaps then
        for i = 1, #childMaps do
            local c_Events = FunctionActivity.Me():GetMapEvents(childMaps[i].id)
            for etype, edata in pairs(c_Events) do
                if edata:InRunningTime() and edata:GetMapInfo() then
                    tempTable[etype] = edata
                end
            end
        end
    end
    for etype, edata in pairs(tempTable) do
        table.insert(self.activityDatas, edata)
    end
    return self.activityDatas
end

function WorldMapAreaCell:UpdateMapActivitys()
    if self.inited then
        self.activityCtl:ResetDatas(self:GetNowAreaActivityDatas())
        return
    else
        return
    end
end

function WorldMapAreaCell:UpdateMapGuide()
    local matched = false
    local guideMapId, symbolType = ((FunctionGuide.Me())):GetGuildMapId()
    if guideMapId ~= nil and type(self.data) == "table" then
        matched = guideMapId == self.data.mapid
        if matched == false then
            local childMaps = self.data.childMaps
            if childMaps ~= nil then
                for i = 1, #childMaps do
                    if childMaps[i].id == guideMapId then
                        matched = true
                        break
                    end
                end
            end
        end
    end
    if matched == true then
        if self.guildGO == nil then
            local effectPath = ResourcePathHelper.EffectUI("71MapIndicates")
            self.guildGO = Game.AssetManager_UI:CreateAsset(effectPath, self.gameObject)
            LuaVector3.Better_Set(tempV3, 2, 2, 2)
            self.guildGO.transform.localScale = tempV3
            self.effectContainer:AddChild(self.guildGO.gameObject)
        end
    else
        self:RemoveGuideGO()
    end
end

function WorldMapAreaCell:RemoveGuideGO()
    if self.guildGO then
        GameObject.Destroy(self.guildGO)
        self.guildGO = nil
    end
end
