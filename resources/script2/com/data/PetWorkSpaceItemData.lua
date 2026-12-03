-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PetWorkSpaceItemData.txt

autoImport("PetEggInfo")
PetWorkSpaceItemData = class("PetWorkSpaceItemData")
local num = 700108
local CONST_GIFT_NUM = 1
local MONTHCARD = 3
local ACTIVITY_SPACE = GameConfig.PetWorkSpace.activity_space

function PetWorkSpaceItemData:ctor(id)
    self.id = id
    self.staticData = Table_Pet_WorkSpace[id]
    self.petEggs = {}
    self.startTime = 0
    self:InitRewardArray()
end

function PetWorkSpaceItemData:SetServiceData(data)
    self.unlock = data.unlock
    self.state = data.state
    self.playtime_count = data.playtime_count or 0
    self.startTime = data.starttime
    self.lastRewardTime = data.lastrewardtime or 0
    self.curCounts = {}
    local serverCounts = data.counts
    if serverCounts then
        for i = 1, #serverCounts do
            self.curCounts[i] = serverCounts[i]
        end
    end
    self.lastCounts = {}
    for i = 1, #data.last_counts do
        self.lastCounts[#self.lastCounts + 1] = data.last_counts[i]
    end
    local serviceEggs = data.datas
    if not serviceEggs then
        return
    end
    for i = 1, #serviceEggs do
        local itemInfo = serviceEggs[i].base
        if itemInfo and itemInfo.guid and "" ~= itemInfo.guid then
            local item = ItemData.new(itemInfo.guid, itemInfo.id)
            local PetInfo = PetEggInfo.new(item.staticData)
            PetInfo:Server_SetData(serviceEggs[i].egg)
            PetInfo.guid = itemInfo.guid
            self.petEggs[#self.petEggs + 1] = PetInfo
        end
    end
end

function PetWorkSpaceItemData:UpdatePlaytimeCount(var)
    if var then
        self.playtime_count = var
        return
    else
        return
    end
end

function PetWorkSpaceItemData:IsOpen()
    return self.unlock ~= nil
end

function PetWorkSpaceItemData:IsUnlock()
    return self.unlock == true
end

function PetWorkSpaceItemData:GetSinglePetByIndex(index)
    return self.petEggs[index]
end

function PetWorkSpaceItemData:GetPetNameByIndex(index)
    local petEgg = self:GetSinglePetByIndex(index)
    if petEgg then
        return petEgg.name
    else
        return ""
    end
end

function PetWorkSpaceItemData:GetPetIDByIndex(index)
    local petEgg = self:GetSinglePetByIndex(index)
    if petEgg then
        return petEgg:GetPartsId()
    else
        return 0
    end
end

function PetWorkSpaceItemData:GetPetEquips(index)
    local petEgg = self:GetSinglePetByIndex(index)
    if not petEgg or not petEgg.equips then
        return nil
    else
        return petEgg.equips
    end
end

local function IsRandomReward(teamId)
    local team_cfg = ItemUtil.GetRewardItemIdsByTeamId(teamId)
    if not team_cfg then
        return false
    end
    for k, v in pairs(team_cfg) do
        if v.type == 2 then
            return true
        end
    end
    return false
end

function PetWorkSpaceItemData:SetActiveForbiddenFlag(var)
    self.activeForbiddenFlag = var
end

function PetWorkSpaceItemData:IsWorking()
    if not self.state then
        return false
    end
    return self.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_WORKING
end

function PetWorkSpaceItemData:IsResting()
    if not self.state then
        return
    end
    return self.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_REST
end

function PetWorkSpaceItemData:Unused()
    if not self.state then
        return false
    end
    return self.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_UNUSED
end

local MONTHCARDID = 3

function PetWorkSpaceItemData:GetMultiCount(pet)
    local min_multi = self:GetDuringMinuteMulti()
    local fre = self:GetFrequency(pet)
    if 0 == min_multi then
        return 0
    end
    if fre <= 0 then
        return 0
    end
    local endTime = self:GetEndTime()
    local lastCounts = self.lastCounts and 0 < #self.lastCounts and self.lastCounts[1] or 0
    local count = PetFun.calcPetWorkRewardCount(self.startTime, endTime, fre,
        self.staticData.Max_reward, lastCounts)
    local maxReward = PetFun.calcPetWorkMaxReward(self.startTime, endTime,
        self.staticData.Max_reward)
    local curCount = self.curCounts and 0 < #self.curCounts and self.curCounts[1] or 0
    if "number" == type(curCount) then
        count = math.min(count, maxReward) - curCount
        return math.floor(count)
    else
        return 0
    end
end

local cfgLimit = GameConfig.PetWorkSpace.pet_work_continue_day

function PetWorkSpaceItemData:GetEndTime()
    local curServerTime = ServerTime.CurServerTime() / 1000
    local endTime = self.startTime + cfgLimit * 86400
    local monthCardExpireTime = PetWorkSpaceProxy.Instance:GetCardExpireTime()
    if self.id == MONTHCARDID then
        if monthCardExpireTime then
            endTime = math.min(endTime, curServerTime)
            endTime = math.min(endTime, monthCardExpireTime)
        end
    else
        endTime = math.min(endTime, curServerTime)
    end
    return endTime
end

function PetWorkSpaceItemData:GetDuringTime()
    if not self.startTime or 0 == self.startTime then
        return 0
    end
    if not self.lastRewardTime or 0 == self.lastRewardTime then
        return 0
    end
    local curTime = ServerTime.CurServerTime() / 1000
    if curTime < self.lastRewardTime then
        helplog("异常,服务器时间被改了 上一次领奖时间 ", self.lastRewardTime, "当前服务器时间: ",
            curTime)
        return 0
    end
    local expireTime = PetWorkSpaceProxy:GetCardExpireTime()
    if self.id ~= MONTHCARD
        or not expireTime
        or not (expireTime < curTime)
        or not (self.lastRewardTime < expireTime) then
        return curTime - self.startTime
    else
        return expireTime - self.lastRewardTime
    end
end

function PetWorkSpaceItemData:GetDuringMinuteMulti()
    local duringTime = self:GetDuringTime()
    if 0 == duringTime then
        return 0
    else
        return ClientTimeUtil.GetFormatSecTimeStr(duringTime)
    end
end

function PetWorkSpaceItemData:IsOverCfgTime()
    local time = self:GetDuringTime()
    local isOver = ClientTimeUtil.FormatTimeBySec(time)
        >= GameConfig.PetWorkSpace.pet_work_continue_day
    if isOver then

    end
    return isOver
end

function PetWorkSpaceItemData:MaxRewardLimited()
    local maxReward = self:GetMaxRewardMulti()
    local curCount = self.curCounts and 0 < #self.curCounts and self.curCounts[1] or 0
    local lastCount = self.lastCounts and 0 < #self.lastCounts and self.lastCounts[1] or 0
    if maxReward <= lastCount then
        return true
    end
    if maxReward <= curCount then
        return true
    end
    local reachedCount = nil
    if not self.petEggs or not (0 < #self.petEggs) then
        return false
    end
    local getCount = self:GetMultiCount(self.petEggs[1])
    reachedCount = getCount + curCount
    if maxReward <= reachedCount then
        return true
    end
    reachedCount = getCount + lastCount
    if maxReward <= reachedCount then
        return true
    end
    reachedCount = curCount + lastCount
    if maxReward <= reachedCount then
        return true
    end
    reachedCount = reachedCount + getCount
    return maxReward <= reachedCount
end

function PetWorkSpaceItemData:GetFrequency(pet)
    if pet then
        local result = PetFun.calcPetWorkFrequency(pet.petid, pet.lv, pet.friendlv, self.id,
            pet.petWorkSkillID)
        return math.floor(result)
    else
        return self.staticData.Frequency
    end
end

function PetWorkSpaceItemData:GetMaxRewardMulti()
    local max_continue_day = GameConfig.PetWorkSpace.pet_work_continue_day
    local curServerTime = ServerTime.CurServerTime() / 1000
    local DAY_SEC = 86400
    local starttime = self.startTime
    if starttime == 0 then
        return self.staticData.Max_reward
    end
    local startRefreshTime = self:_startTimeRefreshTime()
    local curRefreshTime = self:_curDayRefreshTime()
    local multiple = (curRefreshTime - startRefreshTime) / DAY_SEC
    if starttime < startRefreshTime then
        local num = multiple + 1
        if num then
            multiple = num
        end
    end
    if not (curRefreshTime < curServerTime) then
        multiple = math.min(max_continue_day, multiple)
        return math.floor(multiple) * self.staticData.Max_reward
    end
    local num = multiple + 1
    if num then
        multiple = num
    end
    multiple = math.min(max_continue_day, multiple)
    return math.floor(multiple) * self.staticData.Max_reward
end

function PetWorkSpaceItemData:_curDayRefreshTime()
    local curServerTime = ServerTime.CurServerTime() / 1000
    local curDay = os.date("*t", curServerTime)
    local t = os.time({ year = curDay.year, month = curDay.month, day = curDay.day, hour = 5 })
    return t
end

function PetWorkSpaceItemData:_startTimeRefreshTime()
    local starttime = self.startTime
    if starttime == 0 then
        return nil
    end
    local startDate = os.date("*t", starttime)
    local startRefreshTime = os.time({
        year = startDate.year,
        month = startDate.month,
        day = startDate.day,
        hour = 5
    })
    return startRefreshTime
end

function PetWorkSpaceItemData:GetCurDayDuringTime()
    local curServerTime = ServerTime.CurServerTime() / 1000
    local refresTime = self:_curDayRefreshTime()
    refresTime = math.max(self.lastRewardTime, refresTime)
    local t = ClientTimeUtil.GetFormatSecTimeStr(curServerTime - refresTime)
    return t
end

function PetWorkSpaceItemData:GetUIReward()
    if 0 == startTime then
        return nil
    end
    local pet = self.petEggs[1]
    local multiple = self:GetMultiCount(pet)
    local maxReward = self:GetMaxRewardMulti()
    local multiple_limit = math.min(multiple, maxReward)
    if (self.curCounts == nil or #self.curCounts == 0) and 0 < multiple and 0 < #self.rewardArray then
        local item = {}
        item.id = self.rewardArray[1].id
        item.num = self.rewardArray[1].num * multiple_limit
        return item
    end
    for i = 1, #self.rewardArray do
        local getCount = self.curCounts and self.curCounts[i]
        local nilCount = getCount == nil or getCount == 0
        if getCount then

        end
        local curMulti = nil
        if nilCount then
            curMulti = multiple_limit
        else
            local total = multiple + getCount
            if maxReward < total then
                local num = maxReward - getCount
                curMulti = num or multiple
            else
                curMulti = multiple
            end
        end
        if 0 < curMulti then
            local item = {}
            item.id = self.rewardArray[i].id
            item.num = self.rewardArray[i].num * curMulti
            return item
        end
    end
    return nil
end

function PetWorkSpaceItemData:InitRewardArray()
    self.rewardArray = {}
    local cfg = self.staticData.Reward
    if not cfg then
        return
    end
    for i = 1, #cfg do
        local singleTeam = cfg[i]
        local item = {}
        if IsRandomReward(singleTeam) then
            item.num = CONST_GIFT_NUM
            item.id = num
        else
            local rewards = ItemUtil.GetRewardItemIdsByTeamId(singleTeam)
            if rewards then
                if #rewards == 1 then
                    item.num = rewards[1].num
                    item.id = rewards[1].id
                elseif 1 < #rewards then
                    item.num = CONST_GIFT_NUM
                    item.id = num
                end
            end
        end
        local desc = self.staticData.Reward_desc
        item.helpDesc = desc and desc[singleTeam]
        TableUtility.ArrayPushBack(self.rewardArray, item)
    end
end

function PetWorkSpaceItemData:GetRewardArray()
    return self.rewardArray
end

function PetWorkSpaceItemData:IsSpacePetRejected(petID)
    local limitedCsv = self.staticData.Work_limit
    if not limitedCsv or type(limitedCsv) ~= "table" then
        return false
    end
    for i = 1, #limitedCsv do
        if petID == limitedCsv[i] then
            return true
        end
    end
    return false
end

function PetWorkSpaceItemData:GetMenuID()
    local menu = self.staticData.UnlockMenu
    if not menu or menu.type ~= "menu" then
        return nil
    end
    local params = menu.params
    if not params or not (0 < #params) then
        return nil
    else
        return params[1]
    end
end
