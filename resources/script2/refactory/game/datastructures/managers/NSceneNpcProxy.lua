-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/DataStructures/Managers/NSceneNpcProxy.txt

autoImport("SceneCreatureProxy")
NSceneNpcProxy = class("NSceneNpcProxy", SceneCreatureProxy)
NSceneNpcProxy.Instance = nil
NSceneNpcProxy.NAME = "NSceneNpcProxy"
local tmpArray = {}
local tempPos = LuaVector3.Zero()
local _SqrDistance = LuaVector3.Distance_Square
local TrapNpcID = nil

function NSceneNpcProxy:ctor(proxyName, data)
    self:CountClear()
    self.cacheParts = {}
    self.userMap = {}
    self.clientUserMap = {}
    self.npcMap = {}
    self.npcGroupMap = {}
    self.userMapDead = {}
    self.userMapRemove = {}
    if NSceneNpcProxy.Instance == nil then
        NSceneNpcProxy.Instance = self
    end
    self.proxyName = proxyName or NSceneNpcProxy.NAME
    if Game and Game.LogicManager_Creature then
        Game.LogicManager_Creature:SetSceneNpcProxy(self)
    end
    self.siegeCars = {}
    self.delayRemoveDuration = {}
    self.delayRemoveDuration[NpcData.NpcDetailedType.MVP] = GameConfig.MonsterBodyDisappear.MVP
    self.delayRemoveDuration[NpcData.NpcDetailedType.MINI] = GameConfig.MonsterBodyDisappear.MINI
    self.delayRemoveDuration[NpcData.NpcDetailedType.NPC] = GameConfig.MonsterBodyDisappear.NPC
    self.delayRemoveDuration[NpcData.NpcDetailedType.Monster] = GameConfig.MonsterBodyDisappear.Monster
end

function NSceneNpcProxy:SyncMove(data, isPathFidingOptOn)
    local npc = self:Find(data.charid)
    if nil == npc then
        return false
    end
    npc:Server_MoveToXYZCmd(data.pos.x, data.pos.y, data.pos.z)
    local f_notifyMove = npc.data and npc.data.GetFeature_NotifyMove
    if f_notifyMove and f_notifyMove(npc.data) then
        GameFacade.Instance:sendNotification(SceneUserEvent.NpcSyncMove, npc.data.id)
    end
    return true
end

local function FUNC_GET_NPC_CLASSREF(data, classRef)
    if classRef then
        return classRef
    end
    for k, v in pairs(GameConfig.DressUp.stageid) do
        if data.npcID == v then
            return NStageNpc
        end
    end
    return NNpc
end

function NSceneNpcProxy:Add(data, classRef, isTrap)
    local npc = NSceneNpcProxy.super.Find(self, data.id)
    if npc then
        return npc
    end
    local npcID = data.npcID
    if Table_Monster[npcID] == nil and Table_Npc[npcID] == nil then
        LogUtility.Error(string.format("Not Find Config(id: %s) In Table[Monster/Npc].", npcID))
        return
    end
    local clientNpc, id = self:GetClientNpcInfo(data.id, data.uniqueid)
    if clientNpc then
        self:RemoveFromClientMap(id)
        clientNpc:ReInitByServer(data)
        npc = clientNpc
    else
        classRef = FUNC_GET_NPC_CLASSREF(data, classRef)
        npc = classRef.CreateAsTable(data)
        if (classRef == NNpc
            or classRef == NStageNpc
            or classRef == NFollowNpc
            or classRef == NFollowOwnerNpc)
            and isTrap
            and data.owner ~= 0 then
            local creature = SceneCreatureProxy.FindCreature(data.owner)
            if creature and creature.data:GetCamp() == RoleDefines_Camp.ENEMY then
                npc:ShowWarnRingEffect()
            end
        end
    end
    self:AddNpc(npc)
    self.userMap[data.id] = npc
    if 0 < data.searchrange then
        npc:ShowViewRange(data.searchrange)
    end
    self:CountPlus()
    npc:RegistCulling()
    if npc.data:IsMusicBox() then
        FunctionMusicBox.Me():AddMusicBox(npc)
    elseif npc.data:IsSkada() then
        HomeSkadaManager.Me():CreateSkadaMonitor(npc)
    end
    local spEffectDatas = data.speffectdata
    if nil ~= spEffectDatas then
        for i = 1, #spEffectDatas do
            npc:Server_AddSpEffect(spEffectDatas[i])
        end
    end
    npc:PlayAppearanceAnimation_OnInit()
    if Game.Myself then
        Game.Myself:OnAddNpc(npc)
    end
    local chantskill = data.chantskill
    if chantskill then
        npc:SetChantSkill(chantskill)
    end
    self:HandleAddScenicBuffs(data)
    return npc
