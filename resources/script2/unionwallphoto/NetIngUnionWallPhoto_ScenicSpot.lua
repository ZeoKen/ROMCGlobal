-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/UnionWallPhoto/NetIngUnionWallPhoto_ScenicSpot.txt

autoImport("XDCDNInfo")
autoImport("PhotoFileInfo")
autoImport("NetIngScenicSpotPhotoNew")
autoImport("GamePhoto")
NetIngUnionWallPhoto_ScenicSpot = class("NetIngUnionWallPhoto_ScenicSpot")
local gCachedDownloadTaskRecordID = {}

function NetIngUnionWallPhoto_ScenicSpot.Ins()
    if NetIngUnionWallPhoto_ScenicSpot.ins == null then
        NetIngUnionWallPhoto_ScenicSpot.ins = NetIngUnionWallPhoto_ScenicSpot.new()
        EventManager.Me():AddEventListener(AppStateEvent.BackToLogo,
            NetIngUnionWallPhoto_ScenicSpot.StopOnBackToLogo, NetIngUnionWallPhoto_Personal)
    end
    return NetIngUnionWallPhoto_ScenicSpot.ins
end

function NetIngUnionWallPhoto_ScenicSpot:Download(role_id, scenic_spot_id, photo_id, timestamp,
    progress_callback, success_callback, error_callback, o_or_t, extension)
    if self.netIngTerminated then
        return
    end
    local tempDownloadRootPath = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadRootPathOfLocal()
    if not FileHelper.ExistDirectory(tempDownloadRootPath) then
        FileHelper.CreateDirectory(tempDownloadRootPath)
    end
    local path = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadPathOfLocal(photo_id, o_or_t, extension)
    local key = photo_id
    key = key .. "_" .. (o_or_t and "o" or "t")
    if table.ContainsKey(gCachedDownloadTaskRecordID, key) then
        local taskRecordID = gCachedDownloadTaskRecordID[key]
        if self:IsDownloading(photo_id, o_or_t) then
            CloudFile.CloudFileManager.Ins._CloudFileCallbacks:RegisterCallback(taskRecordID,
                progress_callback, success_callback, error_callback)
        else
            if FileHelper.ExistFile(path) then
                FileHelper.DeleteFile(path)
            end
            if BranchMgr.IsTW() or BranchMgr.IsJapan() then
                ServiceOverseasTaiwanCmdProxy.Instance:GetDownLoadPath(OverseasTaiwanCmd_pb.ENUM_GALLERY_TYPE_SCENERY,
                    function(data)
                        local newURL = GoogleStorageConfig.googleStorageDownLoad .. "/" .. data.path
                            .. "/" .. scenic_spot_id .. ".png"
                        local taskRecord = CloudFile.CloudFileManager.Ins._TaskRecordCenter:GetTaskRecord(taskRecordID)
                        taskRecord.URL = newURL
                        CloudFile.CloudFileManager.Ins:RestartTask(taskRecordID)
                        CloudFile.CloudFileManager.Ins._CloudFileCallbacks:UnregisterCallback(taskRecordID)
                        CloudFile.CloudFileManager.Ins._CloudFileCallbacks:RegisterCallback(taskRecordID,
                            progress_callback, success_callback, error_callback)
                    end)
            else
                local fileServerURL = XDCDNInfo.GetFileServerURL()
                local urlPart = (BranchMgr.IsSEA() or BranchMgr.IsNA() or BranchMgr.IsEU())
                    and "!33"
                    or "!100"
                local newURL = fileServerURL
                local str = "/"
                local pathOfServer = self:GetPathOfServer(role_id, scenic_spot_id, extension)
                newURL = newURL .. str .. pathOfServer .. (o_or_t and "" or urlPart) .. "?t="
                    .. timestamp
                local taskRecord = CloudFile.CloudFileManager.Ins._TaskRecordCenter:GetTaskRecord(taskRecordID)
                taskRecord.URL = newURL
                CloudFile.CloudFileManager.Ins:RestartTask(taskRecordID)
                CloudFile.CloudFileManager.Ins._CloudFileCallbacks:UnregisterCallback(taskRecordID)
                CloudFile.CloudFileManager.Ins._CloudFileCallbacks:RegisterCallback(taskRecordID,
                    progress_callback, success_callback, error_callback)
            end
        end
    else
        if FileHelper.ExistFile(path) then
            FileHelper.DeleteFile(path)
        end
        if BranchMgr.IsTW() or BranchMgr.IsJapan() then
            ServiceOverseasTaiwanCmdProxy.Instance:GetDownLoadPath(OverseasTaiwanCmd_pb.ENUM_GALLERY_TYPE_SCENERY,
                function(data)
                    local url = GoogleStorageConfig.googleStorageDownLoad .. "/" .. data.path .. "/"
                        .. scenic_spot_id .. ".png"
                    local taskRecordID = nil
                    if BackwardCompatibilityUtil.CompatibilityMode(BackwardCompatibilityUtil.V13) then
                        taskRecordID = CloudFile.CloudFileManager.Ins:Download(url, path, false,
                            progress_callback, success_callback, error_callback)
                    else
                        taskRecordID = CloudFile.CloudFileManager.Ins:Download(url, path, false,
                            progress_callback, success_callback, error_callback, nil)
                    end
                    if 0 < taskRecordID then
                        gCachedDownloadTaskRecordID[key] = taskRecordID
                    end
                end)
        else
            local fileServerURL = XDCDNInfo.GetFileServerURL()
            local urlPart = (BranchMgr.IsSEA() or BranchMgr.IsNA() or BranchMgr.IsEU()) and "!33"
                or "!100"
            local url = fileServerURL
            local str = "/"
            local pathOfServer = self:GetPathOfServer(role_id, scenic_spot_id, extension)
            url = url .. str .. pathOfServer .. (o_or_t and "" or urlPart) .. "?t=" .. timestamp
            local taskRecordID = nil
            taskRecordID = CloudFile.CloudFileManager.Ins:Download(url, path, false,
                progress_callback, success_callback, error_callback, nil)
            if 0 < taskRecordID then
                gCachedDownloadTaskRecordID[key] = taskRecordID
            end
        end
    end
