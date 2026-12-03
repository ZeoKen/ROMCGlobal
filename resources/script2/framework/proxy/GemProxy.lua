-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/GemProxy.txt

autoImport("GemPageData")
autoImport("UserGemInfo")
autoImport("GemSecretLandData")
GemProxy = class("GemProxy", pm.Proxy)
GemProxy.MultiComposeRowCount = 10
GemProxy.PageSkillCellCountSaveKey = "GemPageSkillCellCount"
GemProxy.PackageCheck = { 14, 15, 21 }
GemProxy.BannedQualityFuncStateId = 149
GemProxy.SculptNeedGemSpriteNames = {
    "Rune_iconS_attack",
    "Rune_iconS_life",
    "Rune_iconS_special",
    [0] = "Rune_iconS_white"
}
local bagIns, tempTable, tempArr, arrayPushBack, arrayFindIndex, arrayClear, tableClear, tableShallowCopy = nil
local maxInt = 2147483648.0

local function _GemEffectSortFunc(l, r)
    return l.id < r.id
end

local function _SameNameEmbeddedPredicate(key, data, itemData)
    return GemProxy.CheckIsSameName(data, itemData)
end

local function _NewGemResultComparer(l, r)
    local skillQualityFromItemData = GemProxy.GetSkillQualityFromItemData(l)
    l = skillQualityFromItemData or 0
    local skillQualityFromItemData2 = GemProxy.GetSkillQualityFromItemData(r)
    r = skillQualityFromItemData2 or 0
    return r < l
end

local function _SkillQualityAndProfessionPredicate(item, q, p, favorToggle)
    if not GemProxy.CheckContainsGemSkillData(item) then
        return false
    end
    if not GemProxy.CheckCharIdIsValid(item.gemSkillData) then
        return false
    end
    if favorToggle and favorToggle.value and not GemProxy.CheckIsFavorite(item) then
        return false
    end
    local id = item.staticData and item.staticData.id
    local staticGemData = item.staticData and Table_GemRate[id]
    if not staticGemData then
        return false
    end
    local result = type(q)
    local pType = type(p)
    local qualityFlag
    if result == "nil" then
        qualityFlag = true
    elseif result == "table" then
        if not next(q) or 0 < arrayFindIndex(q, staticGemData.Quality) then
            qualityFlag = true
        elseif result == "number" then
            qualityFlag = q == 0 or staticGemData.Quality == q
        else
            qualityFlag = false
        end
    elseif result == "number" then
        qualityFlag = q == 0 or staticGemData.Quality == q
    else
        qualityFlag = false
    end
    local profFlag
    if pType == "nil" then
        profFlag = true
    elseif pType == "table" then
        if next(p) then
            profFlag = GemProxy.Instance:CheckIfSkillGemHasSameProfessions(id, p)
            if not profFlag then
                if pType == "number" then
                    profFlag = GemProxy.Instance:CheckIfSkillGemIncludesProfession(id, p)
                else
                    profFlag = false
                end
            end
        else
            profFlag = true
        end
    elseif pType == "number" then
        profFlag = GemProxy.Instance:CheckIfSkillGemIncludesProfession(id, p)
    else
        profFlag = false
    end
    return qualityFlag and profFlag
end

local function _AttributeTypePredicate(item, t, includeExpStone)
    if GemProxy.CheckIsAttrExpStone(item) then
        return includeExpStone == true
    end
    if not GemProxy.CheckContainsGemAttrData(item) then
        return false
    end
    if not GemProxy.CheckCharIdIsValid(item.gemAttrData) then
        return false
    end
    if not t or t == 0 then
        return true
    end
    return item.gemAttrData:GetStaticDataOfCurLevel().Type == t
end

local function _SecretLandTypePredicate(item, t, favorToggle)
    if not GemProxy.CheckContainsGemSecretLandData(item) then
        return false
    end
    if not GemProxy.CheckCharIdIsValid(item.secretLandDatas) then
        return false
    end
    if favorToggle and favorToggle.value and not GemProxy.CheckIsFavorite(item) then
        return false
    end
    if GemProxy.Instance:IsEmbedded(item.id) then
        return false
    end
    return "number" ~= type(t) or not (0 < t) or t == item.secretLandDatas.color
end

GemProxy.SceretLandColor = {
    Red = SceneItem_pb.ESECRETLANDGEMCOLOR_RED,
    Yellow = SceneItem_pb.ESECRETLANDGEMCOLOR_YELLOW
}
GemProxy.GemPackageType = {
    [SceneItem_pb.EPACKTYPE_GEM_ATTR] = 1,
    [SceneItem_pb.EPACKTYPE_GEM_SKILL] = 1,
    [SceneItem_pb.EPACKTYPE_GEM_SECRETLAND] = 1
}
GemProxy.GemType = {
    [SceneItem_pb.EGEMTYPE_ATTR] = 1,
    [SceneItem_pb.EGEMTYPE_SKILL] = 1,
    [SceneItem_pb.EGEMTYPE_SECRETLAND] = 1
}

function GemProxy.IsGemPackage(t)
    return nil ~= GemProxy.GemPackageType[t]
end

function GemProxy.IsGemType(t)
    return nil ~= GemProxy.GemType[t]
end

function GemProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "GemProxy"
    if not GemProxy.Instance then
        GemProxy.Instance = self
    end
    if data then
        self:setData(data)
    end
    self:Init()
end

function GemProxy:Init()
    tempTable = {}
    tempArr = {}
    arrayPushBack = TableUtility.ArrayPushBack
    arrayFindIndex = TableUtility.ArrayFindIndex
    arrayClear = TableUtility.ArrayClear
    tableClear = TableUtility.TableClear
    tableShallowCopy = TableUtility.TableShallowCopy
    if GemSkillQualityMap then
        self:PreprocessNoSmeltProfs()
        self:AddEventListeners()
        self:InitAttributeGemStaticData()
        self:InitSkillGemStaticData()
        self:InitStaticSecretLand()
        self:InitFilters()
        self:InitGemPageAttributeCellNeighborMap()
        self:InitGemPageData()
        self:InitUserGem()
        return
    end
    GemSkillQualityMap = {}
    for i = 1, 4 do
        GemSkillQualityMap[i] = ZhString["Gem_SkillQuality" .. i]
    end
    self:PreprocessNoSmeltProfs()
    self:AddEventListeners()
    self:InitAttributeGemStaticData()
    self:InitSkillGemStaticData()
    self:InitStaticSecretLand()
    self:InitFilters()
    self:InitGemPageAttributeCellNeighborMap()
    self:InitGemPageData()
    self:InitUserGem()
end

function GemProxy:PreprocessNoSmeltProfs()
    self.config_NoSmeltProfMap = {}
    local config = GameConfig.Gem.NoSmeltProfs
    if not config then
        return
    end
    for k, id in pairs(config) do
        self.config_NoSmeltProfMap[id] = 1
    end
end

function GemProxy:InitStaticSecretLand()
    self:InitSecretLandGemLvUp()
    self:InitSecretLandGem()
end

function GemProxy.CheckGemForbidden(t)
    return FunctionUnLockFunc.CheckForbiddenByFuncState("gem_forbidden", t)
end

function GemProxy.CheckAllGemForbidden()
    for _, v in pairs(GemProxy.PackageCheck) do
        if not GemProxy.CheckGemForbidden(v) then
            return false
        end
    end
    return true
end

function GemProxy.QueryPackage(reinit)
    if GemProxy.CheckAllGemForbidden() then
        return
    end
    local _itemProxy = ServiceItemProxy.Instance
    if not GemProxy.CheckGemForbidden(SceneItem_pb.EPACKTYPE_GEM_ATTR) then
        _itemProxy:CallPackageItem(SceneItem_pb.EPACKTYPE_GEM_ATTR, reinit)
    end
    if not GemProxy.CheckGemForbidden(SceneItem_pb.EPACKTYPE_GEM_SKILL) then
        _itemProxy:CallPackageItem(SceneItem_pb.EPACKTYPE_GEM_SKILL, reinit)
    end
    if not GemProxy.CheckGemForbidden(SceneItem_pb.EPACKTYPE_GEM_SECRETLAND) then
        _itemProxy:CallPackageItem(SceneItem_pb.EPACKTYPE_GEM_SECRETLAND, reinit)
    end
end

function GemProxy:CheckNoviceServerCanOpen()
    return not FunctionUnLockFunc.checkFuncStateValid(203)
end

function GemProxy:InitSecretLandGemLvUp()
    self.lvUpConfig = {}
    self.maxSecretLandLv = 2
    if not Table_SecretLandGemLvUp then
        return
    end
    for k, v in pairs(Table_SecretLandGemLvUp) do
        self.lvUpConfig[v.id] = v
        self.maxSecretLandLv = math.max(self.maxSecretLandLv, v.id)
    end
end

