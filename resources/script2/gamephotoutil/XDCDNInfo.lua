-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/GamePhotoUtil/XDCDNInfo.txt

if not BranchMgr.IsChina() then
    autoImport("GoogleStorageConfig")
end
XDCDNInfo = {}
local FILE_SERVER_URL_S = "https://ro.xdcdn.net"
local FILE_SERVER_URL = "http://ro.xdcdn.net"
local COS_FILE_SERVER_URL_S = "https://ro-tf.xdcdn.net"
local COS_FILE_SERVER_URL = "http://ro-tf.xdcdn.net"

local function GetChinaFileServerURL(runtimePlatform)
    if runtimePlatform == RuntimePlatform.Android
        or runtimePlatform == RuntimePlatform.WindowsEditor then
        return COS_FILE_SERVER_URL
    else
        return COS_FILE_SERVER_URL_S
    end
end

function XDCDNInfo.GetSecureFileServerURL()
    if BranchMgr.IsChina() then
        return COS_FILE_SERVER_URL_S
    else
        return FILE_SERVER_URL_S
    end
end

function XDCDNInfo.GetFileServerURL()
    if BranchMgr.IsChina() then
        return GetChinaFileServerURL(ApplicationInfo.GetRunPlatform())
    else
        return GoogleStorageConfig.googleStorageDownLoad
    end
end

function XDCDNInfo.GetAudioServerURL()
    if BranchMgr.IsJapan() then
        return RO.Config.BuildBundleEnvInfo.ResCDN .. "assets"
    end
    if BranchMgr.IsChina() then
        return COS_FILE_SERVER_URL_S
    else
        return FILE_SERVER_URL_S
    end
end

function XDCDNInfo.GetVideoServerURL()
    if BranchMgr.IsChina() then
        return GetChinaFileServerURL(ApplicationInfo.GetRunPlatform())
    end
    return BranchMgr.IsKorea() and "http://kr-cdn.ro.com"
        or GoogleStorageConfig.googleStorageDownLoad
end
