-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/GuildBuildingProxy.txt

local _ArrayFindIndex = TableUtility.ArrayFindIndex
local _ArrayClear = TableUtility.ArrayClear
local _HashToArray = TableUtil.HashToArray
autoImport("GuildTaskTraceData")
autoImport("GuildBuildingData")
autoImport("GuildingRankData")
GuildBuildingProxy = class("GuildBuildingProxy", pm.Proxy)
GuildBuildingProxy.Instance = nil
GuildBuildingProxy.NAME = "GuildBuildingProxy"
GuildBuildingProxy.Type = {
    EGUILDBUILDING_VENDING_MACHINE = GuildCmd_pb.EGUILDBUILDING_VENDING_MACHINE,
    EGUILDBUILDING_BAR = GuildCmd_pb.EGUILDBUILDING_BAR,
    EGUILDBUILDING_CAT_LITTER_BOX = GuildCmd_pb.EGUILDBUILDING_CAT_LITTER_BOX,
    EGUILDBUILDING_MAGIC_SEWING = GuildCmd_pb.EGUILDBUILDING_MAGIC_SEWING,
    EGUILDBUILDING_HIGH_REFINE = GuildCmd_pb.EGUILDBUILDING_HIGH_REFINE,
    EGUILDBUILDING_ARTIFACT_HEAD = GuildCmd_pb.EGUILDBUILDING_ARTIFACT_HEAD,
    EGUILDBUILDING_EGUILDBUILDING_CAT_PILLOW = GuildCmd_pb.EGUILDBUILDING_CAT_PILLOW,
    EGUILDBUILDING_EGUILDBUILDING_MATERIAL_MACHINE = GuildCmd_pb.EGUILDBUILDING_MATERIAL_MACHINE
}
GuildBuildingProxy.BuildAuth = {
    EBuildAuth_OnBuild = 1,
    EBuildAuth_OnCD = 2,
    EBuildAuth_Success = 3
}

function GuildBuildingProxy:ctor(proxyName, data)
    self.proxyName = proxyName or GuildBuildingProxy.NAME
    if GuildBuildingProxy.Instance == nil then
        GuildBuildingProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:ResetData()
end

function GuildBuildingProxy.GetGuildBuildingID(building_type, level)
    return building_type * 1000 + level
end

function GuildBuildingProxy:InitBuilding(nnpc, params)
    self.npc = nnpc
    self.params = params
end

function GuildBuildingProxy:GetNPC()
    return self.npc
end

function GuildBuildingProxy:GetBuildingType()
    return self.params
end

function GuildBuildingProxy:ResetData()
    self.buildDataList = {}
    self.BuildingData = {}
    self.shopBuildType = {}
    self.rankArray = {}
    self.traceTaskList = {}
    self:SetMaxLv()
end

function GuildBuildingProxy:SetMaxLv()
    self.maxLvMap = {}
    for k, v in pairs(Table_GuildBuilding) do
        local lv = self.maxLvMap[v.Type]
        if lv then
            self.maxLvMap[v.Type] = math.max(lv, v.Level)
        else
            self.maxLvMap[v.Type] = v.Level
        end
    end
end

function GuildBuildingProxy:GetMaxLv(type)
    return self.maxLvMap[type] or 10
end

function GuildBuildingProxy:SetBuildingData(serviceData)
    self.buildingDataDirty = true
    for i = 1, #serviceData do
        local data = GuildBuildingData.new()
        data:SetData(serviceData[i])
        local valid = true
        if nil ~= Table_FuncState[4]
            and 0 < _ArrayFindIndex(Table_FuncState[4].NpcID, data.staticData.NpcID) then
            valid = FunctionUnLockFunc.checkFuncStateValid(4)
        end
        if valid then
            self.BuildingData[data.type] = data
        end
        if data.type == GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING then
            local static = self:CfgData(data.type, data.level)
            if static then
                local strength_pos = static.UnlockParam
                    and static.UnlockParam.equip
                    and static.UnlockParam.equip.strength_pos
                    or nil
                if strength_pos then
                    StrengthProxy.Instance:SetValidGuildStrengthSite(static.UnlockParam.equip.strength_pos)
                else
                    redlog("公会建筑魔法缝纫机 未配置加固部位。建筑等级 : ", data.level)
                end
            end
        end
    end
