-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/NetConfig_Japan.txt

local NetConfig2 = NetConfig
NetConfig2.PUBLIC_GAME_SERVER_IP = ""
NetConfig2.PUBLIC_GAME_SERVER_PORT = 0
NetConfig2.PrivateAuthServerUrl = ""
NetConfig2.PrivateAuthServerUrlPort = 0
NetConfig2.PrivateAuthServerUrl = ""
NetConfig2.PrivateAuthServerUrlPort = 0
NetConfig2.PrivateGameServerUrl = "47.102.102.204"
NetConfig2.PrivateGameServerUrlPort = 6001
NetConfig2.AnnounceAddress = "jp-cdn.ro.com/notice"
if HttpOperationJson.Instance then
    local urls = StringUtil.Json2Lua(HttpOperationJson.Instance.rawString).urls
    NetConfig2.NewAccessTokenAuthHost = urls
end
