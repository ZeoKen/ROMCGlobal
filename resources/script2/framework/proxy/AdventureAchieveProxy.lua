-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/AdventureAchieveProxy.txt

AdventureAchieveProxy = class("AdventureAchieveProxy", pm.Proxy)
AdventureAchieveProxy.Instance = nil
AdventureAchieveProxy.NAME = "AdventureAchieveProxy"
autoImport("AdventureAchieveData")
autoImport("AdventureAchieveBagData")
AdventureAchieveProxy.Instance = nil
AdventureAchieveProxy.InitBag = {
    AchieveCmd_pb.EACHIEVETYPE_USER, AchieveCmd_pb.EACHIEVETYPE_SOCIAL,
    AchieveCmd_pb.EACHIEVETYPE_ADVENTURE, AchieveCmd_pb.EACHIEVETYPE_BATTLE,
    AchieveCmd_pb.EACHIEVETYPE_ACTIVITY, AchieveCmd_pb.EACHIEVETYPE_OTHER,
    AchieveCmd_pb.EACHIEVETYPE_DRAMA
}
AdventureAchieveProxy.HomeCategoryId = 1000000
local tempArrayData = {}

function AdventureAchieveProxy:ctor(proxyName, data)
    self.proxyName = proxyName or AdventureAchieveProxy.NAME
    if AdventureAchieveProxy.Instance == nil then
        AdventureAchieveProxy.Instance = self
    end
    self.categoryDatas = {}
    self.reverseDatas = {}
    self:initAchieveData()
    self.bagMap = {}
    for k, v in pairs(AdventureAchieveProxy.InitBag) do
        local bagData = AdventureAchieveBagData.new(nil, v)
        self.bagMap[v] = bagData
    end
    self.advanceClasses = {}
    self.currentCgPfNum = 5
    self:addAchieveToBag()
    self:initChangePfData()
end

function AdventureAchieveProxy:addAchieveToBag()
    for k, v in pairs(self.categoryDatas) do
        if v.childs then
            local bagData = self.bagMap[k]
            if bagData then
                for k1, v1 in pairs(v.childs) do
                    for i = 1, #v1.types do
                        local single = v1.types[i]
                        local data = { id = single.id }
                        local item = AdventureAchieveData.new(data)
                        if item.staticData then
                            bagData:AddItem(item)
                        end
                    end
                end
            end
        end
    end
end

function AdventureAchieveProxy:initChangePfData()
    for key, value in pairs(Table_Class) do
        local advanceClasses = value.AdvanceClass
        if advanceClasses then
            for j = 1, #advanceClasses do
                local single = advanceClasses[j]
                self.advanceClasses[single] = value
            end
        end
    end
end

