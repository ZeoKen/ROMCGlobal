-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AEFreeTransferData.txt

AEFreeTransferData = class("AEFreeTransferData")

function AEFreeTransferData:ctor(data)
    self.mapids = {}
    self.teammapids = {}
    self:SetData(data)
end

function AEFreeTransferData:SetData(data)
    if data == nil then
        return
    end
    self.allfree = data.allfree
    self.teamallfree = data.teamallfree
    TableUtility.TableClear(self.mapids)
    for i = 1, #data.mapids do
        local id = data.mapids[i]
        self.mapids[id] = id
    end
    for i = 1, #data.teammapids do
        local id = data.teammapids[i]
        self.teammapids[id] = id
    end
    self.storefree = data.storefree
end

function AEFreeTransferData:SetTime(data)
    self.beginTime = data.begintime
    self.endTime = data.endtime
end

function AEFreeTransferData:IsExist(mapid, Ftype)
    if Ftype == UIMapMapList.E_TransmitType.Team then
        return self.teammapids[mapid] ~= nil
    end
    if Ftype ~= UIMapMapList.E_TransmitType.Single then
        return
    end
    return self.mapids[mapid] ~= nil
end

function AEFreeTransferData:IsInActivity()
    if self.beginTime == nil or self.endTime == nil then
        return false
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.beginTime <= server and server <= self.endTime
end

function AEFreeTransferData:IsFreeTransferMap(mapid, Ftype)
    if not self:IsInActivity() then
        return false
    end
    if Ftype == UIMapMapList.E_TransmitType.Team and self.teamallfree then
        return true
    end
    if Ftype ~= UIMapMapList.E_TransmitType.Single or not self.allfree then
        return self:IsExist(mapid, Ftype)
    else
        return true
    end
end

function AEFreeTransferData:IsStorageFree()
    if self:IsInActivity() then
        return self.storefree
    else
        return
    end
end
