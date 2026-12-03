-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/EnviromentAnimation/EnviromentAnimation_Weather.txt

EnviromentAnimation_Weather = class("EnviromentAnimation_Weather")

function EnviromentAnimation_Weather:ctor()
    self.color = LuaColor.White()
    self.intensity = 1
    self.running = false
end

function EnviromentAnimation_Weather:Reset(r, g, b, a, scale)
    LuaColor.Better_Set(self.color, r, g, b, a)
    self.intensity = scale
end

function EnviromentAnimation_Weather:Clear()
    LuaColor.Better_Set(self.color, 1, 1, 1, 1)
    self.intensity = 1
end

function EnviromentAnimation_Weather:Start()
    if self.running then
        return
    end
    self.running = true
end

function EnviromentAnimation_Weather:End()
    if self.running then
        self.running = false
        return
    else
        return
    end
end

function EnviromentAnimation_Weather:Update(time, deltaTime, setting)
    if not self.running then
        return
    end
    if not setting.lighting.enable then
        return
    end
    local info = setting.lighting
    if AmbientMode.Trilight == info.ambientMode then
        info.ambientSkyColor = LuaColorUtility.Asign(info.ambientSkyColor, self.color)
    else
        info.ambientLight = LuaColorUtility.Asign(info.ambientLight, self.color)
    end
    info.ambientIntensity = self.intensity
end
