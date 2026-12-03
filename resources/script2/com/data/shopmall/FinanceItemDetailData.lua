-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ShopMall/FinanceItemDetailData.txt

FinanceItemDetailData = class("FinanceItemDetailData")

function FinanceItemDetailData:ctor(data)
    self:SetData(data)
end

function FinanceItemDetailData:SetData(data)
    self.itemid = data.item_id
    self.ratio = data.ratio
end

function FinanceItemDetailData:SetRankType(rankType)
    self.rankType = rankType
end
