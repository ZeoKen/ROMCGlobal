-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ShopMall/ExchangeBriefBuyData.txt

ExchangeBriefBuyData = class("ExchangeBriefBuyData")

function ExchangeBriefBuyData:ctor(data)
    self:SetData(data)
end

function ExchangeBriefBuyData:SetData(data)
    self.name = data.name
    self.time = data.time
end
