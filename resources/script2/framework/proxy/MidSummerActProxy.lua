-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/MidSummerActProxy.txt

autoImport("GlobalActivityProxy")
MidSummerActProxy = class("MidSummerActProxy", GlobalActivityProxy)
MidSummerActProxy.NAME = "MidSummerActProxy"
MidSummerActProxy.Config = GameConfig.FavoriteActivity
MidSummerActProxy.PeriodInteractTimesType = SceneItem_pb.EFAVORITEDESIRE_TYPE_CLICK_TIMES
MidSummerActProxy.RelationshipType = SceneItem_pb.EFAVORITEDESIRE_TYPE_DESIRE_TIMES
local tbl = {}
local bagIns = nil

function MidSummerActProxy:InitStaticData()
    if self.desireSDataMap then
        return
    end
    self.desireSDataMap = {}
    local gActMap = nil
    for _, d in pairs(Table_FavoriteDesire) do
        local desireSDataMap = self.desireSDataMap[d.GlobalActivityID]
        gActMap = desireSDataMap or {}
        gActMap[d.id] = d
        self.desireSDataMap[d.GlobalActivityID] = gActMap
    end
end

function MidSummerActProxy:GetStaticData(id, desireId)
    self:InitStaticData()
    local desireSData = id and self.desireSDataMap[id] or _EmptyTable
    if not desireId then
        return desireSData
    end
    return desireSData[desireId] or _EmptyTable
end

local function staticDataBasicSortFunc(l, r)
    return l.id < r.id
end

function MidSummerActProxy:GetStaticDatasByPredicate(id, sortFunc, predicate, ...)
    local tbl2 = self:GetStaticData(id)
    local hasComplete = false
    TableUtility.TableClear(tbl)
    for _, data in pairs(tbl2) do
        if not predicate or predicate(data, ...) then
            TableUtility.ArrayPushBack(tbl, data)
            if self:CheckDesireComplete(id, data.id) then
                hasComplete = true
            end
        end
    end
    table.sort(tbl, staticDataBasicSortFunc)
    local count = 0
    for i = 1, #tbl do
        count = count + 1
        tbl[i].__displayIndex = count
    end
    if sortFunc then
        table.sort(tbl, sortFunc)
    end
    return tbl, hasComplete
end

local function staticDataSortFunc(l, r)
    local ins = MidSummerActProxy.Instance
    if not ins.showingActId then
        return staticDataBasicSortFunc(l, r)
    end
    local l1 = ins:CheckDesireComplete(ins.showingActId, l.id) and 1 or 0
    local r1 = ins:CheckDesireComplete(ins.showingActId, r.id) and 1 or 0
    if l1 == r1 then
        local l2 = ins:CheckDesireReceived(ins.showingActId, l.id) and 1 or 0
        local r2 = ins:CheckDesireReceived(ins.showingActId, r.id) and 1 or 0
        if l2 == r2 then
            return staticDataBasicSortFunc(l, r)
        end
        return l2 < r2
    else
        return r1 < l1
    end
end

function MidSummerActProxy:GetDesireStaticDatas(id)
    return self:GetStaticDatasByPredicate(id, staticDataSortFunc,
        function(data)
            return data.Type ~= MidSummerActProxy.RelationshipType
        end)
end

function MidSummerActProxy:GetRelationshipStaticDatas(id)
    return self:GetStaticDatasByPredicate(id, staticDataSortFunc,
        function(data)
            return data.Type == MidSummerActProxy.RelationshipType
        end)
end

function MidSummerActProxy:GetDesireData(id)
    if not id then
        id = self.showingActId
    end
    return self.desireDataMap and id and self.desireDataMap[id] or _EmptyTable
end

