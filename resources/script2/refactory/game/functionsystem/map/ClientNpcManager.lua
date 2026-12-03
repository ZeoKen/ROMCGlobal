-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/ClientNpcManager.txt

ClientNpcManager = class("ClientNpcManager")
local ClientNpcRange = GameConfig.System.ClientNpcRange or 50

local function V3_Distance(a, b)
    local x = a[1] - b[1]
    local y = a[2] - b[2]
    local z = a[3] - b[3]
    return math.sqrt(x * x + y * y + z * z)
end

function ClientNpcManager:ctor(mapManager)
    self.mapManager = mapManager
    self.running = false
    self.cacheMyPos = LuaVector3.New(9999, 9999, 9999)
end

function ClientNpcManager:Launch()
    if not self.mapManager:IsMainCity() then
        return
    end
    local npcPoints = self.mapManager:GetNPCPointArray()
    if not npcPoints then
        return
    end
    self.running = true
    self.npcPointMap = {}
    for _, npcPoint in pairs(npcPoints) do
        if npcPoint.uniqueID then
            self.npcPointMap[npcPoint.uniqueID] = npcPoint
        end
    end
end

function ClientNpcManager:Update(time, deltaTime, forceUpdate)
    if not self.running or not self.npcPointMap or self.paused then
        return
    end
    local myPos = Game.Myself:GetPosition()
    if not forceUpdate and V3_Distance(self.cacheMyPos, myPos) < 0.01 then
        return
    end
    self.cacheMyPos:Set(myPos[1], myPos[2], myPos[3])
    for k, point in pairs(self.npcPointMap) do
        if V3_Distance(point.position, myPos) < ClientNpcRange then
            if not self.forbidMap or not self.forbidMap[point.uniqueID] then
                self:CreateClientNpc(point)
            else
                self:RemoveClientNpc(point)
            end
        else
            self:RemoveClientNpc(point)
        end
    end
end

function ClientNpcManager:CreateClientNpc(point)
    local clientNpc = NSceneNpcProxy.Instance:GetClientNpc(point.uniqueID)
    if clientNpc or point.init_no_summon then
        return
    end
    do
        local npcSData = Table_Npc[point.ID]
        if not npcSData or npcSData.Hide or npcSData.NormalDisplay or npcSData.DefaultNotShown then
            return
        end
        if FunctionUnLockFunc.CheckNpcIsForbiddenByFuncState(point.ID) then
            return
        end
        local npc = NSceneNpcProxy.Instance:FindNpc(point.ID, point.uniqueID)
        if npc then
            if not npc.data:GetClientData() then
                local clientData = NpcData.CreateClientData(point)
                if clientData then
                    npc.data:SetClientData(clientData)
                end
            end
        else
            local clientData = NpcData.CreateClientData(point)
            if clientData then
                local clientNpc2 = NNpc.CreateAsTable(clientData)
                NSceneNpcProxy.Instance:AddClientNpc(clientNpc2)
            end
        end
    end
end

function ClientNpcManager:RemoveClientNpc(point)
    local clientNpc = NSceneNpcProxy.Instance:GetClientNpc(point.uniqueID)
    if clientNpc then
        NSceneNpcProxy.Instance:RemoveFromClientMap(point.uniqueID)
        clientNpc:Destroy()
    end
end

function ClientNpcManager:Shutdown()
    self.paused = nil
    self:Clear()
    self.running = false
    self.npcPointMap = nil
end

function ClientNpcManager:Clear()
    NSceneNpcProxy.Instance:ClearClientNpcs()
end

function ClientNpcManager:SetForbidNpcUniqueIds(mapID, uniqueIds)
    self.forbidMap = {}
    for i = 1, #uniqueIds do
        self.forbidMap[ uniqueIds[i] ] = 1
    end
    self:Update(nil, nil, true)
end

function ClientNpcManager:IsForbid(npc)
    local uniqueid = npc and npc.data and npc.data.uniqueid
    return not (not uniqueid or not self.forbidMap or not self.forbidMap[uniqueid])
end

function ClientNpcManager:Pause()
    if self.paused then
        return
    end
    self.paused = true
    self:Clear()
end

function ClientNpcManager:Resume()
    self.paused = nil
    self:Update()
end
