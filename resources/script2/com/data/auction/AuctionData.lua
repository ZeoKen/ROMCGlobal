-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Auction/AuctionData.txt

autoImport("AuctionItemData")
AuctionData = class("AuctionData")

function AuctionData:ctor(data)
    self.itemList = {}
end

function AuctionData:SetData(serverData)
    if not serverData then
        return
    end
    self.batchId = serverData.batchid
    TableUtility.ArrayClear(self.itemList)
    for i = 1, #serverData.iteminfos do
        local data = AuctionItemData.new(serverData.iteminfos[i])
        TableUtility.ArrayPushBack(self.itemList, data)
    end
end

function AuctionData:UpdateItemInfo(serverData)
    for i = 1, #self.itemList do
        local data = self.itemList[i]
        if data.orderid == AuctionProxy.GetOrderID(serverData.signup_id, serverData.itemid) then
            data:SetData(serverData)
            break
        end
    end
end

function AuctionData:SetNextInfo(serverData)
    self.nextStartTime = serverData.start_time
    self.lastOrderid = AuctionProxy.GetOrderID(serverData.last_signup_id, serverData.last_itemid)
    self.nextOrderid = AuctionProxy.GetOrderID(serverData.signup_id, serverData.itemid)
end

function AuctionData:ClearNextInfo()
    self.lastOrderid = nil
    self.nextOrderid = nil
end

function AuctionData:SetFinishTime(time)
    self.finishTime = time
end

function AuctionData:CreateEventPool(keyLimit, containerLimit)
    if self.eventPool == nil then
        self.eventPool = LuaLRUKeyTable.new(keyLimit, 1)
        self.containerLimit = containerLimit
    end
end

function AuctionData:ClearEventPool()
    if self.eventPool then
        self.eventPool:Clear()
    end
end

function AuctionData:DestoryEventPool()
    self:ClearEventPool()
    self.eventPool = nil
end

function AuctionData:TryGetPage(itemid, pageIndex, orderid, originOrder)
    local page, element = self:PureGetPage(orderid, pageIndex)
    if page == nil then
        ServiceAuctionCCmdProxy.Instance:CallReqAuctionFlowingWaterCCmd(self.batchId, itemid,
            pageIndex, nil, originOrder)
    end
    return page, element
end

function AuctionData:PureGetPage(orderid, pageIndex, isAutoCreateElement)
    if not self.eventPool then
        return nil
    end
    local element = self.eventPool:TryGetValueNoRemove(orderid)
    if element ~= nil then
        return self:GetPageData(element, pageIndex), element
    end
    if isAutoCreateElement then
        element = SimpleLuaLRU.new(self.containerLimit)
        self.eventPool:Add(orderid, element)
        return self:GetPageData(element, pageIndex), element
    else
        return nil
    end
end

function AuctionData:GetItemList()
    return self.itemList
end

function AuctionData:GetAuctionItemData(orderid)
    for i = 1, #self.itemList do
        if self.itemList[i].orderid == orderid then
            return self.itemList[i]
        end
    end
    return nil
end

function AuctionData:GetPageData(pagePool, pageIndex)
    local objs = pagePool:GetObjs()
    for i = 1, #objs do
        if objs[i].id == pageIndex then
            return objs[i]
        end
    end
    return nil
end

function AuctionData:GetNextStartTime()
    return self.nextStartTime or ServerTime.CurServerTime() / 1000
end

function AuctionData:GetFinishTime()
    return self.finishTime
end
