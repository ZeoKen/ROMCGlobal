-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ShopMall/FinanceItemData.txt

autoImport("FinanceItemDetailData")
FinanceItemData = class("FinanceItemData")
local _ArrayClear = TableUtility.ArrayClear
local _ArrayPushBack = TableUtility.ArrayPushBack

function FinanceItemData:ctor(data)
    self.detailList = {}
    self:SetData(data)
end

function FinanceItemData:SetData(data)
    self.itemid = data.item_id
    self.ratio = data.ratio
    self.price = data.price
    self:SetChoose(false)
end

function FinanceItemData:SetInfo(rankType, dateType)
    self.rankType = rankType
    self.dateType = dateType
end

function FinanceItemData:SetDetail(list)
    self.maxDetailRatio = nil
    self.minDetailRatio = nil
    _ArrayClear(self.detailList)
    for i = 1, #list do
        local data = FinanceItemDetailData.new(list[i])
        data:SetRankType(self.rankType)
        _ArrayPushBack(self.detailList, data)
        local ratio = data.ratio
        if self.maxDetailRatio == nil or self.maxDetailRatio < ratio then
            self.maxDetailRatio = ratio
        end
        if self.minDetailRatio == nil or ratio < self.minDetailRatio then
            self.minDetailRatio = ratio
        end
    end
end

function FinanceItemData:SetNextValidTime(time)
    self.callTime = UnityUnscaledTime + time
end

function FinanceItemData:SetChoose(isChoose)
    self.isChoose = isChoose
end

function FinanceItemData:CheckCanCall()
    return self.callTime == nil or self.callTime <= UnityUnscaledTime
end

function FinanceItemData:GetItemData()
    if self.itemData == nil then
        self.itemData = ItemData.new("FinanceItemData", self.itemid)
    end
    return self.itemData
end

function FinanceItemData:GetDetailList()
    return self.detailList
end

function FinanceItemData:GetMaxDetailRatio()
    return self.maxDetailRatio or 0
end

function FinanceItemData:GetMinDetailRatio()
    return self.minDetailRatio or 0
end

function FinanceItemData:GetMiddleDetailRatio()
    return (self.maxDetailRatio == nil or self.minDetailRatio == nil) and 0
        or (self.maxDetailRatio + self.minDetailRatio) / 2
end
