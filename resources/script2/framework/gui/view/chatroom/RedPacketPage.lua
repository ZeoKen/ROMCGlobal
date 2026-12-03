-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ChatRoom/RedPacketPage.txt

autoImport("RedPacketCombineCell")
RedPacketPage = class("RedPacketPage", SubView)
local redPacketType = 4208
local numPerRow = 11

function RedPacketPage:Init()
    self.contentScrollView = self:FindGO("RedPacketScrollView", self.container.PopUpWindow):GetComponent(UIScrollView)
    self.emptyHint = self:FindGO("emptyHint", self.contentScrollView.gameObject)
end

function RedPacketPage:OnEnter()

end

function RedPacketPage:OnExit()

end

function RedPacketPage:TryInit()
    if self.inited then
        self:RefreshView()
    else
        self:InitView()
        self.inited = true
    end
end

function RedPacketPage:InitView()
    local data = ReusableTable.CreateTable()
    local container = self:FindGO("RedPacket_Container", self.container.PopUpWindow)
    data.wrapObj = container
    data.pfbNum = 4
    data.cellName = "RedPacketCombineCell"
    data.control = RedPacketCombineCell
    data.dir = 1
    self.itemWrapHelper = WrapCellHelper.new(data)
    self.itemWrapHelper:AddEventListener(MouseEvent.MouseClick, self.HandleClickItem, self)
    ReusableTable.DestroyTable(data)
    self:RefreshView()
end

function RedPacketPage:RefreshView()
    if not self.itemWrapHelper then
        return
    end
    do
        local bagTypes = GameConfig.PackageMaterialCheck.redpacket
        local items = ReusableTable.CreateArray()

        local function sortFunc(val, insertVal)
            local redPacketId = val.redPacketData.staticId
            local insertRedPacketId = insertVal.redPacketData.staticId
            local config = Table_RedPacket[redPacketId]
            local insertConfig = Table_RedPacket[insertRedPacketId]
            if not config or not insertConfig then
                return
            end
            local curChannel = ChatRoomProxy.Instance:GetChatRoomChannel()
            local channelMatch = 0 < TableUtility.ArrayFindIndex(config.channel, curChannel)
            local insertChannelMatch = 0
                < TableUtility.ArrayFindIndex(insertConfig.channel, curChannel)
            if not channelMatch or not insertChannelMatch then
                if channelMatch or insertChannelMatch then
                    return insertChannelMatch
                end
            end
            return insertRedPacketId < redPacketId
        end

        if not bagTypes or not (0 < #bagTypes) then
            local temp = BagProxy.Instance:GetBagItemsByType(redPacketType)
            for i = 1, #temp do
                TableUtility.InsertSort(items, temp[i], sortFunc)
            end
        else
            for i = 1, #bagTypes do
                local bagType = bagTypes[i]
                local temp = BagProxy.Instance:GetBagItemsByType(redPacketType, bagType)
                for j = 1, #temp do
                    TableUtility.InsertSort(items, temp[j], sortFunc)
                end
            end
        end
        if 0 < #items then
            self.emptyHint:SetActive(false)
        else
            self.emptyHint:SetActive(true)
        end
        local info = self:ReUniteCellData(items, numPerRow)
        self.itemWrapHelper:ResetDatas(info)
        ReusableTable.DestroyAndClearArray(items)
    end
end

function RedPacketPage:HandleClickItem(cellCtrl)
    local itemData = cellCtrl.data
    if not itemData or cellCtrl:CheckIfItemInvalid(itemData) then
        return
    end
    do
        local config = Table_RedPacket[itemData.staticData.id]
        if not config or config.source ~= "gvg_new" then
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.RedPacketSendView, viewdata = itemData })
        else
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                { view = PanelConfig.GVGRedPacketSendView, viewdata = itemData })
        end
    end
end

function RedPacketPage:ReUniteCellData(datas, perRowNum)
    local list = {}
    if not datas then
        return list
    end
    for i = 1, #datas do
        local i1 = math.floor((i - 1) / perRowNum) + 1
        local i2 = math.floor((i - 1) % perRowNum) + 1
        list[i1] = list[i1] or {}
        list[i1][i2] = datas[i]
    end
    return list
end
