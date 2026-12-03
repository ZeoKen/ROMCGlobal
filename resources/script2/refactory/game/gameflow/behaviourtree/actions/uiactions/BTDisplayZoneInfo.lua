-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameFlow/BehaviourTree/Actions/UIActions/BTDisplayZoneInfo.txt

BTDisplayZoneInfo = class("BTDisplayZoneInfo", BTAction)
BTDisplayZoneInfo.TypeName = "DisplayZoneInfo"
BTDefine.RegisterAction(BTDisplayZoneInfo.TypeName, BTDisplayZoneInfo)

function BTDisplayZoneInfo:ctor(config)
    BTDisplayZoneInfo.super.ctor(self, config)
    self.zoneId = config.zoneId
    self.duration = config.duration or GameConfig.Weather and GameConfig.Weather.zone_display_time
    self.zoneConfig = Table_MapZone and Table_MapZone[self.zoneId]
end

function BTDisplayZoneInfo:Dispose()
    BTDisplayZoneInfo.super.Dispose(self)
end

function BTDisplayZoneInfo:Exec(time, deltaTime, context)
    local ret = BTDisplayZoneInfo.super.Exec(self, time, deltaTime, context)
    if ret ~= 0 then
        return ret
    end
    if self.zoneConfig then
        FloatingPanel.Instance:ShowMapName(self.zoneConfig.Name, self.zoneConfig.Desc, true, true,
            "tip/MapNameTip_1", self.duration)
        return 0
    end
    self.enabled = false
    return 1
end
