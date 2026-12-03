-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/PersonalArtifactProxy.txt

PersonalArtifactProxy = class("PersonalArtifactProxy", pm.Proxy)
PersonalArtifactDecomposeEvent = { PutIn = "PersonalArtifactDecomposeEvent_PutIn" }
local str = "＋"
local tbl = {}
local arrayPushBack = nil
PersonalArtifactProxy.EArtifactState = {
    Undefined = 0,
    InActivated = 1,
    Fragments = 2,
    Activation = 3,
    Entery = 4
}
local _BagType = BagProxy.BagType.PersonalArtifact
local _EquipBagType = BagProxy.BagType.RoleEquip
PersonalArtifactFunctionState = {
    Default = 0,
    Shop = 0,
    Compose = 1,
    Refresh = 2,
    Decompose = 3,
    Exchange = 4
}

function PersonalArtifactProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "PersonalArtifactProxy"
    if PersonalArtifactProxy.Instance == nil then
        PersonalArtifactProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function PersonalArtifactProxy.QueryPackage(reinit)
    if FunctionUnLockFunc.CheckForbiddenByFuncState("personal_artifact_forbidden") then
        return
    end
    ServiceItemProxy.Instance:CallPackageItem(SceneItem_pb.EPACKTYPE_ARTIFACT, reinit)
    ServiceItemProxy.Instance:CallPackageItem(SceneItem_pb.EPACKTYPE_ARTIFACT_FLAGMENT, reinit)
end

function PersonalArtifactProxy:ProcessSaveData(save_type, save_id)
    self:ResetComposePreview()
    local search_result, id = SaveInfoProxy.Instance:GetPersonalArtifactId(save_id, save_type)
    if nil == search_result then
        return
    end
    if search_result then
        self.previewPersonalArtifactId = id
    else
        self.previewPersonalArtifactItemId = id
    end
end

function PersonalArtifactProxy:GetSaveArtifactId()
    return self.previewPersonalArtifactId
end

function PersonalArtifactProxy:GetSaveMissingArtifactItemId()
    return self.previewPersonalArtifactItemId
end

function PersonalArtifactProxy:GetPreviewProgress(save_type, save_id)
    local search_result, id = SaveInfoProxy.Instance:GetPersonalArtifactId(save_id, save_type)
    if search_result ~= true then
        return 0
    end
    local _bagMgr = BagProxy.Instance
    local data = _bagMgr.roleEquip:GetItemByGuid(id)
        or _bagMgr.personalArtifactBagData:GetItemByGuid(id)
    local aData = data and data.personalArtifactData
    if aData then
        return aData:GetAttrProgress()
    else
        return 0
    end
end

function PersonalArtifactProxy:GetCurArtifactAttrProgress()
    local roleEquip = BagProxy.Instance.roleEquip
    local equipItems = roleEquip:GetItems()
    if not equipItems then
        return 0
    end
    for i = 1, #equipItems do
        if equipItems[i]:IsRarePersonalArtifact() then
            local aData = equipItems[i].personalArtifactData
            return aData:GetAttrProgress()
        end
    end
    return 0
end

function PersonalArtifactProxy:ResetComposePreview()
    self.previewPersonalArtifactId = nil
    self.previewPersonalArtifactItemId = nil
end

function PersonalArtifactProxy:Init()
    if not arrayPushBack then
        arrayPushBack = TableUtility.ArrayPushBack
    end
    self:InitStaticData()
end

function PersonalArtifactProxy:InitStaticData()

end

function PersonalArtifactProxy:SetPreviewFlag(var)
    self.inPreview = var
end

function PersonalArtifactProxy:IsInPreview()
    return self.inPreview == true
end

function PersonalArtifactProxy:InitStaticAttrData()
    self.fragmentAttrBoundsMap = {}
    self.fragmentStaticAttrDataMap = {}
    self.fragmentQualityItemIdsMap = {}
    local fId, attrBoundMap, sDataMap, qItemIds, q = nil
    local _Table_Item = Table_Item
    for _, d in pairs(Table_PersonalArtifactAttr) do
        fId = d.FlagmentId
        local fragmentAttrBoundsMap = self.fragmentAttrBoundsMap[fId]
        attrBoundMap = fragmentAttrBoundsMap or {}
        attrBoundMap[d.id] = d.AttrBound
        self.fragmentAttrBoundsMap[fId] = attrBoundMap
        local fragmentStaticAttrDataMap = self.fragmentStaticAttrDataMap[fId]
        sDataMap = fragmentStaticAttrDataMap or {}
        sDataMap[d.id] = d
        self.fragmentStaticAttrDataMap[fId] = sDataMap
        q = _Table_Item[fId].Quality
        local fragmentQualityItemIdsMap = self.fragmentQualityItemIdsMap[q]
        qItemIds = fragmentQualityItemIdsMap or {}
        arrayPushBack(qItemIds, fId)
        self.fragmentQualityItemIdsMap[q] = qItemIds
    end
    for _, ids in pairs(self.fragmentQualityItemIdsMap) do
        TableUtility.ArrayUnique(ids)
        table.sort(ids)
    end
