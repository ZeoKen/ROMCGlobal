-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/ServiceSceneProxy.txt

local ServiceSceneProxy = class("ServiceSceneProxy", ServiceProxy)
ServiceSceneProxy.Instance = nil
ServiceSceneProxy.NAME = "ServiceSceneProxy"

function ServiceSceneProxy:ctor(proxyName)
    if ServiceSceneProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneProxy.Instance = self
end

function ServiceSceneProxy:Init()

end

function ServiceSceneProxy:onRegister()
    self:Listen(5, 33,
        function(data)
            self:RecvUserActionNtf(data)
        end)
    self:Listen(5, 42,
        function(data)
            self:RecvGoToUserCmd(data)
        end)
end

function ServiceSceneProxy:CallReliveUserCmd(type)
    if NetConfig.PBC then
        local msgId = ProtoReqInfoList.ReliveUserCmd.id
        local msgParam = {}
        msgParam.type = type
        self:SendProto2(msgId, msgParam)
    else
        local msg = SceneUser_pb.ReliveUserCmd()
        msg.type = type
        self:SendProto(msg)
    end
end

function ServiceSceneProxy:RecvUserActionNtf(data)
    self:Notify(ServiceEvent.SceneUserActionNtf, data)
end

local GoToEffect = GameConfig.GoToEffect
local BWTransferSquareRange = 2500

function ServiceSceneProxy:RecvGoToUserCmd(data)
    if data.charid and data.charid == Game.Myself.data.id then
        local mapId = Game.MapManager:GetMapID()
        local squareRange
        if mapId == 149 and BWTransferSquareRange < squareRange then
            FloatingPanel.Instance:HandlePlayBWMapTransferEffect()
            BigWorld.BigWorldManager.Instance:Transmit(Game.Myself:GetPosition(),
                function()
                    FloatingPanel.Instance:HandlePlayBWMapTransferEffect()
                end)
        end
        local cfg = GameConfig.CameraUnlock
        if cfg then
            cfg = GameConfig.CameraUnlock.SmoothTransition
            if cfg then
                cfg = GameConfig.CameraUnlock.SmoothTransition[mapId]
            end
        end
        if cfg then
            if not BackwardCompatibilityUtil.CompatibilityMode_V90 then
                local squareRange2 = VectorUtility.DistanceXZ_Square(Game.Myself:GetPosition(),
                    LuaVector3.New(data.pos.x / 1000, data.pos.y / 1000, data.pos.z / 1000))
                local maxDistance = cfg.maxDistance or 35
                if squareRange2 < maxDistance * maxDistance then
                    local cameraController = CameraController.singletonInstance
                    local curPosition = cameraController.activeCamera.transform.position
                    local curRotation = cameraController.activeCamera.transform.rotation
                    local curFov = cameraController.activeCamera.fieldOfView
                    cameraController.isSmoothTransition = true
                    TimeTickManager.Me():CreateOnceDelayTick(100,
                        function()
                            redlog("相机缓动过渡")
                            cameraController:SmoothTransitionFromState(curPosition, curRotation,
                                curFov, cfg.duration or 0.1)
                            cameraController.isSmoothTransition = false
                        end,
                        self, 99999)
                end
            end
        end
    end
    SceneCreatureProxy.ResetPos(data.charid, data.pos, data.isgomap)
    self:Notify(ServiceEvent.SceneGoToUserCmd, data)
    EventManager.Me():DispatchEvent(ServiceEvent.SceneGoToUserCmd, data)
    local creature = SceneCreatureProxy.FindCreature(data.charid)
    local pathEffectID = data.path_effect or 0
    local pathEffectConfig = GoToEffect[pathEffectID]
    if not pathEffectConfig or not creature then
        return
    end
    do
        local currentPosition = creature:GetPosition()
        local posX, posY, posZ = creature.assetRole:GetEPPosition(pathEffectConfig.epID)
        local GetTempVector3 = LuaGeometry.GetTempVector3
        local num = (data.pos.x or 0) / 1000
        local targetPos = GetTempVector3(num, posY or 0, (data.pos.z or 0) / 1000)
        creature:PlayProjectileEffect(data.charid, pathEffectConfig.effectPath, currentPosition,
            pathEffectConfig.speed, targetPos, true)
    end
end

return ServiceSceneProxy
