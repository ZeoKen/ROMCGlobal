-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ActivityEvent/AELotteryDiscountData.txt

AELotteryDiscountData = class("AELotteryDiscountData")
AELotteryDiscountData.CoinType = {
    Coin = ActivityEvent_pb.ECoinType_Coin,
    Ticket = ActivityEvent_pb.ECoinType_Ticket
}

function AELotteryDiscountData:ctor(data)
    self:SetData(data)
end

function AELotteryDiscountData:SetData(data)
    if data ~= nil then
        self.id = data.id
        self.beginTime = data.begintime
        self.endTime = data.endtime
        local discount = data.lotterydiscount
        self.type = discount.lotterytype
        self.cointype = discount.cointype
        self.usertype = discount.usertype
        self.discount = discount.discount
        self.count = discount.count
        self.yearmonth = discount.yearmonth
        self.year = math.floor(self.yearmonth / 100)
        self.month = self.yearmonth % 100
        self.usedCount = 0
    end
end

function AELotteryDiscountData:SetUsedCount(count)
    self.usedCount = count
end

function AELotteryDiscountData:IsInActivity()
    if self.beginTime == nil or self.endTime == nil then
        return true
    end
    local server = ServerTime.CurServerTime() / 1000
    return self.beginTime <= server and server <= self.endTime
end

function AELotteryDiscountData:GetDiscount()
    return (not self:IsInActivity() or self.count == 0 or not (self.usedCount < self.count)) and 100
        or self.discount
end