end

function PersonalArtifactProxy:InitStaticFormulaItemIds()
    self.formulaId = {}
    self.typeMap = {}
    local PersonalArtifactFilter = GameConfig.PersonalArtifactFilter
    local t, element = nil
    local _Table_PersonalArtifactCompose = Table_PersonalArtifactCompose
    local _Table_Item = Table_Item
    for i = 1, #PersonalArtifactFilter do
        element = { class = PersonalArtifactFilter[i].name }
        for j = 1, #PersonalArtifactFilter[i].types do
            t = PersonalArtifactFilter[i].types[j]
            self.typeMap[t] = 1
            for id, _ in pairs(_Table_PersonalArtifactCompose) do
                if _Table_Item[id] and _Table_Item[id].Type == t then
                    arrayPushBack(self.formulaId, id)
                end
            end
        end
    end
end

function PersonalArtifactProxy:IsPersonalArtifactByItemType(t)
    if not self.typeMap then
        self:InitStaticFormulaItemIds()
    end
    return nil ~= self.typeMap[t]
end

function PersonalArtifactProxy:GetStaticAttrDataByIdAndValue(id, value)
    value = PersonalArtifactProxy.GetRealValue(value)
    if not self.fragmentAttrBoundsMap then
        self:InitStaticAttrData()
    end
    local fragmentAttrBoundsMap = self.fragmentAttrBoundsMap[id]
    local sId = nil
    if not fragmentAttrBoundsMap then
        return
    end
    for aId, attrBound in pairs(fragmentAttrBoundsMap) do
        if attrBound[1] <= value and value <= attrBound[2] then
            sId = aId
            break
        end
    end
    if not sId then
        return
    end
    local sDataMap = self.fragmentStaticAttrDataMap[id]
    if sDataMap then
        return sDataMap[sId]
    else
        return
    end
end

local function _getLabelColorFormatByStaticId(id)
    local f = PersonalArtifactProxy.GetBoundOrderByStaticAttrId(id)
    if f == 1 then
        return "[c][3A579B]%s[-][/c]（%s～%s）"
    end
    if f == 2 then
        return "[c][FFC514]%s[-][/c]（%s～%s）"
    end
    return f == 3 and "[c][FF7C08]%s[-][/c]（%s～%s）" or "[c][FF0000]%s[-][/c]（%s～%s）"
end

function PersonalArtifactProxy:GetAttrDescByIdAndValue(id, value, isActive)
    local sData = self:GetStaticAttrDataByIdAndValue(id, value)
    if not sData then
        return ""
    end
    value = PersonalArtifactProxy.GetRealValue(value)
    local desc = string.split(OverSea.LangManager.Instance():GetLangByKey(sData.Dsc), str)
    local labelColorFormat = _getLabelColorFormatByStaticId(sData.id)
    local attrMin = sData.AttrInit
    local attrMax = sData.AttrMax
    desc = desc[1]
    if not isActive then
        labelColorFormat = "[c][A0A0A0]%s（%s～%s）[-][/c]"
        desc = "[c][A0A0A0]" .. desc .. "[-][/c]"
    end
    if StringUtil.IsEmpty(desc) then
        return ""
    end
    if 0 < sData.IsPercent then
        labelColorFormat = string.gsub(labelColorFormat, "%%s", "%%s%%%%")
        value = value * 100
        attrMin = attrMin * 100
        attrMax = attrMax * 100
    end
    local sb = LuaStringBuilder.CreateAsTable()
    sb:Append(desc)
    sb:Append(str)
    sb:Append(string.format(labelColorFormat, value, attrMin, attrMax))
    local s = sb:ToString()
    sb:Destroy()
    return s
end

local function _getLabelColorFormatByStaticIdForShare(id)
    local f = PersonalArtifactProxy.GetBoundOrderByStaticAttrId(id)
    if f == 1 then
        return "[c][7AD6ED]%s[-][/c]（%s～%s）"
    end
    if f == 2 then
        return "[c][FFC514]%s[-][/c]（%s～%s）"
    end
    return f == 3 and "[c][FF7C08]%s[-][/c]（%s～%s）" or "[c][FF6363]%s[-][/c]（%s～%s）"
end

