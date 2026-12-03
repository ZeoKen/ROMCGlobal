-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GVGGroupZone.txt

local zoneSeparator = ","
GVGGroupZone = class("GVGGroupZone")

function GVGGroupZone:ctor(server_group_id, zoneids)
    self.server_groupid = server_group_id
    local displayStr, timeZoneId, server_id, battleLineId = GuildProxy.ParseServerGroupID(server_group_id)
    self.battleLineId = battleLineId
    self.server_id = server_id
    self.timeZoneId = timeZoneId
    self.displayStr = displayStr
    self.zoneMap = {}
    self.simplyZoneMap = {}
    self.uiZones = ""
    if not zoneids then
        return
    end
    local strZone, simplyZoneId = nil
    for i = 1, #zoneids do
        self.zoneMap[ zoneids[i] ] = 1
        simplyZoneId = ChangeZoneProxy.Instance:GetSimpleZoneId(zoneids[i])
        self.simplyZoneMap[simplyZoneId] = 1
        strZone = ChangeZoneProxy.Instance:ZoneNumToString(zoneids[i])
        if i == 1 then
            self.uiZones = strZone
        else
            self.uiZones = self.uiZones .. zoneSeparator .. strZone
        end
    end
end

function GVGGroupZone:GetDisplayStr()
    return self.displayStr
end

function GVGGroupZone:GetZoneStr()
    return self.uiZones
end

function GVGGroupZone:CheckZoneIndex(zoneid)
    return nil ~= self.zoneMap[zoneid]
end

function GVGGroupZone:CheckSimplyZoneIndex(zoneid)
    return nil ~= self.simplyZoneMap[zoneid]
end
