-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Social/SocialRecallData.txt

SocialRecallData = class("SocialRecallData")

function SocialRecallData:ctor(data)
    self:SetData(data)
end

function SocialRecallData:SetData(data)
    self.guid = data.charid
end

function SocialRecallData:GetName()
    return Game.SocialManager:GetName(self.guid)
end
