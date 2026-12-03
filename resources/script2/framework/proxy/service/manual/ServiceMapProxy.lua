-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceMapProxy.txt

autoImport("ServiceMapAutoProxy")
ServiceMapProxy = class("ServiceMapProxy", ServiceMapAutoProxy)
ServiceMapProxy.Instance = nil
ServiceMapProxy.NAME = "ServiceMapProxy"

function ServiceMapProxy:ctor(proxyName)
    if ServiceMapProxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceMapProxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceMapProxy.Instance = self
end

function ServiceMapProxy:RecvAddMapItem(data)
    SceneItemProxy.Instance:DropItems(data.items)
    self:Notify(ServiceEvent.MapAddMapItem, data)
end

function ServiceMapProxy:RecvPickupItem(data)
    local player = SceneCreatureProxy.FindCreature(data.playerguid)
    if player then
        if data.success then
            FunctionSceneItemCommand.Me():PickUpItem(player, data.itemguid)
        end
    else
        FunctionSceneItemCommand.Me():SetToListPickUp(data.itemguid, data.playerguid)
    end
    self:Notify(ServiceEvent.MapPickupItem, data)
end

function ServiceMapProxy:RecvSyncGemSecretLandNineData(data)
    if not data.charid then
        return
    end
    local role = NSceneUserProxy.Instance:Find(data.charid)
    if not role then
        self:Notify(ServiceEvent.MapSyncGemSecretLandNineData, data)
        return
    end
    role.data:ClearSecretLand()
    do
        local gem = data.secret_land_gem
        if not gem then
            self:Notify(ServiceEvent.MapSyncGemSecretLandNineData, data)
            return
        end
        for i = 1, #gem do
            role.data:UpdateSecretLand(gem[i].id, gem[i].lv)
        end
        self:Notify(ServiceEvent.MapSyncGemSecretLandNineData, data)
    end
end

function ServiceMapProxy:RecvRefineLvSyncMapCmd(data)
    if not data.charid then
        return
    end
    local role = NSceneUserProxy.Instance:Find(data.charid)
    if not role then
        self:Notify(ServiceEvent.MapRefineLvSync, data)
        return
    end
    if data.charid ~= role.data.id then
        role.data:ClearRefineLv()
    end
    do
        local equip_lv = data.equip_lv
        if equip_lv then
            for i = 1, #equip_lv do
                role.data:UpdateEquipRefineLv(equip_lv[i].pos, equip_lv[i].lv)
            end
        end
        local snow_lv = data.snow_lv
        if not snow_lv then
            self:Notify(ServiceEvent.MapRefineLvSync, data)
            return
        end
        for i = 1, #snow_lv do
            role.data:UpdateSnowRefineLv(snow_lv[i].pos, snow_lv[i].lv)
        end
        self:Notify(ServiceEvent.MapRefineLvSync, data)
    end
end

function ServiceMapProxy:RecvAddMapUser(data)
    NSceneUserProxy.Instance:AddSome(data.users)
end

function ServiceMapProxy:RecvAddMapNpc(data)
    NSceneNpcProxy.Instance:AddSome(data.npcs)
    self:Notify(ServiceEvent.MapAddMapNpc, data)
end

function ServiceMapProxy:RecvAddMapTrap(data)
    SceneTrapProxy.Instance:AddSome(data.traps)
end

function ServiceMapProxy:RecvExitPointState(data)
    local id = data.exitid
    local state = data.visible == 1
    Game.AreaTrigger_ExitPoint:SetEPEnable(id, state)
    DungeonProxy.Instance:TryUpdateExitPointState(id, state)
    local note = ReusableTable.CreateTable()
    note.id, note.state = id, state
    self:Notify(MiniMapEvent.ExitPointStateChange, note)
    ReusableTable.DestroyAndClearTable(note)
end

function ServiceMapProxy:RecvAddMapAct(data)
    SceneTriggerProxy.Instance:AddSome(data.acts)
end