function MidSummerActProxy:GetCurrentRelationLevelAndConfig(id)
    if not id then
        id = self.showingActId
    end
    local sData = self:GetStaticData(id)
    if not next(sData) then
        return 0, nil
    end
    local list = ReusableTable.CreateArray()
    local cfg, desireId = self:GetRelationConfig(id)
    for lv, lData in pairs(cfg) do
        desireId = lData[1]
        if desireId == 0 or self:CheckDesireReceived(id, desireId) then
            TableUtility.ArrayPushBack(list, lv)
        end
    end
    table.sort(list)
    local rslt = list[#list]
    ReusableTable.DestroyAndClearArray(list)
    return rslt, cfg[rslt]
end

function MidSummerActProxy:GetRelationConfig(id, level)
    local cfg = id and self.Config[id]
    if cfg then
        cfg = cfg.RelationLevel
    end
    if not level then
        return cfg
    end
    return cfg and cfg[level]
end

function MidSummerActProxy:RecvDesire(id, data)
    if not self:CheckActivityId(id) then
        LogUtility.WarningFormat("Received wrong activity id = {0}!!!", id)
        return
    end
    self.desireDataMap = self.desireDataMap or {}
    if not id then
        id = data.activityid
    end
    local localData = self.desireDataMap[id] or {}
    localData.id = id
    localData.level = data.level or 0
    localData.exp = data.exp or 0
    localData.favorite = data.favorite_item
    localData.isFavoriteShow = data.show_favorite
    localData.interactTimes = data.interact_times
    localData.interacted = data.has_interact
    local map = localData.gotRewardMap or {}
    for i = 1, #data.rewardids do
        map[ data.rewardids[i] ] = true
    end
    localData.gotRewardMap = map
    map = localData.desireCountMap or {}
    for i = 1, #data.desires do
        map[data.desires[i].type] = data.desires[i].count
    end
    localData.desireCountMap = map
    self.desireDataMap[id] = localData
end

function MidSummerActProxy:OnRemoveActivity(id)
    if self.desireDataMap then
        self.desireDataMap[id] = nil
    end
end

local function checkReceived(desireData, staticData)
    return desireData.gotRewardMap[staticData.id] or false
end

function MidSummerActProxy:CheckDesireReceived(id, desireId)
    return self:CheckDesireByPredicate(id, desireId, checkReceived)
end

local function checkComplete(desireData, staticData)
    if checkReceived(desireData, staticData) then
        return false
    end
    local count = desireData.desireCountMap[staticData.Type] or 0
    return staticData.Count <= count
end

function MidSummerActProxy:CheckDesireComplete(id, desireId)
    return self:CheckDesireByPredicate(id, desireId, checkComplete)
end

local function checkUnlock(desireData, staticData)
    if checkReceived(desireData, staticData) or checkComplete(desireData, staticData) then
        return true
    end
    local level = desireData.level
    return (staticData.HeartNum or 0) <= level
end

function MidSummerActProxy:CheckDesireUnlock(id, desireId)
    return self:CheckDesireByPredicate(id, desireId, checkUnlock)
end

function MidSummerActProxy:CheckDesireByPredicate(id, desireId, predicate, ...)
    if not id then
        return false
    end
    local desireData = self:GetDesireData(id)
    if not next(desireData) or not desireId then
        return false
    end
    local staticData = self:GetStaticData(id, desireId)
    if next(staticData) then
        return predicate(desireData, staticData, ...)
    else
        return false
    end
end

function MidSummerActProxy:CheckCanGainFavorability(id)
    local rslt = false
    self:_TryActionByActId(id,
        function(actId, self)
            local times = self:GetDesireData(actId).interactTimes or 0
            rslt = times < self.Config[actId].TapMax
        end,
        self)
    return rslt
end

local function addGift(items, sId, count)
    if count and count < 1 then
        return
    end
    local sitem = NetConfig.PBC and {} or SceneItem_pb.SItem()
    sitem.id, sitem.count = sId, count or 1
    table.insert(items, sitem)
end

function MidSummerActProxy:GiveOneGift(gift, id)
    self:_TryActionByActId(id,
        function(actId, giftId, self)
            local level = self:GetDesireData(actId).level
            if level and self.Config[actId].HeartMax <= level then
                MsgManager.ShowMsgByIDTable(42003)
            end
            if not bagIns then
                bagIns = BagProxy.Instance
            end
            local itemNum = bagIns:GetItemNumByStaticID(giftId,
                GameConfig.PackageMaterialCheck.favorite_pack)
            if 0 < itemNum then
                local items = ReusableTable.CreateArray()
                addGift(items, giftId)
                ServiceItemProxy.Instance:CallFavoriteGiveItemCmd(actId, items, false)
                ReusableTable.DestroyAndClearArray(items)
            else
                MsgManager.ShowMsgByIDTable(25418, Table_Item[giftId].NameZh)
            end
        end,
        gift, self)
end

function MidSummerActProxy:GiveAllGift(id)
    self:_TryActionByActId(id,
        function(actId, self)
            local level = self:GetDesireData(actId).level
            if level and self.Config[actId].HeartMax <= level then
                MsgManager.ShowMsgByIDTable(42003)
            end
            local reusable, itemNum = ReusableTable.CreateArray()
            if not bagIns then
                bagIns = BagProxy.Instance
            end
            for sId, _ in pairs(self.Config[actId].GiftItem) do
                itemNum = bagIns:GetItemNumByStaticID(sId,
                    GameConfig.PackageMaterialCheck.favorite_pack)
                if 0 < itemNum then
                    addGift(reusable, sId, itemNum)
                end
            end
            ServiceItemProxy.Instance:CallFavoriteGiveItemCmd(actId, reusable, true)
            ReusableTable.DestroyAndClearArray(reusable)
        end,
        self)
end

local function getRewardAction(actId, rewardId)
    ServiceItemProxy.Instance:CallFavoriteRewardItemCmd(actId, rewardId)
end

function MidSummerActProxy:GetReward(reward, id)
    self:_TryActionByActId(id, getRewardAction, reward)
end

local tbl2 = {}
local period = 60

function MidSummerActProxy:Interact(id)
    self:_TryActionByActId(id,
        function(actId, self)
            if self:CheckCanGainFavorability(actId) then
                ServiceItemProxy.Instance:CallFavoriteInteractItemCmd(actId)
            end
            local PeriodInteract = MidSummerActProxy.PeriodInteract(actId)
            local PeriodInteractTimesType = MidSummerActProxy.PeriodInteractTimesType
            local dData = self:GetDesireData(actId)
            local record = dData.desireCountMap and dData.desireCountMap[PeriodInteractTimesType]
                or 0
            redlog("NowCount", PeriodInteract, "Record", record)
            if record < PeriodInteract then
                ServiceItemProxy.Instance:CallFavoriteDesireConditionItemCmd(actId, PeriodInteract,
                    PeriodInteractTimesType)
            end
        end,
        self)
end

local function queryAction(actId)
    ServiceItemProxy.Instance:CallFavoriteQueryItemCmd(actId)
end

function MidSummerActProxy:Query(id)
    self:_TryActionByActId(id, queryAction)
end

function MidSummerActProxy.PeriodInteract(id)
    if not id then
        return
    end
    local q = tbl2[id] or LuaQueue.new()
    local nowTime = math.floor(ServerTime.CurClientTime() / 1000)
    redlog("ClickNowTime", nowTime)
    TableUtil.Print(q.container)
    q:Push(nowTime)
    while nowTime - q:Peek() >= period do
        q:Pop()
        redlog("Popped")
        TableUtil.Print(q.container)
    end
    tbl2[id] = q
    return q:Count()
end
