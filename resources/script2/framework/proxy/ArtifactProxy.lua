-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ArtifactProxy.txt

autoImport("ArtifactMakeData")
autoImport("ArtifactItemData")
ArtifactProxy = class("ArtifactProxy", pm.Proxy)
ArtifactProxy.Instance = nil
ArtifactProxy.NAME = "ArtifactProxy"
ArtifactProxy.OptionType = {
    Distribute = GuildCmd_pb.EARTIFACTOPTTYPE_DISTRIBUTE,
    Retrieve = GuildCmd_pb.EARTIFACTOPTTYPE_RETRIEVE,
    RetrieveCancle = GuildCmd_pb.EARTIFACTOPTTYPE_RETRIEVE_CANCEL,
    Return = GuildCmd_pb.EARTIFACTOPTTYPE_GIVEBACK,
    Decompose = GuildCmd_pb.EARTIFACTOPTTYPE_DECOMPOSE,
    RetrieveAll = GuildCmd_pb.EARTIFACTOPTTYPE_RETRIEVE_ALL
}
ArtifactProxy.NpcIDByType = {
    2621, 2622, 2623, 2624, 2625, 2626, 2627, 2628, 2629, 2630, 2631, 2632
}
ArtifactProxy.Type = { WeaponArtifact = 1, HeadBackArtifact = 2 }
local defaultProduceCount = 1
local typeCfg = GameConfig.ArtifactType

function ArtifactProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ArtifactProxy.NAME
    if ArtifactProxy.Instance == nil then
        ArtifactProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ArtifactProxy:Init()
    self.memberArtData = {}
    self.artifactData = {}
    self.produceMap = {}
    self.makeList = {}
    self.makeTable = {}
    self:ProcessLv1Artifact()
    self:InitReturnData()
end

function ArtifactProxy:ProcessLv1Artifact()
    self.autoUnlockId = {}
    for k, v in pairs(Table_Artifact) do
        if v.Level == 1 then
            self.autoUnlockId[v.id] = v.Type
        end
    end
end

function ArtifactProxy:InitParam(param)
    self.artifactType = param
end

function ArtifactProxy:GetArtifactType()
    return self.artifactType
end

