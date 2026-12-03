-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/LoopAct10thPreviewSubView.txt

autoImport("ActivityIntegration10thPreviewSubView")
LoopAct10thPreviewSubView = class("LoopAct10thPreviewSubView", ActivityIntegration10thPreviewSubView)

local function FormatTime(timestamp)
    if not timestamp or not StringUtil or not StringUtil.FormatTimeStamp2NormalTimeStr then
        return nil
    else
        return StringUtil.FormatTimeStamp2NormalTimeStr(timestamp)
    end
end

local CycleMonthStep = { monthly = 1, seasonly = 3, yearly = 12 }

local function AddMonths(timestamp, months)
    local date = ServerTime.Ori_OsDate("*t", timestamp)
    local monthIndex = date.year * 12 + (date.month - 1) + months
    local year = math.floor(monthIndex / 12)
    local month = monthIndex % 12 + 1
    local day = date.day
    local maxDay = LoopActIntegrationProxy.Instance:GetMaxDayInMonth(year, month)
    if maxDay < day then
        day = maxDay
    end
    return ServerTime.Ori_OsTime({
        year = year,
        month = month,
        day = day,
        hour = date.hour,
        min = date.min,
        sec = date.sec
    })
end

local function ParseConfigTime(timeStr)
    if not timeStr or timeStr == "" then
        return nil
    end
    local year, month, day, hour, min, sec = tostring(timeStr):match("(%d+)%-(%d+)%-(%d+)%s+(%d+):(%d+):(%d+)")
    if year then
        return ServerTime.Ori_OsTime({
            year = tonumber(year),
            month = tonumber(month),
            day = tonumber(day),
            hour = tonumber(hour),
            min = tonumber(min),
            sec = tonumber(sec)
        })
    else
        return nil
    end
end

local function ApplyTfDayInAdvance(staticData, startStr, endStr)
    if not EnvChannel.IsTFBranch() then
        return startStr, endStr
    end
    local days = tonumber(staticData and staticData.TfDayInAdvance) or 0
    if days <= 0 then
        return startStr, endStr
    end
    local startTime = ParseConfigTime(startStr)
    local endTime = ParseConfigTime(endStr)
    if not startTime or not endTime then
        return startStr, endStr
    end
    local offset = days * 86400
    return FormatTime(startTime - offset) or startStr, FormatTime(endTime - offset) or endStr
end

local function ShiftToUpcomingCycle(staticData, startTime, endTime, anchorTime)
    local step = staticData and CycleMonthStep[staticData.Cycle]
    if not step or not startTime or not endTime then
        return startTime, endTime
    end
    local anchor = anchorTime or ServerTime.CurServerTime() / 1000
    local guard = 0
    while not (not (endTime < anchor) or not (guard < 24)) do
        local nextStart = AddMonths(startTime, step)
        local nextEnd = AddMonths(endTime, step)
        if not LoopActIntegrationProxy.Instance:IsCycleBeforeAbort(staticData, nextStart) then
            break
        end
        startTime = nextStart
        endTime = nextEnd
        guard = guard + 1
    end
    return startTime, endTime
end

function LoopAct10thPreviewSubView:OnEnter(id)
    local sourceData = Table_ActivityNew and Table_ActivityNew[id]
    if not sourceData then
        redlog("Table_ActivityNew缺少十周年预览配置", id)
        return
    end
    self.staticData = sourceData
    local params = sourceData.Params_Inte or {}
    self.pages = params.Pages or {}
    self.pageIndex = 1
    self:BuildNodeCells(#self.pages)
    self:ShowPage(self:GetDefaultPageIndex())
end

function LoopAct10thPreviewSubView:GetActStaticData(actId)
    if Table_ActivityNew and Table_ActivityNew[actId] then
        return Table_ActivityNew[actId]
    end
    return Table_ActivityIntegration and Table_ActivityIntegration[actId]
end

function LoopAct10thPreviewSubView:GetActDuration(staticData, pageDuration)
    if not staticData then
        return nil
    end
    if not staticData.StartTime then
        if staticData.Duration or staticData.TFDuration then
            if not EnvChannel.IsTFBranch()
                or not staticData.TFDuration
                or not staticData.TFDuration[1]
                or staticData.TFDuration[1] == "" then
                return staticData.Duration
            else
                return staticData.TFDuration
            end
        end
    end
    if not LoopActIntegrationProxy or not LoopActIntegrationProxy.Instance then
        return nil
    end
    local anchorTime = pageDuration and ParseConfigTime(pageDuration[1])
    local _, startTime, endTime = LoopActIntegrationProxy.Instance:CheckTimeValid(staticData)
    startTime, endTime = ShiftToUpcomingCycle(staticData, startTime, endTime, anchorTime)
    local startStr = FormatTime(startTime)
    local endStr = FormatTime(endTime)
    if (not startStr or startStr == "" or not endStr or endStr == "")
        and staticData.StartTime
        and staticData.StartTime ~= ""
        and staticData.EndTime
        and staticData.EndTime ~= "" then
        startStr, endStr = ApplyTfDayInAdvance(staticData, staticData.StartTime, staticData.EndTime)
    end
    if not startStr or not endStr or startStr == "" or endStr == "" then
        return nil
    else
        return { startStr, endStr }
    end
end

function LoopAct10thPreviewSubView:GetActIntegrationPanel(staticData)
    if not staticData then
        return nil
    end
    if staticData.StartTime == nil then
        return ActivityIntegrationProxy.Instance:GetIntegrationPanel(staticData.Group)
    else
        return LoopActIntegrationProxy.Instance:GetIntegrationPanel(staticData.Group)
    end
end
