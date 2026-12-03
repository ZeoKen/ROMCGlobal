-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AECardResource.txt

AECardResource = class("AECardResource")

function AECardResource:ctor(data)
    self:SetData(data)
end

function AECardResource:SetData(data)
    if nil ~= data then
        self.cardtype = data.cardtype
        self.url = data.url
    end
end
