-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/Service/manual/ServiceSceneUser3Proxy.txt

autoImport("ServiceSceneUser3AutoProxy")
autoImport("SpyInfo")
ServiceSceneUser3Proxy = class("ServiceQueueEnterCmdProxy", ServiceSceneUser3AutoProxy)
ServiceSceneUser3Proxy.Instance = nil
ServiceSceneUser3Proxy.NAME = "ServiceSceneUser3Proxy"

function ServiceSceneUser3Proxy:ctor(proxyName)
    if ServiceSceneUser3Proxy.Instance ~= nil then
        return
    end
    self.proxyName = proxyName or ServiceSceneUser3Proxy.NAME
    ServiceProxy.ctor(self, self.proxyName)
    self:Init()
    ServiceSceneUser3Proxy.Instance = self
end

function ServiceSceneUser3Proxy:CallUserIceSlideStopUserCmd(pos, dir, speed, stop)
    local charid = Game.Myself.data.id
    if stop then
        ServiceSceneUser3Proxy.super.CallUserIceSlideStopUserCmd(self, charid, nil, nil, nil, true)
        return
    end
    local startpos = nil
    if pos ~= nil then
        local tbl = {}
        tbl.x = self:ToServerFloat(pos[1] or 0)
        tbl.y = self:ToServerFloat(pos[2] or 0)
        tbl.z = self:ToServerFloat(pos[3] or 0)
        startpos = tbl
    end
    if dir == nil then
        dir = nil
    else
        local UniformAngle = GeometryUtils.UniformAngle(dir)
        dir = UniformAngle or nil
    end
    ServiceSceneUser3Proxy.super.CallUserIceSlideStopUserCmd(self, charid, dir, speed, startpos,
        false)
end

function ServiceSceneUser3Proxy:RecvUserIceSlideStopUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3UserIceSlideStopUserCmd, data)
    local charid = data and data.charid
    if charid == Game.Myself.data.id then
        return
    end
    local player = NSceneUserProxy.Instance:Find(charid)
    if player == nil or player.skatingMove == nil then
        return
    end
    if data.stop then
        player.skatingMove:ApplyRemoteIceSlideSync(nil, nil, nil, true)
    else
        local startpos = data.startpos
        local pos
        if startpos == nil then
            pos = nil
        else
            pos = {}
            pos.x = self:ToFloat(startpos.x or 0)
            pos.y = self:ToFloat(startpos.y or 0)
            pos.z = self:ToFloat(startpos.z or 0)
            if not pos then
                pos = nil
            end
        end
        player.skatingMove:ApplyRemoteIceSlideSync(pos, data.dir, data.speed, false)
    end
end

function ServiceSceneUser3Proxy:RecvKickNotifyUserCmd(data)
    local evt = ServiceEvent.SceneUser3KickNotifyUserCmd
    if evt ~= nil then
        self:Notify(evt, data)
    end
    local guid = data and data.target_guid
    if guid == nil then
        return
    end
    local target = SceneCreatureProxy.FindCreature(guid)
    if target == nil or target.ApplyStoneKickNotify == nil then
        return
    end
    local pos = data.current_pos
    local tbl = {
        action = data.action,
        target_guid = guid,
        map_id = data.map_id,
        area_id = data.area_id,
        kick_start_dir_x = data.kick_start_dir_x,
        kick_start_dir_z = data.kick_start_dir_z,
        move_dir_x = data.move_dir_x,
        move_dir_z = data.move_dir_z,
        wall_bounce_count = data.wall_bounce_count,
        entity_bounce_count = data.entity_bounce_count,
        collision_type = data.collision_type,
        stop_reason = data.stop_reason
    }
    local current_pos
    if pos == nil then
        current_pos = nil
    else
        current_pos = {}
        current_pos.x = self:ToFloat(pos.x or 0)
        current_pos.y = self:ToFloat(pos.y or 0)
        current_pos.z = self:ToFloat(pos.z or 0)
        if not current_pos then
            current_pos = nil
        end
    end
    tbl.current_pos = current_pos
    target:ApplyStoneKickNotify(tbl)