function GemProxy:InitSecretLandGem()
    self.embeddedSecretLandTypeCount = {}
    self.embeddedSecretLandPosColorMap = {}
    self.allSecretLandGemMap = {}
    self.allSecretLandGem = {}
    self.secretLandItemID2ConfigID = {}
    self.allSecretLandGemCount = 0
    if not Table_SecretLandGem then
        redlog("GemProxy:InitSecretLandGem() Table_SecretLandGem is nil")
        return
    end
    for k, v in pairs(Table_SecretLandGem) do
        local data = GemSecretLandData.new(v.id)
        self.allSecretLandGemMap[data.id] = data
        self.secretLandItemID2ConfigID[v.ItemID] = v.id
        self.allSecretLandGemCount = self.allSecretLandGemCount + 1
    end
    self.secretLandGemDirty = true
end

function GemProxy:GetSecretLandID(itemid)
    return self.secretLandItemID2ConfigID[itemid]
end

function GemProxy:GetAllSecretLandGem()
    if not self.secretLandGemDirty then
        return self.allSecretLandGem
    end
    do
        local bagData = BagProxy.Instance:GetSecretLandBagData()
        local items = bagData:GetItems()
        for i = 1, #items do
            local id = items[i].secretLandDatas.id
            if self.allSecretLandGemMap[id] then
                self.allSecretLandGemMap[id] = items[i].secretLandDatas
            end
        end
        TableUtility.ArrayClear(self.allSecretLandGem)
        for k, v in pairs(self.allSecretLandGemMap) do
            TableUtility.ArrayPushBack(self.allSecretLandGem, v)
        end
        self.secretLandGemDirty = false
    end
    return self.allSecretLandGem
end

function GemProxy:GetSecretLand(id)
    return self.allSecretLandGemMap[id]
end

function GemProxy.GetMaximumSkillCost()
    if not GemProxy.MaximumSkillCost then
        GemProxy.MaximumSkillCost = {}
        GemProxy.MaximumSkillCost[1] = GameConfig.Gem.FullGemSkillCost[1][1]
        GemProxy.MaximumSkillCost[2] = GameConfig.Gem.FullGemSkillCost[1][2]
    end
    return GemProxy.MaximumSkillCost
end

