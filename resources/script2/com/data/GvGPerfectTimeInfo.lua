-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GvGPerfectTimeInfo.txt

GvGPerfectTimeInfo = class("GvGPerfectTimeInfo")

function GvGPerfectTimeInfo:ctor(data)
    self.pause = data.pause
    self.time = data.time
end
