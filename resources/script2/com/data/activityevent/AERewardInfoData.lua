-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AERewardInfoData.txt

AERewardInfoData = class("AERewardInfoData")

function AERewardInfoData:ctor(data, begintime, endtime)
    self:SetData(data)
    self:SetTime(begintime, endtime)
end

function AERewardInfoData:SetData(data)
    if data == nil then
        return
    end
    self.mode = data.mode
    self.multiple = data.multiplereward.multiple
    self.multipleDaylimit = data.multiplereward.daylimit
    self.multipleAcclimit = data.multiplereward.acclimit
    self.extratimes = data.extratimes
    do
        local extraRewards = data.extrareward
        local rewards = extraRewards and extraRewards.rewards
        local rewardList = {}
        if not rewards or not (0 < #rewards) then
            self.extraRewards = rewardList
            self.extraDayLimit = extraRewards.daylimit
            self.extraAccLimit = extraRewards.acclimit
            self.extraFinishCnt = extraRewards.finishcount
            return
        end
        for i = 1, #rewards do
            local reward = { id = rewards[i].id, count = rewards[i].count }
            table.insert(rewardList, reward)
        end
        self.extraRewards = rewardList
        self.extraDayLimit = extraRewards.daylimit
        self.extraAccLimit = extraRewards.acclimit
        self.extraFinishCnt = extraRewards.finishcount
    end
end

function AERewardInfoData:SetTime(begintime, endtime)
    self.beginTime = begintime
    self.endTime = endtime
end

function AERewardInfoData:IsInActivity()
    if self.beginTime == nil or self.endTime == nil then
        return true
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.beginTime <= server and server <= self.endTime
end

function AERewardInfoData:CheckMultipleReward()
    local _ActivityEventProxy = ActivityEventProxy.Instance
    local userData = _ActivityEventProxy:GetUserDataByType(self.mode)
    local multipledaycount = userData and userData:GetMultipleDayCount() or 0
    if self.multipleDaylimit ~= 0 and self.multipleDaylimit <= multipledaycount then
        return false
    end
    if not self.multipleAcclimit then
        return true
    end
    local multipleacclimitcharid = userData and userData:GetMultipleAcclimitCharid() or 0
    return multipleacclimitcharid == 0 or multipleacclimitcharid == Game.Myself.data.id
end

function AERewardInfoData:GetMultiple()
    if self:CheckMultipleReward() then
        return self.multiple
    else
        return 0
    end
end

function AERewardInfoData:GetExtraTimes()
    return self.extratimes
end

function AERewardInfoData:CheckExtraRewardValid()
    local _ActivityEventProxy = ActivityEventProxy.Instance
    local userData = _ActivityEventProxy:GetUserDataByType(self.mode)
    local limitCharid = userData and userData:GetAccLimitCharID()
    if limitCharid and limitCharid ~= 0 and limitCharid ~= Game.Myself.data.id then
        return false
    end
    local extradaycount = userData and userData:GetExtraDayCount() or 0
    return not self.extraDayLimit
        or self.extraDayLimit == 0
        or not (self.extraDayLimit <= extradaycount)
end

function AERewardInfoData:GetExtraRewardCount()
    local _ActivityEventProxy = ActivityEventProxy.Instance
    local userData = _ActivityEventProxy:GetUserDataByType(self.mode)
    local extradaycount = userData and userData:GetExtraDayCount() or 0
    local daylimit = self.extraDayLimit
    local acclimit = self.extraAccLimit
    return extradaycount, daylimit, acclimit
end

function AERewardInfoData:GetExtraRewards()
    return self.extraRewards
end