end

function GuildBuildingProxy:HandleRecvBuildingTaskUpdate(server_data)
    if GuildProxy.Instance:IHaveGuild() then
        GuildProxy.Instance.myGuildData.challenge_task_list_dirty = true
    end
    _ArrayClear(self.traceTaskList)
    for i = 1, #server_data do
        local reward = server_data[i].reward
        local refresh_time = server_data[i].refreshtime
        local id = GuildBuildingProxy.GetGuildBuildingID(server_data[i].type, server_data[i].level)
        local traceTaskData = GuildTaskTraceData.new()
        traceTaskData:SetBuildingData(id, refresh_time, reward)
        self.traceTaskList[#self.traceTaskList + 1] = traceTaskData
    end
end

function GuildBuildingProxy:GetTaskTraceData()
    return self.traceTaskList
end

function GuildBuildingProxy:SetSubmitTimes(t)
    self.curSubmitTime = t
end

function GuildBuildingProxy:PlayBuildingLvupEff(effects)
    local sendTypes = {}
    for i = 1, #effects do
        local gType = effects[i].type
        local glevel = effects[i].level
        local buildingData = self:GetBuildingDataByType(gType)
        if buildingData and buildingData.staticData then
            local data = GuildCmd_pb.BuildingLvupEffect()
            local name = buildingData.staticData.Name
            local icon = buildingData.staticData.Icon
            self:_playEffect(icon, name, glevel)
            data.type = gType
            data.level = glevel
            sendTypes[#sendTypes + 1] = data
        end
    end
    if 0 < #sendTypes then
        ServiceGuildCmdProxy.Instance:CallBuildingLvupEffGuildCmd(sendTypes)
    end
end

function GuildBuildingProxy:PlayUpdateEffect()
    local myGuildMemberData = GuildProxy.Instance:GetMyGuildMemberData()
    if not myGuildMemberData then
        return
    end
    do
        local guildings = myGuildMemberData:GetBuildingLevelup()
        local sendTypes = {}
        for i = 1, #guildings do
            local gType = guildings[i].type
            local needPlay = guildings[i].levelupeffect
            if needPlay then
                local buildingData = self.BuildingData[gType]
                if buildingData and buildingData.staticData then
                    local data = GuildCmd_pb.BuildingLvupEffect()
                    local name = buildingData.staticData.Name
                    local glevel = buildingData.staticData.Level
                    local icon = buildingData.staticData.Icon
                    self:_playEffect(icon, name, glevel)
                    data.type = gType
                    data.level = glevel
                    sendTypes[#sendTypes + 1] = data
                end
            end
        end
        if 0 < #sendTypes then
            ServiceGuildCmdProxy.Instance:CallBuildingLvupEffGuildCmd(sendTypes)
        end
    end
end

function GuildBuildingProxy:_playEffect(icon, name, level)
    local data = {}
    data.icontype = 0
    data.icon = icon or "item_150"
    data.content = string.format(ZhString.GuildBuilding_TypeLevelUp, name, level)
    GameFacade.Instance:sendNotification(UIEvent.ShowUI, { viewname = "SystemUnLockView" })
    GameFacade.Instance:sendNotification(SystemUnLockEvent.CommonUnlockInfo, data)
end

function GuildBuildingProxy:GetMatData(type)
    local data = self:GetBuildingDataByType(type)
    if data then
        return data.uiMatData
    else
        return nil
    end
end

function GuildBuildingProxy:HasAuthorization()
    return GuildProxy.Instance:CanIDoAuthority(GuildAuthorityMap.Guild) and true or false
end

function GuildBuildingProxy:GetTotalSubmitCount(type)
    if not self.BuildingData[type] then
        return
    end
    local matData = self.BuildingData[type].uiMatData
    local num = 0
    for k, v in pairs(matData) do
        num = num + v.materials.count
    end
    return num
end

function GuildBuildingProxy:GetBuildingDataByType(type)
    if self.BuildingData[type] then
        return self.BuildingData[type]
    else
        return nil
    end
end

function GuildBuildingProxy:GetBuildingData()
    if self.buildingDataDirty then
        self.buildingDataDirty = false
        _ArrayClear(self.buildDataList)
        _HashToArray(self.BuildingData, self.buildDataList)
        table.sort(self.buildDataList,
            function(a, b)
                return a.staticData.sortid < b.staticData.sortid
            end)
    end
    return self.buildDataList
end

function GuildBuildingProxy:GetBuildingLevelByType(type)
    local buildData = self:GetBuildingDataByType(type)
    if buildData then
        return buildData.level
    else
        return nil
    end
end

function GuildBuildingProxy:SortRankArray(a, b)
    if a.submitCountTotal == b.submitCountTotal then
        return a.submitTime < b.submitTime
    else
        return a.submitCountTotal > b.submitCountTotal
    end
end

function GuildBuildingProxy:SetBuildingRank(data)
    self:ClearRankArray()
    local myGuildData = GuildProxy.Instance.myGuildData
    local items = data.items
    local memberData
    for i = 1, #items do
        local data2 = GuildingRankData.new()
        local item = items[i]
        if myGuildData and memberData then
            data2:Server_SetData(item)
            self.rankArray[#self.rankArray + 1] = data2
        end
    end
    if not self.rankArray or #self.rankArray < 0 then
        return
    end
    table.sort(self.rankArray,
        function(l, r)
            return self:SortRankArray(l, r)
        end)
end

function GuildBuildingProxy:ClearRankArray()
    _ArrayClear(self.rankArray)
end

function GuildBuildingProxy:GetRankArray()
    return self.rankArray
end

function GuildBuildingProxy:GetCurBuilding()
    for k, v in pairs(self.BuildingData) do
        if v.isbuilding then
            return v
        end
    end
    return nil
end

function GuildBuildingProxy:GetBuildAuth()
    for k, v in pairs(self.BuildingData) do
        if v.isbuilding then
            return GuildBuildingProxy.BuildAuth.EBuildAuth_OnBuild
        end
        if not v:CanBuildByTime() then
            return GuildBuildingProxy.BuildAuth.EBuildAuth_OnCD
        end
    end
    return GuildBuildingProxy.BuildAuth.EBuildAuth_Success
end

function GuildBuildingProxy:_getBuildingTypeByShopType(t)
    for k, v in pairs(Table_GuildBuilding) do
        if v.UnlockParam and v.UnlockParam.shoptype and v.UnlockParam.shoptype == t then
            self.shopBuildType[t] = v.Type
            return v.Type
        end
    end
    return nil
end

function GuildBuildingProxy:ShopGoodsLocked(shopType, shopId)
    local bType = self.shopBuildType[shopType] or self:_getBuildingTypeByShopType(shopType)
    if not bType then
        return true
    end
    do
        local buildData = self:GetBuildingDataByType(bType)
        if not buildData
            or not buildData.staticData
            or not buildData.staticData.UnlockParam
            or not buildData.staticData.UnlockParam.shopid then
            return true
        end
        local unlockIDs = buildData.staticData.UnlockParam.shopid
        if not unlockIDs or not (0 < #unlockIDs) then
            return true
        end
        for i = 1, #unlockIDs do
            if shopId == unlockIDs[i] then
                return false
            end
        end
    end
    return true
end

function GuildBuildingProxy:CfgData(type, lv)
    for k, v in pairs(Table_GuildBuilding) do
        if v.Type == type and v.Level == lv then
            return v
        end
    end
    return nil
end

local sewing = GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING
local pillow = GuildBuildingProxy.Type.EGUILDBUILDING_EGUILDBUILDING_CAT_PILLOW

function GuildBuildingProxy:GetStrengthMaxLvl()
    local sewingLvl = self:GetBuildingLevelByType(sewing)
    local pillowLvl = self:GetBuildingDataByType(pillow)
    if sewingLvl then
        sewingLvl = self:CfgData(sewing, sewingLvl)
    end
    if not sewingLvl or not sewingLvl.UnlockParam or not sewingLvl.UnlockParam.equip then
        sewingLvl = 0
    else
        local strengthmaxlv = sewingLvl.UnlockParam.equip.strengthmaxlv
        sewingLvl = strengthmaxlv or 0
    end
    if not pillowLvl or not pillowLvl.staticData or not pillowLvl.staticData.UnlockParam then
        pillowLvl = 0
    else
        local strengthmaxlv_add = pillowLvl.staticData.UnlockParam.strengthmaxlv_add
        pillowLvl = strengthmaxlv_add or 0
    end
    return sewingLvl + pillowLvl
end

function GuildBuildingProxy:GetGuildMaterialLimitCount()
    local gb = self:GetBuildingDataByType(GuildBuildingProxy.Type.EGUILDBUILDING_EGUILDBUILDING_MATERIAL_MACHINE)
    return (not gb or not gb.staticData or not gb.staticData.UnlockParam.maxcount) and 0
        or gb.staticData.UnlockParam.maxcount
end

function GuildBuildingProxy:GetGuildBuildingTaskInfo(type)
    local taskList = self:GetTaskTraceData()
    if not taskList or not (0 < #taskList) then
        return
    end
    for i = 1, #taskList do
        if taskList[i].buildingType == type then
            return taskList[i]
        end
    end
end

function GuildBuildingProxy:GetNextRefineMaxUpLv(curRefineMaxlv)
    if 15 <= curRefineMaxlv then
        return
    end
    local nextUnlockLv = nil
    for k, v in pairs(Table_GuildBuilding) do
        if v.Type == GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING then
            local unlockParam = v.UnlockParam
            local unlockRefineLv = unlockParam
                and unlockParam.equip
                and unlockParam.equip.refinemaxlv
            if unlockRefineLv and curRefineMaxlv < unlockRefineLv then
                if not nextUnlockLv or v.Level < nextUnlockLv then
                    nextUnlockLv = v.Level
                end
            end
        end
    end
    return nextUnlockLv
end

function GuildBuildingProxy:GetMiyinRefineValid(equipType)
    local taskData = self:GetGuildBuildingTaskInfo(GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING)
    if not taskData then
        return false
    end
    local taskID = taskData.id
    local sData = Table_GuildBuilding[taskID]
    if not sData then
        return false
    end
    local unlockParam = sData.UnlockParam
    local equipConfig = unlockParam and unlockParam.equip
    return not (not equipConfig
        or not equipConfig.refine_type
        or not (0 < TableUtility.ArrayFindIndex(equipConfig.refine_type, equipType)))
end

function GuildBuildingProxy:GetMiyinRefineUnlockLv(equipType)
    local nextUnlockLv = nil
    for k, v in pairs(Table_GuildBuilding) do
        if v.Type == GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING then
            local unlockParam = v.UnlockParam
            local unlockRefineType = unlockParam
                and unlockParam.equip
                and unlockParam.equip.refine_type
            if 0 < TableUtility.ArrayFindIndex(unlockRefineType, equipType) then
                if not nextUnlockLv or v.Level < nextUnlockLv then
                    nextUnlockLv = v.Level
                end
            end
        end
    end
    return nextUnlockLv
end

function GuildBuildingProxy:GetMiyinRefineUnlockedType()
    local result = {}
    local taskData = self:GetGuildBuildingTaskInfo(GuildBuildingProxy.Type.EGUILDBUILDING_MAGIC_SEWING)
    if not taskData then
        return
    end
    local taskID = taskData.id
    local sData = Table_GuildBuilding[taskID]
    if not sData then
        return
    end
    local unlockParam = sData.UnlockParam
    local equipConfig = unlockParam and unlockParam.equip
    if not equipConfig or not equipConfig.refine_type then
        return
    end
    TableUtility.ArrayShallowCopy(result, equipConfig.refine_type)
    return result
end
