-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/CardMake/CardMakeMaterialData.txt

CardMakeMaterialData = class("CardMakeMaterialData")

function CardMakeMaterialData:ctor(data, slotId)
    self:SetData(data)
    self.slotId = slotId
end

function CardMakeMaterialData:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.id = data.id
    self.itemData = ItemData.new("CardMake", self.id)
    self.checkPackage = data.checkPackage
    if data.num then
        self.itemData.num = data.num
        self.costNum = data.num
    end
    self:UpdateOwnNum()
    self.isExtra = data.isExtra
end

function CardMakeMaterialData:UpdateOwnNum()
    if not self.data or not self.data.extraItems then
        return
    end
    do
        local ownNum = 0
        for i = 1, #self.data.extraItems do
            local id = self.data.extraItems[i]
            local bagNum = nil
            if id == GameConfig.MoneyId.Zeny then
                bagNum = MyselfProxy.Instance:GetROB()
            else
                bagNum = CardMakeProxy.Instance:GetItemNumByStaticIDExceptFavoriteCard(id,
                    self.checkPackage)
            end
            ownNum = ownNum + bagNum
        end
        self.ownNum = ownNum
    end
end
