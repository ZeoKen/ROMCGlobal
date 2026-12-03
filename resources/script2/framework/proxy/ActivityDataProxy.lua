-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/ActivityDataProxy.txt

ActivityDataProxy = class("ActivityDataProxy", pm.Proxy)
ActivityDataProxy.Instance = nil
ActivityDataProxy.NAME = "ActivityDataProxy"
autoImport("ActivityGroupData")
autoImport("ActivitySubData")
autoImport("CurrentRecommendActivityData")

function ActivityDataProxy:ctor(proxyName, data)
    self.proxyName = proxyName or ActivityDataProxy.NAME
    if ActivityDataProxy.Instance == nil then
        ActivityDataProxy.Instance = self
    end
    self.activitys = {}
end

function ActivityDataProxy:InitActivityDatas(data)
    TableUtility.ArrayClear(self.activitys)
    local activitys = data.activity
    if not activitys or not (0 < #activitys) then
        return
    end
    for i = 1, #activitys do
        local single = activitys[i]
        local data2 = ActivityGroupData.new(single)
        self.activitys[#self.activitys + 1] = data2
    end
end

function ActivityDataProxy:getActiveActivitys()
    if not self.activitys or not (0 < #self.activitys) then
        return
    end
    local result = {}
    local currentTime = ServerTime.CurServerTime()
    currentTime = math.floor(currentTime / 1000)
    local amIMonthlyVIP = NewRechargeProxy.Ins:AmIMonthlyVIP()
    for i = 1, #self.activitys do
        local single = self.activitys[i]
        local monthcardForbid = single.monthcard
        if monthcardForbid then
            if 0 < single.monthcard then
                monthcardForbid = (amIMonthlyVIP == true and 1 or 2) ~= single.monthcard
            else
                monthcardForbid = false
            end
        end
        if single:CheckRegionValid()
            and single.begintime <= currentTime
            and currentTime <= single.endtime
            and monthcardForbid ~= true then
            local subActs = single.sub_activity
            local valid = false
            if subActs and 0 < #subActs then
                for i2 = 1, #subActs do
                    local singleSub = subActs[i2]
                    local monthcardSubForbid = singleSub.monthcard
                    if monthcardSubForbid then
                        if 0 < singleSub.monthcard then
                            monthcardSubForbid = (amIMonthlyVIP == true and 1 or 2)
                                ~= singleSub.monthcard
                        else
                            monthcardSubForbid = false
                        end
                    end
                    if singleSub.begintime <= currentTime
                        and currentTime <= singleSub.endtime
                        and monthcardSubForbid ~= true then
                        valid = true
                        break
                    end
                end
            end
            if valid then
                result[#result + 1] = single
            end
        end
    end
    return result
end

function ActivityDataProxy:getActiveSubActivitys(groupId)
    local currentTime = ServerTime.CurServerTime()
    currentTime = math.floor(currentTime / 1000)
    local amIMonthlyVIP = NewRechargeProxy.Ins:AmIMonthlyVIP()
    for i = 1, #self.activitys do
        local activity = self.activitys[i]
        if not (activity.id ~= groupId or not activity:CheckRegionValid()) then
            local subActs = activity.sub_activity
            if not subActs or not (0 < #subActs) then
                break
            end
            local result = {}
            for i2 = 1, #subActs do
                local single = subActs[i2]
                local monthcardForbid = single.monthcard
                if monthcardForbid then
                    if 0 < single.monthcard then
                        monthcardForbid = (amIMonthlyVIP == true and 1 or 2) ~= single.monthcard
                    else
                        monthcardForbid = false
                    end
                end
                if single.begintime <= currentTime
                    and currentTime <= single.endtime
                    and monthcardForbid ~= true then
                    result[#result + 1] = single
                end
            end
            return result
        end
    end
end

function ActivityDataProxy:getActivitys()
    return self.activitys
end

function ActivityDataProxy:InitTimeLimitActivityInfo(data)
    if self.currentTimeLimitActivity == nil then
        self.currentTimeLimitActivity = CurrentRecommendActivityData.new(data)
    else
        self.currentTimeLimitActivity:SetData(data)
    end
end

function ActivityDataProxy:getCurrentTimeLimitActivity()
    return self.currentTimeLimitActivity
end
