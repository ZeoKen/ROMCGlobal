-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/UnionWallPhoto/PhotoAdpter.txt

autoImport("XDCDNInfo")
PhotoAdpter = class("PhotoAdpter")
local MAX_WAIT_LIST = 5

function PhotoAdpter.Ins()
    if PhotoAdpter.ins == nil then
        PhotoAdpter.ins = PhotoAdpter.new()
    end
    return PhotoAdpter.ins
end

function PhotoAdpter:ctor()
    self.loadingList = {}
    self.waitList = {}
    self.httpReqestList = {}
    self:InitCdnUrl()
end

local cdn4Area = {
    "https://ro.xdcdn.net", "http://ro-tw-gcs.gnjoy.com.tw", "http://sea-ugc.ro.com",
    "http://jp-cdn.ro.com", "http://kr-ugc.ro.com", "http://na-ugc.ro.com", "http://eu-cdn.ro.com"
}

function PhotoAdpter:InitCdnUrl()
    local rolesInfo = MyselfProxy.Instance:GetUserRolesInfo()
    self.legacyCdnUrl = nil
    if not rolesInfo or not rolesInfo.area then
        return
    end
    if rolesInfo.area == 1 then
        self.cdnUrl = XDCDNInfo.GetSecureFileServerURL()
        if self.cdnUrl == "https://ro-tf.xdcdn.net" then
            self.legacyCdnUrl = "https://ro.xdcdn.net"
        elseif self.cdnUrl == "https://ro.xdcdn.net" then
            self.legacyCdnUrl = "https://ro-tf.xdcdn.net"
        end
    else
        self.cdnUrl = cdn4Area[rolesInfo.area]
    end
end

