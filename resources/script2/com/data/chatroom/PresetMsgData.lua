-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ChatRoom/PresetMsgData.txt

PresetMsgData = class("PresetMsgData")

function PresetMsgData:ctor(data)
    self:SetData(data)
end

function PresetMsgData:SetData(msg)
    self.msg = msg
end

function PresetMsgData:SetMsg(msg)
    self.msg = msg
end
