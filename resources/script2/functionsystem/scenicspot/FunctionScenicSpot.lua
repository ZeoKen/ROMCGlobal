-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/ScenicSpot/FunctionScenicSpot.txt

FunctionScenicSpot = class("FunctionScenicSpot")
FunctionScenicSpot.Event = { StateChanged = {}, ScenicSpotInvalidated = {} }
local tempVector3 = LuaVector3.Zero()

function FunctionScenicSpot.Me()
    if nil == FunctionScenicSpot.me then
        FunctionScenicSpot.me = FunctionScenicSpot.new()
    end
    return FunctionScenicSpot.me
end

function FunctionScenicSpot:ctor()
    self:Reset()
    self.hideScenicSpots = {}
    EventManager.Me():AddEventListener(CreatureEvent.Hiding_Change, self.HandleCreatureHideChange,
        self)
end

function FunctionScenicSpot:Reset()
    self.deltaTime = 0
    return true
end

function FunctionScenicSpot:GetAllScenicSpot()
    if nil == self.creatureScenicSpots then
        return self.scenicSpots
    end
    if nil == self.scenicSpots then
        return self.creatureScenicSpots
    end
    local allScenicSpots = {}
    for k, v in pairs(self.scenicSpots) do
        allScenicSpots[k] = v
    end
    for k, v in pairs(self.creatureScenicSpots) do
        if allScenicSpots[k] == nil then
            allScenicSpots[k] = v
        else
            allScenicSpots[string.format("creature_%s", tostring(k))] = v
        end
    end
    return allScenicSpots
end

function FunctionScenicSpot:GetScenicSpots(ssID)
    if nil == self.scenicSpots then
        if self.creatureScenicSpots then
            return self.creatureScenicSpots[ssID]
        else
            return nil
        end
    end
    if self.scenicSpots[ssID] then
        return self.scenicSpots[ssID]
    end
    if not self.creatureScenicSpots or not self.creatureScenicSpots[ssID] then
        return nil
    else
        return self.creatureScenicSpots[ssID]
    end
end

function FunctionScenicSpot:GetScenicSpot(ssID)
    local spot = self.scenicSpots and self.scenicSpots[ssID]
    if spot then
        return spot
    end
    if not self.creatureScenicSpots or not self.creatureScenicSpots[ssID] then
        return nil
    end
    spot = self.creatureScenicSpots[ssID]
    if spot[1] then
        self:UpdateScenicCreaturePos(spot[1])
        return spot[1]
    else
        return nil
    end
end

function FunctionScenicSpot:RemoveScenicSpot(ssID)
    if nil == self.scenicSpots then
        return nil
    end
    local ss = self.scenicSpots[ssID]
    self.scenicSpots[ssID] = nil
    return ss
end

