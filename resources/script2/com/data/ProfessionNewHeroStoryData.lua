-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ProfessionNewHeroStoryData.txt

ProfessionNewHeroStoryData = class("ProfessionNewHeroStoryData")

function ProfessionNewHeroStoryData:ctor(serverData)
    local staticData = Table_HeroStoryQuest[serverData.id]
    self:SetStaticData(staticData)
    self:SetServerData(serverData)
end

function ProfessionNewHeroStoryData:SetStaticData(staticData)
    self.id = staticData.id
    self.staticData = staticData
end

function ProfessionNewHeroStoryData:SetServerData(serverData)
    if not serverData or serverData.id ~= self.id then
        return
    end
    if not self.serverData then
        self.serverData = {}
    end
    self.serverData.state = serverData.queststate
    do
        local reward = serverData.reward
        if not reward or not (0 < #reward) then
            return
        end
        if self.rewards then
            TableUtility.ArrayClear(self.rewards)
        else
            self.rewards = {}
        end
        for i = 1, #reward do
            local questid = reward[i].questid
            local onceRewardMap = QuestProxy.Instance:GetOnceRewardByQuestID(questid)
            local pairReward = reward[i].reward
            for j = 1, #pairReward do
                if pairReward[j].origin_reward and pairReward[j].origin_reward ~= 0 then
                    table.insert(self.rewards, pairReward[j].replace_reward)
                    if not onceRewardMap or not onceRewardMap[pairReward[j].origin_reward] then
                        table.insert(self.rewards, pairReward[j].origin_reward)
                    else
                        table.insert(self.rewards, onceRewardMap[pairReward[j].origin_reward])
                    end
                end
            end
        end
    end
end

function ProfessionNewHeroStoryData:IsLocked()
    local serverData = self.serverData
    if not serverData then
        return serverData
    end
    return self.serverData.state == SceneUser3_pb.HEROSTORY_QUEST_STATE_UNLOCK
end

function ProfessionNewHeroStoryData:IsWaitUnlock()
    local serverData = self.serverData
    if not serverData then
        return serverData
    end
    return self.serverData.state == SceneUser3_pb.HEROSTORY_QUEST_STATE_UNACCEPT
end

function ProfessionNewHeroStoryData:IsInProgress()
    local serverData = self.serverData
    if not serverData then
        return serverData
    end
    return self.serverData.state == SceneUser3_pb.HEROSTORY_QUEST_STATE_INPROCESS
end

function ProfessionNewHeroStoryData:IsCompleted()
    local serverData = self.serverData
    if not serverData then
        return serverData
    end
    return self.serverData.state == SceneUser3_pb.HEROSTORY_QUEST_STATE_COMPLETE
end

function ProfessionNewHeroStoryData:IsRewarded()
    local serverData = self.serverData
    if not serverData then
        return serverData
    end
    return self.serverData.state == SceneUser3_pb.HEROSTORY_QUEST_STATE_REWARD
end

function ProfessionNewHeroStoryData:UnlockByServer()
    if self:IsWaitUnlock() then
        self.serverData.state = SceneUser3_pb.HEROSTORY_QUEST_STATE_INPROCESS
    end
end

function ProfessionNewHeroStoryData:GetTitlePrefix()
    return self.staticData and self.staticData.StoryNamePrefix or ""
end

function ProfessionNewHeroStoryData:GetTitle()
    return self.staticData and self.staticData.StoryName or ""
end

function ProfessionNewHeroStoryData:GetDesc()
    return self.staticData and self.staticData.StoryContent or ""
end

function ProfessionNewHeroStoryData:GetUnlockDesc()
    return self.staticData and self.staticData.UnlockDesc or ""
end

function ProfessionNewHeroStoryData:GetQuestData()
    local firstQuestId = self.staticData and self.staticData.FirstQuestID
    if firstQuestId then
        return QuestProxy.Instance:getSameQuestID(firstQuestId)
    else
        return
    end
end

function ProfessionNewHeroStoryData:GetTaskDesc()
    local questData = self:GetQuestData()
    if questData then
        return questData:parseTranceInfo()
    else
        return ""
    end
end

function ProfessionNewHeroStoryData:GetReward()
    local staticData = self.staticData
    if not staticData then
        return staticData
    end
    return self.staticData.Reward and self.staticData.Reward[1]
end

function ProfessionNewHeroStoryData:GetRewardItemId()
    local reward = self:GetReward()
    return reward and reward[1]
end

function ProfessionNewHeroStoryData:GetRewardItemIcon()
    local itemId = self:GetRewardItemId()
    if not itemId then
        return
    end
    local itemConfig = Table_Item[itemId]
    return itemConfig and itemConfig.Icon
end

function ProfessionNewHeroStoryData:GetRewardItemNum()
    local reward = self:GetReward()
    return reward and reward[2]
end

function ProfessionNewHeroStoryData:OnRewarded()
    if self:IsCompleted() then
        self.serverData.state = SceneUser3_pb.HEROSTORY_QUEST_STATE_REWARD
    end
end

function ProfessionNewHeroStoryData:GetReplacedRewards()
    return self.rewards
end