function ServiceMapProxy:RecvMapCmdEnd(data)
    self:Notify(ServiceEvent.MapMapCmdEnd, data);
    ((FunctionMapEnd.Me())):Launch()
    FunctionChangeScene.Me():RecvServerSceneLoaded(data)
end

function ServiceMapProxy:RecvNpcSearchRangeCmd(data)
    NSceneNpcProxy.Instance:SetSearchRange(data)
end

function ServiceMapProxy:RecvUserHandsCmd(data)

end

function ServiceMapProxy:RecvSpEffectCmd(data)
    local creature = SceneCreatureProxy.FindCreature(data.senderid)
    if nil == creature then
        return
    end
    local spEffectData = data.data
    if data.isadd then
        creature:Server_AddSpEffect(spEffectData)
    else
        creature:Server_RemoveSpEffect(spEffectData)
    end
    self:Notify(ServiceEvent.MapSpEffectCmd, data)
end

function ServiceMapProxy:RecvUserHandNpcCmd(data)
    SceneAINpcProxy.Instance:SetHandNpc(data)
    self:Notify(ServiceEvent.MapUserHandNpcCmd, data)
end

function ServiceMapProxy:RecvGingerBreadNpcCmd(data)
    SceneAINpcProxy.Instance:SetExpressNpc(data)
    self:Notify(ServiceEvent.MapGingerBreadNpcCmd, data)
end

function ServiceMapProxy:RecvUserSecretQueryMapCmd(data)
    BFBuildingProxy.Instance:RecvUserSecretQueryMapCmd(data)
    self:Notify(ServiceEvent.MapUserSecretQueryMapCmd, data)
end

function ServiceMapProxy:RecvUserSecretGetMapCmd(data)
    BFBuildingProxy.Instance:RecvUserSecretGetMapCmd(data)
    self:Notify(ServiceEvent.MapUserSecretGetMapCmd, data)
end

function ServiceMapProxy:RecvObjStateSyncMapCmd(data)
    Game.GameObjectManagers[Game.GameObjectType.SceneBossAnime]:PlayAnimation(data.objid, data.state)
end

function ServiceMapProxy:RecvMultiObjStateSyncMapCmd(data)
    local state = nil
    local manager = Game.GameObjectManagers[Game.GameObjectType.SceneBossAnime]
    for i = 1, #data.obj_states do
        state = data.obj_states[i]
        manager:PlayAnimation(state.objid, state.state)
    end
end

function ServiceMapProxy:RecvAddMapObjNpc(data)
    NSceneNpcProxy.Instance:AddSome(data.npcs)
end

function ServiceMapProxy:RecvTeamFollowBanListCmd(data)
    WorldMapProxy.Instance:RecvFollowBannedMapList(data)
    self:Notify(ServiceEvent.MapTeamFollowBanListCmd, data)
end

function ServiceMapProxy:RecvQueryCloneMapStatusMapCmd(data)
    WorldMapProxy.Instance:RecvQueryCloneMapStatusMap(data)
    self:Notify(ServiceEvent.MapQueryCloneMapStatusMapCmd, data)
end

function ServiceMapProxy:RecvStormBossAffixQueryCmd(data)
    WildMvpProxy.Instance:UpdateActiveAffixDatas(data)
    self:Notify(ServiceEvent.MapStormBossAffixQueryCmd, data)
end

function ServiceMapProxy:RecvBuffRewardQueryCmd(data)
    WildMvpProxy.Instance:UpdateActiveBuffDatas(data)
    self:Notify(ServiceEvent.MapBuffRewardQueryCmd, data)
end

function ServiceMapProxy:RecvBuffRewardSelectCmd(data)
    if not data.dialog or not (0 < data.dialog) or not data.npc_guid or not (0 < data.npc_guid) then
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = PanelConfig.WildMvpSelectBuffView, viewdata = data })
    else
        autoImport("DialogView")
        local ret = DialogView.ShowNPCDialog(data.dialog, data.npc_guid,
            function()
                GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.WildMvpSelectBuffView, viewdata = data })
            end)
        if not ret then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.WildMvpSelectBuffView, viewdata = data })
        end
    end
