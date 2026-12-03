-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/TipoffReason.txt

TipoffReason = class("TipoffReason")

function TipoffReason:ctor(server_data)
    self.reason_id = server_data.reason_id
    self.data = server_data.data
    self.report_count = server_data.report_count
end
