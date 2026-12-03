-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/QuestAction/FunctionQuestDisChecker.txt

FunctionQuestDisChecker = class("FunctionQuestDisChecker")

function FunctionQuestDisChecker.Me()
    if nil == FunctionQuestDisChecker.me then
        FunctionQuestDisChecker.me = FunctionQuestDisChecker.new()
    end
    return FunctionQuestDisChecker.me
end

function FunctionQuestDisChecker:ctor()
    self.quests = {}
    self.teleportMap = {}
    self.gmCm = NGUIUtil:GetCameraByLayername("Default")
    TimeTickManager.Me():CreateTick(0, 1500, self.Update, self)
    local eventManager = EventManager.Me()
    eventManager:AddEventListener(MyselfEvent.PlaceTo, self.SceneGoToUserCmd, self)
end

function FunctionQuestDisChecker:AddQuestCheck(argData)
    local id = argData.questData.id
    local data = self.quests[id]
    if data then
        ReusableTable.DestroyAndClearTable(data)
        self.quests[id] = nil
    end
    local map = self.teleportMap[id]
    if not map then
        data = ReusableTable.CreateTable()
        data.questData = argData.questData
        data.owner = argData.owner
        data.callback = argData.callback
        self.quests[id] = data
        self:initTeleportInfo(data)
        self:Update()
        return
    end
    self.teleportMap[id] = nil
    do
        local inner = map.inner
        if inner then
            WorldTeleport.DestroyInnerTeleportInfo(inner)
        end
        ReusableTable.DestroyAndClearTable(map)
        data = ReusableTable.CreateTable()
        data.questData = argData.questData
        data.owner = argData.owner
        data.callback = argData.callback
        self.quests[id] = data
        self:initTeleportInfo(data)
        self:Update()
    end
end

function FunctionQuestDisChecker.RemoveQuestCheck(id)
    if FunctionQuestDisChecker.me then
        FunctionQuestDisChecker.Me():RemoveQuestCheckById(id)
    end
end

function FunctionQuestDisChecker:RemoveQuestCheckById(id)
    local data = self.quests[id]
    if data then
        self.quests[id] = nil
        ReusableTable.DestroyAndClearTable(data)
    end
    local map = self.teleportMap[id]
    if map then
        self.teleportMap[id] = nil
        local inner = map.inner
        if inner then
            WorldTeleport.DestroyInnerTeleportInfo(inner)
        end
        ReusableTable.DestroyAndClearTable(map)
    end
    local count = 0
    for _ in pairs(self.quests) do
        count = count + 1
    end
    if count < 1 then
        self:stopChecker()
    end
end

function FunctionQuestDisChecker:stopChecker()
    TimeTickManager.Me():ClearTick(self)
    local eventManager = EventManager.Me()
    eventManager:RemoveEventListener(MyselfEvent.PlaceTo, self.SceneGoToUserCmd, self)
    FunctionQuestDisChecker.me = nil
end

function FunctionQuestDisChecker:handlePlayerMapChange(note)
    if note.type == LoadSceneEvent.StartLoad then
        return
    end
    self:SceneGoToUserCmd()
end

function FunctionQuestDisChecker:Update(deltaTime)
    if SceneProxy.Instance:IsLoading() then
        return
    end
    if not self.gmCm or LuaGameObject.ObjectIsNull(self.gmCm) then
        self.gmCm = NGUIUtil:GetCameraByLayername("Default")
    end
    for _, argData in pairs(self.quests) do
        self:adjustQuestDisAndRota(argData)
    end
end

function FunctionQuestDisChecker:SceneGoToUserCmd()
    for id, map in pairs(self.teleportMap) do
        local inner = map.inner
        local outter = map.outter
        if inner then
            WorldTeleport.DestroyInnerTeleportInfo(inner)
        end
        if outter then
            WorldTeleport.DestroyOutterTeleportInfo(outter)
        end
        ReusableTable.DestroyAndClearTable(map)
    end
    TableUtility.TableClear(self.teleportMap)
    for id, argData in pairs(self.quests) do
        self:initTeleportInfo(argData)
    end
    EventManager.Me():DispatchEvent(MyselfEvent.SceneGoToUserCmdHanded)
end

function FunctionQuestDisChecker:initTeleportInfo(argData)
    if not self:canTeleport(argData) then
        return
    end
    local quest = argData.questData
    local id = quest.id
    local targetPos = self:getDestPost(quest)
    local currentMapID = Game.MapManager:GetMapID()
    local tarMap = quest.map or currentMapID
    if currentMapID == tarMap then
        if not targetPos then
            return
        end
        local innerTeleportInfo = WorldTeleport.CreateInnerTeleportInfo(Game.Myself:GetPosition(),
            targetPos)
        if nil ~= innerTeleportInfo then
            local map = ReusableTable.CreateTable()
            map.inner = innerTeleportInfo
            self.teleportMap[id] = map
        end
    else
        local npcUID, npcMapID = WorldTeleport.GetTransitNPCInfo(currentMapID, tarMap)
        if nil == npcUID or nil == npcMapID then
            local outter, innerTeleportInfo = WorldTeleport.CreateOutterTeleportInfo(Game.Myself:GetPosition(),
                tarMap, nil, targetPos)
            if nil ~= innerTeleportInfo then
                local map = ReusableTable.CreateTable()
                map.inner = innerTeleportInfo
                self.teleportMap[id] = map
            end
            if outter then
                WorldTeleport.DestroyOutterTeleportInfo(outter)
            end
        else
            local pos = self:getDestPostByUniqueId(npcUID)
            if npcMapID == currentMapID then
                if pos ~= nil then
                    local innerTeleportInfo = WorldTeleport.CreateInnerTeleportInfo(Game.Myself:GetPosition(),
                        pos)
                    if nil ~= innerTeleportInfo then
                        local map = ReusableTable.CreateTable()
                        map.inner = innerTeleportInfo
                        self.teleportMap[id] = map
                    end
                end
            else
                local outter, innerTeleportInfo = WorldTeleport.CreateOutterTeleportInfo(Game.Myself:GetPosition(),
                    npcMapID, nil, pos)
                if nil ~= innerTeleportInfo then
                    local map = ReusableTable.CreateTable()
                    map.inner = innerTeleportInfo
                    self.teleportMap[id] = map
                end
                if outter then
                    WorldTeleport.DestroyOutterTeleportInfo(outter)
                end
            end
        end
    end
