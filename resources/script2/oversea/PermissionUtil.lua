-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/OverSea/PermissionUtil.txt

PermissionUtil = {}
local isAndroid = RuntimePlatform.Android == Application.platform

function PermissionUtil.Access_SavePicToMediaStorage(callback)
    if BranchMgr.IsChina() then
        if PermissionUtil.Access_Camera() then
            return PermissionUtil.Access_WriteMediaStorage()
        else
            return false
        end
    end
    if not callback then
        return true
    end
    if isAndroid then
        callback()
    else
        callback()
    end
    return true
end

function PermissionUtil.Access_Camera()
    if isAndroid then
        helplog("Access_Camera")
    end
    return true
end

function PermissionUtil.Access_WriteMediaStorage()
    if isAndroid then
        helplog("Access_WriteMediaStorage")
    end
    return true
end

function PermissionUtil.Access_RecordAudio(callback)
    if not BranchMgr.IsChina() then
        if isAndroid then
            OverSeas_TW.OverSeasManager.GetInstance():AndroidPermissionAudio(function()
                callback()
            end)
        else
            callback()
        end
    end
    if isAndroid then
        helplog("Access_RecordAudio")
    end
    return true
end
