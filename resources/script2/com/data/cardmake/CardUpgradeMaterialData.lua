-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/CardMake/CardUpgradeMaterialData.txt

CardUpgradeMaterialData = class("CardUpgradeMaterialData")

function CardUpgradeMaterialData:ctor(data, num)
    self:SetData(data, num)
end

function CardUpgradeMaterialData:SetData(data, num)
    self.id = data[1]
    self.oriNum = data[2]
    if not num then
        num = self.oriNum
    end
    self.itemData = ItemData.new("CardUpgrade", self.id)
    if num then
        self.itemData.num = num
    end
end
