-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Msg/MsgData.txt

MsgData = class("MsgData")

function MsgData:ctor(title, text, params)
    self.title = title
    self.text = text
    self.params = params
    self.parsed = false
end
