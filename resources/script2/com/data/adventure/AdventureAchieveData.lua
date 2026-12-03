-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Adventure/AdventureAchieveData.txt

AdventureAchieveData = class("AdventureAchieveData")

function AdventureAchieveData:ctor(serverData)
    self:updateServerData(serverData)
    self:initStaticData()
end

function AdventureAchieveData:updateServerData(serverData)
    self.id = serverData.id
    self.finishtime = serverData.finishtime
    self.process = serverData.process
    self.reward_get = serverData.reward_get
    self.resetTime = serverData.resettime
    self:updateQuests(serverData)
    self:initCompleteString()
end

function AdventureAchieveData:updateQuests(serverData)
    local quests = serverData.quests
    if not quests or not (0 < #quests) then
        return
    end
    self.questDatas = {}
    for i = 1, #quests do
        local single = quests[i]
        local id = single.id
        local name = single.name
        local data = { id = id, name = name }
        local pre = single.pre
        if pre and 0 < #pre then
            local pres = {}
            for j = 1, #pre do
                pres[#pres + 1] = { id = pre[j].id, name = pre[j].name }
            end
            data.pre = pres
        end
        self.questDatas[#self.questDatas + 1] = data
    end
end

function AdventureAchieveData:initStaticData()
    self.staticData = Table_Achievement[self.id]
end

function AdventureAchieveData:initCompleteString()
    if not self.finishtime or not (0 < self.finishtime) then
        self.dateStr = nil
    else
        self.dateStr = os.date("%Y.%m.%d", self.finishtime)
    end
end

function AdventureAchieveData:getCompleteString()
    return self.dateStr
end

function AdventureAchieveData:getProcess()
    return self.process or 0
end

function AdventureAchieveData:canGetReward()
    if self.dateStr then
        return not self.reward_get
    else
        return false
    end
end

function AdventureAchieveData:setSelected(bRet)
    self.isSelected = bRet
end

function AdventureAchieveData:getSelected()
    return self.isSelected
end

function AdventureAchieveData:getResetTime()
    if not self.resetTime or self.resetTime == 0 then
        return
    end
    local curTime = ServerTime.CurServerTime() / 1000
    if self.resetTime < curTime then
        return ZhString.AdventureAchievePage_IsExpired
    end
    local leftTime = self.resetTime - curTime
    local day, hour, min, sec = ClientTimeUtil.FormatTimeBySec(leftTime)
    if 0 < day then
        return string.format(ZhString.AdventureAchievePage_LeftTime_Day, day)
    else
        return string.format(ZhString.AdventureAchievePage_LeftTime_Hour, hour)
    end
end
