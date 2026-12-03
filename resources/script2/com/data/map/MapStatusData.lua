-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Map/MapStatusData.txt

MapStatusData = class("MapStatusData")

function MapStatusData:ctor(data)
    self.id = data.mapid
    self.name = data.name
    self.status = data.status
end
