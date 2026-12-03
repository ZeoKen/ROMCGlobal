-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AECalendarData.txt

AECalendarData = class("AECalendarData")

function AECalendarData:ctor(data, index, eventid)
    self:SetData(data, index, eventid)
end

function AECalendarData:SetData(data, index, eventid)
    self.data = data
    if self.data ~= nil then
        self.name = self.data.name
        self.iconurl = self.data.iconurls
        self.photourl = self.data.photourls
        self.desc = self.data.desc
        self.location = self.data.location
        self.id = eventid
    end
end

function AECalendarData:SetEventTime(eventStarttime, evnetEndtime)
    self.eventStarttime = eventStarttime
    self.evnetEndtime = evnetEndtime
    self.id = self.id + self.eventStarttime
end

function AECalendarData:SetTime(data)
    self.beginTime = data.begintime
    self.endTime = data.endtime
end

function AECalendarData:IsInEventActivity()
    if self.beginTime == nil or self.endTime == nil then
        return false
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.beginTime <= server and server <= self.endTime
end

function AECalendarData:IsInActivity()
    if self.eventStarttime == nil or self.evnetEndtime == nil then
        return false
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.eventStarttime <= server and server <= self.evnetEndtime
end

function AECalendarData:SetTrackInfo(trackType, trackInfo)
    self.trackType = trackType
    self.trackInfo = trackInfo
end

function AECalendarData:SetDurationDay(starttime, endtime)
    self.durationStart = starttime
    self.durationEnd = endtime
end
