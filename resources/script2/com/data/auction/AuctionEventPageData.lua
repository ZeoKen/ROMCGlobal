-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Auction/AuctionEventPageData.txt

autoImport("AuctionEventData")
AuctionEventPageData = class("AuctionEventPageData")

function AuctionEventPageData:ctor(batchid, itemid, pageIndex, orderid)
    self.eventList = {}
    self.batchid = batchid
    self.orderid = orderid
    self.itemid = itemid
    self.id = pageIndex
end

function AuctionEventPageData:AddEvent(data)
    if not data then
        return
    end
    do
        local length = #self.eventList
        local event
        if not (GameConfig.Auction.FlowingWaterMaxCount <= length) then
            event = AuctionEventData.CreateAsArray(data)
            event:SetInfo(self.batchid, self.itemid, self.orderid)
            TableUtility.ArrayPushBack(self.eventList, event)
            return
        end
        local event2 = TableUtility.ArrayPopFront(self.eventList)
        if event2 then
            event2:Destroy()
        end
        event = AuctionEventData.CreateAsArray(data)
        event:SetInfo(self.batchid, self.itemid, self.orderid)
        TableUtility.ArrayPushBack(self.eventList, event)
    end
end

function AuctionEventPageData:GetEventList()
    return self.eventList
end

function AuctionEventPageData:Clear()
    for i = 1, #self.eventList do
        self.eventList[i]:Destroy()
    end
    TableUtility.ArrayClear(self.eventList)
end
