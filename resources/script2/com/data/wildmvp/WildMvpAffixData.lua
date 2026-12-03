-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/WildMvp/WildMvpAffixData.txt

WildMvpAffixData = class("WildMvpAffixData")

function WildMvpAffixData:ctor(staticData)
    self:SetData(staticData)
end

function WildMvpAffixData:SetData(staticData)
    self.id = staticData.id
    self.staticData = staticData
end
