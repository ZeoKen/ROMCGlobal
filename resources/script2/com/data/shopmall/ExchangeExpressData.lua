-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ShopMall/ExchangeExpressData.txt

ExchangeExpressData = class("ExchangeExpressData")

function ExchangeExpressData:ctor(data)
    self:SetData(data)
end

function ExchangeExpressData:SetData(data)
    self.id = data.id
    self.itemid = data.itemid
    if not data.itemdata or not data.itemdata.base or data.itemdata.base.id == 0 then
        self.itemData = ItemData.new("ExchangeLog", self.itemid)
    else
        self.itemData = ItemData.new(data.itemdata.base.guid, data.itemdata.base.id)
        self.itemData:ParseFromServerData(data.itemdata)
    end
    self.itemData.num = data.count
    self.sendername = data.sendername
    self.anonymous = data.anonymous
    self.content = data.content
    self.background = data.background
    self.senderserverid = data.senderserverid
end

function ExchangeExpressData:GetId()
    return self.id
end

function ExchangeExpressData:GetItemData()
    return self.itemData
end

function ExchangeExpressData:GetSenderName()
    return self.sendername or ""
end

function ExchangeExpressData:GetAnonymous()
    return self.anonymous
end

function ExchangeExpressData:GetContent()
    return self.content or ""
end

function ExchangeExpressData:GetBg()
    return self.background or 1
end

function ExchangeExpressData:GetSenderServerId()
    return self.senderserverid
end
