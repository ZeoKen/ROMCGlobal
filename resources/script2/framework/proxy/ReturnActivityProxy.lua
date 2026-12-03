-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ReturnActivityProxy.txt

ReturnActivityProxy = class("ReturnActivityProxy", pm.Proxy)

function ReturnActivityProxy:ctor(proxyName, data)
    self.proxyName = proxyName or "ReturnActivityProxy"
    if ReturnActivityProxy.Instance == nil then
        ReturnActivityProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function ReturnActivityProxy:Init()
    self.globalActMap = {}
    self.isFirstOpen = true
    self.userReturnInviteData = {}
    self.userReturnInviteData.invitenum = 0
    self.userInviteData = {}
    self.userInviteData.awardid = {}
    self.userInviteData.records = {}
end

function ReturnActivityProxy:RecvUserReturnInfoCmd(data)
    self.activityEndTime = data.endtime
    self.loginDay = data.loginday
    if not self.awardDays then
        self.awardDays = {}
    end
    TableUtility.TableShallowCopy(self.awardDays, data.awardday)
    if not self.quests then
        self.quests = {}
    end
    local quests = data.quests
    if not quests or not (0 < #quests) then
        self.bBind = data.bBind
        return
    end
    for i = 1, #quests do
        local single = quests[i]
        local id = single.id
        if Table_Mission[id] then
            local data2 = {}
            TableUtility.TableShallowCopy(data2, single)
            if data2.process >= data2.goal then
                data2.finish = true
            end
            data2.finish = data2.process >= data2.goal
            self.quests[id] = data2
        end
    end
    self.bBind = data.bBind
end

function ReturnActivityProxy:RecvUserReturnQuestAddCmd(data)
    local quest = data.quest
    local id = quest.id
    if not Table_Mission[id] then
        return
    end
    do
        local data2 = {}
        TableUtility.TableShallowCopy(data2, quest)
        data2.finish = data2.process >= data2.goal
        self.quests[id] = data2
    end
end

function ReturnActivityProxy:RecvUserReturnLoginAwardCmd(data)
    local days = data.day
    if not days or not (0 < #days) then
        return
    end
    if not self.awardDays then
        self.awardDays = {}
    end
    for i = 1, #days do
        local day = days[i]
        table.insert(self.awardDays, day)
    end
end

function ReturnActivityProxy:RecvUserReturnQuestAwardCmd(data)
    local id = data.id
    local rewarded = data.success
    xdlog("rewarded", rewarded)
    if not self.quests[id] or not rewarded then
        redlog("任务列表不存在任务ID", id)
        return
    end
    xdlog("任务奖励切换", id, rewarded)
    self.quests[id].awarded = rewarded
end

function ReturnActivityProxy:RecvUserReturnInviteActivityNtfCmd(data)
    local id = data.activityid
    self.userReturnInviteID = id
    if id and id ~= 0 then
        self.inviteActID = id
    end
end

function ReturnActivityProxy:RecvUserReturnBindCmd(data)
    local success = data.success
    if success then
        self.bBind = true
    end
end

function ReturnActivityProxy:RecvUserInviteCmd(data)
    self.userInviteData.code = data.code
    self.userInviteData.hasnewinvite = data.hasnewinvite
    self.userInviteData.awardid = {}
    if not data.awardid then
        self.userInviteData.records = {}
        return
    end
    for i = 1, #data.awardid do
        self.userInviteData.awardid[ data.awardid[i] ] = data.awardid[i]
    end
    self.userInviteData.records = {}
end

function ReturnActivityProxy:RecvUserInviteAwardCmd(data)
    if not data.awardid then
        return
    end
    for i = 1, #data.awardid do
        self.userInviteData.awardid[ data.awardid[i] ] = data.awardid[i]
    end
end

function ReturnActivityProxy:GetActivityState(id)
    local state = EAWARDSTATE.EAWARD_STATE_PROHIBIT
    for i = 1, #ReturnActivityProxy.Instance.userInviteData.awardid do
        if ReturnActivityProxy.Instance.userInviteData.awardid[i].id == id then
            state = ReturnActivityProxy.Instance.userInviteData.awardid[i].state
            break
        end
    end
    return state
end

function ReturnActivityProxy:RecvUserReturnInviteCmd(data)
    self.userReturnInviteData.code = data.code
    self.userReturnInviteData.hasnewinvite = data.hasnewinvite
    self.userReturnInviteData.invitenum = data.invitenum
    self.userReturnInviteData.got_share_reward = data.got_share_reward
    self.userReturnInviteData.records = {}
    if data.records then
        for i = 1, #data.records do
            self.userReturnInviteData.records[i] = {}
            self.userReturnInviteData.records[i] = data.records[i]
        end
    end
    if not data.awardid then
        self:RecvReturnInviteInfo(data)
        return
    end
    self.userReturnInviteData.awardid = {}
    for i = 1, #data.awardid do
        self.userReturnInviteData.awardid[ data.awardid[i] ] = data.awardid[i]
    end
    self:RecvReturnInviteInfo(data)
end

function ReturnActivityProxy:RecvReturnInviteInfo(data)
    if not data then
        return
    end
    self.actID = data.act_id or self.actID
    if data.act_id and data.act_id ~= 0 then
        self.inviteActID = data.act_id
    end
    self.activityMode = data.mode
    self.taskEndTime = data.task_end_time and 0 < data.task_end_time and data.task_end_time or nil
    self.weekNextRefreshTime = data.week_next_refresh_time
        and 0 < data.week_next_refresh_time
        and data.week_next_refresh_time
        or nil
    self.returnBalance = data.return_balance or self.returnBalance
    self.returnTotalGained = data.return_total_gained or self.returnTotalGained
    self.reunionBalance = data.reunion_balance or self.reunionBalance
    self.inviteBindList = data.bound_users or {}
    self.exchangeStates = data.exchange_states or {}
    self.inviterAccid = data.inviter_accid
    self.signDays = data.sign_days
    self.availableSignDays = data.available_sign_days
    if data.inviter_accid and data.inviter_accid ~= 0 then
        self.bBind = true
    end
    local tasks = data.tasks
    self.inviteQuests = self.inviteQuests or {}
    if tasks and 0 < #tasks then
        for i = 1, #tasks do
            self:ApplyInviteQuest(tasks[i])
        end
    end
    if not data.sign_days then
        return
    end
    self.loginDay = data.sign_days
    self.awardDays = {}
    for i = 1, data.sign_days do
        table.insert(self.awardDays, i)
    end
end

function ReturnActivityProxy:ApplyInviteQuest(single)
    if not single or not single.id then
        return
    end
    local config = self:GetInviteTaskConfig(single.id)
    if not config then
        return
    end
    self.inviteQuests = self.inviteQuests or {}
    local quest = self.inviteQuests[single.id]
    if not quest then
        quest = {}
        self.inviteQuests[single.id] = quest
    end
    TableUtility.TableShallowCopy(quest, single)
    if quest.process == nil or quest.goal == nil then
        quest.taskType = config.Type
        quest.frequency = config.Frequency
        quest.isInviter = self:IsInviterTaskConfig(config)
        quest.type = self:GetInviteTaskTabIndex(config.Frequency)
        return
    end
    quest.finish = quest.process >= quest.goal
    quest.taskType = config.Type
    quest.frequency = config.Frequency
    quest.isInviter = self:IsInviterTaskConfig(config)
    quest.type = self:GetInviteTaskTabIndex(config.Frequency)
end

function ReturnActivityProxy:SyncInviteActID(actID)
    if actID and actID ~= 0 then
        self.actID = actID
        self.inviteActID = actID
    end
end

function ReturnActivityProxy:RecvUserReturnInviteCurrencyUpdateCmd(data)
    if not data then
        return
    end
    self:SyncInviteActID(data.act_id)
    self.reunionBalance = data.reunion_balance or self.reunionBalance
    self.returnBalance = data.return_balance or self.returnBalance
    self.returnTotalGained = data.return_total_gained or self.returnTotalGained
    local state = data.exchange_state
    if not state or not state.id or state.id == 0 then
        return
    end
    self.exchangeStates = self.exchangeStates or {}
    do
        local found = false
        for i = 1, #self.exchangeStates do
            if self.exchangeStates[i].id == state.id then
                local exchangeState = self.exchangeStates[i]
                exchangeState.exchanged_count = state.exchanged_count or 0
                found = true
                break
            end
        end
        if found then
            return
        end
        local insert = table.insert
        local exchangeStates = self.exchangeStates
        local tbl = { id = state.id }
        tbl.exchanged_count = state.exchanged_count or 0
        insert(exchangeStates, tbl)
    end
end

function ReturnActivityProxy:RecvUserReturnInviteSignUpdateCmd(data)
    if not data then
        return
    end
    self:SyncInviteActID(data.act_id)
    self.signDays = data.sign_days or self.signDays
    self.availableSignDays = data.available_sign_days
    if not self.signDays then
        return
    end
    self.loginDay = self.signDays
    self.awardDays = {}
    for i = 1, self.signDays do
        table.insert(self.awardDays, i)
    end
end

function ReturnActivityProxy:RecvUserReturnInviteTaskUpdateCmd(data)
    if not data then
        return
    end
    self:SyncInviteActID(data.act_id)
    local weekRefresh = data.week_next_refresh_time
    self.weekNextRefreshTime = weekRefresh and 0 < weekRefresh and weekRefresh or nil
    self:ApplyInviteQuest(data.task)
end

function ReturnActivityProxy:RecvUserReturnInviteRecordCmd(data)
    if not data.records then
        return
    end
    self.userReturnInviteData.records = {}
    self.userInviteData.records = {}
    for i = 1, #data.records do
        self.userReturnInviteData.records[i] = {}
        self.userReturnInviteData.records[i].charid = data.records[i].charid
        self.userReturnInviteData.records[i].name = data.records[i].name
        self.userReturnInviteData.records[i].time = data.records[i].time
        self.userReturnInviteData.records[i].portrait = {}
        TableUtility.TableShallowCopy(self.userReturnInviteData.records[i].portrait,
            data.records[i].portrait)
        self.userInviteData.records[i] = {}
        self.userInviteData.records[i].charid = data.records[i].charid
        self.userInviteData.records[i].name = data.records[i].name
        self.userInviteData.records[i].time = data.records[i].time
        self.userInviteData.records[i].portrait = {}
        TableUtility.TableShallowCopy(self.userInviteData.records[i].portrait,
            data.records[i].portrait)
    end
end

function ReturnActivityProxy:RecvUserReturnInviteAwardCmd(data)

end

function ReturnActivityProxy:RecvUserReturnShareAwardCmd(data)
    if self:IsInviteActivity() then
        self:CallInviteInfo()
        return
    end
    if self.userReturnInviteData then
        self.userReturnInviteData.got_share_reward = true
    end
end

function ReturnActivityProxy:GetReturnLoginInfo()
    if self.awardDays then
        return self.awardDays
    else
        return
    end
end

function ReturnActivityProxy:GetReturnTaskInfo()
    if self.quests then
        return self.quests
    else
        return
    end
end

function ReturnActivityProxy:GetInviteTaskInfo()
    return self.inviteQuests or {}
end

function ReturnActivityProxy:GetActivityEnterValid()
    local flag = MyselfProxy.Instance:GetAccVarValueByType(Var_pb.EACCVARTYPE_USERRETURN_FLAG) or 0
    if flag == 0 then
        self.curActID = nil
        return false
    end
    local config = GameConfig.Return.Feature[flag]
    if not config then
        return false
    end
    self.curActID = flag
    self.shopID = config.ShopID or 1
    self.costID = config.ShopItemID or 3004942
    self.shopType = config.ShopType or 20262
    self.shopType2 = config.ShopType2 or 20262
    return true
end

function ReturnActivityProxy:CheckInvitationValid(actid)
    if not actid then
        return
    end
    if not GameConfig.Invitation then
        return false
    end
    for id, info in pairs(GameConfig.Invitation) do
        if info.ReturnActivityId and info.ReturnActivityId == actid then
            return true
        end
    end
    return false
end

function ReturnActivityProxy:IsUserReturnInviteValid(k)
    return not (not self.userReturnInviteID or self.userReturnInviteID ~= k)
end

function ReturnActivityProxy:TryGetLoginReward()
    if self:IsInviteActivity() then
        self:CallInviteSign()
        return
    end
    if not self.loginDay then
        return
    end
    local days = {}
    for i = 1, self.loginDay do
        if self.awardDays and TableUtility.ArrayFindIndex(self.awardDays, i) == 0 then
            xdlog("未签到日期", i)
            table.insert(days, i)
        end
    end
    if 0 < #days then
        xdlog("申请签到")
        ServiceActivityCmdProxy.Instance:CallUserReturnLoginAwardCmd(days)
    end
end

function ReturnActivityProxy:GetCurrentActivityEndTime()
    if not self:IsInviteActivity() then
        return self.activityEndTime
    end
    return self:GetInviteActivityEndTime() or self.activityEndTime
end

function ReturnActivityProxy:GetActivityEndTime()
    local endTime = self:GetCurrentActivityEndTime()
    if endTime then
        local leftDay, leftHour, leftMin, leftSec = ClientTimeUtil.GetFormatRefreshTimeStr(endTime)
        return leftDay, leftHour, leftMin, leftSec
    else
        return
    end
end

function ReturnActivityProxy:RecommendActData(data)
    self.recommendactData = {}
    for k, v in pairs(data) do
        self.recommendactData[k] = v
    end
end

function ReturnActivityProxy:IsRecommendActOpen(k)
    return not (not self.recommendactData
        or self.recommendactData.id ~= k
        or not self.recommendactData.open)
end

function ReturnActivityProxy:GetReturnBufferID()
    self:GetActivityEnterValid()
    if self.curActID then
        local buffID = GameConfig.Return.Feature[self.curActID].BuffID
        return buffID
    else
        return
    end
end

local pb = ActivityCmd_pb
local ReturnActivityProxy2 = ReturnActivityProxy
ReturnActivityProxy2.MODE_NONE = pb and pb.ERETURN_INVITE_MODE_NONE or 0
local ReturnActivityProxy3 = ReturnActivityProxy
ReturnActivityProxy3.MODE_INVITER = pb and pb.ERETURN_INVITE_MODE_INVITER or 1
local ReturnActivityProxy4 = ReturnActivityProxy
ReturnActivityProxy4.MODE_RETURNER = pb and pb.ERETURN_INVITE_MODE_RETURNER or 2
ReturnActivityProxy.INVITE_BIND_MAX = 5

function ReturnActivityProxy:GetInviteActID()
    if self.inviteActID then
        return self.inviteActID
    end
    if not Table_ActivityNew or not LoopActIntegrationProxy or not LoopActIntegrationProxy.Instance then
        return self.inviteActID
    end
    for id, staticData in pairs(Table_ActivityNew) do
        if type(staticData) == "table"
            and staticData.Type == "return_invite"
            and LoopActIntegrationProxy.Instance:CheckActivityValid(id) then
            self.inviteActID = id
            break
        end
    end
    return self.inviteActID
end

function ReturnActivityProxy:GetInviteStaticData(actID)
    local id = actID or self:GetInviteActID()
    local staticData = id and Table_ActivityNew and Table_ActivityNew[id]
    if not staticData or staticData.Type ~= "return_invite" then
        return nil
    else
        return staticData
    end
end

function ReturnActivityProxy:IsInviteActivity(actID)
    return self:GetInviteStaticData(actID) ~= nil
end

function ReturnActivityProxy:GetInviteParams(actID)
    local staticData = self:GetInviteStaticData(actID)
    return staticData and staticData.Params_Inte or nil
end

function ReturnActivityProxy:ApplyInviteBg(key, uiTexture, defaultTexture)
    if not uiTexture then
        return
    end
    local params = self:GetInviteParams()
    local texName = params and params[key] or defaultTexture
    if texName then
        PictureManager.Instance:SetReturnInviteTexture(texName, uiTexture)
    end
end

function ReturnActivityProxy:GetInviteShareConfig()
    return self:GetInviteParams()
end

function ReturnActivityProxy:GetInviteShareQRCode(actID)
    local shareConfig = GameConfig.ReturnInviteShare
    local id = actID or self:GetInviteActID()
    local info = shareConfig and id and shareConfig[id]
    return info and info.QRCode or nil
end

function ReturnActivityProxy:GetInviteShareSnsPlatform(actID)
    local shareConfig = GameConfig.ReturnInviteShare
    local id = actID or self:GetInviteActID()
    local info = shareConfig and id and shareConfig[id]
    return info and info.SnsPlatform or nil
end

function ReturnActivityProxy:GetFeatureConfig()
    return self.curActID and GameConfig.Return.Feature[self.curActID]
end

function ReturnActivityProxy:GetActivityMode()
    if self.activityMode then
        return self.activityMode
    end
    if self.bBind then
        return ReturnActivityProxy.MODE_RETURNER
    else
        return self.activityMode
    end
end

function ReturnActivityProxy:SetActivityMode(mode)
    self.activityMode = mode
end

function ReturnActivityProxy:GetReturnCoin()
    return self.returnBalance or 0
end

function ReturnActivityProxy:GetReturnCoinTotal()
    return self.returnTotalGained or 0
end

function ReturnActivityProxy:GetReturnCoinLimit()
    local params = self:GetInviteParams()
    return params and params.ReturnCoinLimit or 0
end

function ReturnActivityProxy:GetInviteCoin()
    return self.reunionBalance or 0
end

function ReturnActivityProxy:GetInviteCurrentCoin()
    if self:GetActivityMode() == ReturnActivityProxy.MODE_RETURNER then
        return self:GetReturnCoin()
    else
        return self:GetInviteCoin()
    end
end

function ReturnActivityProxy:GetInviteBindList()
    return self.inviteBindList or {}
end

function ReturnActivityProxy:HasDoneFirstShare()
    if self:IsInviteActivity() then
        local quests = self.inviteQuests
        if not quests then
            return false
        end
        for id, quest in pairs(quests) do
            local config = self:GetInviteTaskConfig(id)
            if config and config.Type == ReturnActivityProxy.INVITE_TASK_TYPE_SHARE then
                return quest.finish == true or quest.awarded == true
            end
        end
        return false
    end
    local userReturnInviteData = self.userReturnInviteData
    if not userReturnInviteData then
        return userReturnInviteData
    end
    return self.userReturnInviteData.got_share_reward == true
end

function ReturnActivityProxy:GetInviteActivityEndTime(actID)
    local id = actID or self:GetInviteActID()
    if not id then
        return nil
    end
    if not ActivityIntegrationProxy or not ActivityIntegrationProxy.Instance then
        return nil
    end
    local info = ActivityIntegrationProxy.Instance:GetActPersonalActInfo(id)
    if info then
        return info.endtime
    else
        return nil
    end
end

function ReturnActivityProxy:GetInviteTaskEndTime()
    return self.taskEndTime
end

function ReturnActivityProxy:GetInviteWeekRefreshTime()
    return self.weekNextRefreshTime
end

function ReturnActivityProxy:IsInviteTaskEnded()
    return self.taskEndTime ~= nil and ServerTime.CurServerTime() / 1000 >= self.taskEndTime
end

function ReturnActivityProxy:GetInviteActivityLeftTime(actID)
    local endTime = self:GetInviteActivityEndTime(actID)
    if endTime then
        return ClientTimeUtil.GetFormatRefreshTimeStr(endTime)
    else
        return nil
    end
end

ReturnActivityProxy.INVITE_TASK_TYPE_SHARE = 65
ReturnActivityProxy.INVITE_TASK_TYPE_INVITE = 66
ReturnActivityProxy.INVITE_TASK_TYPE_QUEST = 6
ReturnActivityProxy.TASK_FREQ_NONE = "None"
ReturnActivityProxy.TASK_FREQ_DAILY = "Daily"
ReturnActivityProxy.TASK_FREQ_WEEKLY = "Weekly"
local DEFAULT_COMPANION_TIERS = { 10, 20, 30, 40 }
local cachedCompanionTiers = nil

function ReturnActivityProxy:GetCompanionRewardNum(tier)
    local staticData = self:GetInviteStaticData()
    local reward = staticData and staticData.Misc and staticData.Misc.companion_reward
    return reward and reward[tier] or 0
end

function ReturnActivityProxy:GetCompanionRewardTiers()
    if cachedCompanionTiers then
        return cachedCompanionTiers
    end
    local tiers = {}
    local staticData = self:GetInviteStaticData()
    local reward = staticData and staticData.Misc and staticData.Misc.companion_reward
    if reward then
        for tier, _ in pairs(reward) do
            table.insert(tiers, tier)
        end
    end
    if #tiers == 0 then
        tiers = DEFAULT_COMPANION_TIERS
    end
    table.sort(tiers)
    cachedCompanionTiers = tiers
    return tiers
end

function ReturnActivityProxy:IsCompanionClaimable(boundInfo)
    return 0 < self:GetCompanionClaimableTier(boundInfo)
end

function ReturnActivityProxy:GetCompanionClaimableTier(boundInfo)
    if not boundInfo then
        return 0
    end
    local claimed = boundInfo.claimed_tier or 0
    local total = boundInfo.total_gained or 0
    local best = 0
    local tiers = self:GetCompanionRewardTiers()
    for i = 1, #tiers do
        local t = tiers[i]
        if t <= total and claimed < t then
            best = t
        end
    end
    return best
end

function ReturnActivityProxy:HasClaimableInviteTask(isInviter, tabIndex)
    for _, quest in pairs(self:GetInviteTaskInfo()) do
        if quest.finish == true and quest.awarded ~= true then
            if isInviter then
                if quest.isInviter then
                    return true
                end
            elseif not tabIndex or quest.type == tabIndex then
                return true
            end
        end
    end
    return false
end

function ReturnActivityProxy:HasClaimableCompanionAward()
    for _, info in pairs(self:GetInviteBindList()) do
        if self:IsCompanionClaimable(info) then
            return true
        end
    end
    return false
end

function ReturnActivityProxy:CallInviteInfo(actID)
    local id = actID or self.actID or self:GetInviteActID() or 0
    if id ~= 0 then
        self.actID = id
        self.inviteActID = id
    end
    ServiceActivityCmdProxy.Instance:CallUserReturnInviteCmd(id)
end

function ReturnActivityProxy:TryPrefetchInviteInfo()
    if self.inviteInfoPrefetched then
        return
    end
    self.inviteInfoPrefetched = true
    self:CallInviteInfo()
end

local ReturnActivityProxy5 = ReturnActivityProxy
ReturnActivityProxy5.AWARD_TYPE_TASK = pb and pb.ERETURN_INVITE_AWARD_TYPE_TASK or 1
local ReturnActivityProxy6 = ReturnActivityProxy
ReturnActivityProxy6.AWARD_TYPE_SIGN = pb and pb.ERETURN_INVITE_AWARD_TYPE_SIGN or 2
local ReturnActivityProxy7 = ReturnActivityProxy
ReturnActivityProxy7.AWARD_TYPE_COMPANION = pb and pb.ERETURN_INVITE_AWARD_TYPE_COMPANION or 3

function ReturnActivityProxy:CallInviteAward(awardType, id)
    ServiceActivityCmdProxy.Instance:CallUserReturnInviteAwardCmd(self.actID, awardType, id)
end

function ReturnActivityProxy:CallInviteCompanionAward(accid)
    self:CallInviteAward(ReturnActivityProxy.AWARD_TYPE_COMPANION, accid)
end

function ReturnActivityProxy:HasClaimableInviteSign()
    local value = self.availableSignDays or 0
    return (self.signDays or 0) < value
end

function ReturnActivityProxy:CallInviteSign()
    if self:HasClaimableInviteSign() then
        self:CallInviteAward(ReturnActivityProxy.AWARD_TYPE_SIGN)
        return
    else
        return
    end
end

function ReturnActivityProxy:CallInviteTaskAward(taskId)
    self:CallInviteAward(ReturnActivityProxy.AWARD_TYPE_TASK, taskId)
end

function ReturnActivityProxy:CallInviteShare()
    ServiceActivityCmdProxy.Instance:CallUserReturnShareAwardCmd(self.actID, nil)
end

function ReturnActivityProxy:CallInviteBind(code)
    ServiceActivityCmdProxy.Instance:CallUserReturnBindCmd(code, nil, self.actID)
end

function ReturnActivityProxy:CallInviteExchange(id, count)
    ServiceActivityCmdProxy.Instance:CallUserReturnInviteExchangeCmd(self.actID, id, nil, nil, count)
end

function ReturnActivityProxy:GetInviteExchangeCount(id)
    local states = self.exchangeStates
    if not states then
        return 0
    end
    for i = 1, #states do
        if states[i].id == id then
            return states[i].exchanged_count or 0
        end
    end
    return 0
end

function ReturnActivityProxy:GetInviteTaskConfig(id)
    return Table_ReturnInviteTask and Table_ReturnInviteTask[id] or nil
end

function ReturnActivityProxy:GetInviteTaskTabIndex(frequency)
    if frequency == ReturnActivityProxy.TASK_FREQ_DAILY then
        return 1
    end
    return frequency == ReturnActivityProxy.TASK_FREQ_WEEKLY and 2 or 3
end

function ReturnActivityProxy:IsInviterTaskConfig(config)
    if not config then
        return false
    end
    local isInviterType = config.Type == ReturnActivityProxy.INVITE_TASK_TYPE_SHARE
        or config.Type == ReturnActivityProxy.INVITE_TASK_TYPE_INVITE
    local freq = config.Frequency
    return isInviterType and (freq == nil or freq == ReturnActivityProxy.TASK_FREQ_NONE)
end

function ReturnActivityProxy:GetInviteRewardItems(rewardId)
    local rewards = rewardId and ItemUtil.GetRewardItemIdsByTeamId(rewardId)
    if not rewards or not rewards[1] then
        return nil
    end
    local list = {}
    for i = 1, #rewards do
        local staticData = Table_Item[rewards[i].id]
        if staticData then
            table.insert(list,
                {
                    itemData = ItemData.new("Reward", rewards[i].id),
                    num = rewards[i].num,
                    icon = staticData.Icon,
                    id = rewards[i].id
                })
        end
    end
    return list
end

function ReturnActivityProxy:GetInviteSignRewardId(day)
    local staticData = self:GetInviteStaticData()
    local reward = staticData and staticData.Misc and staticData.Misc.sign_reward
    return reward and reward[day]
end

function ReturnActivityProxy:GetInviteSignTotalDays()
    local staticData = self:GetInviteStaticData()
    local reward = staticData and staticData.Misc and staticData.Misc.sign_reward
    if not reward then
        return 0
    end
    local count = 0
    for _, _ in pairs(reward) do
        count = count + 1
    end
    return count
end

function ReturnActivityProxy:GetInviteCoinItemID(isInviter)
    local params = self:GetInviteParams()
    if not params then
        return nil
    end
    if isInviter == nil then
        isInviter = self:GetActivityMode() == ReturnActivityProxy.MODE_INVITER
    end
    if isInviter then
        return params.InviteCoinItemID
    else
        return params.ReturnCoinItemID
    end
end

function ReturnActivityProxy:GetInviteShareRewards()
    local params = self:GetInviteParams()
    if not params then
        return nil
    end
    local groups = {}
    for i = 1, 2 do
        local rewardId = params["ShareRewardId" .. i]
        local items = rewardId and self:GetInviteRewardItems(rewardId)
        if items and items[1] then
            local insert = table.insert
            local value = groups
            local tbl = {}
            tbl.title = params["ShareRewardTitle" .. i] or ""
            tbl.items = items
            insert(value, tbl)
        end
    end
    return groups
end

function ReturnActivityProxy:GetInviteExchangeList()
    local list = {}
    if not Table_ReturnInviteExchange then
        return list
    end
    local mode = self:GetActivityMode()
    for _, cfg in pairs(Table_ReturnInviteExchange) do
        if cfg.InviteMode == mode then
            table.insert(list, cfg)
        end
    end
    table.sort(list,
        function(l, r)
            return l.id < r.id
        end)
    return list
end

function ReturnActivityProxy:GetInviteShopInfo()
    local staticData = self:GetInviteStaticData()
    if not staticData then
        return nil
    end
    local shopType, shopID = nil
    if self:GetActivityMode() == ReturnActivityProxy.MODE_RETURNER then
        shopType, shopID = staticData.ReturnShopType, staticData.ReturnShopId
    else
        shopType, shopID = staticData.InviteShopType, staticData.InviteShopId
    end
    if not shopType or not shopID then
        return nil
    else
        return shopType, shopID
    end
end

function ReturnActivityProxy:GetInvitePaidShopList()
    local list = {}
    local shopType, shopID = self:GetInviteShopInfo()
    if not shopType or not shopID then
        return list
    end
    local goods = ShopProxy.Instance:GetConfigByTypeId(shopType, shopID)
    for _, item in pairs(goods) do
        if not item.menuHide then
            table.insert(list, item)
        end
    end
    table.sort(list,
        function(l, r)
            if l.ShopOrder == r.ShopOrder then
                return l.id < r.id
            else
                return l.ShopOrder < r.ShopOrder
            end
        end)
    return list
end

function ReturnActivityProxy:GetInviteShopList()
    local list = {}
    local exchangeList = self:GetInviteExchangeList()
    for i = 1, #exchangeList do
        local cfg = {}
        TableUtility.TableShallowCopy(cfg, exchangeList[i])
        cfg.isInviteExchange = true
        list[#list + 1] = cfg
    end
    local paidList = self:GetInvitePaidShopList()
    for i = 1, #paidList do
        list[#list + 1] = paidList[i]
    end
    return list
end