end

local tempVector3 = LuaVector3.Zero()
local LuaVector2Up = LuaVector2.Up()

function FunctionQuestDisChecker:getDestPost(quest)
    local pos = quest.pos
    if pos then
        return pos
    end
    local tarMap = quest.map or Game.MapManager:GetMapID()
    local currentMap = SceneProxy.Instance.currentScene
    if not currentMap or not currentMap:IsSameMapOrRaid(tarMap) then
        return
    end
    local uniqueid = quest.params.uniqueid
    pos = self:getDestPostByUniqueId(uniqueid)
    return pos
end

function FunctionQuestDisChecker:getDestPostByUniqueId(uniqueid)
    if not uniqueid then
        return
    end
    local npcPoint = Game.MapManager:FindNPCPoint(uniqueid)
    if npcPoint then
        local pos = npcPoint.position
        LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
        return tempVector3
    else
        return
    end
end

function FunctionQuestDisChecker:getTargetPos(id)
    local temp = self.teleportMap[id]
    local innerTeleportInfo = temp and temp.inner or nil
    if nil == innerTeleportInfo then
        return
    end
    local targetPos, epId = nil
    if nil == innerTeleportInfo.ep then
        targetPos = innerTeleportInfo.targetPos
    else
        targetPos = innerTeleportInfo.ep.position
        epId = innerTeleportInfo.ep.ID
    end
    local argData = self.quests[id]
    if not argData or not argData.questData or not self:checkNotInRaidCd(argData.questData) then
        return
    else
        return targetPos, epId, argData.questData.map
    end
end

function FunctionQuestDisChecker:canTeleport(argData)
    local currentMapID = Game.MapManager:GetMapID()
    local tarMap = argData.questData.map or currentMapID
    if tarMap == currentMapID then
        return true
    end
    local disableInnerTeleport = Table_Map[currentMapID].MapNavigation
    if nil ~= disableInnerTeleport and 0 ~= disableInnerTeleport then
        return false
    end
    local disableOutterTeleport = Table_Map[currentMapID].LeapsMapNavigation
    if nil ~= disableOutterTeleport and 0 ~= disableOutterTeleport then
        return false
    end
    if not Table_Map[tarMap] then
        return false
    end
    disableOutterTeleport = Table_Map[tarMap].LeapsMapNavigation
    if nil ~= disableOutterTeleport and 0 ~= disableOutterTeleport then
        return false
    end
    if not MapOutterTeleport then
        return true
    end
    if nil == MapOutterTeleport[currentMapID] then
        return false
    end
    return nil ~= MapOutterTeleport[currentMapID][tarMap]
end

function FunctionQuestDisChecker:checkNotInRaidCd(questData)
    return true
end

function FunctionQuestDisChecker:adjustQuestDisAndRota(argData)
    local cell = argData.owner
    local quest = argData.questData
    local teleMap = self.teleportMap[quest.id]
    if not teleMap then
        self:initTeleportInfo(argData)
    end
    local callback = argData.callback
    local currentMap = SceneProxy.Instance.currentScene
    local tarMap = quest.map or 0
    local teleData = ReusableTable.CreateTable()
    teleData.questId = quest.id
    if not currentMap or not currentMap:IsSameMapOrRaid(tarMap) then
        local mapData = Table_Map[tarMap]
        if mapData then
            teleData.toMap = mapData.CallZh
        end
    else
        local indicatorPos = self:getTargetPos(quest.id)
        local targetPos = self:getDestPost(quest)
        teleData.indicatorPos = indicatorPos
        if not targetPos or not self:checkNotInRaidCd(quest) then
            local mapData = Table_Map[tarMap]
            if mapData then
                teleData.toMap = mapData.CallZh
            end
            teleData.distance = nil
        else
            local currentDis = VectorUtility.DistanceXZ(Game.Myself:GetPosition(), targetPos)
            currentDis = math.floor(currentDis)
            teleData.distance = currentDis
        end
    end
    if callback then
        callback(cell, teleData)
        ReusableTable.DestroyAndClearTable(teleData)
    end
end

function FunctionQuestDisChecker:getRotationByIconPosAndTarPos(iconObj, worldTarPos)
    if Game.GameObjectUtil:ObjectIsNULL(iconObj) or not self.gmCm then
        return
    end
    LuaVector3.Better_Sub(worldTarPos, Game.Myself:GetPosition(), tempVector3)
    LuaVector3.Better_Set(tempVector3,
        LuaGameObject.InverseTransformVector(self.gmCm.transform, tempVector3))
    local float = LuaVector2.Angle(tempVector3, LuaVector2Up)
    if 0 < tempVector3[1] then
        float = -float
    end
    return float
end
