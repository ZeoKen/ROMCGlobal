-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/MissionCommand/MissionCommandVisitNpc.txt

MissionCommandVisitNpc = class("MissionCommandVisitNpc", MissionCommand)
MissionCommandVisitNpc.TRIGGER_RANGE = 3
local tempVector3 = LuaVector3.Zero()

function MissionCommandVisitNpc:GetTargetPos()
    local args = self.args
    local currentMapID = SceneProxy.Instance:GetCurMapID()
    if currentMapID ~= args.targetMapID then
        return args.targetPos
    end
    if nil ~= self.npcPoint then
        local pos = self.npcPoint.position
        LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
        return tempVector3
    end
    if nil ~= self.npcBuildingCooperateData then
        do
            local pos = self.npcBuildingCooperateData.Pos[1].pos
            LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
        end
        return tempVector3
    end
    if nil == args.npcUID then
        return args.targetPos
    end
    local npcPointMap = Game.MapManager:GetNPCPointMap()
    if nil ~= npcPointMap then
        self.npcPoint = npcPointMap[args.npcUID]
        if nil ~= self.npcPoint then
            local pos = self.npcPoint.position
            LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
            return tempVector3
        end
    end
    local npcs = NSceneNpcProxy.Instance:FindNpcByUniqueId(args.npcUID)
    if npcs and 0 < #npcs then
        local pos = npcs[1] and npcs[1].logicTransform and npcs[1].logicTransform.currentPosition
        if pos then
            LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
            return tempVector3
        end
    end
    if nil == args.npcID then
        LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>can't find npc by unique id, uID={0}, mapID={1}",
            args.npcUID, currentMapID)
        return args.targetPos
    end
    local npcsByID = NSceneNpcProxy.Instance:FindNpcs(args.npcID)
    if nil == npcsByID or not (0 < #npcsByID) then
        LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>can't find npc by unique id, uID={0}, mapID={1}",
            args.npcUID, currentMapID)
        return args.targetPos
    end
    local npc = npcsByID[1]
    local pos = npc and npc.logicTransform and npc.logicTransform.currentPosition
    if not pos then
        LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>can't find npc by unique id, uID={0}, mapID={1}",
            args.npcUID, currentMapID)
        return args.targetPos
    end
    if nil ~= npc.data and nil ~= npc.data.uniqueid then
        args.npcUID = npc.data.uniqueid
    end
    LuaVector3.Better_Set(tempVector3, pos[1], pos[2], pos[3])
    return tempVector3
end

function MissionCommandVisitNpc:Log()
    local args = self.args
    LogUtility.InfoFormat("MissionCommandVisitNpc: {0}, {1}",
        LogUtility.StringFormat("targetMapID={0}, realTargetMapID={1}, targetBPID={2}",
            LogUtility.ToString(args.targetMapID), LogUtility.ToString(args.realTargetMapID),
            LogUtility.ToString(args.targetBPID)),
        LogUtility.StringFormat("targetPos=({0}), npcID={1}, npcUID={2}", targetPos,
            LogUtility.ToString(args.npcID), LogUtility.ToString(args.npcUID)))
end

function MissionCommandVisitNpc:DoLaunch()
    local args = self.args
    local targetPos = self:GetTargetPos()
    if self.teleport:Launch(args.targetMapID, args.targetBPID, targetPos) then
        LogUtility.InfoFormat("<color=green>MissionCommandVisitNpc: </color>{0}, {1}",
            LogUtility.StringFormat("targetMapID={0}, realTargetMapID={1}, targetBPID={2}",
                LogUtility.ToString(args.targetMapID), LogUtility.ToString(args.realTargetMapID),
                LogUtility.ToString(args.targetBPID)),
            LogUtility.StringFormat("targetPos=({0}), npcID={1}, npcUID={2}", targetPos,
                LogUtility.ToString(args.npcID), LogUtility.ToString(args.npcUID)))
    else
        LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>teleport failed, {0}, {1}",
            LogUtility.StringFormat("targetMapID={0}, realTargetMapID={1}, targetBPID={2}",
                LogUtility.ToString(args.targetMapID), LogUtility.ToString(args.realTargetMapID),
                LogUtility.ToString(args.targetBPID)),
            LogUtility.StringFormat("targetPos=({0}), npcID={1}, npcUID={2}", targetPos,
                LogUtility.ToString(args.npcID), LogUtility.ToString(args.npcUID)))
        if nil ~= args.callback then
            args.callback(self, MissionCommandMove.CallbackEvent.TeleportFailed)
        end
    end
end

function MissionCommandVisitNpc:DoShutdown()
    self.teleport:Shutdown()
end