end

function NetIngUnionWallPhoto_ScenicSpot:Download_Account(account_id, scenic_spot_id, photo_id,
    timestamp, progress_callback, success_callback, error_callback, o_or_t)
    if self.netIngTerminated then
        return
    end
    local tempDownloadRootPath = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadRootPathOfLocal()
    if not FileHelper.ExistDirectory(tempDownloadRootPath) then
        FileHelper.CreateDirectory(tempDownloadRootPath)
    end
    local path = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadPathOfLocal(photo_id, o_or_t, extension)
    local key = photo_id
    key = key .. "_" .. (o_or_t and "o" or "t")
    if table.ContainsKey(gCachedDownloadTaskRecordID, key) then
        local taskRecordID = gCachedDownloadTaskRecordID[key]
        if self:IsDownloading(photo_id, o_or_t) then
            CloudFile.CloudFileManager.Ins._CloudFileCallbacks:RegisterCallback(taskRecordID,
                progress_callback, success_callback, error_callback)
        else
            if FileHelper.ExistFile(path) then
                FileHelper.DeleteFile(path)
            end
            local fileServerURL = XDCDNInfo.GetFileServerURL()
            local urlPart = (BranchMgr.IsSEA() or BranchMgr.IsNA() or BranchMgr.IsEU()) and "!33"
                or "!100"
            local newURL = fileServerURL
            local str = "/"
            local pathOfServer_Account = self:GetPathOfServer_Account(account_id, scenic_spot_id)
            newURL = newURL .. str .. pathOfServer_Account .. (o_or_t and "" or urlPart) .. "?t="
                .. timestamp
            local taskRecord = CloudFile.CloudFileManager.Ins._TaskRecordCenter:GetTaskRecord(taskRecordID)
            taskRecord.URL = newURL
            CloudFile.CloudFileManager.Ins:RestartTask(taskRecordID)
            CloudFile.CloudFileManager.Ins._CloudFileCallbacks:UnregisterCallback(taskRecordID)
            CloudFile.CloudFileManager.Ins._CloudFileCallbacks:RegisterCallback(taskRecordID,
                progress_callback, success_callback, error_callback)
        end
    else
        if FileHelper.ExistFile(path) then
            FileHelper.DeleteFile(path)
        end
        local fileServerURL = XDCDNInfo.GetFileServerURL()
        local urlPart = (BranchMgr.IsSEA() or BranchMgr.IsNA() or BranchMgr.IsEU()) and "!33"
            or "!100"
        local url = fileServerURL
        local str = "/"
        local pathOfServer_Account = self:GetPathOfServer_Account(account_id, scenic_spot_id)
        url = url .. str .. pathOfServer_Account .. (o_or_t and "" or urlPart) .. "?t=" .. timestamp
        local taskRecordID = nil
        taskRecordID = CloudFile.CloudFileManager.Ins:Download(url, path, false, progress_callback,
            success_callback, error_callback, nil)
        if 0 < taskRecordID then
            gCachedDownloadTaskRecordID[key] = taskRecordID
        end
    end
end

function NetIngUnionWallPhoto_ScenicSpot:IsDownloading(photo_id, o_or_t)
    local key = photo_id
    key = key .. "_" .. (o_or_t and "o" or "t")
    local taskRecordID = gCachedDownloadTaskRecordID[key]
    if taskRecordID == nil then
        return false
    end
    local taskRecord = CloudFile.CloudFileManager.Ins._TaskRecordCenter:GetTaskRecord(taskRecordID)
    return taskRecord.State == CloudFile.E_TaskState.None
        or taskRecord.State == CloudFile.E_TaskState.Progress
