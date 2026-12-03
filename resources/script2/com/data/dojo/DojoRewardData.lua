-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Dojo/DojoRewardData.txt

DojoRewardData = class("DojoRewardData")

function DojoRewardData:ctor(data)
    self:SetData(data)
end

function DojoRewardData:SetData(data)
    self.id = data.id
    self.count = data.count
end
