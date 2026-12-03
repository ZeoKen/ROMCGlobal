-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/RecallCatchUpProxy.txt

RecallCatchUpProxy = class("RecallCatchUpProxy", pm.Proxy)
RecallCatchUpProxy.Instance = nil
RecallCatchUpProxy.NAME = "RecallCatchUpProxy"
RecallCatchUpProxy.ShopType = 20326
RecallCatchUpProxy.ShopID = 1

function RecallCatchUpProxy:ctor(proxyName, data)
    self.proxyName = proxyName or RecallCatchUpProxy.NAME
    if RecallCatchUpProxy.Instance == nil then
        RecallCatchUpProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self:Init()
end

function RecallCatchUpProxy:Init()
    self.staticCatchUpData = {}
    self.latestCatchUpData = nil
    self:InitStaticData()
end

function RecallCatchUpProxy:InitStaticData()
    if not Table_UserRecall_CatchUp then
        redlog("表格不存在 Table_UserRecall_CatchUp")
        return
    end
    self.staticCatchUpData = {}
    for configId, config in pairs(Table_UserRecall_CatchUp) do
        local index = config.Index
        if index then
            if config.Deposit or config.ShopID then
                if not self.staticCatchUpData[index] then
                    self.staticCatchUpData[index] = {}
                end
                local depositData = {
                    configId = configId,
                    config = config,
                    depositID = config.Deposit,
                    shopID = RecallCatchUpProxy.ShopID,
                    shopType = RecallCatchUpProxy.ShopType,
                    shopItemID = config.ShopID
                }
                table.insert(self.staticCatchUpData[index], depositData)
            end
        end
    end
end

function RecallCatchUpProxy:UpdateCatchUpData(data)
    if not data then
        redlog("RecallCatchUpProxy:UpdateCatchUpData 参数无效", data)
        return
    end
    self.latestCatchUpData = nil
    local maxIndex = -1
    if not data.adv_pass then
        xdlog("RecallCatchUpProxy:UpdateCatchUpData 最新数据",
            TableUtil.Print(self.latestCatchUpData))
        return
    end
    for i, passData in ipairs(data.adv_pass) do
        if passData.index and maxIndex < passData.index then
            local actualIndex = RecallInfoProxy.Instance:GetIndex(passData.index + 1)
                or passData.index
            local endTime = passData.end_time
            if passData.start_time and RecallInfoProxy.Instance then
                local continueDay = RecallInfoProxy.Instance:GetContinueDay("CatchUp", actualIndex)
                if continueDay then
                    endTime = ClientTimeUtil.GetDailyRefreshTimeByTimeStamp(passData.start_time
                        + continueDay * 86400)
                end
            end
            maxIndex = passData.index
            self.latestCatchUpData = {
                index = passData.index,
                start_time = passData.start_time,
                end_time = endTime
            }
        end
    end
    xdlog("RecallCatchUpProxy:UpdateCatchUpData 最新数据", TableUtil.Print(self.latestCatchUpData))
end

function RecallCatchUpProxy:GetLatestCatchUpData()
    return self.latestCatchUpData
end

function RecallCatchUpProxy:GetStaticCatchUpData(index)
    return self.staticCatchUpData[index] or {}
end

function RecallCatchUpProxy:GetDisplayInfo()
    local latestCatchUpData = self.latestCatchUpData
    if not latestCatchUpData then
        return { startTime = 0, endTime = 0 }
    end
    local tbl = {}
    tbl.startTime = latestCatchUpData.start_time or 0
    tbl.endTime = latestCatchUpData.end_time or 0
    return tbl
end

function RecallCatchUpProxy:HasServerData()
    return self.latestCatchUpData ~= nil
end

function RecallCatchUpProxy:IsActivityEnded()
    local latestCatchUpData = self.latestCatchUpData
    if not latestCatchUpData then
        return true
    end
    local currentTime = ServerTime.CurServerTime() / 1000
    return not latestCatchUpData.end_time or not (currentTime < latestCatchUpData.end_time)
end

function RecallCatchUpProxy:GetCatchUpDataFirst()
    return self.latestCatchUpData
end

function RecallCatchUpProxy:RequestCatchUpData()
    ServiceRecallCCmdProxy.Instance:CallCatchUpQueryInfoRecallCmd()
end

function RecallCatchUpProxy:GetDisplayDataList()
    local dataList = {}
    local latestCatchUpData = self.latestCatchUpData
    if not latestCatchUpData then
        return dataList
    end
    do
        local latestIndex = latestCatchUpData.index
        local staticDataArray = self:GetStaticCatchUpData(latestIndex + 1)
        if not staticDataArray or not (0 < #staticDataArray) then
            return dataList
        end
        for _, staticData in ipairs(staticDataArray) do
            if staticData.depositID then
                local depositConfig = Table_Deposit and Table_Deposit[staticData.depositID]
                if depositConfig then
                    table.insert(dataList,
                        {
                            index = latestIndex,
                            depositID = staticData.depositID,
                            depositConfig = depositConfig,
                            catchUpData = latestCatchUpData,
                            startTime = latestCatchUpData.start_time,
                            configId = staticData.configId,
                            staticConfig = staticData.config
                        })
                end
            elseif staticData.shopItemID then
                local shopType = staticData.shopType or RecallCatchUpProxy.ShopType
                local shopID = staticData.shopID or RecallCatchUpProxy.ShopID
                local shopItemData = ShopProxy.Instance:GetShopItemDataByTypeId(shopType, shopID,
                    staticData.shopItemID)
                if shopItemData and not shopItemData.menuHide then
                    table.insert(dataList,
                        {
                            index = latestIndex,
                            shopType = shopType,
                            shopID = shopID,
                            shopItemID = staticData.shopItemID,
                            shopItemData = shopItemData,
                            catchUpData = latestCatchUpData,
                            startTime = latestCatchUpData.start_time,
                            configId = staticData.configId,
                            staticConfig = staticData.config
                        })
                end
            end
        end
    end
    return dataList
end

function RecallCatchUpProxy:QueryShopConfig()
    local latestCatchUpData = self.latestCatchUpData
    if not latestCatchUpData then
        return
    end
    local staticDataArray = self:GetStaticCatchUpData(latestCatchUpData.index + 1)
    for _, staticData in ipairs(staticDataArray) do
        if staticData.shopItemID then
            HappyShopProxy.Instance:InitShop(nil, RecallCatchUpProxy.ShopID,
                RecallCatchUpProxy.ShopType)
            return
        end
    end
end