end

function NSceneNpcProxy:Remove(guid, delay, fadeout)
    local targetguid = MyselfProxy.Instance:GetTargetAndPos()
    if targetguid and targetguid == guid then
        return
    end
    local npc = self:Find(guid)
    if nil == npc then
        return false
    end
    self:RemoveNpc(npc)
    if not npc:IsDead() or not npc.data:IsMonster_Detail() then
        if delay == nil or not (0 < delay) then
            if fadeout == nil or not (0 < fadeout) then
                self:RealRemove(guid, false)
            else
                self:DelayRemove(npc, delay, fadeout)
            end
        else
            self:DelayRemove(npc, delay, fadeout)
        end
    else
        GameFacade.Instance:sendNotification(CreatureEvent.NpcDie, npc)
        EventManager.Me():PassEvent(CreatureEvent.NpcDie, npc)
        self:Die(guid, npc, fadeout ~= nil and 0 < fadeout and fadeout or nil)
    end
    return true
end

function NSceneNpcProxy:AddClientNpc(clientNpc, byUniqueId)
    if not clientNpc then
        return
    end
    local uid = 0
    if byUniqueId then
        if clientNpc.data then
            local uniqueid = clientNpc.data.uniqueid
            uid = uniqueid or 0
        else
            uid = 0
        end
    elseif clientNpc.data then
        local id = clientNpc.data.id
        uid = id or 0
    else
        uid = 0
    end
    local temp = self.clientUserMap[uid]
    if temp and temp ~= clientNpc then
        self.clientUserMap[uid] = nil
        temp:Destroy()
    end
    self.clientUserMap[uid] = clientNpc
    clientNpc:RegistCulling()
    clientNpc:InitByClient()
end

function NSceneNpcProxy:ChangeClientNpc(from, to)
    if from == nil or from == 0 or to == nil or to == 0 then
        return
    end
    local npc = self.clientUserMap[from]
    if npc == nil then
        return
    end
    self.clientUserMap[from] = nil
    do
        local temp = self.clientUserMap[to]
        if temp ~= nil and temp ~= npc then
            self.clientUserMap[to] = nil
            temp:Destroy()
        end
        self.clientUserMap[to] = npc
    end
end

function NSceneNpcProxy:GetClientNpc(uniqueid)
    return self.clientUserMap[uniqueid]
end

function NSceneNpcProxy:GetClientNpcInfo(guid, uniqueid)
    local npc = nil
    if guid ~= nil and guid ~= 0 then
        npc = self.clientUserMap[guid]
        if npc ~= nil then
            return npc, guid
        end
    end
    if uniqueid == nil or uniqueid == 0 then
        return
    end
    npc = self.clientUserMap[uniqueid]
    if npc == nil then
        return
    else
        return npc, uniqueid
    end
end

function NSceneNpcProxy:GetClientAll()
    return self.clientUserMap
end

function NSceneNpcProxy:GetClientNpcByGUID(id)
    for _, clientNpc in pairs(self.clientUserMap) do
        if clientNpc.data and clientNpc.data.id == id then
            return clientNpc
        end
    end
    return nil
end

function NSceneNpcProxy:GetClientNpcsByNpcID(npcid)
    local list = {}
    for _, clientNpc in pairs(self.clientUserMap) do
        if clientNpc.data and clientNpc.data.staticData.id == npcid then
            table.insert(list, clientNpc)
        end
    end
    return list
end