function ArtifactProxy:SetArtifactData(data)
    local guildId = data.guild_id
    for i = 1, #data.itemupdates do
        local cellData = ArtifactItemData.new(data.itemupdates[i])
        helplog("data.itemupdates[i].guid: ", data.itemupdates[i].guid, guildId)
        cellData:SetGuildID(guildId)
        self.artifactData[data.itemupdates[i].guid] = cellData
    end
    for i = 1, #data.itemdels do
        local itemdel = data.itemdels[i]
        for guid, data2 in pairs(self.artifactData) do
            if guid == itemdel then
                self.artifactData[guid] = nil
            end
        end
    end
    for i = 1, #data.dataupdates do
        local data2 = ArtifactTypeData.new(data.dataupdates[i])
        local t = data2.type
        self.produceMap[t] = data2
    end
    TableUtility.ArrayClear(self.makeList)
    TableUtility.TableClear(self.makeTable)
    for k, v in pairs(self.produceMap) do
        local unlockIDs = self:_getUnlockID(v.type, v.maxLv)
        if unlockIDs then
            for j = 1, #unlockIDs do
                self.makeList[#self.makeList + 1] = unlockIDs[j]
            end
        end
    end
    self:_AddAutoUnlock()
    self:_setMakeTable()
    self:ResetGuildMemberArtifact()
end

local unlockID = {}

function ArtifactProxy:_getUnlockID(type, curMaxLv)
    TableUtility.ArrayClear(unlockID)
    for k, v in pairs(Table_Artifact) do
        if v.Type == type and v.Level <= curMaxLv + 1 then
            unlockID[#unlockID + 1] = v.id
        end
    end
    return unlockID
end

function ArtifactProxy:_AddAutoUnlock()
    for id, t in pairs(self.autoUnlockId) do
        if not self.produceMap[t] and not self.makeTable[id] then
            self.makeList[#self.makeList + 1] = id
        end
    end
    self:_setMakeTable()
end

function ArtifactProxy:_setMakeTable()
    for i = 1, #self.makeList do
        local id = self.makeList[i]
        if self.makeTable[id] == nil then
            self.makeTable[id] = ArtifactMakeData.new(id)
        end
    end
end

function ArtifactProxy:_getUnlockParam()
    local buildType = self.artifactType == 1 and GuildBuildingProxy.Type.EGUILDBUILDING_HIGH_REFINE
        or GuildBuildingProxy.Type.EGUILDBUILDING_ARTIFACT_HEAD
    local buildingData = GuildBuildingProxy.Instance:GetBuildingDataByType(buildType)
    if not buildingData or not buildingData.staticData or not buildingData.staticData.UnlockParam then
        return 0, 0
    end
    local param = buildingData.staticData.UnlockParam
    local ownlimit = param.ownlimit or 10
    local singlelimit = param.singlelimit or 10
    return ownlimit, singlelimit
end

function ArtifactProxy:IsOverLimitCount(data)
    local totalLimit, singleLimit = self:_getUnlockParam()
    local isLvUp = 1 < data.Level
    local singleTypeCount = self:_getOwnCountByType(data.Type)
    local totalCount = self:_getTotalArtifactCount()
    local single = isLvUp and singleTypeCount - 1 or singleTypeCount
    local total = isLvUp and totalCount - 1 or totalCount
    if singleLimit <= single then
        return 1
    end
    return totalLimit <= total and 2 or 0
end

function ArtifactProxy:_getOwnCountByType(t)
    local singleTypeCount = 0
    for guid, v in pairs(self.artifactData) do
        if v.type == t and v:IsBelongToMyselfGuild() then
            singleTypeCount = singleTypeCount + 1
        end
    end
    return singleTypeCount
end

function ArtifactProxy:_getTotalArtifactCount()
    local num = 0
    local buildType = self.artifactType == 1 and GuildBuildingProxy.Type.EGUILDBUILDING_HIGH_REFINE
        or GuildBuildingProxy.Type.EGUILDBUILDING_ARTIFACT_HEAD
    for k, v in pairs(self.artifactData) do
        if v.staticData and v.staticData.BuildingType == buildType and v:IsBelongToMyselfGuild() then
            num = num + 1
        end
    end
    return num
end

local typeFilter = {}

function ArtifactProxy:GetAreaFilter(filterData)
    TableUtility.ArrayClear(typeFilter)
    for k, v in pairs(filterData) do
        table.insert(typeFilter, k)
    end
    table.sort(typeFilter,
        function(l, r)
            return l < r
        end)
    return typeFilter
end

local data = {}

function ArtifactProxy:GetMakeList()
    TableUtility.ArrayClear(data)
    local typeConfig
    for i = 1, #self.makeList do
        local id = self.makeList[i]
        local itemtype = Table_Item[id] and Table_Item[id].Type
        if itemtype and typeConfig[itemtype] then
            data[#data + 1] = id
        end
    end
    table.sort(data,
        function(l, r)
            return self:SortMakeList(l, r)
        end)
    return data
end

function ArtifactProxy:SortMakeList(left, right)
    if left == nil or right == nil then
        return false
    end
    local lStaticData = Table_Artifact[left]
    local rStaticData = Table_Artifact[right]
    if lStaticData.Type == rStaticData.Type then
        return lStaticData.Level < rStaticData.Level
    else
        return lStaticData.Type < rStaticData.Type
    end
end

function ArtifactProxy:GetMakeData(id)
    return self.makeTable[id]
end

function ArtifactProxy:GetMySelfArtifact()
    local myId = Game.Myself.data.id
    local data = {}
    for k, v in pairs(self.artifactData) do
        if v.ownerID == myId then
            data[#data + 1] = v
        end
    end
    return data
end

function ArtifactProxy:InitReturnData()
    if self.readyReturnData then
        TableUtility.TableClear(self.readyReturnData)
    else
        self.readyReturnData = {}
    end
end

function ArtifactProxy:SetReturnArtifact(data)
    local guid = data.guid
    if self.readyReturnData[guid] then
        self.readyReturnData[guid] = nil
    else
        self.readyReturnData[guid] = data
    end
end

function ArtifactProxy:GetReturnArtifact()
    return self.readyReturnData
end

function ArtifactProxy:GetUnUseArtifacts()
    local result = {}
    for k, v in pairs(self.artifactData) do
        if v.Phase == ArtifactProxy.OptionType.Distribute and v:IsBelongToMyselfGuild() then
            result[#result + 1] = v
        end
    end
    return result
end

function ArtifactProxy:SetDistributeActiveFlag(v)
    self.distributeBtnSwitch = v
end

function ArtifactProxy:GetDistributeActiveFlag()
    return self.distributeBtnSwitch
end

function ArtifactProxy:ResetGuildMemberArtifact()
    self.memberArtData = {}
    for _, v in pairs(self.artifactData) do
        if v:IsBelongToMyselfGuild() then
            if not self.memberArtData[v.ownerID] then
                self.memberArtData[v.ownerID] = {}
            end
            table.insert(self.memberArtData[v.ownerID], v)
        end
    end
end

function ArtifactProxy:GetMemberArti(memberId)
    return self.memberArtData[memberId]
end

function ArtifactProxy:GetOptionalArtifacts(memberId)
    local result = {}
    local memberArtData = self:GetMemberArti(memberId)
    if memberArtData then
        for i = 1, #memberArtData do
            result[#result + 1] = memberArtData[i]
        end
    end
    local unUseArt = self:GetUnUseArtifacts()
    if not unUseArt then
        table.sort(result,
            function(l, r)
                if l.Phase == r.Phase then
                    if l.itemID == r.itemID then
                        return l.guid < r.guid
                    else
                        return l.itemID < r.itemID
                    end
                else
                    return l.Phase > r.Phase
                end
            end)
        return result
    end
    for i = 1, #unUseArt do
        result[#result + 1] = unUseArt[i]
    end
    table.sort(result,
        function(l, r)
            if l.Phase == r.Phase then
                if l.itemID == r.itemID then
                    return l.guid < r.guid
                else
                    return l.itemID < r.itemID
                end
            else
                return l.Phase > r.Phase
            end
        end)
    return result
end

function ArtifactProxy:ShowFloatAward(itemid)
    local itemData = ItemData.new("Temp", itemid)
    local temp = ReusableTable.CreateTable()
    temp.leftBtnText = ZhString.ArtifactMake_DisText

    function temp.leftBtnCallback()
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel, { view = PanelConfig.GuildInfoView })
    end

    temp.rightBtnText = ZhString.FloatAwardView_Confirm

    function temp.rightBtnCallback()
        GameFacade.Instance:sendNotification(UIEvent.CloseUI, UIViewType.Show3D2DLayer)
    end

    FloatAwardView.addItemDatasToShow({ itemData }, temp)
    ReusableTable.DestroyAndClearTable(temp)
end

function ArtifactProxy:GetProduceCount(t)
    if not self.produceMap or not self.produceMap[t] then
        return defaultProduceCount
    else
        return self.produceMap[t].produceCount
    end
end

function ArtifactProxy:ClearData()
    self.artifactData = {}
    self.produceMap = {}
    self.makeList = {}
    self.makeTable = {}
    self.memberArtData = {}
end
