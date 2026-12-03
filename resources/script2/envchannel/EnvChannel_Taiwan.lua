-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/EnvChannel/EnvChannel_Taiwan.txt

local EnvChannel2 = EnvChannel
EnvChannel2.ChannelConfig.Develop = {
    Name = "Develop",
    ServerList = "Table_ServerList",
    ip = { "rohub-tw.vvv.io" },
    port = 6002
}
EnvChannel2.ChannelConfig.Release = {
    Name = "Release",
    ServerList = "Table_ServerList",
    ip = { "rom-prod-gateway.wegames.com.tw" },
    port = 8888
}
EnvChannel2.ChannelConfig.Alpha = {
    Name = "Alpha",
    ServerList = "Table_ServerList",
    ip = { "rom-release-gateway.wegames.com.tw" },
    port = 8888
}
EnvChannel2.ChannelConfig.Studio = {
    Name = "Studio",
    ServerList = "Table_ServerList",
    ip = { "rom-release-gateway.wegames.com.tw" },
    port = 8888
}
EnvChannel2.ChannelConfig.Oversea = {
    Name = "Oversea",
    ServerList = "Table_ServerList",
    ip = { "rohub-tw.vvv.io" },
    port = 6002
}
EnvChannel2.BranchBitValue[EnvChannel2.ChannelConfig.Oversea.Name] = 8