function NSceneNpcProxy:RemoveFromClientMap(uniqueid)
    if self.clientUserMap[uniqueid] then
        self.clientUserMap[uniqueid] = nil
        return true
    else
        return false
    end
end

function NSceneNpcProxy:ClearClientNpcs()
    for k, npc in pairs(self.clientUserMap) do
        self.clientUserMap[k] = nil
        npc:Destroy()
    end
end

function NSceneNpcProxy:CheckNpcType(guid)
    local npc = self:Find(guid)
    if npc ~= nil and npc.data:IsMonster_Detail() then
        npc:SetDeadTime()
    end
end

function NSceneNpcProxy:SetSearchRange(data)
    local npc = self:Find(data.id)
    if npc ~= nil then
        npc:ShowViewRange(data.range)
    end
end

local tmpNpcs = {}

function NSceneNpcProxy:PureAddSome(datas)
    local data = nil
    if not TrapNpcID then
        TrapNpcID = {}
        for i = 1, #GameConfig.TrapNpcID do
            TrapNpcID[ GameConfig.TrapNpcID[i] ] = 1
        end
    end
    for i = 1, #datas do
        data = datas[i]
        if data ~= nil then
            local isTrap = TrapNpcID[data.npcID] ~= nil
            local staticData = Table_Npc[data.npcID]
            local npcType = staticData and staticData.Type or -1
            if npcType == "UserHandcartNpc" then
                tmpNpcs[#tmpNpcs + 1] = self:Add(data, NFollowOwnerNpc, isTrap)
            elseif npcType == "RotateNpc" then
                tmpNpcs[#tmpNpcs + 1] = self:Add(data, NCircleTraceNpc, isTrap)
            elseif npcType == "Firework" then
                tmpNpcs[#tmpNpcs + 1] = self:Add(data, nil, isTrap)
            elseif npcType == "ShowNpc" then
                tmpNpcs[#tmpNpcs + 1] = self:Add(data, NShowNpc, isTrap)
            elseif data.owner == 0 or isTrap then
                tmpNpcs[#tmpNpcs + 1] = self:Add(data, nil, isTrap)
            else
                tmpArray[#tmpArray + 1] = data
            end
        end
    end
    if 0 < #tmpNpcs then
        GameFacade.Instance:sendNotification(SceneUserEvent.SceneAddNpcs, tmpNpcs)
        EventManager.Me():PassEvent(SceneUserEvent.SceneAddNpcs, tmpNpcs)
        TableUtility.ArrayClear(tmpNpcs)
    end
    if tmpArray and 0 < #tmpArray then
        NScenePetProxy.Instance:PureAddSome(tmpArray)
        TableUtility.ArrayClear(tmpArray)
    end
    SceneCarrierProxy.Instance:PureAddSome(datas)
end

function NSceneNpcProxy:RemoveSome(guids, delay, fadeout)
    local npcs = NSceneNpcProxy.super.RemoveSome(self, guids, delay, fadeout)
    if npcs and 0 < #npcs then
        GameFacade.Instance:sendNotification(SceneUserEvent.SceneRemoveNpcs, npcs)
        EventManager.Me():PassEvent(SceneUserEvent.SceneRemoveNpcs, npcs)
        self:HandleRemoveScenicBuffs(guids)
    end
end

function NSceneNpcProxy:Die(guid, npc, delay)
    if npc == nil then
        npc = self:Find(guid)
    end
    if not npc then
        return npc
    end
    if not delay then
        delay = self.delayRemoveDuration[npc.data.detailedType]
    end
    if delay == nil then
        delay = 2000
    end
    npc:SetDelayRemove(delay / 1000)
    return npc
end

function NSceneNpcProxy:DelayRemove(npc, delay, duration)
    if not npc then
        return
    end
    if not delay then
        delay = 0
    end
    local value = npc
    local SetDelayRemove = value.SetDelayRemove
    local num = delay / 1000
    SetDelayRemove(value, num, duration and duration / 1000)
end

function NSceneNpcProxy:DieWithoutDelayRemove(guid)
    return NSceneNpcProxy.super.Die(self, guid)
end

function NSceneNpcProxy:RealRemove(guid, fade)
    if guid and MyselfProxy.Instance:GetTargetAndPos() == guid then
        return false
    end
    local npc = self.userMap[guid]
    if not npc then
        return false
    end
    if not npc.data:GetClientData() or Game.MapManager.clientNpcManager:IsForbid(npc) then
        npc:Destroy()
    else
        self:AddClientNpc(npc, Game.BigWorldManager:GetData(npc.data.id) == nil)
    end
    self.userMap[guid] = nil
    self:CountMinus()
    EventManager.Me():DispatchEvent(SceneCreatureEvent.CreatureRemove, guid)
    return true
end

local clearArr = {}

function NSceneNpcProxy:Clear()
    self:ChangeAddMode(SceneCreatureProxy.AddMode.Normal)
    self:ClearNpc()
    local npcs = NSceneNpcProxy.super.Clear(self)
    if npcs and 0 < #npcs then
        GameFacade.Instance:sendNotification(SceneUserEvent.SceneRemoveNpcs, npcs)
        EventManager.Me():PassEvent(SceneUserEvent.SceneRemoveNpcs, npcs)
    end
    self:ClearPartsCache()
    self:ClearClientNpcs()
end

function NSceneNpcProxy:GetOrCreatePartsFromStaticData(staticData)
    local parts = self.cacheParts[staticData.id]
    if parts == nil then
        parts = Asset_Role.CreatePartArray()
        Asset_RoleUtility.SetRoleParts(staticData, parts)
        self.cacheParts[staticData.id] = parts
    end
    return parts
end

local emptyParts = nil

function NSceneNpcProxy:GetNpcEmptyParts()
    if emptyParts == nil then
        emptyParts = Asset_Role.CreatePartArray()
    end
    return emptyParts
end

function NSceneNpcProxy:ClearPartsCache()
    if self.cacheParts then
        for k, v in pairs(self.cacheParts) do
            Asset_Role.DestroyPartArray(v)
            self.cacheParts[k] = nil
        end
    else
        self.cacheParts = {}
    end
end

function NSceneNpcProxy:AddNpcIntoMap(npc)
    local npcID = npc.data.staticData.id
    local npcList = self.npcMap[npcID]
    if nil == npcList then
        npcList = {}
        self.npcMap[npcID] = npcList
        npcList[#npcList + 1] = npc
        return
    end
    if 1 <= TableUtil.ArrayIndexOf(npcList, npc) then
        return
    end
    npcList[#npcList + 1] = npc
end

function NSceneNpcProxy:AddNpcIntoGroupMap(npc)
    local npcGroupID = npc.data:GetGroupID()
    if nil == npcGroupID then
        return
    end
    local npcList = self.npcGroupMap[npcGroupID]
    if nil == npcList then
        npcList = {}
        self.npcGroupMap[npcGroupID] = npcList
        npcList[#npcList + 1] = npc
        return
    end
    if 1 <= TableUtil.ArrayIndexOf(npcList, npc) then
        return
    end
    npcList[#npcList + 1] = npc
end

function NSceneNpcProxy:AddNpc(npc)
    self:AddNpcIntoMap(npc)
    self:AddNpcIntoGroupMap(npc)
end

function NSceneNpcProxy:RemoveNpcFromMap(npc)
    local npcID = npc.data.staticData.id
    local npcList = self.npcMap[npcID]
    if nil ~= npcList then
        TableUtil.Remove(npcList, npc)
    end
end

function NSceneNpcProxy:RemoveNpcFromGroupMap(npc)
    local npcGroupID = npc.data:GetGroupID()
    if nil == npcGroupID then
        return
    end
    local npcList = self.npcGroupMap[npcGroupID]
    if nil ~= npcList then
        TableUtil.Remove(npcList, npc)
    end
end

function NSceneNpcProxy:RemoveNpc(npc)
    if nil == npc then
        return
    end
    if npc.data:IsMusicBox() then
        FunctionMusicBox.Me():RemoveMusicBox(npc)
    end
    if npc.data:IsSkada() then
        HomeSkadaManager.Me():RemoveSkadaMonitor(npc)
    end
    self:RemoveNpcFromMap(npc)
    self:RemoveNpcFromGroupMap(npc)
end

function NSceneNpcProxy:ClearNpc()
    self.npcMap = {}
    self.npcGroupMap = {}
end

function NSceneNpcProxy:Find(guid)
    local ret = NSceneNpcProxy.super.Find(self, guid) or self:GetClientNpcByGUID(guid)
    return ret
end

function NSceneNpcProxy:PureFind(guid)
    return NSceneNpcProxy.super.Find(self, guid)
end

function NSceneNpcProxy:FindNpcs(npcID)
    return self.npcMap[npcID]
end

function NSceneNpcProxy:FindNpc(npcId, uniqueId, filter)
    local npcs = self.npcMap[npcId]
    if not npcs then
        return nil
    end
    for i = 1, #npcs do
        local npc = npcs[i]
        if (nil == filter or filter(npc)) and uniqueId == npc.data.uniqueid then
            return npc
        end
    end
    return nil
end

function NSceneNpcProxy:FindNpcsByGroupID(npcGroupID)
    return self.npcGroupMap[npcGroupID]
end

function NSceneNpcProxy:_FindNearestNpc(npcs, position, filter, randomDistance)
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    local nearestNpc, minDist = nil
    if nil == randomDistance then
        randomDistance = 0
    end
    local sqrRequireDis = randomDistance * randomDistance
    local canArrive
    for i = 1, #npcs do
        local npc = npcs[i]
        if nil == filter or filter(npc) then
            local npcPosition = npc:GetPosition()
            local sqrDis = _SqrDistance(npcPosition, tempPos)
            if 0 < sqrRequireDis and sqrDis < sqrRequireDis then
                return npc, math.sqrt(sqrDis)
            end
            if (not minDist or sqrDis < minDist) and canArrive then
                minDist = sqrDis
                nearestNpc = npc
            end
        end
    end
    return nearestNpc, minDist and math.sqrt(minDist)
end

local templist = nil

function NSceneNpcProxy:_FindNearestNpcByNavmesh(npcs, position, filter, randomDistance)
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    if templist == nil then
        templist = {}
    end
    if nil == randomDistance then
        randomDistance = 0
    end
    local sqrRequireDis = randomDistance * randomDistance
    local num = 3
    local insertCount = 0
    local inserted = nil
    for i = 1, #npcs do
        local npc = npcs[i]
        if nil == filter or filter(npc) then
            local npcPosition = npc:GetPosition()
            local sqrDis = _SqrDistance(npcPosition, tempPos)
            if 0 < sqrRequireDis and sqrDis < sqrRequireDis then
                TableUtility.ArrayClear(templist)
                return npc, math.sqrt(sqrDis)
            end
            inserted = false
            if insertCount < num then
                for j = 1, insertCount do
                    if sqrDis < templist[j][3] then
                        inserted = true
                        table.insert(templist, j, { npc, npcPosition, sqrDis })
                    end
                end
                if not inserted then
                    table.insert(templist, { npc, npcPosition, sqrDis })
                end
                insertCount = insertCount + 1
            else
                for j = 1, insertCount do
                    if sqrDis < templist[j][3] then
                        inserted = true
                        table.insert(templist, j, { npc, npcPosition, sqrDis })
                    end
                end
                if inserted then
                    table.remove(templist)
                end
            end
        end
    end
    local minDist = math.huge
    local nearestNpc = nil
    for i = 1, #templist do
        local npcPosition = templist[i][2]
        local suc, path = nil
        suc, path = NavMeshUtils.CanArrived(tempPos, npcPosition,
            WorldTeleport.DESTINATION_VALID_RANGE, true, nil)
        if suc then
            local dist = NavMeshUtils.GetPathDistance(path)
            if dist < minDist then
                minDist = dist
                nearestNpc = templist[i][1]
            end
        end
    end
    TableUtility.ArrayClear(templist)
    return nearestNpc, minDist
end

function NSceneNpcProxy:FindNearestNpc(position, npcID, filter, randomDistance, useNavmesh)
    local npcs = self:FindNpcs(npcID)
    if nil == npcs then
        return nil
    end
    if useNavmesh then
        return self:_FindNearestNpcByNavmesh(npcs, position, filter, randomDistance)
    else
        return self:_FindNearestNpc(npcs, position, filter, randomDistance)
    end
end

function NSceneNpcProxy:FindNearestNpc_IngoreCanArrive(position, npcID, filter, randomDistance)
    local npcs = self:FindNpcs(npcID)
    if nil == npcs then
        return nil
    end
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    local nearestNpc = nil
    local minDist = math.huge
    if not randomDistance then
        randomDistance = 0
    end
    randomDistance = randomDistance * randomDistance
    local sqrDistance = nil
    for i = 1, #npcs do
        if nil == filter or filter(npcs[i]) then
            sqrDistance = LuaVector3.Distance_Square(npcs[i]:GetPosition(), tempPos)
            if 0 < randomDistance and sqrDistance < randomDistance then
                return npcs[i], math.sqrt(sqrDistance)
            end
            if not nearestNpc or sqrDistance < minDist then
                minDist = sqrDistance
                nearestNpc = npcs[i]
            end
        end
    end
    return nearestNpc, minDist and math.sqrt(minDist)
end

function NSceneNpcProxy:FindNearestNpcByGroupID(position, npcGroupID, filter, randomDistance)
    local npcs = self:FindNpcsByGroupID(npcGroupID)
    if nil == npcs then
        return nil
    else
        return self:_FindNearestNpc(npcs, position, filter, randomDistance)
    end
end

function NSceneNpcProxy:FindNearestClientNpc(position, npcID, filter, randomDistance, useNavmesh)
    local npcs = self:GetClientNpcsByNpcID(npcID)
    if npcs == nil then
        return nil
    end
    if useNavmesh then
        return self:_FindNearestNpcByNavmesh(npcs, position, filter, randomDistance)
    else
        return self:_FindNearestNpc(npcs, position, filter, randomDistance)
    end
end

function NSceneNpcProxy:FindNearestNpcByNpcIDs(position, npcIDs, filter, randomDistance, useNavmesh)
    local npcs = {}
    for i = 1, #npcIDs do
        local singleNpcList = self:FindNpcs(npcIDs[i]) or {}
        for j = 1, #singleNpcList do
            table.insert(npcs, singleNpcList[j])
        end
    end
    if useNavmesh then
        return self:_FindNearestNpcByNavmesh(npcs, position, filter, randomDistance)
    else
        return self:_FindNearestNpc(npcs, position, filter, randomDistance)
    end
end

local nearNpcList = {}

function NSceneNpcProxy:FindNearNpcs(position, distance, filter)
    if Game.LogicManager_MapCell:IsCreatureUpdateWorking() then
        return Game.LogicManager_MapCell:GetCreaturesAround(position, filter, distance,
            Creature_Type.Npc)
    end
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    TableUtility.TableClear(nearNpcList)
    local sqrDis = distance * distance
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            if _SqrDistance(npc:GetPosition(), tempPos) <= sqrDis then
                if nil == filter or filter(npc) then
                    table.insert(nearNpcList, npc)
                end
            end
        end
    end
    return nearNpcList
end

function NSceneNpcProxy:FindNpcInRange(position, distance, filter, useRealTimeData)
    if not useRealTimeData and Game.LogicManager_MapCell:IsCreatureUpdateWorking() then
        return Game.LogicManager_MapCell:FindCreatureAround(position, filter, distance,
            Creature_Type.Npc)
    end
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    local sqrDis = distance * distance
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            if _SqrDistance(npc:GetPosition(), tempPos) <= sqrDis then
                if nil == filter or filter(npc) then
                    return npc
                end
            end
        end
    end
end

function NSceneNpcProxy:FindNearestInNearNpc(position, distance, filter)
    if Game.LogicManager_MapCell:IsCreatureUpdateWorking() then
        return Game.LogicManager_MapCell:FindNearestCreatureAround(position, filter, distance,
            Creature_Type.Npc)
    end
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    local nearestNpc = nil
    local minDistSq = distance * distance
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            local dist = _SqrDistance(npc:GetPosition(), tempPos)
            if dist <= minDistSq then
                if nil == filter or filter(npc) then
                    minDistSq = dist
                    nearestNpc = npc
                end
            end
        end
    end
    return nearestNpc
end

function NSceneNpcProxy:TraversingCreatureAround(position, distance, action)
    if not action then
        return
    end
    if Game.LogicManager_MapCell:IsCreatureUpdateWorking() then
        Game.LogicManager_MapCell:TraversingCreatureAround(position, action, distance,
            Creature_Type.Npc)
        return
    end
    LuaVector3.Better_Set(tempPos, position[1], position[2], position[3])
    local sqrDis = distance * distance
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            if _SqrDistance(v[i]:GetPosition(), tempPos) <= sqrDis then
                action(v[i])
            end
        end
    end
end

function NSceneNpcProxy:FindNpcByUniqueId(uniqueId, filter)
    local list = {}
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            if (nil == filter or filter(npc)) and uniqueId == npc.data.uniqueid then
                table.insert(list, npc)
            end
        end
    end
    local clientNpc = self.clientUserMap and self.clientUserMap[uniqueId]
    if not clientNpc then
        return list
    end
    if nil == filter or filter(clientNpc) then
        table.insert(list, clientNpc)
    end
    return list
end

function NSceneNpcProxy:PickSingleNpc(filter)
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            if nil == filter or filter(npc) then
                return npc
            end
        end
    end
end

function NSceneNpcProxy:PickNpcs(filter, tarList)
    local list = tarList or {}
    for k, v in pairs(self.npcMap) do
        for i = 1, #v do
            local npc = v[i]
            if nil == filter or filter(npc) then
                table.insert(list, npc)
            end
        end
    end
    return list
end

function NSceneNpcProxy:UpdateCamp(monstermap, camp)
    local campid = 1
    for npcStaticID, roles in pairs(self.npcMap) do
        for i = 1, #roles do
            local role = roles[i]
            if role and role.data then
                campid = monstermap[npcStaticID] and camp or 3 - camp
                if monstermap[npcStaticID] then
                    role.data:Camp_SetIsInTwelveScene(false)
                    role.data:Camp_SetIsInMyTeam(true)
                elseif role.data:IsBeingNpc_Detail() then
                    role.data:Camp_SetIsInTwelveScene(role.master_pvp_camp ~= camp)
                    role.data:Camp_SetIsInMyTeam(role.master_pvp_camp == camp)
                else
                    role.data:Camp_SetIsInTwelveScene(true)
                    role.data:Camp_SetIsInMyTeam(false)
                end
                if role.data:IsSiegeCar() then
                    self.siegeCars[campid] = role.data.id
                    local sceneUI = role:GetSceneUI()
                    if sceneUI then
                        sceneUI.roleTopUI:SetSiegeCarInfo(role, campid)
                    end
                end
            end
        end
    end
end

function NSceneNpcProxy:SyncServerSkill(data)
    local petid = data.petid
    if petid == nil or not (0 < petid) then
        return NSceneUserProxy.super.SyncServerSkill(self, data)
    else
        return self:SyncServerPetSkill(data)
    end
end

function NSceneNpcProxy:AddToDeadMap(guid)
    self.userMapDead[guid] = guid
end

function NSceneNpcProxy:AddToRemoveMap(guid)
    self.userMapRemove[guid] = guid
end

function NSceneNpcProxy:PrintNpcDeadRemoveMap()
    redlog("PrintNpcDeadRemoveMap ========== start ==========")
    local containsMap = {}
    local diffMap = {}
    local countDead = 0
    for k, v in pairs(self.userMapDead) do
        countDead = countDead + 1
        if TableUtility.TableFindKey(self.userMapRemove, k) then
            containsMap[k] = v
        else
            diffMap[k] = v
        end
    end
    local countContains = 0
    for k, v in pairs(containsMap) do
        countContains = countContains + 1
    end
    local countDiff = 0
    for k, v in pairs(diffMap) do
        redlog("[PrintNpcDeadRemoveMap diffMap ========== ]", k, v)
        countDiff = countDiff + 1
    end
    redlog("PrintNpcDeadRemoveMap containsMapCount = " .. countContains .. ", diffMapCount = "
        .. countDiff .. ", deadCount = " .. countDead)
    redlog("PrintNpcDeadRemoveMap ========== end ==========")
end

function NSceneNpcProxy:SetOwnerDressEnable(owner, enable)
    local npcdata = nil
    local ownerid = owner.data.id
    for k, v in pairs(self.userMap) do
        npcdata = v.data
        if npcdata.ownerID == ownerid and npcdata:ShouldUpdateDressEnable() then
            v:SetDressEnable(enable)
        end
    end
end

function NSceneNpcProxy:NtfVisibleNpcUserCmd(serverData)
    if not self.visibleNpcMap then
        self.visibleNpcMap = {}
    end
    local curMapId = Game.MapManager:GetMapID()
    if self.visibleNpcMapId then
        if self.visibleNpcMapId ~= curMapId then
            self.visibleNpcMapId = curMapId
            self.visibleNpcMap = {}
        end
    else
        self.visibleNpcMapId = curMapId
    end
    local opt = serverData.type
    local npcs = serverData.npcs
    if opt == 0 then
        for i = 1, #npcs do
            local npc = npcs[i]
            if self.visibleNpcMap[npc.uniqueid] then
                self.visibleNpcMap[npc.uniqueid] = nil
            end
        end
    else
        for i = 1, #npcs do
            local npc = npcs[i]
            if not self.visibleNpcMap[npc.uniqueid] then
                self.visibleNpcMap[npc.uniqueid] = {
                    npcid = npc.npcid,
                    pos = { npc.pos.x / 1000, npc.pos.y / 1000, npc.pos.z / 1000 },
                    uniqueid = npc.uniqueid,
                    active_time = npc.active_time,
                    total_need_time = npc.total_need_time
                }
            end
        end
    end
end

function NSceneNpcProxy:GetVisibleNpcMap()
    local curMapId = Game.MapManager:GetMapID()
    if self.visibleNpcMapId ~= curMapId then
        self.visibleNpcMapId = curMapId
        self.visibleNpcMap = {}
    end
    return self.visibleNpcMap
end

function NSceneNpcProxy:AddScenicBuff(guid, buffId)
    local buffData = Table_Buffer[buffId]
    if not buffData or buffData.BuffEffect.type ~= "Scenery" then
        return
    end
    do
        local data = FunctionScenicSpot.Me():AddCreatureScenicSpot(guid, buffData.BuffEffect.scenic)
        if data then
            GameFacade.Instance:sendNotification(MiniMapEvent.CreatureScenicAdd, { data })
        end
    end
end

local tempArray = {}

function NSceneNpcProxy:HandleAddScenicBuffs(serverData)
    TableUtility.ArrayClear(tempArray)
    local buffDatas = serverData.buffs
    if not buffDatas or not (0 < #buffDatas) then
        return
    end
    for i = 1, #buffDatas do
        local scenic = self:AddScenicBuff(serverData.id, buffDatas[i].id)
        if scenic then
            tempArray[#tempArray + 1] = scenic
        end
    end
end

function NSceneNpcProxy:HandleRemoveScenicBuffs(guids)
    for i = 1, #guids do
        FunctionScenicSpot.Me():RemoveCreatureScenicSpot(guids[i])
    end
end

function NSceneNpcProxy:HandleNpcCircleTraceNtf(data)
    if not data or not data.items or #data.items == 0 then
        return
    end
    for i = 1, #data.items do
        local item = data.items[i]
        if item and item.guid then
            local npc = self:Find(item.guid)
            if npc and npc.isCircleTraceNpc then
                if item.center then
                    item.center.x = item.center.x / 1000
                    item.center.y = item.center.y / 1000
                    item.center.z = item.center.z / 1000
                end
                local moveData = {
                    guid = item.guid,
                    center = item.center,
                    radius = item.radius,
                    angle = item.angle,
                    angle_speed = item.angle_speed,
                    center_guid = item.center_guid
                }
                npc:UpdateNpcMovement(moveData)
            end
        end
    end
end
