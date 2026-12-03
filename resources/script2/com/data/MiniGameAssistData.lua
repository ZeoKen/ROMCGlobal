-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/MiniGameAssistData.txt

MiniGameAssistData = class("MiniGameAssistData")

function MiniGameAssistData:ctor(serverdata)
    self.type = serverdata.type
    self.count = serverdata.count
    self.effect = serverdata.effect
end
