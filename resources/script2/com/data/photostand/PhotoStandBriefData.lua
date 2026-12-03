-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PhotoStand/PhotoStandBriefData.txt

PhotoStandBriefData = class("PhotoStandBriefData")

function PhotoStandBriefData:ctor(idx)
    self.id = nil
    self.accid = nil
    self.idx = idx
end

function PhotoStandBriefData:Server_SetBaseData(serverData)
    self.id = serverData.id
    self.accid = serverData.accid
end

function PhotoStandBriefData:TryGetPicData()
    if not self.id or not self.accid then
        redlog("TryGetPicData", "not inited yet")
        return
    else
        return PhotoStandProxy.Instance:_GetPicData(self.id, self.accid)
    end
end
