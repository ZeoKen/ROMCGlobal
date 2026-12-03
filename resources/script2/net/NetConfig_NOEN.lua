-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/NetConfig_NOEN.txt

local NetConfig2 = NetConfig
NetConfig2.PrivateGameServerUrl = "47.102.102.204"
NetConfig2.PrivateGameServerUrlPort = 6006
NetConfig2.AnnounceAddress = "storage.googleapis.com/ro-noen-notice"
if HttpOperationJson.Instance then
    local urls = StringUtil.Json2Lua(HttpOperationJson.Instance.rawString).urls
    NetConfig2.NewAccessTokenAuthHost = urls
end
