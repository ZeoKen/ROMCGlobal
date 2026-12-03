-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Adventure/PhotoData.txt

PhotoData = class("PhotoData")

function PhotoData:ctor(serverData, type)
    if type == PhotoDataProxy.PhotoType.PersonalPhotoType then
        self:updatePersonalPhoto(serverData)
    elseif type == PhotoDataProxy.PhotoType.SceneryPhotoType then
        self:updateMySceneryPhoto(serverData)
    else
        self:updateWallPhoto(serverData)
    end
    self.type = type
end

function PhotoData:setBelongAcc(b)
    self.isBelongAccPic = b
end

function PhotoData:isBelongAcc()
    return self.isBelongAccPic
end

function PhotoData:updateMySceneryPhoto(adventureData)
    self.index = adventureData.staticId
    self.roleId = adventureData.roleId
    self.charid = self.roleId
    self.time = adventureData.time or 0
    self.anglez = adventureData.anglez or 0
    self.sourceid = self.index
    self.source = ProtoCommon_pb.ESOURCE_PHOTO_SCENERY
    self.isMyself = true
end

function PhotoData:updateWallPhoto(serverData)
    self.index = serverData.index
    self.mapid = serverData.mapid
    self.time = serverData.time
    self.anglez = serverData.anglez
    self.charid = serverData.charid
    if self.charid == Game.Myself.data.id then
        self.isMyself = true
    end
    self.sourceid = serverData.sourceid
    self.source = serverData.source
    if not serverData.accid or serverData.accid == 0 then
        self.isBelongAccPic = false
    else
        self.charid = serverData.accid
        local loginData = ((FunctionLogin.Me())):getLoginData()
        local account = loginData ~= nil and loginData.accid or 0
        if self.charid == account then
            self.isMyself = true
        end
        self.isBelongAccPic = true
    end
    if serverData.isBelongAccPic then
        self.isBelongAccPic = serverData.isBelongAccPic
    end
    self.serverData = {}
    self.serverData.charid = serverData.charid or 0
    self.serverData.accid_svr = serverData.accid_svr or 0
    self.charid = self:GetWallPhotoCorrectACCID()
end

function PhotoData:updatePersonalPhoto(serverData)
    self.index = serverData.index
    self.mapid = serverData.mapid
    self.time = serverData.time
    self.isupload = serverData.isupload
    self.anglez = serverData.anglez
    self.sourceid = self.index
    self.source = ProtoCommon_pb.ESOURCE_PHOTO_SELF
    self.charid = serverData.charid
end

function PhotoData:TryGetCdnDlUrl(isThumb)
    if not FunctionPhotoStorage.IsActive() then
        return "fxxk"
    end
    if self.type == PhotoDataProxy.PhotoType.PersonalPhotoType then
        return FunctionPhotoStorage.Me():GetPersonalPhotoDownloadUrl(self.index, self.time,
            PhotoFileInfo.Extension, isThumb)
    end
    if self.type == PhotoDataProxy.PhotoType.SceneryPhotoType then
        local pType = FunctionPhotoStorage.GetSceneryPhotoType(self:isBelongAcc())
        return FunctionPhotoStorage.Me():GetSceneryPhotoDownloadUrl(pType, self.roleId, self.index,
            self.time, PhotoFileInfo.Extension, isThumb)
    else
        return
    end
end

function PhotoData:TryGetLocalResPath(isThumb)
    if not FunctionPhotoStorage.IsActive() then
        return "fxxk"
    end
    if self.type == PhotoDataProxy.PhotoType.PersonalPhotoType then
        return FunctionPhotoStorage.Me():GetPersonalPhotoPath(self.index, self.time,
            PhotoFileInfo.Extension, isThumb)
    end
    if self.type == PhotoDataProxy.PhotoType.SceneryPhotoType then
        local pType = FunctionPhotoStorage.GetSceneryPhotoType(self:isBelongAcc())
        return FunctionPhotoStorage.Me():GetSceneryPhotoPath(pType, self.roleId, self.index,
            self.time, PhotoFileInfo.Extension, isThumb)
    else
        return
    end
end

function PhotoData:GetWallPhotoCorrectACCID()
    if not self.isBelongAccPic
        or self.source ~= ProtoCommon_pb.ESOURCE_PHOTO_SCENERY
        or not BranchMgr.IsKorea()
        or not EnvChannel.IsReleaseBranch()
        or ((FunctionLogin.Me())):getCurServerDataSid() ~= 82002 then
        return self.charid
    end
    if not self.isMyself then
        return 0
    end
    return GamePhoto.playerSdkUid or 0
end
