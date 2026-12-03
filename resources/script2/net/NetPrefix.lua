-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Net/NetPrefix.txt

using("RO.Net")
autoImport("ProtobufPool")
require("Script.Net.NetConfig")
require("Script.Net.NetProtocol")
autoImport("protobuf")
if NetConfig.PBC then
    PbMgr = autoImport("PbMgr")
    PbMgr.InitPbs()
else
    require("Script.Net.Protos.Proto_Include")
    SceneUser_pb.UserAttr.PoolNum = 600
    SceneUser_pb.UserData.PoolNum = 600
    SceneUser2_pb.BufferData.PoolNum = 250
end