function GemProxy:GetSecretLandGem(t, isSecretLandSortOrderDescending)
    local result = {}
    local allSecretLandGem = self:GetAllSecretLandGem()
    if not t then
        table.sort(result,
            function(a, b)
                if a.sortId == b.sortId then
                    if a.lv == b.lv then
                        if a.color == b.color then
                            return a.sData.ItemID < b.sData.ItemID
                        else
                            return a.color < b.color
                        end
                    elseif isSecretLandSortOrderDescending then
                        return a.lv > b.lv
                    else
                        return a.lv < b.lv
                    end
                else
                    return a.sortId < b.sortId
                end
            end)
        return result
    end
    for i = 1, #allSecretLandGem do
        if not t or t == 0 or t == allSecretLandGem[i].color then
            result[#result + 1] = allSecretLandGem[i]
        end
    end
    table.sort(result,
        function(a, b)
            if a.sortId == b.sortId then
                if a.lv == b.lv then
                    if a.color == b.color then
                        return a.sData.ItemID < b.sData.ItemID
                    else
                        return a.color < b.color
                    end
                elseif isSecretLandSortOrderDescending then
                    return a.lv > b.lv
                else
                    return a.lv < b.lv
                end
            else
                return a.sortId < b.sortId
            end
        end)
    return result
end

function GemProxy:GetStaticLvUp(lv)
    return self.lvUpConfig[lv]
end

function GemProxy:AddEventListeners()
    EventManager.Me():AddEventListener(ItemEvent.GemUpdate, self.OnGemUpdate, self)
    EventManager.Me():AddEventListener(ItemEvent.SecretLandUpdate, self.OnSecretGemUpdate, self)
end

function GemProxy:InitSkillGemStaticData()
    self:InitSkillGemEffectStaticData()
    self:InitSkillGemParamStaticData()
    self:InitSkillGemProfessionStaticData()
    self:InitSkillGemQualityGroupData()
end

function GemProxy:InitFilters()
    self.newProfessionFilterData = {}
    GemAttributeFilter = {
        ZhString.Gem_FilterAllGem, ZhString.Gem_FilterAttributeAtk, ZhString.Gem_FilterAttributeDef,
        ZhString.Gem_FilterAttributeSpc
    }
    self:InitSkillQualityFilter()
    GemSecretLandFilter = {
        ZhString.Gem_FilterAllGem, ZhString.Gem_FilterSecretLand_Atk,
        ZhString.Gem_FilterSecretLand_Common
    }
    GemSecretLandFilterData = { 0, 10001, 10002 }
end

function GemProxy:InitViewQualityFilter()
    GemProxy.QualityTogs = {
        AllTab = { key = 0, value = GemSkillQualityFilter[1] },
        StarTab = { key = 4, value = GemSkillQualityFilter[5] },
        STab = { key = 3, value = GemSkillQualityFilter[4] },
        ATab = { key = 2, value = GemSkillQualityFilter[3] },
        BTab = { key = 1, value = GemSkillQualityFilter[2] }
    }
    GemProxy.MaximumSkillQualityTogs = {
        AllTab = { key = { 3, 4 }, value = GemSkillQualityFilter[1] },
        StarTab = { key = 4, value = GemSkillQualityFilter[5] },
        STab = { key = 3, value = GemSkillQualityFilter[4] }
    }
end

function GemProxy:InitSkillQualityFilter()
    GemSkillQualityFilter = { ZhString.Gem_FilterAllGem }
    GemSkillQualityFilterData = { {} }
    local newIndex, filterData = nil
    for i = 1, #GemSkillQualityMap do
        newIndex = arrayFindIndex(GemSkillQualityFilter, GemSkillQualityMap[i])
        if newIndex == 0 then
            newIndex = #GemSkillQualityFilter + 1
        end
        GemSkillQualityFilter[newIndex] = GemSkillQualityMap[i]
        filterData = GemSkillQualityFilterData[newIndex] or {}
        arrayPushBack(filterData, i)
        GemSkillQualityFilterData[newIndex] = filterData
    end
    self:InitViewQualityFilter()
end

function GemProxy:CheckProfessionInvalid(class_id)
    local needCheckPro = Game.Config_ProfessionForbidMap[class_id]
    return not (not needCheckPro or FunctionUnLockFunc.checkFuncStateValid(needCheckPro))
end

function GemProxy:CheckGemRateValid(id)
    local staticData = Table_GemRate[id]
    if not staticData or not staticData.ClassType then
        return false
    end
    for i = 1, #staticData.ClassType do
        if not self:CheckProfessionInvalid(staticData.ClassType[i]) then
            return true
        end
    end
    return false
end

function GemProxy:InitSkillProfessionFilter()
    if self.skillProfessionFiterInited then
        return
    end
    self.skillProfessionFiterInited = true
    GemSkillProfessionFilter = { ZhString.Gem_FilterAllProfession }
    GemSkillProfessionFilterData = { {} }
    tableClear(tempTable)
    arrayClear(tempArr)
    local tb, profArr = nil
    for _, data in pairs(self.skillProfessionStaticData) do
        for p, _ in pairs(data) do
            tb = Table_Class[p] and Table_Class[p].TypeBranch
            if tb then
                profArr = tempTable[tb] or {}
                if arrayFindIndex(profArr, p) == 0 then
                    arrayPushBack(profArr, p)
                end
                tempTable[tb] = profArr
            end
        end
    end
    for _, data in pairs(tempTable) do
        table.sort(data)
        arrayPushBack(tempArr, data)
    end
    table.sort(tempArr,
        function(l, r)
            return l[1] < r[1]
        end)
    local classId = nil
    local classIds = {}
    local heroClassIds = {}
    local myGender = MyselfProxy.Instance:GetMySex()
    for i = 1, #tempArr do
        classId = tempArr[i][1]
        if not self:CheckProfessionInvalid(classId) then
            if ProfessionProxy.IsHero(classId) then
                arrayPushBack(heroClassIds, classId)
            else
                arrayPushBack(classIds, classId)
            end
            arrayPushBack(GemSkillProfessionFilter,
                ProfessionProxy.GetProfessionName(classId, myGender))
            arrayPushBack(GemSkillProfessionFilterData, tempArr[i])
        end
    end
    NewGemSkillProfessionData = {}
    arrayPushBack(NewGemSkillProfessionData, 0)
    arrayPushBack(NewGemSkillProfessionData, ZhString.Gem_ProfessionType)
    local tbl = {}
    local heroClassID = {}
    for i = 1, #classIds, 3 do
        local singleAdventure = {}
        singleAdventure[1] = classIds[i]
        singleAdventure[2] = classIds[i + 1]
        singleAdventure[3] = classIds[i + 2]
        arrayPushBack(NewGemSkillProfessionData, singleAdventure)
    end
    if 0 < #heroClassIds then
        arrayPushBack(NewGemSkillProfessionData, ZhString.Gem_HeroProfessionType)
    end
    for i = 1, #heroClassIds, 3 do
        local singleHero = {}
        singleHero[1] = heroClassIds[i]
        singleHero[2] = heroClassIds[i + 1]
        singleHero[3] = heroClassIds[i + 2]
        arrayPushBack(NewGemSkillProfessionData, singleHero)
    end
end

function GemProxy:SetCurTargetProfession(classid)
    self.targetProfession = classid
end

function GemProxy:SetCurNewProfessionFilterData(classid)
    self.newProfession = classid
    local mySex = MyselfProxy.Instance:GetMySex()
    self.newProfessionName = classid == 0 and ZhString.Gem_FilterAllProfession
        or ProfessionProxy.GetProfessionName(classid, mySex)
    self.newProfessionFilterData = self:GetCurSkillProfessionFilterData(classid)
end

function GemProxy:GetCurProfressionName()
    return self.newProfessionName or ZhString.Gem_FilterAllProfession
end

function GemProxy:SetTargetProChooseFlag()
    self.startChooseTargetProfession = true
end

function GemProxy:ClearTargetProChooseFlag()
    self.startChooseTargetProfession = nil
end

function GemProxy:GetCurNewProfession()
    return self.newProfession
end

function GemProxy:GetCurNewProfessionFilterData()
    return self.newProfessionFilterData
end

function GemProxy:GetCurSkillProfessionFilterData(classid)
    self.newProfessionFilterMapData = self.newProfessionFilterMapData or {}
    local data = self.newProfessionFilterMapData[classid]
    if data then
        return self.newProfessionFilterMapData[classid]
    end
    do
        local find = false
        for i = 1, #GemSkillProfessionFilterData do
            local profArray = GemSkillProfessionFilterData[i]
            for i2 = 1, #profArray do
                if profArray[i2] == classid then
                    self.newProfessionFilterMapData[classid] = profArray
                    find = true
                    break
                end
            end
            if find then
                break
            end
        end
    end
    return self.newProfessionFilterMapData[classid]
end

function GemProxy:GetMyFirstProfession()
    local myPro = MyselfProxy.Instance:GetMyProfession()
    local array = self:GetCurSkillProfessionFilterData(myPro)
    if array then
        return array[1]
    else
        return
    end
end

function GemProxy:InitAttributeGemStaticData()
    self.attributeStaticData = {}
    local gemId, lv = nil
    for id, data in pairs(Table_GemUpgrade) do
        gemId = math.floor(id / 100)
        lv = id - gemId * 100
        self.attributeStaticData[gemId] = self.attributeStaticData[gemId] or {}
        self.attributeStaticData[gemId][lv] = data
    end
end

function GemProxy:InitSkillGemEffectStaticData()
    self.skillEffectStaticData = {}
    for _, data in pairs(Table_GemEffect) do
        if data.GemID then
            self.skillEffectStaticData[data.GemID] = self.skillEffectStaticData[data.GemID] or {}
            arrayPushBack(self.skillEffectStaticData[data.GemID], data)
        end
    end
    for _, data in pairs(self.skillEffectStaticData) do
        if next(data) then
            table.sort(data, _GemEffectSortFunc)
        end
    end
end

function GemProxy:InitSkillGemParamStaticData()
    self.skillParamStaticData = {}
    local paramStaticData, data = nil
    for i = 1, #Table_GemParam do
        data = Table_GemParam[i]
        self.skillParamStaticData[data.ParamID] = self.skillParamStaticData[data.ParamID] or {}
        paramStaticData = self.skillParamStaticData[data.ParamID]
        if not paramStaticData.min then
            paramStaticData.min = data.Nor_Min
        end
        paramStaticData.max = data.Nor_Max
        if not paramStaticData.isPercent then
            paramStaticData.isPercent = data.IsPercent ~= nil and 0 < data.IsPercent or false
        end
        paramStaticData.list = paramStaticData.list or {}
        arrayPushBack(paramStaticData.list, data)
    end
end

function GemProxy:InitSkillGemProfessionStaticData()
    self.skillProfessionStaticData = {}
    local profMap = nil
    for _, data in pairs(Table_GemRate) do
        profMap = {}
        if data.ClassType and next(data.ClassType) then
            for _, ct in pairs(data.ClassType) do
                profMap[ct] = true
            end
        end
        self.skillProfessionStaticData[data.id] = profMap
    end
end

function GemProxy:InitSkillGemQualityGroupData()
    self.skillQualityGroupMap = {}
    self.skillQualityGroupProfGemIdMap = {}
    for group, qualities in pairs(GameConfig.Gem.Group) do
        for _, q in pairs(qualities) do
            self.skillQualityGroupMap[q] = group
            if group ~= 1 then
                self.skillQualityGroupProfGemIdMap[group] = {}
            end
        end
    end
    local profGemIdMap = nil
    for gemId, sData in pairs(Table_GemRate) do
        profGemIdMap = self.skillQualityGroupProfGemIdMap[ self.skillQualityGroupMap[sData.Quality] ]
        if profGemIdMap then
            for _, prof in pairs(sData.ClassType) do
                profGemIdMap[prof] = profGemIdMap[prof] or {}
                arrayPushBack(profGemIdMap[prof], gemId)
            end
        end
    end
end

function GemProxy:InitGemPageAttributeCellNeighborMap()
    self.gemPageAttributeCellNeighborMap = self.gemPageAttributeCellNeighborMap or {}
    self.pageSkillGemMaxCount, self.pageAttrGemMaxCount = 0, 0
    for skillCellId, skillCellNeighborIds in pairs(GameConfig.Gem.Page) do
        self.pageSkillGemMaxCount = self.pageSkillGemMaxCount + 1
        for _, attrCellId in pairs(skillCellNeighborIds) do
            self.gemPageAttributeCellNeighborMap[attrCellId] = self.gemPageAttributeCellNeighborMap[attrCellId]
                or {}
            arrayPushBack(self.gemPageAttributeCellNeighborMap[attrCellId], skillCellId)
        end
    end
    for _, _ in pairs(self.gemPageAttributeCellNeighborMap) do
        self.pageAttrGemMaxCount = self.pageAttrGemMaxCount + 1
    end
end

function GemProxy:InitGemPageData()
    self.gemPageData = GemPageData.new()
    self.embeddedGemAvailableMap = {}
end

function GemProxy:InitUserGem()
    self.userGemMap = {}
end

local oldEmbeddedGemAvailableMap = {}

function GemProxy:OnGemUpdate()
    tableClear(oldEmbeddedGemAvailableMap)
    tableShallowCopy(oldEmbeddedGemAvailableMap, self.embeddedGemAvailableMap)
    self:UpdateAvailability()
    self:CompareAvailabilityWithOld()
end

function GemProxy:OnSecretGemUpdate()
    self.secretLandGemDirty = true
end

function GemProxy:UpdateAvailability()
    tableClear(self.embeddedSecretLandPosColorMap)
    tableClear(self.embeddedGemAvailableMap)
    local datas, pos = self.GetSkillItemData()
    for _, data in pairs(datas) do
        local available = data.gemSkillData.available
        pos = available and GemProxy.GetEmbeddedPosition(data)
        if pos and 0 < pos then
            self.embeddedGemAvailableMap[data.id] = pos
        end
    end
    datas = self.GetAttributeItemData()
    for _, data in pairs(datas) do
        pos = GemProxy.GetEmbeddedPosition(data)
        if 0 < pos then
            self.embeddedGemAvailableMap[data.id] = pos
        end
    end
    datas = self.GetSecretLandItemDataByType()
    for _, data in pairs(datas) do
        pos = data.secretLandDatas and data.secretLandDatas and data.secretLandDatas:GetPos()
        if 0 < pos then
            self.embeddedGemAvailableMap[data.id] = pos
            local color = data.secretLandDatas.color
            self.embeddedSecretLandPosColorMap[pos] = color
        end
    end
end

function GemProxy:CheckSecretLandIsEmbedded(pos)
    return nil ~= self.embeddedSecretLandPosColorMap[pos]
end

function GemProxy:SetContainerViewOpen(var)
    self.containerViewIsOpen = var
end

function GemProxy:IsContainerViewOpen()
    return self.containerViewIsOpen == true
end

function GemProxy:CheckSecretLandTypeInvalid(itemData)
    if not GemProxy.CheckContainsGemSecretLandData(itemData) then
        return false
    end
    tableClear(self.embeddedSecretLandTypeCount)
    local colorLimit = GameConfig.Gem.SecretLandGemColorLimit or 2
    local invalidColor = nil
    for k, _ in pairs(GameConfig.Gem.SecretLandGemPos) do
        if k ~= self.choosePageCellID then
            local color = self.embeddedSecretLandPosColorMap[k]
            if color then
                local cnt = self.embeddedSecretLandTypeCount[color]
                if cnt then
                    self.embeddedSecretLandTypeCount[color] = cnt + 1
                else
                    self.embeddedSecretLandTypeCount[color] = 1
                end
            end
            if self.embeddedSecretLandTypeCount[color] == colorLimit then
                invalidColor = color
                break
            end
        end
    end
    local color = itemData and itemData.secretLandDatas.color
    return not (not color or invalidColor ~= color)
end

function GemProxy:IsEmbedded(id)
    return nil ~= id and nil ~= self.embeddedGemAvailableMap[id]
end

function GemProxy:CompareAvailabilityWithOld()
    local changed = nil
    for id, _ in pairs(oldEmbeddedGemAvailableMap) do
        if self.embeddedGemAvailableMap[id] ~= oldEmbeddedGemAvailableMap[id] then
            changed = true
            break
        end
    end
    if not changed then
        for id, _ in pairs(self.embeddedGemAvailableMap) do
            if oldEmbeddedGemAvailableMap[id] ~= self.embeddedGemAvailableMap[id] then
                changed = true
                break
            end
        end
    end
    if changed then
        self:UpdateGemPageData()
    end
end

function GemProxy:UpdateGemPageData()
    arrayClear(tempArr)
    for id, _ in pairs(self.embeddedGemAvailableMap) do
        arrayPushBack(tempArr, bagIns:GetItemByGuid(id, self.PackageCheck))
    end
    self.gemPageData:SetData(tempArr)
    EventManager.Me():PassEvent(ItemEvent.GemPageUpdate)
end

function GemProxy:GetStaticDatasOfAttributeGem(id)
    if not self.attributeStaticData then
        LogUtility.Error("Cannot get static data of attribute gem before attributeStaticData is initialized!")
        return
    end
    if not id or not self.attributeStaticData[id] then
        LogUtility.Warning("Cannot get static data of attribute gem with id = {0}!", id)
        return
    else
        return self.attributeStaticData[id]
    end
end

function GemProxy:GetEffectStaticDatasOfSkillGem(id)
    if not self.skillEffectStaticData then
        LogUtility.Error("Cannot get static data of skill gem effect before skillEffectStaticData is initialized!")
        return
    end
    if not id or not self.skillEffectStaticData[id] then
        LogUtility.Warning("Cannot get static data of skill gem effect with id = {0}!", id)
        return
    else
        return self.skillEffectStaticData[id]
    end
end

function GemProxy:GetStaticDataOfSkillGemParam(paramId)
    if not self.skillParamStaticData then
        LogUtility.Error("Cannot get static data of skill gem param before skillParamStaticData is initialized!")
        return
    end
    if not paramId or not self.skillParamStaticData[paramId] then
        LogUtility.Warning("Cannot get static data of skill gem param with id = {0}!", paramId)
        return
    else
        return self.skillParamStaticData[paramId]
    end
end

function GemProxy:GetParamValueFromBuffParamId(paramId)
    if self.gemPageData then
        return self.gemPageData:GetParamValueFromBuffParamId(paramId)
    else
        return 0
    end
end

function GemProxy:GetSameNameEmbedded(itemData)
    if not itemData or not itemData.staticData then
        return
    else
        return self.gemPageData:GetCellDataByPredicate(_SameNameEmbeddedPredicate, itemData)
    end
end

function GemProxy:GetSkillQualityGroupFromItemData(data)
    local q = GemProxy.GetSkillQualityFromItemData(data)
    return q and self.skillQualityGroupMap[q]
end

function GemProxy:GetSkillQualityGroupByStaticId(id)
    local q = GemProxy.GetSkillQualityByStaticId(id)
    return q and self.skillQualityGroupMap[q]
end

function GemProxy:GetAllGemIdsBySkillQualityGroupAndProfession(group, prof)
    if self.skillQualityGroupProfGemIdMap[group] then
        return self.skillQualityGroupProfGemIdMap[group][prof]
    else
        return
    end
end

function GemProxy:GetSkillGemExhibitEffectDescArray(staticId)
    local effectStaticDatas = self:GetEffectStaticDatasOfSkillGem(staticId)
    local tbl = {}
    local paramArr = ReusableTable.CreateArray()
    local sData, paramId, paramStaticData, paramDescFormat, paramDesc = nil
    if not effectStaticDatas or not next(effectStaticDatas) then
        ReusableTable.DestroyAndClearArray(paramArr)
        return tbl
    end
    for i = 1, #effectStaticDatas do
        sData = effectStaticDatas[i]
        if next(sData.ParamsID) then
            arrayClear(paramArr)
            for j = 1, #sData.ParamsID do
                paramId = sData.ParamsID[j]
                paramStaticData = self:GetStaticDataOfSkillGemParam(paramId)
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
                    arrayPushBack(paramArr, paramDesc)
                end
            end
            arrayPushBack(tbl,
                ItemTipDefaultUiIconPrefix .. string.format(sData.Desc, unpack(paramArr)))
        else
            local probText = ""
            if sData.NormalRate < 100 then
                probText = string.format(ZhString.Gem_SkillEffectProbabilityFormat, sData.NormalRate)
            end
            arrayPushBack(tbl, ItemTipDefaultUiIconPrefix .. sData.Desc .. probText)
        end
    end
    ReusableTable.DestroyAndClearArray(paramArr)
    return tbl
end

function GemProxy:CheckIsSkillEffectValid(gemItemId)
    return self.gemPageData:CheckIsSkillEffectValid(gemItemId)
end

function GemProxy:CheckGemSpeedUpOpen()
    local serverGroup = GameConfig.SpeedUp.gem_exp_speedup.servergroup
    local cur_groupid = ChangeZoneProxy.Instance:GetCurServerGroupId()
    local server_open_day = MyselfProxy.Instance.server_open_day
    local gem_SpeedUpConfig = Table_SpeedUp[2003]
    local server_open_day_Valid = not gem_SpeedUpConfig
        or not gem_SpeedUpConfig.Param
        or gem_SpeedUpConfig.Param == _EmptyTable
        or not gem_SpeedUpConfig.Param.after_open_server
        or server_open_day and gem_SpeedUpConfig.Param.after_open_server <= server_open_day
    if not server_open_day or not server_open_day_Valid then
        return false
    end
    if (not serverGroup or nil ~= next(serverGroup))
        and not (0 < TableUtility.ArrayFindIndex(serverGroup, cur_groupid)) then
        return false
    end
    local openDay = server_open_day < #Table_ExpectedLevel and server_open_day
        or #Table_ExpectedLevel
    local config = Table_ExpectedLevel[openDay]
    if not config then
        return false
    end
    local weekday_when_server_open = ServerTime.GetServerOpenWeekday()
    local curWeek = math.floor(server_open_day / 7)
    if 7 < server_open_day % 7 + (weekday_when_server_open - 1) then
        local num = curWeek + 1
        if num then
            curWeek = num
        end
    end
    local week = curWeek < #Table_GemSpeedUp and curWeek or #Table_GemSpeedUp
    return 0 < week, week
end

function GemProxy:GetSpeedUpConfigExp()
    local _, week = self:CheckGemSpeedUpOpen()
    if _ then
        week = math.min(week, #Table_GemSpeedUp)
        return Table_GemSpeedUp[week].value
    else
        return
    end
end

function GemProxy:GetExtraExp(material_count_4_upgrade)
    local base_speedup_exp = self:GetSpeedUpConfigExp()
    if not base_speedup_exp then
        return nil
    end
    if 0 == base_speedup_exp then
        return nil
    end
    local rate = GameConfig.SpeedUp
        and GameConfig.SpeedUp.gem_exp_speedup
        and GameConfig.SpeedUp.gem_exp_speedup.rate
    if not rate then
        return nil
    end
    if not material_count_4_upgrade then
        material_count_4_upgrade = 0
    end
    local total_gem_exp = BagProxy.Instance:GetTotalGemExp()
    for i = 1, #rate do
        local ratioMin = rate[i - 1] and rate[i - 1][1] or 0
        local ratioMax = rate[i][1]
        local min = math.floor(ratioMin / 100 * base_speedup_exp + 0.5)
        local max = math.floor(ratioMax / 100 * base_speedup_exp + 0.5)
        if min <= total_gem_exp and total_gem_exp < max then
            return rate[i][2] * material_count_4_upgrade
        end
    end
    return 0
end

function GemProxy:CheckIfCanReplaceSameName(newItemData, cellIdToReplace)
    if not newItemData then
        LogUtility.Warning("There's no valid data of newItemData!")
        return false
    end
    if not cellIdToReplace or cellIdToReplace <= 0 then
        LogUtility.Error("CellIdToReplace invalid!")
        return false
    end
    local sameNameData = GemProxy.Instance:GetSameNameEmbedded(newItemData)
    if not sameNameData then
        return true
    end
    local oldItemData = self.gemPageData:GetCellData(cellIdToReplace)
    if oldItemData then
        return GemProxy.CheckIsSameName(oldItemData, newItemData)
    else
        return false
    end
end

function GemProxy:CheckIsMyProfessionAvailable()
    if not GemSkillProfessionFilterData then
        return false
    end
    local myPro = MyselfProxy.Instance:GetMyProfession()
    for _, data in pairs(GemSkillProfessionFilterData) do
        if 0 < arrayFindIndex(data, myPro) then
            return true
        end
    end
    return false
end

function GemProxy:CheckIfSkillGemIncludesProfession(gemId, prof)
    if not self.skillProfessionStaticData then
        LogUtility.Error("Cannot get profession data of skill gem before skillProfessionStaticData is initialized!")
        return false
    end
    if not gemId or not prof or not self.skillProfessionStaticData[gemId] then
        LogUtility.WarningFormat("ArgumentException id = {0}, prof = {1}", gemId, prof)
        return false
    end
    return self.skillProfessionStaticData[gemId][prof] or false
end

function GemProxy:CheckIfSkillGemHasSameProfessions(gemId, professions)
    if not self.skillProfessionStaticData then
        LogUtility.Error("Cannot get profession data of skill gem before skillProfessionStaticData is initialized!")
        return false
    end
    if not gemId or not professions or not self.skillProfessionStaticData[gemId] then
        LogUtility.WarningFormat("ArgumentException id = {0}, professions = {1}", gemId, professions)
        return false
    end
    local result = false
    for _, p in pairs(professions) do
        if not result then
            local skillProfessionStaticData = self.skillProfessionStaticData[gemId][p]
            result = skillProfessionStaticData or false
        end
    end
    return result
end

function GemProxy:ShowNewGemResults(serverData, isShowFuncBtns)
    if type(serverData) ~= "table" then
        return
    end
    if isShowFuncBtns == nil then
        isShowFuncBtns = true
    end
    self.updatedGems = self.updatedGems or {}
    local data = nil
    for i = 1, #serverData do
        local updatedGem = self.updatedGems[i]
        data = updatedGem or ItemData.new()
        data:ParseFromServerData(serverData[i])
        self.updatedGems[i] = data
    end
    for i = #serverData + 1, #self.updatedGems do
        self.updatedGems[i] = nil
    end
    if next(self.updatedGems) then
        table.sort(self.updatedGems, _NewGemResultComparer)
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            {
                view = PanelConfig.GemResultView,
                viewdata = { data = self.updatedGems, isShowFuncBtns = isShowFuncBtns }
            })
    else
        LogUtility.Warning("Cannot find updated gems from GemDataUpdateItemCmd! Please report to server developer!")
    end
end

function GemProxy.GetSkillItemData()
    return GemProxy.GetSkillItemDataByQualityAndProfession()
end

function GemProxy.GetSkillItemDataByQualityAndProfession(q, p, viewFavorTog)
    if GemProxy.CheckSkillBagDataExists() then
        return GemProxy.GetItemDataOfTypeByPredicate(SceneItem_pb.EGEMTYPE_SKILL,
            _SkillQualityAndProfessionPredicate, q, p, viewFavorTog)
    else
        return _EmptyTable
    end
end

function GemProxy.GetSkillItemDataByFilterDatasOfView(view, p)
    local datas = GemProxy.GetSkillItemDataByQualityAndProfession(view.curSkillClassFilterPopData,
        p or view.curSkillProfessionFilterPopData, view.favorToggle)
    return datas
end

function GemProxy.GetAttributeItemData()
    return GemProxy.GetAttributeItemDataByType()
end

function GemProxy.GetAttributeItemDataByType(t, includeExpStone)
    if GemProxy.CheckAttributeBagDataExists() then
        return GemProxy.GetItemDataOfTypeByPredicate(SceneItem_pb.EGEMTYPE_ATTR,
            _AttributeTypePredicate, t, includeExpStone)
    else
        return _EmptyTable
    end
end

function GemProxy.GetSecretLandItemDataByType(t, viewFavorTog)
    if GemProxy.CheckSecretLandBagDataExists() then
        return GemProxy.GetItemDataOfTypeByPredicate(SceneItem_pb.EGEMTYPE_SECRETLAND,
            _SecretLandTypePredicate, t, viewFavorTog)
    else
        return _EmptyTable
    end
end

function GemProxy.GetSecretLandItemDataByTypeOfView(view)
    local t = view.secretLandFilterType or 0
    local datas = GemProxy.GetSecretLandItemDataByType(t, view.secretLandFavorToggle)
    return datas
end

function GemProxy.GetAttributeItemDataByFilterDatasOfView(view, includeExpStone)
    local datas = nil
    if type(view.curAttributeFilterPopData) == "function" then
        datas = GemProxy.GetAttributeItemDataByType(nil, includeExpStone)
        GemProxy.RemoveNotRequiredItemData(datas,
            function(data)
                if GemProxy.CheckIsAttrExpStone(data) then
                    return true
                else
                    return view.curAttributeFilterPopData(data)
                end
            end)
    else
        datas = GemProxy.GetAttributeItemDataByType(view.curAttributeFilterPopData, includeExpStone)
    end
    return datas
end

function GemProxy.GetUnappraisedGemItemData()
    if GemProxy.TryAssignBagProxyInstance() then
        return GemProxy.GetItemDataFromBagByPredicate(bagIns:GetMainBag(),
            GemProxy.CheckIsUnappraised)
    else
        return _EmptyTable
    end
end

function GemProxy.GetFoldedUnappraisedGemItemData()
    local allItemData = GemProxy.GetUnappraisedGemItemData()
    local rslt = nil
    arrayClear(tempArr)
    for i = 1, #allItemData do
        rslt = TableUtility.ArrayFindByPredicate(tempArr,
            function(item)
                local staticData = allItemData[i].staticData
                if not staticData then
                    return staticData
                end
                return item.staticData.id == allItemData[i].staticData.id
            end)
        if rslt then
            rslt:SetItemNum(rslt.num + allItemData[i].num)
        else
            arrayPushBack(tempArr, allItemData[i]:Clone())
        end
    end
    tableClear(tempTable)
    TableUtility.ArrayShallowCopy(tempTable, tempArr)
    table.sort(tempTable,
        function(l, r)
            return l.staticData.id > r.staticData.id
        end)
    return tempTable
end

function GemProxy.GetItemDataOfTypeByPredicate(gemType, predicate, ...)
    local bagData = GemProxy.GetBagDataOfGemType(gemType)
    if bagData then
        return GemProxy.GetItemDataFromBagByPredicate(bagData, predicate, ...)
    end
    LogUtility.WarningFormat("Cannot find gem bag data with gem type = {0}", gemType)
    return _EmptyTable
end

function GemProxy.GetItemDataFromBagByPredicate(bagData, predicate, ...)
    if type(bagData) ~= "table" or not bagData.GetItems then
        return _EmptyTable
    end
    tableClear(tempTable)
    local items = bagData:GetItems()
    local item = nil
    for i = 1, #items do
        item = items[i]
        if not predicate or predicate(item, ...) then
            arrayPushBack(tempTable, item)
        end
    end
    return tempTable
end

function GemProxy.GetBagDataOfGemType(gemType)
    if not GemProxy.TryAssignBagProxyInstance() then
        return
    end
    if gemType == SceneItem_pb.EGEMTYPE_ATTR then
        return bagIns.attributeGemBagData
    end
    if gemType == SceneItem_pb.EGEMTYPE_SKILL then
        return bagIns.skillGemBagData
    end
    if gemType == SceneItem_pb.EGEMTYPE_SECRETLAND then
        return bagIns.secretLandGemBagData
    else
        return
    end
end

function GemProxy.GetEmbeddedPosition(itemData)
    local data = nil
    if GemProxy.CheckContainsGemAttrData(itemData) then
        data = itemData.gemAttrData
    elseif GemProxy.CheckContainsGemSkillData(itemData) then
        data = itemData.gemSkillData
    else
        if not GemProxy.CheckContainsGemSecretLandData(itemData) then
            return -1
        end
        data = itemData.secretLandDatas
    end
    return GemProxy.CheckCharIdIsValid(data) and data.pos or 0
end

function GemProxy.GetMagnifierCount()
    if GemProxy.TryAssignBagProxyInstance() then
        return bagIns:GetItemNumByStaticID(GameConfig.Gem.CheckUpItemId)
    else
        return 0
    end
end

function GemProxy.GetSimpleGemName(staticData)
    local str = staticData.NameZh
    local normalCount = 6
    for i = 1, string.len(str) do
        if string.sub(str, i, i) == " " and i <= 6 then
            normalCount = normalCount + 1
        end
    end
    return StringUtil.Sub(str, 1, normalCount)
end

function GemProxy.GetAttributeItemDataLevelComparer(isDescending)
    return isDescending and GemProxy.AttributeLevelDescendingComparer
        or GemProxy.AttributeLevelAscendingComparer
end

function GemProxy.GetSecretLandItemDataLvComparer(isDescending)
    return isDescending and GemProxy.SecretLandLevelDescendingComparer
        or GemProxy.SecretLandLevelAscendingComparer
end

function GemProxy.GetSkillQualityFromItemData(data)
    if not data or not data.staticData then
        return
    else
        return GemProxy.GetSkillQualityByStaticId(data.staticData.id)
    end
end

function GemProxy.GetSkillQualityByStaticId(id)
    if type(id) ~= "number" then
        return
    end
    local rData = Table_GemRate[id]
    return rData and rData.Quality
end

function GemProxy.GetWeightDataFromItemDatas(datas)
    local isSame = nil
    tableClear(tempTable)
    for i = 1, #datas do
        arrayPushBack(tempTable, GemProxy.GetSkillQualityFromItemData(datas[i]))
    end
    table.sort(tempTable,
        function(l, r)
            return r < l
        end)
    for _, staticData in pairs(Table_GemFuse) do
        if not staticData.Quality or type(staticData.Quality) ~= "table" or #staticData.Quality < 3 then
            return
        end
        isSame = true
        for i = 1, 3 do
            if isSame then
                isSame = staticData.Quality[i] == tempTable[i]
            end
        end
        if isSame then
            return staticData.Weight
        end
    end
end

function GemProxy.GetMaxQualityWeightOf3to1Compose(materials)
    if type(materials) ~= "table" or #materials < 3 then
        return
    end
    local weightData = GemProxy.GetWeightDataFromItemDatas(materials)
    if not weightData then
        return
    end
    local maxQuality, weight = nil
    for i = #GemSkillQualityMap, 1, -1 do
        if weightData[i] and 0 < weightData[i] then
            maxQuality = GemSkillQualityMap[i]
            weight = weightData[i]
            break
        end
    end
    return maxQuality, weight
end

function GemProxy.GetMaxQualityWeightOf5to1Compose(materials)
    if type(materials) ~= "table" or #materials < 5 then
        return
    end
    local quality = nil
    arrayClear(tempArr)
    for i = 1, #GemSkillQualityMap do
        tempArr[i] = 0
    end
    for i = 1, 5 do
        quality = GemProxy.GetSkillQualityFromItemData(materials[i])
        tempArr[quality] = tempArr[quality] + 1
    end
    local array = ReusableTable.CreateArray()
    local sum = 0
    local maxQuality, weight = nil
    for i = 1, #GemSkillQualityMap do
        array[i] = GameConfig.Gem.FiveCompose[i] * tempArr[i]
        sum = sum + array[i]
    end
    for i = #GemSkillQualityMap, 1, -1 do
        if 0 < array[i] then
            maxQuality = GemSkillQualityMap[i]
            weight = math.ceil(array[i] * 100 / sum)
            break
        end
    end
    ReusableTable.DestroyAndClearArray(array)
    return maxQuality, weight
end

function GemProxy.GetExpSumFromAttributeItemDatas(datas)
    local sum = 0
    local data, attrData = nil
    local expStoneExp = GemProxy.GetAttrExpStoneExp()
    for i = 1, #datas do
        data = datas[i]
        if GemProxy.CheckIsAttrExpStone(data) then
            sum = sum + expStoneExp * data.num
        else
            attrData = data.gemAttrData
            if attrData then
                sum = sum + attrData:GetTotalExp() * data.num
            end
        end
    end
    return sum
end

function GemProxy.GetDescNameValueDataFromAttributeItemDatas(datas)
    local propDesc, gemUpgradeDsc, valueSign, valueValue, valueUnit, existed, nameValueData = nil
    arrayClear(tempArr)
    for i = 1, #datas do
        if GemProxy.CheckContainsGemAttrData(datas[i]) then
            for j = 1, #datas[i].gemAttrData.propDescs do
                propDesc = datas[i].gemAttrData.propDescs[j]
                existed = false
                valueSign, valueValue, valueUnit = string.match(datas[i].gemAttrData.valueDescs[j],
                    "(%D+)(%d+%.*%d*)(%D*)")
                for k = 1, #tempArr do
                    gemUpgradeDsc = tempArr[k]
                    if gemUpgradeDsc[1] == propDesc and gemUpgradeDsc[4] == valueUnit then
                        gemUpgradeDsc[3] = gemUpgradeDsc[3] + tonumber(valueValue)
                        existed = true
                        break
                    end
                end
                if not existed then
                    gemUpgradeDsc = ReusableTable.CreateArray()
                    gemUpgradeDsc[1] = propDesc
                    gemUpgradeDsc[2] = valueSign
                    gemUpgradeDsc[3] = tonumber(valueValue)
                    gemUpgradeDsc[4] = valueUnit
                    arrayPushBack(tempArr, gemUpgradeDsc)
                end
            end
        end
    end
    tableClear(tempTable)
    for _, dsc in pairs(tempArr) do
        nameValueData = {}
        nameValueData.name = dsc[1]
        nameValueData.value = table.concat(dsc, nil, 2)
        arrayPushBack(tempTable, nameValueData)
    end
    for _, dsc in pairs(tempArr) do
        ReusableTable.DestroyAndClearArray(dsc)
    end
    return tempTable
end

function GemProxy.GetProfessionDescFromSkillGem(gemId)
    if not gemId or gemId <= 0 then
        return
    end
    if not Table_GemRate[gemId] then
        return
    end
    local ClassType = Table_GemRate[gemId].ClassType
    local bannedProfessions = ProfessionProxy.GetBannedProfessions()
    local myPro = MyselfProxy.Instance:GetMyProfession()
    local profUnavailable = true
    local asTable = LuaStringBuilder.CreateAsTable()
    local mySex = MyselfProxy.Instance:GetMySex()
    if not ClassType or not next(ClassType) then
        profUnavailable = false
        asTable:Append(ZhString.ItemTip_AllPro)
    else
        for i = 1, #ClassType do
            if not myPro or myPro == ClassType[i] then
                profUnavailable = false
            end
            if Table_Class[ ClassType[i] ] and nil == bannedProfessions[ ClassType[i] ] then
                asTable:Append(ProfessionProxy.GetProfessionName(ClassType[i], mySex))
                asTable:Append("/")
            end
        end
    end
    if asTable.content[asTable:GetCount()] == "/" then
        asTable:RemoveLast()
    end
    table.insert(asTable.content, 1, ZhString.ItemTip_Profession)
    if profUnavailable then
        table.insert(asTable.content, 1, "[c]")
        table.insert(asTable.content, 2, CustomStrColor.BanRed)
        asTable:Append("[-][/c]")
    end
    local s = asTable:ToString()
    asTable:Destroy()
    return s
end

function GemProxy.GetSkillAndAttrGemCountDescFromItemDatas(itemDatas)
    local skillCount = 0
    local attrCount = 0
    if not itemDatas then
        return skillCount, attrCount
    end
    for _, item in pairs(itemDatas) do
        if GemProxy.CheckContainsGemSkillData(item) then
            skillCount = skillCount + 1
        elseif GemProxy.CheckContainsGemAttrData(item) then
            attrCount = attrCount + 1
        end
    end
    return skillCount, attrCount
end

function GemProxy.GetRowAndColFromIndexAndColumnCount(index, columnCount)
    local col = (index - 1) % columnCount + 1
    local row = GemProxy.ToInteger((index - col) / columnCount + 1)
    if row then
        return row, col
    end
    LogUtility.ErrorFormat("Get Row failed while index = {0}, maxMaterialCount = {1} and col = {2}",
        index, columnCount, col)
end

function GemProxy.GetMaxMultiFunctionCellCount(columnCount)
    return GemProxy.MultiComposeRowCount * columnCount
end

function GemProxy.AttributeLevelAscendingComparer(l, r)
    return GemProxy._AttributeLevelComparer(l, r, false)
end

function GemProxy.AttributeLevelDescendingComparer(l, r)
    return GemProxy._AttributeLevelComparer(l, r, true)
end

function GemProxy._AttributeLevelComparer(l, r, isDescending)
    local totalExp = l.gemAttrData:GetTotalExp()
    local rLv = r.gemAttrData:GetTotalExp()
    if totalExp == rLv then
        return GemProxy.BasicComparer(l, r)
    end
    if isDescending then
        return rLv < totalExp
    else
        return totalExp < rLv
    end
end

function GemProxy.SecretLandLevelAscendingComparer(l, r)
    return GemProxy._SecretLandLevelComparer(l, r, false)
end

function GemProxy.SecretLandLevelDescendingComparer(l, r)
    return GemProxy._SecretLandLevelComparer(l, r, true)
end

function GemProxy._SecretLandLevelComparer(l, r, isDescending)
    local lLv = l.lv or l.secretLandDatas.lv
    local rLv = r.lv or r.secretLandDatas.lv
    if lLv == rLv then
        return
    end
    if isDescending then
        return rLv < lLv
    else
        return lLv < rLv
    end
end

function GemProxy.BasicComparer(l, r)
    if l.staticData.id == r.staticData.id then
        return l.id < r.id
    else
        return l.staticData.id > r.staticData.id
    end
end

function GemProxy.SecretLandComparer(l, r)
    if l.secretLandDatas.lv == r.secretLandDatas.lv then
        return l.staticData.id < r.staticData.id
    else
        return l.secretLandDatas.lv > r.secretLandDatas.lv
    end
end

function GemProxy.SkillQualityDescendingComparer(l, r)
    local skillQualityFromItemData = GemProxy.GetSkillQualityFromItemData(l)
    l = skillQualityFromItemData or 0
    local skillQualityFromItemData2 = GemProxy.GetSkillQualityFromItemData(r)
    r = skillQualityFromItemData2 or 0
    return r < l
end

function GemProxy.SkillQualityAscendingComparer(l, r)
    local skillQualityFromItemData = GemProxy.GetSkillQualityFromItemData(l)
    l = skillQualityFromItemData or maxInt
    local skillQualityFromItemData2 = GemProxy.GetSkillQualityFromItemData(r)
    r = skillQualityFromItemData2 or maxInt
    return l < r
end

function GemProxy.PredicateComparer(l, r, predicate)
    local lPredicate = predicate(l) and 1 or 0
    local rPredicate = predicate(r) and 1 or 0
    if lPredicate == rPredicate then
        return
    end
    return rPredicate < lPredicate
end

function GemProxy.GetAttrExpStoneItemID()
    local config = GameConfig.Gem and GameConfig.Gem.AttrExpStone
    local itemId = config and config.ItemID
    if type(itemId) ~= "number" or itemId <= 0 then
        return
    else
        return itemId
    end
end

function GemProxy.GetAttrExpStoneExp()
    local config = GameConfig.Gem and GameConfig.Gem.AttrExpStone
    local exp = config and config.Exp
    return (type(exp) ~= "number" or exp <= 0) and 0 or exp
end

function GemProxy.CheckIsAttrExpStoneStaticId(staticId)
    local expStoneId = GemProxy.GetAttrExpStoneItemID()
    return expStoneId ~= nil and staticId == expStoneId
end

function GemProxy.CheckIsAttrExpStone(itemData)
    if type(itemData) ~= "table" then
        return false
    end
    if itemData.staticData then
        return GemProxy.CheckIsAttrExpStoneStaticId(itemData.staticData.id)
    else
        return false
    end
end

function GemProxy.GetAttrExpStoneItemData()
    local expStoneId = GemProxy.GetAttrExpStoneItemID()
    if not expStoneId then
        return
    end
    if not GemProxy.CheckAttributeBagDataExists() then
        return
    end
    if not GemProxy.TryAssignBagProxyInstance() then
        return
    end
    local items = bagIns:GetItemsByStaticID(expStoneId, SceneItem_pb.EPACKTYPE_GEM_ATTR)
    if not items then
        return
    end
    for i = 1, #items do
        if items[i] and items[i].num and 0 < items[i].num then
            return items[i]
        end
    end
end

function GemProxy.CheckContainsGemAttrData(itemData)
    if type(itemData) == "table" then
        return GemProxy.CheckIsGemAttrData(itemData.gemAttrData)
    else
        return false
    end
end

function GemProxy.CheckContainsGemSkillData(itemData)
    if type(itemData) == "table" then
        return GemProxy.CheckIsGemSkillData(itemData.gemSkillData)
    else
        return false
    end
end

function GemProxy.CheckContainsGemSecretLandData(itemData)
    if type(itemData) == "table" then
        return GemProxy.CheckIsSecretLandData(itemData.secretLandDatas)
    else
        return false
    end
end

function GemProxy.CheckIsGemAttrData(data)
    return data ~= nil
        and type(data) == "table"
        and data.itemGuid ~= nil
        and data.itemGuid ~= ""
        and data.GetStaticDataOfCurLevel ~= nil
        and data:GetStaticDataOfCurLevel() ~= nil
end

function GemProxy.CheckIsGemSkillData(data)
    return data ~= nil
        and type(data) == "table"
        and data.itemGuid ~= nil
        and data.itemGuid ~= ""
        and data.id ~= nil
        and data.buffs ~= nil
end

function GemProxy.CheckIsSecretLandData(data)
    return data ~= nil and type(data) == "table" and nil ~= data.sData
end

function GemProxy.CheckIsEmbedded(itemData)
    local pos = GemProxy.GetEmbeddedPosition(itemData)
    return pos ~= nil and 0 < pos
end

function GemProxy.CheckIsSameName(a, b)
    if type(a) ~= "table" or type(b) ~= "table" or not a.staticData or not b.staticData then
        return false
    end
    local id = a.staticData.id
    if not id then
        return id
    end
    id = b.staticData.id
    if not id then
        return id
    end
    return a.staticData.id == b.staticData.id and a.id ~= b.id
end

function GemProxy.CheckIsFavorite(itemData)
    if type(itemData) ~= "table" then
        return false
    end
    if GemProxy.TryAssignBagProxyInstance() then
        return bagIns:CheckIsFavorite(itemData, GemProxy.PackageCheck)
    else
        return false
    end
end

function GemProxy.CheckIsUnappraised(itemData)
    if type(itemData) ~= "table" then
        return false
    end
    return GameConfig.Gem.Unidentified[itemData.staticData.id] ~= nil
end

function GemProxy.CheckAttributeBagDataExists()
    return GemProxy.CheckGemBagDataOfTypeExists(SceneItem_pb.EGEMTYPE_ATTR)
end

function GemProxy.CheckSkillBagDataExists()
    return GemProxy.CheckGemBagDataOfTypeExists(SceneItem_pb.EGEMTYPE_SKILL)
end

function GemProxy.CheckSecretLandBagDataExists()
    return GemProxy.CheckGemBagDataOfTypeExists(SceneItem_pb.EGEMTYPE_SECRETLAND)
end

function GemProxy.CheckGemBagDataOfTypeExists(gemType)
    local bagData = GemProxy.GetBagDataOfGemType(gemType)
    if bagData then
        return true
    end
    LogUtility.WarningFormat("Cannot find gem bag data with gem type = {0}", gemType)
    return false
end

function GemProxy.CheckIsGemPageAttributeCellId(cellId)
    return cellId and type(cellId) == "number" and 0 < cellId and cellId < 1000
end

function GemProxy.CheckIsGemPageSkillCellId(cellId)
    return cellId and type(cellId) == "number" and 1000 < cellId
end

function GemProxy.CheckGemIsUnlocked(withTip)
    if withTip == nil then
        withTip = true
    end
    return FunctionUnLockFunc.Me():CheckCanOpen(6200, withTip)
end

function GemProxy.CheckIsGemStaticData(staticData)
    if type(staticData) ~= "table" then
        return false
    end
    local t = staticData.Type
    if not t then
        return false
    end
    return t == 53 or t == 54 or t == 98
end

function GemProxy.CheckComposeDataGroupIsSameName(group)
    if type(group) ~= "table" or #group < 3 then
        return false
    end
    local sId
    if type(group[1]) == "table" then
        sId = group[1].staticData and group[1].staticData.id
    else
        sId = false
    end
    if not sId then
        return false
    end
    for i = 2, #group do
        if group[i] == BagItemEmptyType.Empty then
            return false
        end
        if type(group[i]) == "table" and group[i].staticData and group[i].staticData.id ~= sId then
            return false
        end
    end
    return true
end

function GemProxy.CheckComposeDataGroup(group)
    if type(group) ~= "table" or #group < 3 then
        return false
    end
    for i = 1, #group do
        if group[i] == BagItemEmptyType.Empty then
            return false
        end
    end
    return true
end

function GemProxy.CheckGemIsSculpted(gemItemData)
    if GemProxy.CheckContainsGemSkillData(gemItemData) then
        return GemProxy.CheckSkillDataIsSculpted(gemItemData.gemSkillData)
    else
        return false
    end
end

function GemProxy.CheckSkillDataIsSculpted(gemSkillData)
    if not gemSkillData or not next(gemSkillData) then
        return false
    end
    local sculpt = gemSkillData.sculptures
    return sculpt ~= nil and next(sculpt) ~= nil
end

function GemProxy.CheckIsGemDataDifferentFrom(saveData)
    if not GemProxy.TryAssignBagProxyInstance() then
        return false
    end
    if not saveData or type(saveData) ~= "table" then
        return false
    end
    do
        local sameName, itemExp, sameNameExp, foundSameNameWithMoreExp = nil
        for _, item in pairs(saveData) do
            if GemProxy.CheckContainsGemSkillData(item) then
                if not bagIns:GetItemByGuid(item.id, SceneItem_pb.EPACKTYPE_GEM_SKILL) then
                    return true
                end
            elseif GemProxy.CheckContainsGemSecretLandData(item) then
                if not bagIns:GetItemByGuid(item.id, SceneItem_pb.EPACKTYPE_GEM_SECRETLAND) then
                    return true
                end
            elseif GemProxy.CheckContainsGemAttrData(item) then
                itemExp = item.gemAttrData:GetTotalExp()
                sameName = bagIns:GetItemsByStaticID(item.staticData.id,
                    SceneItem_pb.EPACKTYPE_GEM_ATTR)
                foundSameNameWithMoreExp = false
                if sameName then
                    for _, sameNameItem in pairs(sameName) do
                        sameNameExp = sameNameItem.gemAttrData:GetTotalExp()
                        if GemProxy.CheckCharIdIsValid(sameNameItem.gemAttrData)
                            and itemExp <= sameNameExp then
                            foundSameNameWithMoreExp = true
                        end
                    end
                end
                if not foundSameNameWithMoreExp then
                    return true
                end
            end
        end
    end
    return false
end

function GemProxy.CheckCharIdIsValid(gem_data)
    if type(gem_data) ~= "table" then
        LogUtility.Warning("Argument invalid exception while checking charId")
        return false
    end
    if gem_data.__cname == "GemSecretLandData" then
        return gem_data:CheckCharIdIsValid()
    end
    local charId = gem_data.charid or gem_data.charId
    return not charId or charId == 0 or charId == Game.Myself.data.id
end

function GemProxy.TryAddFavoriteFilterToFilterPop(filterPop)
    if filterPop then
        filterPop:AddItem(ZhString.Gem_FilterFavorite, GemProxy.CheckIsFavorite)
        return
    else
        return
    end
end

function GemProxy.TryRemoveBannedProfessionsFromFilter(filterPop)
    if not filterPop then
        return
    end
    local bannedProfs = ProfessionProxy.GetBannedProfessions()
    for p, _ in pairs(bannedProfs) do
        if Table_Class[p] then
            filterPop:RemoveItem(ProfessionProxy.GetProfessionName(p,
                MyselfProxy.Instance:GetMySex()))
        end
    end
end

function GemProxy.TrySetFakeGemDataToGemCell(itemData, gemCell)
    if not GemProxy.CheckIsGemStaticData(itemData.staticData) or not gemCell or not gemCell.SetData then
        return
    end
    local fakeData = ReusableTable.CreateTable()
    fakeData.id = itemData.staticData.id
    if GemProxy.CheckIsAttrExpStone(itemData) then
        ReusableTable.DestroyAndClearTable(fakeData)
        gemCell:SetData(itemData)
        return
    end
    if itemData.staticData.Type == 53 then
        fakeData.lv = 1
        fakeData.exp = 0
        itemData.gemAttrData = GemAttrData.new("shop", fakeData)
    elseif itemData.staticData.Type == 54 then
        fakeData.buffs = _EmptyTable
        itemData.gemSkillData = GemSkillData.new("shop", fakeData)
    elseif itemData.staticData.Type == 98 then
        local secretLand_id = GemProxy.Instance:GetSecretLandID(itemData.staticData.id)
        itemData.secretLandDatas = GemSecretLandData.new(secretLand_id)
    end
    ReusableTable.DestroyAndClearTable(fakeData)
    gemCell:SetData(itemData)
end

function GemProxy.TryAssignBagProxyInstance()
    if not bagIns then
        bagIns = BagProxy.Instance
    end
    if bagIns then
        return true
    end
    LogUtility.Error("BagProxy.Instance not available!")
    return false
end

function GemProxy.TryParseGemAttrDataFromServerItemData(localItemData, serverItemData)
    localItemData.gemAttrData = nil
    if not serverItemData.attr or not serverItemData.attr.id or serverItemData.attr.id == 0 then
        return
    end
    if GemProxy.CheckIsAttrExpStoneStaticId(serverItemData.attr.id) then
        return
    end
    localItemData.gemAttrData = GemAttrData.new(serverItemData.base.guid, serverItemData.attr)
end

function GemProxy.TryParseGemSkillDataFromServerItemData(localItemData, serverItemData)
    localItemData.gemSkillData = nil
    if serverItemData.skill and serverItemData.skill.id and serverItemData.skill.id ~= 0 then
        localItemData.gemSkillData = GemSkillData.new(serverItemData.base.guid, serverItemData.skill)
    end
end

function GemProxy.RemoveEmbedded(datas)
    return GemProxy.RemoveItemDataByPredicate(datas, GemProxy.CheckIsEmbedded)
end

function GemProxy.RemoveFavorite(datas)
    return GemProxy.RemoveItemDataByPredicate(datas, GemProxy.CheckIsFavorite)
end

function GemProxy.RemoveNotRequiredItemData(datas, requiredPredicate, arg)
    if type(requiredPredicate) == "function" then
        return GemProxy.RemoveItemDataByPredicate(datas,
            function(data, arg2)
                return not requiredPredicate(data, arg2)
            end,
            arg)
    else
        return
    end
end

function GemProxy.RemoveItemDataByPredicate(datas, predicate, arg)
    if type(datas) ~= "table" then
        return
    end
    for i = #datas, 1, -1 do
        if predicate(datas[i], arg) then
            table.remove(datas, i)
        end
    end
end

function GemProxy.ToInteger(num)
    if type(num) ~= "number" then
        LogUtility.Error("You're trying to convert a non-number variable to integer!")
        return
    end
    local round = math.floor(num + 0.5)
    local delta = math.abs(num - round)
    if delta < 0.005 then
        return round
    else
        return nil
    end
end

function GemProxy.CreateGemComposeGroups(datas, countOfEveryGroup, groupCheck)
    tableClear(tempTable)
    local group, data = nil
    for i = 1, GemProxy.MultiComposeRowCount do
        arrayClear(tempArr)
        for j = 1, countOfEveryGroup do
            data = datas[countOfEveryGroup * (i - 1) + j]
            if not data or type(data) ~= "table" or not data.id then
                break
            end
            TableUtility.ArrayPushBack(tempArr, data)
            if j == countOfEveryGroup then
                if not groupCheck or groupCheck(tempArr) then
                    group = NetConfig.PBC and {} or SceneItem_pb.GemComposeGroup()
                    if not group.guids then
                        group.guids = {}
                    end
                    for k = 1, countOfEveryGroup do
                        group.guids[k] = tempArr[k].id
                    end
                    arrayPushBack(tempTable, group)
                end
            end
        end
    end
end

function GemProxy.CallAppraisal(staticId, count)
    if not staticId then
        return
    end
    if not count then
        count = 1
    end
    ServiceItemProxy.Instance:CallGemSkillAppraisalItemCmd(staticId, count)
end

function GemProxy.CallSkillSameNameCompose(datas)
    if not datas or not next(datas) then
        return
    end
    GemProxy.CreateGemComposeGroups(datas, 3, GemProxy.CheckComposeDataGroupIsSameName)
    ServiceItemProxy.Instance:CallGemSkillComposeSameItemCmd(tempTable)
end

function GemProxy.CallSkill3to1Compose(datas)
    if not datas or not next(datas) then
        return
    end
    GemProxy.CreateGemComposeGroups(datas, 3)
    ServiceItemProxy.Instance:CallGemSkillComposeQualityItemCmd(SceneItem_pb.EGEMCOMPOSETYPE_THREE,
        tempTable)
end

function GemProxy.CallSkill5to1Compose(datas, profession)
    if not datas or not next(datas) then
        return
    end
    GemProxy.CreateGemComposeGroups(datas, 5)
    ServiceItemProxy.Instance:CallGemSkillComposeQualityItemCmd(SceneItem_pb.EGEMCOMPOSETYPE_FIVE,
        tempTable, profession)
end

function GemProxy.CallAttributeUpgrade(targetGuid, materials)
    tableClear(tempTable)
    local sItem = nil
    for _, material in pairs(materials) do
        sItem = TableUtility.ArrayFindByPredicate(tempTable,
            function(item)
                return item.guid == material.id
            end)
        if sItem then
            sItem.count = sItem.count + material.num
        else
            sItem = NetConfig.PBC and {} or SceneItem_pb.SItem()
            sItem.guid, sItem.count = material.id, material.num or 0
            table.insert(tempTable, sItem)
        end
    end
    ServiceItemProxy.Instance:CallGemAttrUpgradeItemCmd(targetGuid, tempTable)
end

function GemProxy.CallEmbed(gemType, id, pos)
    if not gemType or not id or not pos then
        LogUtility.Error("Invalid argument while calling CallEmbed!")
        return
    end
    if GemProxy.IsGemType(gemType) then
        helplog("GemProxy:CallGemMountItemCmd gemType|id|pos: ", gemType, id, pos)
        ServiceItemProxy.Instance:CallGemMountItemCmd(gemType, id, pos)
        return
    end
    redlog("----------------------CallGemMountItemCmd 符文镶嵌 error gem_type ： ", gemType)
end

function GemProxy.CallRemove(gemType, id)
    if not gemType or not id then
        LogUtility.Error("Invalid argument while calling CallEmbed!")
        return
    end
    if GemProxy.IsGemType(gemType) then
        helplog("GemProxy:CallGemUnmountItemCmd gemType|id: ", gemType, id)
        ServiceItemProxy.Instance:CallGemUnmountItemCmd(gemType, id)
        return
    end
    redlog("----------------------CallGemUnmountItemCmd 符文卸载 error gem_type ： ", gemType)
end

function GemProxy.CallSculpt(guid, type, pos, isReset)
    isReset = isReset and true or false
    ServiceItemProxy.Instance:CallGemCarveItemCmd(guid, type, pos, isReset)
end

function GemProxy.CallSmelt(targetStaticId, datas, countOfEveryGroup)
    if not datas or not next(datas) then
        return
    end
    if not countOfEveryGroup then
        countOfEveryGroup = 3
    end
    GemProxy.CreateGemComposeGroups(datas, countOfEveryGroup)
    ServiceItemProxy.Instance:CallGemSmeltItemCmd(targetStaticId, tempTable)
end