end

function ServiceSceneUser3Proxy:RecvFirstDepositInfo(data)
    NoviceShopProxy.Instance:RecvFirstDepositInfo(data)
    self:Notify(ServiceEvent.SceneUser3FirstDepositInfo, data)
end

function ServiceSceneUser3Proxy:RecvFirstDepositReward(data)
    self:Notify(ServiceEvent.SceneUser3FirstDepositReward, data)
end

function ServiceSceneUser3Proxy:RecvAccumDepositInfo(data)
    AccumulativeShopProxy.Instance:RecvAccumDepositInfo(data)
    self:Notify(ServiceEvent.SceneUser3AccumDepositInfo, data)
end

function ServiceSceneUser3Proxy:RecvAccumDepositReward(data)
    AccumulativeShopProxy.Instance:RecvAccumDepositReward(data)
    self:Notify(ServiceEvent.SceneUser3AccumDepositReward, data)
end

function ServiceSceneUser3Proxy:RecvDailyDepositInfo(data)
    DailyDepositProxy.Instance:RecvDailyDepositInfo(data)
    self:Notify(ServiceEvent.SceneUser3DailyDepositInfo, data)
end

function ServiceSceneUser3Proxy:RecvBattleTimeCostSelectCmd(data)
    BattleTimeDataProxy.Instance:HandleRecvBattleTimeCostSelectCmd(data)
    self:Notify(ServiceEvent.SceneUser3BattleTimeCostSelectCmd, data)
end

function ServiceSceneUser3Proxy:RecvPlugInNotify(data)
    helplog("RecvPlugInNotify")
    if BackwardCompatibilityUtil.CompatibilityMode_V68 then
        return
    end
    helplog("start spy detect")
    SpyInfo.SetSpyConfig(data.infos)
    do
        local detectInterval = data.detectinterval * 1000
        if self.spyDetecter ~= nil then
            TimeTickManager.Me():ClearTick(self.spyDetecter)
        end
        self.spyDetecter = TimeTickManager.Me():CreateTick(0, detectInterval,
            function()
                SpyInfo.Detect()
            end,
            self)
    end
end

function ServiceSceneUser3Proxy:RecvHeroGrowthQuestInfo(data)
    HeroProfessionProxy.Instance:UpdateHeroQuests(data.profession, data.growth_quests, data)
    self:Notify(ServiceEvent.SceneUser3HeroGrowthQuestInfo, data)
end

function ServiceSceneUser3Proxy:RecvHeroStoryQuestInfo(data)
    HeroProfessionProxy.Instance:UpdateHeroStories(data)
    self:Notify(ServiceEvent.SceneUser3HeroStoryQuestInfo, data)
end

function ServiceSceneUser3Proxy:RecvHeroStoryQuestAccept(data)
    HeroProfessionProxy.Instance:HandleUnlockStoryResp(data)
    self:Notify(ServiceEvent.SceneUser3HeroStoryQuestAccept, data)
end

function ServiceSceneUser3AutoProxy:RecvHeroQuestReward(data)
    HeroProfessionProxy.Instance:HandleHeroQuestRewardResp(data)
    self:Notify(ServiceEvent.SceneUser3HeroQuestReward, data)
end