function FunctionScenicSpot:AddCreatureScenicSpot(guid, ssID)
    if self.hideScenicSpots[guid] then
        self.hideScenicSpots[guid] = ssID
        return
    end
    local creature = SceneCreatureProxy.FindCreature(guid)
    if not creature then
        return
    end
    if 0 < ((creature.data.props:GetPropByName("Hiding"))):GetValue() then
        if not Game.Myself or not Game.Myself.data or Game.Myself.data.id ~= guid then
            self.hideScenicSpots[guid] = ssID
            return
        end
    end
    self.creatureScenicSpots = self.creatureScenicSpots or {}
    local ss = self.creatureScenicSpots[ssID]
    if ss then
        for i = 1, #ss do
            local single = ss[i]
            if single.guid == guid then
                return
            end
        end
    else
        ss = {}
    end
    local posX, posY, posZ = creature.assetRole:GetEPPosition(RoleDefines_EP.Top)
    local data = { ID = ssID, position = LuaVector3.Zero(), guid = guid }
    if posX then
        data.position = LuaVector3(posX, posY, posZ)
    end
    ss[#ss + 1] = data
    self.creatureScenicSpots[ssID] = ss
    return data
end

function FunctionScenicSpot:RemoveCreatureScenicSpot(guid, ssID)
    self.hideScenicSpots[guid] = nil
    if nil == self.creatureScenicSpots then
        return nil
    end
    local removeData = nil
    if ssID then
        local ss = self.creatureScenicSpots[ssID]
        if not ss then
            return
        end
        for i = 1, #ss do
            local single = ss[i]
            if single.guid == guid then
                table.remove(ss, i)
                removeData = single
                if #ss == 0 then
                    self.creatureScenicSpots[ssID] = nil
                    break
                else
                    break
                end
            end
        end
        if removeData then
            self:Notify(MiniMapEvent.CreatureScenicRemove, removeData)
        end
        return
    end
    for k, v in pairs(self.creatureScenicSpots) do
        for i = 1, #v do
            local single = v[i]
            if single.guid == guid then
                ssID = single.ID
                removeData = single
                table.remove(v, i)
                if #v == 0 then
                    self.creatureScenicSpots[single.ID] = nil
                    break
                else
                    break
                end
            end
        end
        if removeData then
            break
        end
    end
    if removeData then
        self:Notify(MiniMapEvent.CreatureScenicRemove, removeData)
    end
end

function FunctionScenicSpot:GetNearestScenicSpot(originPos, camera)
    if nil == self.scenicSpots and nil == self.creatureScenicSpots then
        return nil
    end
    local nearestScenicSpot = nil
    local minDistance = 9999999
    local pairs2 = pairs
    local value = self.scenicSpots or {}
    for k, v in pairs2(value) do
        local ss = v
        local distance = -1
        if v.ID then
            if nil == camera then
                distance = LuaVector3.Distance(ss.position, originPos)
            else
                local viewport = camera:WorldToViewportPoint(ss.position)
                if 0 < viewport.x
                    and viewport.x < 1
                    and 0 < viewport.y
                    and viewport.y < 1
                    and camera.nearClipPlane < viewport.z
                    and camera.farClipPlane > viewport.z then
                    distance = viewport.z
                end
            end
            if 0 < distance
                and distance < minDistance
                and not self:IsThisSceneSpotShouldBeRemoved(ss) then
                minDistance = distance
                nearestScenicSpot = ss
            end
        end
    end
    local pairs3 = pairs
    local value2 = self.creatureScenicSpots or {}
    for k, v in pairs3(value2) do
        for i = 1, #v do
            local single = v[i]
            self:UpdateScenicCreaturePos(single)
            local distance = -1
            if nil == camera then
                distance = LuaVector3.Distance(single.position, originPos)
            else
                local viewport = camera:WorldToViewportPoint(single.position)
                if 0 < viewport.x
                    and viewport.x < 1
                    and 0 < viewport.y
                    and viewport.y < 1
                    and camera.nearClipPlane < viewport.z
                    and camera.farClipPlane > viewport.z then
                    distance = viewport.z
                end
            end
            if 0 < distance
                and distance < minDistance
                and not self:IsThisSceneSpotShouldBeRemoved(single) then
                minDistance = distance
                nearestScenicSpot = single
            end
        end
    end
    return nearestScenicSpot
end

function FunctionScenicSpot:IsThisSceneSpotShouldBeRemoved(nearestScenicSpot)
    if not nearestScenicSpot or not nearestScenicSpot.ID then
        return false
    end
    local viewSpotData = Table_Viewspot[nearestScenicSpot.ID]
    return not (not viewSpotData
        or not AdventureDataProxy.Instance:IsSceneryUnlock(nearestScenicSpot.ID)
        or viewSpotData.Type ~= 3)
end

function FunctionScenicSpot:UpdateScenicCreaturePos(senicData)
    local creature = SceneCreatureProxy.FindCreature(senicData.guid)
    if not creature then
        return
    end
    local posX, posY, posZ = creature.assetRole:GetEPPosition(RoleDefines_EP.Top)
    if not posX then
        return
    end
    LuaVector3.Better_Set(tempVector3, posX, posY, posZ)
    if not senicData.position or not LuaVector3.Equal(tempVector3, senicData.position) then
        senicData.position = VectorUtility.TryAsign_3(senicData.position, tempVector3)
        return true
    else
        return
    end
end

function FunctionScenicSpot:ResetValidScenicSpots(validScenicSpotIDs)
    if not self:Reset() then
        return false
    end
    local validScenicSpots = {}
    for i = 1, #validScenicSpotIDs do
        local ssID = validScenicSpotIDs[i].sceneryid
        if nil ~= ssID then
            local info = Table_Viewspot[ssID]
            if nil ~= info then
                local coordinate = info.Coordinate
                local ss = {}
                ss.mapid = info.MapName
                ss.ID = ssID
                ss.position = LuaVector3(coordinate[1], coordinate[2], coordinate[3])
                validScenicSpots[ssID] = ss
            end
        end
    end
    self.scenicSpots = validScenicSpots
    local data = { validScenicSpots = {} }
    local curMapID = Game.MapManager:GetMapID()
    for k, info in pairs(validScenicSpots) do
        if info.mapid == curMapID then
            table.insert(data.validScenicSpots, info)
        end
    end
    local pairs2 = pairs
    local value = self.creatureScenicSpots or {}
    for k, v in pairs2(value) do
        table.insert(data.validScenicSpots, v)
    end
    self:Notify(FunctionScenicSpot.Event.StateChanged, data)
    return true
end

function FunctionScenicSpot:InvalidateScenicSpot(data)
    ServiceNUserProxy.Instance:CallSceneryUserCmd(nil, { [1] = data })
    return true
end

function FunctionScenicSpot:HandleCreatureHideChange(guid)
    local creature = SceneCreatureProxy.FindCreature(guid)
    if not creature then
        return
    end
    local hideValue = ((creature.data.props:GetPropByName("Hiding"))):GetValue()
    if 0 < hideValue then
        if Game.Myself and Game.Myself.data and Game.Myself.data.id == guid then
            return
        end
        if not self.creatureScenicSpots or self.hideScenicSpots[guid] then
            return
        end
        local pairs2 = pairs
        local value = self.creatureScenicSpots or {}
        for k, v in pairs2(value) do
            for i = 1, #v do
                local single = v[i]
                if single.guid == guid then
                    self:RemoveCreatureScenicSpot(guid, single.ID)
                    self.hideScenicSpots[guid] = single.ID
                    break
                end
            end
            if self.hideScenicSpots[guid] then
                break
            end
        end
        return
    end
    local ssID = self.hideScenicSpots[guid]
    if ssID then
        self.hideScenicSpots[guid] = nil
        self:AddCreatureScenicSpot(guid, ssID)
    end
end

function FunctionScenicSpot:Update(time, deltaTime)
    if self.deltaTime < 1 and deltaTime then
        self.deltaTime = self.deltaTime + deltaTime
        return
    end
    self.deltaTime = 0
    if not self.creatureScenicSpots then
        return
    end
    local changeList = {}
    for k, v in pairs(self.creatureScenicSpots) do
        for i = 1, #v do
            local single = v[i]
            local changed = self:UpdateScenicCreaturePos(single)
            if changed then
                changeList[#changeList + 1] = single
            end
        end
    end
    if 0 < #changeList then
        self:Notify(MiniMapEvent.CreatureScenicChange, changeList)
    end
end

function FunctionScenicSpot:Notify(event, data)
    if nil == GameFacade then
        return
    end
    GameFacade.Instance:sendNotification(event, data)
end