end

function ServiceMapProxy:RecvUpdateZoneMapCmd(data)
    FloatingPanel.Instance:RecvUpdateZoneMapCmd(data)
end

function ServiceMapProxy:RecvNpcPreloadForbidMapCmd(data)
    if data.data then
        Game.MapManager.clientNpcManager:SetForbidNpcUniqueIds(data.data.mapid, data.data.uniqueid)
        Game.BigWorldManager:RecvNpcPreloadForbidMapCmd(data.data.uniqueid)
    end
    self:Notify(ServiceEvent.MapNpcPreloadForbidMapCmd, data)
end

function ServiceMapProxy:RecvMapNpcShowMapCmd(data)
    Game.BigWorldManager:RecvMapNpcShowMapCmd(data)
end

function ServiceMapProxy:RecvMapNpcDelMapCmd(data)
    Game.BigWorldManager:RecvMapNpcDelMapCmd(data)
end

function ServiceMapProxy:RecvDropItem(data)
    local guid = data.npcguid
    local target = SceneCreatureProxy.FindCreature(guid)
    local pos = data.droppos
    local dropPos = LuaVector3(pos.x, pos.y, pos.z)
    ProtolUtility.Better_S2C_Vector3(dropPos, dropPos)
    NavMeshUtility.Better_Sample(dropPos, dropPos, 1)
    if target then
        Game.Myself:PlayDropItemTrackEffect(EffectMap.Maps.DropItemEffect, target:GetPosition(), 12,
            dropPos)
    end
    self:Notify(ServiceEvent.MapDropItem, data)
end

function ServiceMapProxy:RecvShowNpcInfoMapCmd(data)
    local npc = SceneCreatureProxy.FindCreature(data.npcguid)
    if npc == nil then
        return
    end
    local skillInfo = Game.LogicManager_Skill:GetSkillInfo(data.skillid)
    if skillInfo == nil then
        return
    end
    local skillName = skillInfo:GetSpeakName(npc)
    if skillName == nil or skillInfo:NoSpeak(npc) then
        return
    end
    local sceneUI = npc:GetSceneUI()
    if sceneUI == nil or sceneUI.roleTopUI == nil then
        return
    end
    do
        local castTime = skillInfo:GetCastTime(npc) or 0
        sceneUI.roleTopUI:SpeakSkill(skillName, npc, (castTime + 2) * 1000)
    end
end

function ServiceMapProxy:RecvCardRewardQueryCmd(data)
    WildMvpProxy.Instance:RecvCardRewardQueryCmd(data)
    self:Notify(ServiceEvent.MapCardRewardQueryCmd, data)
end

function ServiceMapProxy:RecvSkillWeatherSyncCmd(data)
    SkillProxy.Instance:RecvSkillWeatherSyncCmd(data.weather)
    self:Notify(ServiceEvent.MapSkillWeatherSyncCmd, data)
end

function ServiceMapProxy:RecvAbyssBossUpdateCmd(data)
    AbyssLakeProxy.Instance:RecvAbyssBossUpdateCmd(data)
    self:Notify(ServiceEvent.MapAbyssBossUpdateCmd, data)
end

function ServiceMapProxy:RecvExtraRewardUpdateMapCmd(data)
    AbyssLakeProxy.Instance:RecvExtraRewardUpdateMapCmd(data)
    self:Notify(ServiceEvent.MapExtraRewardUpdateMapCmd, data)
end

function ServiceMapProxy:RecvSnowRealmSnowmanProgressCmd(data)
    redlog("ServiceMapProxy:RecvSnowRealmSnowmanProgressCmd")
    SnowmanProxy.Instance:UpdateSnowmanProcessInfo(data)
    self:Notify(ServiceEvent.MapSnowRealmSnowmanProgressCmd, data)
    EventManager.Me():PassEvent(ServiceEvent.MapSnowRealmSnowmanProgressCmd, data)
end
