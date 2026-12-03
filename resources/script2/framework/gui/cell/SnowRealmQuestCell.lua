-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SnowRealmQuestCell.txt

autoImport("AbyssQuestCell")
SnowRealmQuestCell = class("SnowRealmQuestCell", AbyssQuestCell)

function SnowRealmQuestCell:SetReward(data)
    local conf = Table_SnowRealmDailyQuest[data.id]
    if not conf then
        return
    end
    do
        local reward = conf.Reward
        local items = ItemUtil.GetRewardItemIdsByTeamId(reward and reward[1])
        if not items then
            return
        end
        local itemId = items[1] and items[1].id
        IconManager:SetItemIconById(itemId, self.rewardIcon)
        local itemConf = Table_Item[itemId]
        self.rewardLabel.text = itemConf and itemConf.NameZh or ""
    end
end

function SnowRealmQuestCell:SetUnlockTip(data)
    if not (data.crownLv < data.myCrownLv) or not (data.unlockLv <= data.myCrownLv) then
        self.unlockTip.text = string.format(ZhString.SnowRealm_QuestUnlockTip, data.unlockLv)
        self.lock:SetActive(true)
    else
        self.unlockTip.text = ZhString.Abyss_QuestUnlocked
        self.lock:SetActive(false)
    end
end