end

function NetIngUnionWallPhoto_ScenicSpot:StopDownload(photo_id, o_or_t)
    local key = photo_id
    key = key .. "_" .. (o_or_t and "o" or "t")
    local taskRecordID = gCachedDownloadTaskRecordID[key]
    if taskRecordID ~= nil then
        CloudFile.CloudFileManager.Ins:StopTask(taskRecordID)
    end
end

function NetIngUnionWallPhoto_ScenicSpot:ClearTempDownloadFileOfRole(role_id)
    local rootPath = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadRootPathOfLocal()
    local sFileName = FileHelper.GetChildrenName(rootPath)
    for i = 1, #sFileName do
        local fileName = sFileName[i]
        local nameExceptExtension = StringUtility.Split(fileName, ".")[1]
        local strRoleID = StringUtility.Split(nameExceptExtension, "_")[1]
        local roleID = tonumber(strRoleID)
        if roleID == role_id then
            local localPath = ApplicationHelper.persistentDataPath .. "/"
                .. self:GetTempDownloadPathOfLocal_FileName(fileName)
            FileHelper.DeleteFile(localPath)
        end
    end
end

function NetIngUnionWallPhoto_ScenicSpot:ClearTempDownloadFileOfAccount(account_id)
    local rootPath = ApplicationHelper.persistentDataPath .. "/"
        .. self:GetTempDownloadRootPathOfLocal()
    local sFileName = FileHelper.GetChildrenName(rootPath)
    local accountID
    for i = 1, #sFileName do
        local fileName = sFileName[i]
        local nameExceptExtension = StringUtility.Split(fileName, ".")[1]
        local nameExceptExtensionSplitByUnderline = StringUtility.Split(nameExceptExtension, "_")
        local accountFlag = nameExceptExtensionSplitByUnderline[4]
        if accountFlag == "a" and accountID == account_id then
            local localPath = ApplicationHelper.persistentDataPath .. "/"
                .. self:GetTempDownloadPathOfLocal_FileName(fileName)
            FileHelper.DeleteFile(localPath)
        end
    end
end

function NetIngUnionWallPhoto_ScenicSpot:SetUserPathOfServer(user_path)
    self.userPathOfServer = user_path
end

function NetIngUnionWallPhoto_ScenicSpot:SetUserPathOfServer_Account(user_path)
    self.userPathOfServer_Account = user_path
end

function NetIngUnionWallPhoto_ScenicSpot:GetPathOfServer(role_id, scenic_spot_id, pExtension)
    local extension = PhotoFileInfo.Extension
    if pExtension ~= nil then
        extension = pExtension
    end
    return self.userPathOfServer .. "/" .. role_id .. "/" .. scenic_spot_id .. "." .. extension
end

function NetIngUnionWallPhoto_ScenicSpot:GetPathOfServer_Account(account_id, scenic_spot_id)
    local extension = PhotoFileInfo.Extension
    return self.userPathOfServer_Account .. "/" .. account_id .. "/" .. scenic_spot_id .. "."
        .. extension
end

function NetIngUnionWallPhoto_ScenicSpot:GetTempDownloadRootPathOfLocal()
    return "TempUsedToDownloadUnionWallPhoto"
end

function NetIngUnionWallPhoto_ScenicSpot:GetTempDownloadPathOfLocal(photo_id, o_or_t, pExtension)
    local extension = PhotoFileInfo.Extension
    if pExtension ~= nil then
        extension = pExtension
    end
    local fileName = photo_id
    fileName = fileName .. "_" .. (o_or_t and "o" or "t") .. "." .. extension
    return self:GetTempDownloadPathOfLocal_FileName(fileName)
end

function NetIngUnionWallPhoto_ScenicSpot:GetTempDownloadPathOfLocal_FileName(file_name)
    return self:GetTempDownloadRootPathOfLocal() .. "/" .. file_name
end

function NetIngUnionWallPhoto_ScenicSpot:CheckExist(role_id, scenic_spot_id, exist_callback,
    error_callback, extension)
    NetIngScenicSpotPhotoNew.Ins():CheckExist(role_id, scenic_spot_id, exist_callback,
        error_callback, extension)
end

function NetIngUnionWallPhoto_ScenicSpot:StopOnBackToLogo()
    self.netIngTerminated = 1
    for _k, v in pairs(gCachedDownloadTaskRecordID) do
        CloudFile.CloudFileManager.Ins:StopTask(v)
        CloudFile.CloudFileManager.Ins._CloudFileCallbacks:UnregisterCallback(v)
    end
end