function PersonalArtifactProxy:GetAttrDescByIdAndValueForShare(id, value)
    local sData = self:GetStaticAttrDataByIdAndValue(id, value)
    if not sData then
        return ""
    end
    value = PersonalArtifactProxy.GetRealValue(value)
    local desc = string.split(OverSea.LangManager.Instance():GetLangByKey(sData.Dsc), str)
    local labelColorFormat = _getLabelColorFormatByStaticIdForShare(sData.id)
    local attrMin = sData.AttrInit
    local attrMax = sData.AttrMax
    desc = desc[1]
    if StringUtil.IsEmpty(desc) then
        return ""
    end
    if 0 < sData.IsPercent then
        labelColorFormat = string.gsub(labelColorFormat, "%%s", "%%s%%%%")
        value = value * 100
        attrMin = attrMin * 100
        attrMax = attrMax * 100
    end
    local sb = LuaStringBuilder.CreateAsTable()
    sb:Append(desc)
    sb:Append(str)
    sb:Append(string.format(labelColorFormat, value, attrMin, attrMax))
    local s = sb:ToString()
    sb:Destroy()
    return s
end

function PersonalArtifactProxy:GetCurEquipedPersonalArtifactGuid()
    return self.equipedPersonalArtifactGuid
end

function PersonalArtifactProxy:GetAllFormulaItems()
    if not self.formulaId then
        self:InitStaticFormulaItemIds()
    end
    local formulaData = {}
    local IDs = self.formulaId
    for i = 1, #IDs do
        local bagItems = self:TryGetPersonalArtifactItems(IDs[i])
        if nil == next(bagItems) then
            local fakeItemdata = ItemData.new("personalArtifactFormula" .. tostring(i), IDs[i])
            fakeItemdata.personalArtifactData = PersonalArtifactData.new(fakeItemdata.staticData.id)
            fakeItemdata.personalArtifactData:SetFakeData()
            formulaData[#formulaData + 1] = fakeItemdata
        else
            for i2 = 1, #bagItems do
                formulaData[#formulaData + 1] = bagItems[i2]
                if bagItems[i2].bagtype == BagProxy.BagType.RoleEquip then
                    self.equipedPersonalArtifactGuid = bagItems[i2].id
                end
            end
        end
    end
    table.sort(formulaData,
        function(a, b)
            local aState = a:GetPersonalArtifactState()
            local bState = b:GetPersonalArtifactState()
            if aState == bState then
                if a.staticData.id == b.staticData.id then
                    return a.id < b.id
                else
                    return a.staticData.id < b.staticData.id
                end
            else
                return bState < aState
            end
        end)
    return formulaData
end

function PersonalArtifactProxy:GetFragmentItemIdsByQuality(quality)
    if not self.fragmentQualityItemIdsMap then
        self:InitStaticAttrData()
    end
    return quality and self.fragmentQualityItemIdsMap[quality]
end

function PersonalArtifactProxy.TryParseDataFromServerItemData(localItemData, serverItemData)
    localItemData.personalArtifactData = nil
    if not serverItemData.artifact then
        return
    end
    do
        local data = PersonalArtifactData.new(serverItemData.base.id, serverItemData.artifact)
        if data.isInited then
            localItemData.personalArtifactData = data
        end
    end
end

function PersonalArtifactProxy.GetFragmentItemDatasByStaticId(sId, includeFavorite)
    TableUtility.TableClear(tbl)
    local Instance = BagProxy.Instance
    local bagType = BagProxy.BagType.PersonalArtifactFragment
    local mats = Instance:GetItemsByStaticID(sId, bagType)
    if not mats then
        return tbl
    end
    for i = 1, #mats do
        if includeFavorite or not Instance:CheckIsFavorite(mats[i], bagType) then
            arrayPushBack(tbl, mats[i])
        end
    end
    return tbl
end

function PersonalArtifactProxy.GetFragmentItemNumByStaticId(sId, includeFavorite)
    local datas = PersonalArtifactProxy.GetFragmentItemDatasByStaticId(sId, includeFavorite)
    local sum = 0
    local guid = ""
    for i = 1, #datas do
        guid = datas[i].id
        sum = sum + (datas[i].num or 0)
    end
    return sum, guid
end

function PersonalArtifactProxy.GetBoundOrderByStaticAttrId(id)
    if type(id) ~= "number" then
        id = 0
    end
    return math.fmod(id, 4)
end

function PersonalArtifactProxy.GetRealValue(v)
    return v / 1000
end

function PersonalArtifactProxy.CallExchange(targetId, materials)
    if not targetId or type(materials) ~= "table" then
        return
    end
    local itemNumMap, mat = ReusableTable.CreateTable()
    for i = 1, #materials do
        mat = materials[i]
        local id = mat.staticData.id
        itemNumMap[id] = (itemNumMap[mat.staticData.id] or 0) + mat.num
    end
    local mats, items, targetNum, sitem = ReusableTable.CreateArray()
    for sId, num in pairs(itemNumMap) do
        if 0 < num then
            items = PersonalArtifactProxy.GetFragmentItemDatasByStaticId(sId)
            targetNum = num
            for i = 1, #items do
                sitem = NetConfig.PBC and {} or SceneItem_pb.SItem()
                sitem.guid, sitem.count = items[i].id, math.min(items[i].num, targetNum)
                table.insert(mats, sitem)
                targetNum = targetNum - sitem.count
                if targetNum <= 0 then
                    break
                end
            end
        end
    end
    ServiceItemProxy.Instance:CallPersonalArtifactExchangeItemCmd(targetId, mats)
    ReusableTable.DestroyArray(mats)
    ReusableTable.DestroyTable(itemNumMap)
end

function PersonalArtifactProxy.CallDecompose(chooseEquipMap)
    if type(chooseEquipMap) ~= "table" then
        return
    end
    local items, sitem = ReusableTable.CreateArray()
    for guid, data in pairs(chooseEquipMap) do
        if 0 < data.num then
            sitem = NetConfig.PBC and {} or SceneItem_pb.SItem()
            sitem.guid, sitem.count = guid, data.num
            table.insert(items, sitem)
        end
    end
    ServiceItemProxy.Instance:CallPersonalArtifactDecomposeItemCmd(items)
    ReusableTable.DestroyArray(items)
end

function PersonalArtifactProxy.CallCompose(targetId, materials)
    if not targetId or type(materials) ~= "table" then
        return
    end
    local items, sitem = ReusableTable.CreateArray()
    for i = 1, #materials do
        sitem = NetConfig.PBC and {} or SceneItem_pb.SItem()
        sitem.guid, sitem.count = materials[i].id, materials[i].num or 0
        table.insert(items, sitem)
    end
    ServiceItemProxy.Instance:CallPersonalArtifactComposeItemCmd(targetId, items)
    ReusableTable.DestroyArray(items)
end

function PersonalArtifactProxy:SetTargetArtifact(itemdata)
    self.curArtifact = itemdata
    self.curArtifactId = itemdata.staticData.id
    self.curArtifactguid = itemdata.id
    self.curArtifactComposeStatic = Table_PersonalArtifactCompose[self.curArtifactId]
end

function PersonalArtifactProxy:CheckFragmentActive(fragmentid)
    if self.curArtifact then
        return self.curArtifact:CheckFragmentActive(fragmentid)
    else
        return
    end
end

function PersonalArtifactProxy:GetRealTargetGuid()
    if string.match(self.curArtifactguid, "personalArtifactFormula") then
        return nil
    else
        return self.curArtifactguid
    end
end

function PersonalArtifactProxy:GetCurArtifactID()
    return self.curArtifactId
end

function PersonalArtifactProxy:GetCostNumByIndex(index)
    return self.curArtifactComposeStatic.CostFlagments[index][2]
end

function PersonalArtifactProxy:TryGetPersonalArtifactItem(id)
    local bagIns = BagProxy.Instance
    local bag = bagIns:GetBagByType(_BagType)
    local bagItems = bag and bag:GetItems()
    local item = nil
    if bagItems then
        for i = 1, #bagItems do
            item = bagItems[i]
            if item.id == id and item:IsRarePersonalArtifact() then
                return item
            end
        end
    end
    local roleEquip = bagIns.roleEquip
    local equipItems = roleEquip:GetItems()
    if not equipItems then
        return
    end
    for i = 1, #equipItems do
        if equipItems[i].id == id and equipItems[i]:IsRarePersonalArtifact() then
            return equipItems[i]
        end
    end
end

function PersonalArtifactProxy:TryGetPersonalArtifactItems(id, firstActive)
    local bagIns = BagProxy.Instance
    local bag = bagIns:GetBagByType(_BagType)
    local bagItems = bag and bag:GetItems()
    local item = nil
    local result = {}
    if bagItems then
        for i = 1, #bagItems do
            item = bagItems[i]
            if not (item.staticData.id ~= id or not item:IsRarePersonalArtifact()) then
                if firstActive then
                    return item
                end
                result[#result + 1] = item
            end
        end
    end
    local roleEquip = bagIns.roleEquip
    local equipItems = roleEquip:GetItems()
    if not equipItems then
        return result
    end
    for i = 1, #equipItems do
        if not (equipItems[i].staticData.id ~= id or not equipItems[i]:IsRarePersonalArtifact()) then
            if firstActive then
                return equipItems[i]
            end
            result[#result + 1] = equipItems[i]
        end
    end
    return result
end