function PhotoAdpter:AddRequest(photoUrl, isAbsUrl, customLocalPath, ex)
    if isAbsUrl then
        photoUrl = self:NormalizeCdnUrl(photoUrl)
    else
        photoUrl = self:GetCDNUrl(photoUrl)
    end
    for i = 1, #self.loadingList do
        if self.loadingList[i][1] == photoUrl and self.loadingList[i][2] == customLocalPath then
            return
        end
    end
    for i = 1, #self.waitList do
        if self.waitList[i][1] == photoUrl and self.waitList[i][2] == customLocalPath then
            return
        end
    end
    local pl = { photoUrl, customLocalPath, ex }
    if #self.waitList > MAX_WAIT_LIST then
        EventManager.Me():DispatchEvent(MyselfEvent.PhotoDonwloadRequestMax, pl)
        GameFacade.Instance:sendNotification(MyselfEvent.PhotoDonwloadRequestMax, pl)
        return
    end
    local localPath = customLocalPath or self:GetLocalPath(photoUrl)
    if not FileHelper.ExistFile(localPath) or not FileHelper.ExistFile(localPath .. ".done") then
        self.waitList[#self.waitList + 1] = pl
        self:CheckCanDownload()
        return
    end
    helplog("file exist:" .. localPath)
    EventManager.Me():DispatchEvent(MyselfEvent.PhotoDonwloadSucc, pl)
    GameFacade.Instance:sendNotification(MyselfEvent.PhotoDonwloadSucc, pl)
end

function PhotoAdpter:CancelRequest(photoUrl, isAbsUrl, customLocalPath)
    if isAbsUrl then
        photoUrl = self:NormalizeCdnUrl(photoUrl)
    else
        photoUrl = self:GetCDNUrl(photoUrl)
    end
    for i = 1, #self.waitList do
        if self.waitList[i][1] == photoUrl and self.waitList[i][2] == customLocalPath then
            table.remove(self.waitList, i)
            break
        end
    end
    for i = 1, #self.loadingList do
        if self.loadingList[i][1] == photoUrl and self.loadingList[i][2] == customLocalPath then
            table.remove(self.loadingList, i)
            self:CancelDownloading(photoUrl)
            break
        end
    end
end

function PhotoAdpter:ClearRequest()
    local wl = table.deepcopy(self.waitList)
    self.waitList = {}
    for i = 1, #wl do
        EventManager.Me():DispatchEvent(MyselfEvent.PhotoDonwloadTerminated, wl[i])
        GameFacade.Instance:sendNotification(MyselfEvent.PhotoDonwloadTerminated, wl[i])
    end
end

function PhotoAdpter:GetCDNUrl(photoUrl)
    local cdnUrl = string.format("%s/%s", self.cdnUrl, photoUrl)
    return cdnUrl
end

local function ReplaceCdnHost(photoUrl, sourceHost, targetHost)
    if string.sub(photoUrl, 1, string.len(sourceHost)) ~= sourceHost then
        return nil
    end
    local nextCharacter = string.sub(photoUrl, string.len(sourceHost) + 1,
        string.len(sourceHost) + 1)
    if nextCharacter == "" or nextCharacter == "/" or nextCharacter == "?" or nextCharacter == "#" then
        return targetHost .. string.sub(photoUrl, string.len(sourceHost) + 1)
    else
        return nil
    end
end

function PhotoAdpter:NormalizeCdnUrl(photoUrl)
    if not photoUrl or not self.cdnUrl or not self.legacyCdnUrl then
        return photoUrl
    end
    local normalizedUrl = ReplaceCdnHost(photoUrl, self.legacyCdnUrl, self.cdnUrl)
    if normalizedUrl then
        return normalizedUrl
    end
    local legacyHttpUrl = string.gsub(self.legacyCdnUrl, "^https://", "http://")
    local currentHttpUrl = string.gsub(self.cdnUrl, "^https://", "http://")
    return ReplaceCdnHost(photoUrl, legacyHttpUrl, currentHttpUrl) or photoUrl
end

function PhotoAdpter:GetLocalPath(photoPath)
    local endIndex = nil
    for _, cdnUrl in ipairs({ self.cdnUrl, self.legacyCdnUrl }) do
        if cdnUrl then
            local _, currentEndIndex = string.find(photoPath, cdnUrl, 1, true)
            if currentEndIndex then
                endIndex = currentEndIndex
                break
            end
            local httpUrl = string.gsub(cdnUrl, "^https://", "http://")
            local _, httpEndIndex = string.find(photoPath, httpUrl, 1, true)
            if httpEndIndex then
                endIndex = httpEndIndex
                break
            end
        end
    end
    if endIndex then
        local sub = string.sub(photoPath, endIndex + 1, #photoPath)
        photoPath = sub or ""
    else
        photoPath = ""
    end
    local photoLocalPath = ApplicationHelper.persistentDataPath .. "/"
        .. ApplicationInfo.GetRunPlatformStr() .. "/PhotoAdpter/album_abc" .. photoPath
    local sps = string.split(photoPath, "/")
    local _photoPath = StringUtil.Replace(photoPath, sps[#sps], "")
    local photoDirectory = ApplicationHelper.persistentDataPath .. "/"
        .. ApplicationInfo.GetRunPlatformStr() .. "/PhotoAdpter/album_abc" .. _photoPath
    return photoLocalPath, photoDirectory, sps[#sps]
end

function PhotoAdpter:_GetDirectory(path)
    local sps = string.split(path, "/")
    return StringUtil.Replace(path, sps[#sps], "")
end

function PhotoAdpter:CheckCanDownload()
    if not (0 < #self.waitList) then
        return
    end
    do
        local isCanStart = #self.loadingList < 1
        if not isCanStart then
            return
        end
        local pl = self.waitList[1]
        local photoUrl = pl[1]
        self.loadingList[#self.loadingList + 1] = pl
        self:RemoveFromWait(pl)
        local photoLocalPath, photoDirectory = nil
        if pl[2] then
            photoLocalPath = pl[2]
            photoDirectory = self:_GetDirectory(photoLocalPath)
        else
            photoLocalPath, photoDirectory = self:GetLocalPath(photoUrl)
        end
        if not FileHelper.ExistFile(photoLocalPath)
            or not FileHelper.ExistFile(photoLocalPath .. ".done") then
            if not FileHelper.ExistDirectory(photoDirectory) then
                FileHelper.CreateDirectory(photoDirectory)
            end
            HTTPRequest.GetTexture(photoUrl, photoLocalPath, pl,
                function(unityWebRequest, localpath, pl)
                    if not unityWebRequest.downloadHandler
                        or not unityWebRequest.downloadHandler.isDone then
                        helplog("下载失败:" .. pl[1])
                        EventManager.Me():DispatchEvent(MyselfEvent.PhotoDonwloadFailed, pl)
                        GameFacade.Instance:sendNotification(MyselfEvent.PhotoDonwloadFailed, pl)
                        if FileHelper.ExistFile(localpath) then
                            FileHelper.DeleteFile(localpath)
                        end
                    else
                        helplog("下载成功:" .. pl[1])
                        local file = io.open(localpath .. ".done", "wb")
                        if file ~= nil then
                            file:flush()
                            file:close()
                        end
                        EventManager.Me():DispatchEvent(MyselfEvent.PhotoDonwloadSucc, pl)
                        GameFacade.Instance:sendNotification(MyselfEvent.PhotoDonwloadSucc, pl)
                    end
                    self:RemoveFromLoading(pl)
                    self:CheckCanDownload()
                end)
        else
            helplog("file exist:" .. photoLocalPath)
        end
    end
end

function PhotoAdpter:RemoveFromWait(pl)
    for i = 1, #self.waitList do
        if self.waitList[i][1] == pl[1] and self.waitList[i][2] == pl[2] then
            table.remove(self.waitList, i)
            break
        end
    end
end

function PhotoAdpter:RemoveFromLoading(pl)
    for i = 1, #self.loadingList do
        if self.loadingList[i][1] == pl[1] and self.loadingList[i][2] == pl[2] then
            table.remove(self.loadingList, i)
            break
        end
    end
end

function PhotoAdpter:CancelDownloading(url)
    HTTPRequest.CancelTextureDownloading(url)
end

function PhotoAdpter:DeleteAllLocalFile()
    for i = 1, #self.loadingList do
        self:CancelDownloading(self.loadingList[i][1])
    end
    FileHelper.DeleteFileWithExtension(ApplicationHelper.persistentDataPath .. "/"
            .. ApplicationInfo.GetRunPlatformStr() .. "/PhotoAdpter/",
        ".jpg")
    FileHelper.DeleteFileWithExtension(ApplicationHelper.persistentDataPath .. "/"
            .. ApplicationInfo.GetRunPlatformStr() .. "/PhotoAdpter/",
        ".png")
    FileHelper.DeleteFileWithExtension(ApplicationHelper.persistentDataPath .. "/"
            .. ApplicationInfo.GetRunPlatformStr() .. "/PhotoAdpter/",
        ".done")
end

function PhotoAdpter.DeleteDownloadResult(filePath)
    local doneFilePath = filePath .. ".done"
    if FileHelper.ExistFile(filePath) then
        FileHelper.DeleteFile(filePath)
    end
    if FileHelper.ExistFile(doneFilePath) then
        FileHelper.DeleteFile(doneFilePath)
    end
end