function MissionCommandVisitNpc:DoUpdate(time, deltaTime)
    local moving = self.teleport.running
    local args = self.args
    local currentMapID
    if nil == args.realTargetMapID or currentMapID ~= args.realTargetMapID then
        if self:_MyselfNoMove() then
            if not self.teleport.pausing then
                self.teleport:Pause()
                Game.Myself:Logic_StopMove()
                Game.Myself:Logic_PlayAction_Idle()
            end
            return true
        end
        if self.teleport.pausing then
            self.teleport:Resume()
        end
        self.teleport:Update()
        do
            local currentMapID2 = Game.MapManager:GetMapID()
            if currentMapID2 == args.targetMapID then
                local targetPos2 = self:GetTargetPos()
                if nil == targetPos2 then
                    return true
                end
                local arrived = false
                local myPosition = Game.Myself:GetPosition()
                local distance = VectorUtility.DistanceXZ(myPosition, targetPos2)
                if distance < MissionCommandVisitNpc.TRIGGER_RANGE then
                    local npc = nil
                    if nil == args.npcUID then
                        npc = NSceneNpcProxy.Instance:FindNearestNpc(myPosition, args.npcID)
                    else
                        local npcs = NSceneNpcProxy.Instance:FindNpcByUniqueId(args.npcUID)
                        if nil ~= npcs and 0 < #npcs then
                            npc = npcs[1]
                        end
                    end
                    if nil == npc then
                        if nil == args.distance then
                            arrived = distance < 0.01
                        else
                            arrived = distance < args.distance
                        end
                    else
                        if AccessCustomType.Follow == args.customType then
                            Game.Myself:Client_AccessTarget(npc, args.teleportMapID, nil,
                                args.customType)
                            if nil ~= args.custom and nil ~= args.customDeleter then
                                args.customDeleter(args.custom)
                            end
                        else
                            Game.Myself:Client_AccessTarget(npc, args.custom, args.customDeleter,
                                args.customType)
                        end
                        args.custom = nil
                        args.customDeleter = nil
                        args.customType = nil
                        return false
                    end
                end
                if arrived then
                    if moving then
                        self.teleport:Shutdown()
                        Game.Myself:Logic_PlayAction_Idle()
                    end
                elseif not self.teleport.running
                    and not self.teleport:Launch(args.targetMapID, args.targetBPID, targetPos2) then
                    LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>teleport failed, {0}, {1}",
                        LogUtility.StringFormat("targetMapID={0}, realTargetMapID={1}, targetBPID={2}",
                            LogUtility.ToString(args.targetMapID),
                            LogUtility.ToString(args.realTargetMapID),
                            LogUtility.ToString(args.targetBPID)),
                        LogUtility.StringFormat("targetPos=({0}), npcID={1}, npcUID={2}", targetPos2,
                            LogUtility.ToString(args.npcID), LogUtility.ToString(args.npcUID)))
                    return false
                end
            elseif not self.teleport.running then
                Game.Myself:Logic_PlayAction_Idle()
                LogUtility.InfoFormat("<color=red>MissionCommandVisitNpc: </color>teleport failed, {0}, {1}",
                    LogUtility.StringFormat("targetMapID={0}, realTargetMapID={1}, targetBPID={2}",
                        LogUtility.ToString(args.targetMapID),
                        LogUtility.ToString(args.realTargetMapID),
                        LogUtility.ToString(args.targetBPID)),
                    LogUtility.StringFormat("targetPos=({0}), npcID={1}, npcUID={2}", targetPos,
                        LogUtility.ToString(args.npcID), LogUtility.ToString(args.npcUID)))
                return false
            end
        end
        return true
    end
    if moving then
        self.teleport:Shutdown()
        Game.Myself:Logic_PlayAction_Idle()
    end
    return false
end

function MissionCommandVisitNpc:DoConstruct(asArray, args)
    MissionCommandVisitNpc.super.DoConstruct(self, asArray, args)
    if nil == self.args.targetMapID then
        self.args.targetMapID = Game.MapManager:GetMapID()
    end
    if nil ~= self.args.targetPos then
        self.args.targetPos = self.args.targetPos:Clone()
    end
    if nil == self.args.npcID then
        self.teleport = Game.WorldTeleport
        self.npcPoint = nil
        return
    end
    self.npcBuildingCooperateData = Table_BuildingCooperate[self.args.npcID]
    if self.npcBuildingCooperateData then
        self.args.npcUID = nil
    end
    self.teleport = Game.WorldTeleport
    self.npcPoint = nil
end

function MissionCommandVisitNpc:DoDeconstruct(asArray)
    local args = self.args
    if nil ~= args.targetPos then
        args.targetPos:Destroy()
    end
    MissionCommandVisitNpc.super.DoDeconstruct(self, asArray)
    self.teleport = nil
    self.npcPoint = nil
    if nil ~= args.custom and nil ~= args.customDeleter then
        args.customDeleter(args.custom)
    end
    args.custom = nil
    args.customDeleter = nil
end