function ServiceSceneUser3Proxy:RecvHeroShowUserCmd(data)
    ProfessionProxy.Instance:UpdateRechargeHeroList(data)
    self:Notify(ServiceEvent.SceneUser3HeroShowUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvQueryProfessionRecordSimpleData(data)
    MultiProfessionSaveProxy.Instance:RecvProfessionRecordSimpleData(data)
    self:Notify(ServiceEvent.SceneUser3QueryProfessionRecordSimpleData, data)
end

function ServiceSceneUser3Proxy:RecvBoliGoldGetReward(data)
    TreasuryRechargeProxy.Instance:RecvBoliGoldGetReward(data)
    self:Notify(ServiceEvent.SceneUser3BoliGoldGetReward, data)
end

function ServiceSceneUser3Proxy:RecvBoliGoldInfo(data)
    TreasuryRechargeProxy.Instance:RecvBoliGoldInfoCmd(data)
    self:Notify(ServiceEvent.SceneUser3BoliGoldInfo, data)
end

function ServiceSceneUser3Proxy:RecvBoliGoldGetFreeReward(data)
    TreasuryRechargeProxy.Instance:RecvBoliGoldGetFreeReward(data)
    self:Notify(ServiceEvent.SceneUser3BoliGoldGetFreeReward, data)
end

function ServiceSceneUser3Proxy:RecvResourceCheckUserCmd(data)
    local versionPath = table.concat({
        ApplicationHelper.persistentDataPath, "/", ApplicationHelper.platformFolder, "/",
        RO.Config.ROPathConfig.VersionFileName
    })
    local config = RO.Config.BuildBundleConfig.CreateByFile(versionPath)
    local resVersion = config ~= nil and tostring(config.currentVersion) or "Unknown"
    local retData = {}
    local installVersion = "0"
    local ta = Resources.Load(RO.Config.ROPathConfig.TrimExtension(RO.Config.ROPathConfig.VersionFileName))
    if ta then
        local config2 = RO.Config.BuildBundleConfig.CreateByStr(ta.text)
        installVersion = config2 ~= nil and config2.currentVersion or 0
    end
    local subs = FileDirectoryHandler.GetChildrenName(table.concat({
        ApplicationHelper.persistentDataPath, "/", ApplicationHelper.platformFolder
    }))
    local tb = {}
    for i = 1, #subs do
        tb[#tb + 1] = subs[i]
    end
    local ps = table.concat(tb, ";")
    local info = data.uploadinfo
    local url = info.path or ""
    for i = 1, #data.resources do
        local s = data.resources[i]
        local path = table.concat({
            ApplicationHelper.persistentDataPath, "/", ApplicationHelper.platformFolder, "/",
            s.resource
        })
        helplog("RecvResourceCheckUserCmd:[path]", s.resource)
        local exists = FileHelper.ExistFile(path)
        local server = {}
        local rePath = nil
        if exists then
            local fileMD5 = MyMD5.HashFile(path)
            rePath = path
            server.checksum = fileMD5
        else
            path = table.concat({ Application.streamingAssetsPath, "/", s.resource })
            rePath = "not in persistent!!!" .. path
            server.checksum = MyMD5.HashFile(path)
        end
        server.resource = rePath .. ";yun:" .. url .. ps
        server.platform = ApplicationHelper.platformFolder .. "@" .. SystemInfo.deviceModel
        server.version = resVersion .. "@" .. installVersion
        retData[#retData + 1] = server
    end
    local result = OverseaHostHelper:GenUpLoadSignObj2(info.useaws, info.params)
    local policy = self.GetValue(info.params, "policy")
    local authorization = self.GetValue(info.params, "authorization")
    local operatorName = "roxdcdn"
    HotUpdateMgr.UploadPatchFileToYun(url, policy, authorization, result.signObj)
    self:CallResourceCheckUserCmd(retData)
end

function ServiceSceneUser3Proxy.GetValue(array, key)
    for i = 1, #array do
        local s = array[i]
        if s.key == key then
            return s.value
        end
    end
end

function ServiceSceneUser3Proxy:RecvUpdateRecordSlotIndex(data)
    MultiProfessionSaveProxy.Instance:UpdateSlotIndexInfo(data)
    self:Notify(ServiceEvent.SceneUser3UpdateRecordSlotIndex, data)
end

function ServiceSceneUser3Proxy:RecvNoviceChargeSync(data)
    NoviceRechargeProxy.Instance:RecvNoviceChargeSyncCmd(data)
    self:Notify(ServiceEvent.SceneUser3NoviceChargeSync, data)
end

function ServiceSceneUser3Proxy:RecvNoviceChargeReward(data)
    NoviceRechargeProxy.Instance:RecvNoviceChargeReward(data)
    self:Notify(ServiceEvent.SceneUser3NoviceChargeReward, data)
end

function ServiceSceneUser3Proxy:RecvEquipPosEffectTime(data)
    MyselfProxy.Instance:SyncEquipPosEffectTime(data)
    self:Notify(ServiceEvent.SceneUser3EquipPosEffectTime, data)
end

function ServiceSceneUser3Proxy:RecvSyncInterferenceData(data)
    MyselfProxy.Instance:RecvSyncInterferenceData(data)
    self:Notify(ServiceEvent.SceneUser3SyncInterferenceData, data)
end

function ServiceSceneUser3Proxy:RecvAuthQueryUserCmd(data)
    AuthUserInfoProxy.Instance:RecvAuthUserInfo(data)
    self:Notify(ServiceEvent.SceneUser3AuthQueryUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvBattleTimeOffUserCmd(data)
    BattleTimeDataProxy.Instance:RecvBattleTimeSwitch(data.off, data.cd)
    self:Notify(ServiceEvent.SceneUser3BattleTimeOffUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvPlayTimeOffUserCmd(data)
    BattleTimeDataProxy.Instance:RecvPlayTimeSwitch(data.off)
    self:Notify(ServiceEvent.SceneUser3PlayTimeOffUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvAuthUpdateUserCmd(data)
    AuthUserInfoProxy.Instance:UpdateAuthUserInfo(data)
    self:Notify(ServiceEvent.SceneUser3AuthUpdateUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvQueryPrestigeCmd(data)
    xdlog("RecvQueryPrestigeCmd声望数据同步")
    VersionPrestigeProxy.Instance:RecvQueryPrestigeCmd(data)
    self:Notify(ServiceEvent.SceneUser3QueryPrestigeCmd, data)
end

function ServiceSceneUser3Proxy:RecvPrestigeRewardCmd(data)
    VersionPrestigeProxy.Instance:RecvPrestigeRewardCmd(data)
    self:Notify(ServiceEvent.SceneUser3PrestigeRewardCmd, data)
end

function ServiceSceneUser3Proxy:RecvPrestigeLevelUpNotifyCmd(data)
    xdlog("RecvPrestigeLevelUpNotifyCmd  声望等级提升同步")
    VersionPrestigeProxy.Instance:RecvPrestigeLevelUpNotifyCmd(data)
    self:Notify(ServiceEvent.SceneUser3PrestigeLevelUpNotifyCmd, data)
end

function ServiceSceneUser3Proxy:RecvSuperSignInUserCmd(data)
    ActivityIntegrationProxy.Instance:RecvSuperSignInUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3SuperSignInUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvSuperSignInNtfUserCmd(data)
    ActivityIntegrationProxy.Instance:RecvSuperSignInNtfUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3SuperSignInNtfUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvQueryQuestSignInfoUserCmd(data)
    ActivityIntegrationProxy.Instance:RecvQueryQuestSignInfoUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3QueryQuestSignInfoUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvQueryYearMemoryUserCmd(data)
    YearMemoryProxy.Instance:RecvQueryYearMemoryUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3QueryYearMemoryUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvYearMemoryProcessUserCmd(data)
    YearMemoryProxy.Instance:RecvYearMemoryProcessUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3YearMemoryProcessUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvActivityExchangeGiftsQueryUserCmd(data)
    redlog("RecvActivityExchangeGiftsQueryUserCmd")
    DonateProxy.Instance:HandleActivityExchangeGiftsQueryUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3ActivityExchangeGiftsQueryUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvActivityExchangeGiftsRewardUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3ActivityExchangeGiftsRewardUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvGvgExcellectQueryUserCmd(data)
    GvgProxy.Instance:RecvGvgExcellectQueryUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3GvgExcellectQueryUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvGvgExcellectRewardUserCmd(data)
    GvgProxy.Instance:RecvGvgExcellectRewardUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3GvgExcellectRewardUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvEffectInfoSyncUserCmd(data)
    PvpProxy.Instance:RecvEffectInfoSyncUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3EffectInfoSyncUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvEffectInfoUpdateUserCmd(data)
    PvpProxy.Instance:RecvEffectInfoUpdateUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3EffectInfoUpdateUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvEffectInfoUseUserCmd(data)
    PvpProxy.Instance:RecvEffectInfoUseUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3EffectInfoUseUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvFairyTaleRankQueryCmd(data)
    FairyTaleProxy.Instance:UpdateRankInfo(data)
    self:Notify(ServiceEvent.SceneUser3FairyTaleRankQueryCmd, data)
end

function ServiceSceneUser3Proxy:RecvGeffenMagicRankQueryCmd(data)
    GeffenMagicWaveScoreProxy.Instance:HandleRankQuery(data)
    self:Notify(ServiceEvent.SceneUser3GeffenMagicRankQueryCmd, data)
end

function ServiceSceneUser3Proxy:RecvGeffenMagicWaveScoreQueryCmd(data)
    GeffenMagicWaveScoreProxy.Instance:HandleWaveScoreInfo(data)
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        { view = PanelConfig.PveGeffenMagicScorePopUp })
    self:Notify(ServiceEvent.SceneUser3GeffenMagicWaveScoreQueryCmd, data)
end

function ServiceSceneUser3Proxy:RecvGeffenMagicGetRewardUserCmd(data)
    GeffenMagicWaveScoreProxy.Instance:HandleGetReward(data)
    self:Notify(ServiceEvent.SceneUser3GeffenMagicGetRewardUserCmd, data)
end

function ServiceSceneUser3Proxy:RecvNpcCircleTraceNtf(data)
    NSceneNpcProxy.Instance:HandleNpcCircleTraceNtf(data)
    self:Notify(ServiceEvent.SceneUser3NpcCircleTraceNtf, data)
end

function ServiceSceneUser3Proxy:RecvGroupPlayTimeUpdateUserCmd(data)
    BattleTimeDataProxy.Instance:HandleGroupPlayTimeUpdate(data.updates)
    self:Notify(ServiceEvent.SceneUser3GroupPlayTimeUpdateUserCmd, data)
end

function ServiceSceneUser3Proxy:CallSnakeCoasterQueryRankCmd(page, page_size)
    if NetConfig.PBC then
        local msgId = ProtoReqInfoList.SnakeCoasterQueryRankCmd.id
        local msgParam = {}
        if page ~= nil then
            msgParam.page = page
        end
        if page_size ~= nil then
            msgParam.page_size = page_size
        end
        self:SendProto2(msgId, msgParam)
    else
        local msg = SceneUser3_pb.SnakeCoasterQueryRankCmd()
        if page ~= nil then
            msg.page = page
        end
        if page_size ~= nil then
            msg.page_size = page_size
        end
        self:SendProto(msg)
    end
end

function ServiceSceneUser3Proxy:RecvSnakeCoasterInfoCmd(data)
    SnakeCoasterManager.Me():HandleSnakeCoasterInfoCmd(data)
    self:Notify(ServiceEvent.SceneUser3SnakeCoasterInfoCmd, data)
end

function ServiceSceneUser3Proxy:RecvSnakeCoasterStateNtf(data)
    SnakeCoasterManager.Me():HandleSnakeCoasterStateNtf(data)
    self:Notify(ServiceEvent.SceneUser3SnakeCoasterStateNtf, data)
end

function ServiceSceneUser3Proxy:RecvSnakeCoasterFinishCmd(data)
    SnakeCoasterManager.Me():HandleSnakeCoasterFinishCmd(data)
    self:Notify(ServiceEvent.SceneUser3SnakeCoasterFinishCmd, data)
end

function ServiceSceneUser3Proxy:RecvExtractionCardUserCmd(data)
    AttrExtractionProxy.Instance:RecvExtractionCardUserCmd(data)
    self:Notify(ServiceEvent.SceneUser3ExtractionCardUserCmd, data)
    EventManager.Me():DispatchEvent(ServiceEvent.SceneUser3ExtractionCardUserCmd, data)
end
