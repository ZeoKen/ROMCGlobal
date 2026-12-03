-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/EnvChannel/EnvChannel_NA.txt

local EnvChannel2 = EnvChannel
EnvChannel2.ChannelConfig.Develop = {
    Name = "Develop",
    ServerList = "Table_ServerList",
    ip = { "kr-gateway.vvv.io" },
    port = 8888
}
EnvChannel2.ChannelConfig.Release = {
    Name = "Release",
    ServerList = "Table_ServerList",
    ip = { "kr-prod-gateway.ro.com" },
    port = 8888
}
EnvChannel2.ChannelConfig.Alpha = {
    Name = "Alpha",
    ServerList = "Table_ServerList",
    ip = { "gstar-gateway.kr.mmo.ro.com" },
    port = 8888
}
EnvChannel2.ChannelConfig.Studio = {
    Name = "Studio",
    ServerList = "Table_ServerList",
    ip = { "104.199.150.66" },
    port = 8888
}
EnvChannel2.ChannelConfig.Oversea = {
    Name = "Oversea",
    ServerList = "Table_ServerList_Oversea",
    ip = { "rohub-na.vvv.io" },
    port = 5222
}
EnvChannel2.BranchBitValue[EnvChannel2.ChannelConfig.Oversea.Name] = 8
EnvChannel2.Channel = EnvChannel2.ChannelConfig.Oversea