function AdventureAchieveProxy:getCategoryRedtip(id)
    local category = self.categoryDatas[id]
    if not category or not category.childs then
        return
    end
    local list = {}
    for k, v in pairs(category.childs) do
        if v.staticData.RedTip then
            list[#list + 1] = v.staticData.RedTip
        end
    end
    return list
end

function AdventureAchieveProxy:initAchieveData()
    self.categoryDatas[AdventureAchieveProxy.HomeCategoryId] = {
        staticData = Table_Achievement[AdventureAchieveProxy.HomeCategoryId]
    }
    for k, v in pairs(Table_Achievement) do
        if v.Tier == 3 then
            local subData = Table_Achievement[v.SubGroup]
            if subData and subData.SubGroup then
                local uperData = Table_Achievement[subData.SubGroup]
                if uperData then
                    local categorys = self.categoryDatas[uperData.id] or { staticData = uperData }
                    local childs = categorys.childs or {}
                    local child = childs[v.SubGroup] or { staticData = subData }
                    local types = child.types or {}
                    table.insert(types, v)
                    child.types = types
                    childs[v.SubGroup] = child
                    categorys.childs = childs
                    self.categoryDatas[uperData.id] = categorys
                    self.reverseDatas[k] = { subData, uperData }
                end
            end
        end
    end
end

function AdventureAchieveProxy:getTopCategoryIdByAchiveId(id)
    if self.reverseDatas[id] then
        local data = self.reverseDatas[id]
        return data[2].id
    else
        return
    end
end

function AdventureAchieveProxy:QueryAchieveDataAchCmd(data)
    local type = data.type
    local bagData = self.bagMap[type]
    if bagData then
        bagData:UpdateItems(data)
        self:CheckRedTips(bagData)
    end
end

function AdventureAchieveProxy:CheckRedTips(bagData)
    for k1, v1 in pairs(bagData.tabs) do
        local tbs = v1:GetItems()
        local addRedTip = false
        local RedTip = v1.tab.RedTip
        if RedTip then
            for i = 1, #tbs do
                local single = tbs[i]
                if single:canGetReward() then
                    addRedTip = true
                    break
                end
            end
            if addRedTip then
                RedTipProxy.Instance:UpdateRedTip(RedTip)
            else
                RedTipProxy.Instance:RemoveWholeTip(RedTip)
            end
        end
    end
end

function AdventureAchieveProxy:getCanGetRewardNum(list)
    local num = 0
    local items, single = nil
    for _, bagData in pairs(self.bagMap) do
        for _, v in pairs(bagData.tabs) do
            items = v:GetItems()
            for i = 1, #items do
                single = items[i]
                if single:canGetReward() then
                    num = num + 1
                    if list then
                        table.insert(list, single)
                    end
                end
            end
        end
    end
    return num
end

function AdventureAchieveProxy:QueryUserResumeAchCmd(data)
    local userResume = data.data
    self.createtime = userResume.createtime
    self.logintime = userResume.logintime
    self.bepro_1_time = userResume.bepro_1_time
    self.bepro_2_time = userResume.bepro_2_time
    self.bepro_3_time = userResume.bepro_3_time
    self.bepro_4_time = userResume.bepro_4_time
    self.bepro_5_time = userResume.bepro_5_time
    self.walk_distance = userResume.walk_distance
    self.max_team = userResume.max_teams
    self.max_hand = userResume.max_hands
    self.max_wheel = userResume.max_wheels
    self.max_chat = userResume.max_chats
    self.max_music = userResume.max_music
    self.max_save = userResume.max_save
    self.max_besave = userResume.max_besave
end

function AdventureAchieveProxy:GetLastTenAchieveDatas()
    local items = {}
    for k, v in pairs(self.bagMap) do
        local tbs = v:GetItems()
        for i = 1, #tbs do
            if tbs[i]:getCompleteString() then
                items[#items + 1] = tbs[i]
            end
        end
    end
    table.sort(items,
        function(l, r)
            if l.finishtime == r.finishtime then
                return l.id < r.id
            end
            if l.finishtime == nil then
                return false
            end
            if r.finishtime == nil then
                return true
            end
            return l.finishtime > r.finishtime
        end)
    return items
end

function AdventureAchieveProxy:getTabsByCategory(categoryId)
    return self.categoryDatas[categoryId]
end

function AdventureAchieveProxy:getTotalAchieveProgress()
    local unlock = 0
    local total = 0
    for k, v in pairs(AdventureAchieveProxy.InitBag) do
        local unlock1, total1 = self:getAchieveAndTotalNum(v)
        unlock = unlock + unlock1
        total = total + total1
    end
    return unlock, total
end

function AdventureAchieveProxy:getAchieveAndTotalNum(categoryId, SubGroup)
    local unlock = 0
    local total = 0
    local bagData = self.bagMap[categoryId]
    if not bagData then
        return unlock, total
    end
    local items = bagData:GetItems(SubGroup)
    if not items or #items == 0 then
        return unlock, total
    end
    total = #items
    for i = 1, #items do
        local single = items[i]
        if single:getCompleteString() then
            unlock = unlock + 1
        end
    end
    return unlock, total
end

function AdventureAchieveProxy:getAllUnlockedAchieve()
    local items = {}
    local ids = {}
    for k, v in pairs(self.bagMap) do
        local tbs = v:GetItems()
        for i = 1, #tbs do
            if not tbs[i]:canGetReward() and tbs[i]:getCompleteString() then
                table.insert(ids, tbs[i].id)
            end
        end
    end
    return ids
end

function AdventureAchieveProxy:getAllUnlockedAchieveProp()
    local achieveIds = self:getAllUnlockedAchieve()
    local achieveAttrMap = {}
    if not achieveIds or not (0 < #achieveIds) then
        return achieveAttrMap
    end
    for i = 1, #achieveIds do
        local achieveConfig = Table_Achievement[ achieveIds[i] ]
        local baseProp = achieveConfig and achieveConfig.RewardAttr
        if baseProp ~= _EmptyTable then
            for k, v in pairs(baseProp) do
                if achieveAttrMap[k] then
                    achieveAttrMap[k] = achieveAttrMap[k] + v
                else
                    achieveAttrMap[k] = v
                end
            end
        end
    end
    return achieveAttrMap
end

function AdventureAchieveProxy:IsAchievementUnlocked(id)
    local type = self:getTopCategoryIdByAchiveId(id)
    local bagData = self.bagMap[type]
    if not bagData then
        return false
    end
    local item = bagData:GetItemByStaticID(id)
    return item ~= nil and item:getCompleteString() ~= nil
end

function AdventureAchieveProxy:GetMvpLimitIncrease()
    local cfg = GameConfig.MvpLimit and GameConfig.MvpLimit.MvpLimitIncreaseAchievements
    if not cfg then
        return 0
    end
    local count = 0
    for i = 1, #cfg do
        if self:IsAchievementUnlocked(cfg[i]) then
            count = count + 1
        end
    end
    return count
end

function AdventureAchieveProxy:GetMiniLimitIncrease()
    local cfg = GameConfig.MvpLimit and GameConfig.MvpLimit.MiniLimitIncreaseAchievements
    if not cfg then
        return 0
    end
    local count = 0
    for i = 1, #cfg do
        if self:IsAchievementUnlocked(cfg[i]) then
            count = count + 1
        end
    end
    return count
end
