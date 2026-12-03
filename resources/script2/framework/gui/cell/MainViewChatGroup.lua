-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MainViewChatGroup.txt

autoImport("MainViewChatCell")
local baseCell = autoImport("BaseCell")
MainViewChatGroup = class("MainViewChatGroup", baseCell)
MainViewChatGroup.rid = ResourcePathHelper.UICell("MainViewChatCell")
MainViewChatGroup.LevelCount = { [1] = 0, [2] = 3, [3] = 5, [4] = 18 }

function MainViewChatGroup:Init()
    self:FindObjs()
    self:InitShow()
end

function MainViewChatGroup:FindObjs()
    self.table = self:FindGO("Table"):GetComponent(UITable)
    self.emptyTip = self:FindGO("EmptyTip"):GetComponent(UILabel)
end

function MainViewChatGroup:InitShow()
    self.chatCellList = {}
    self:SetTweenLevel(1)
end

function MainViewChatGroup:SetData(channel)
    self.data = channel
    local channelName = ChatRoomProxy.Instance.channelNames[channel]
    if channelName then
        self.emptyString = string.format(ZhString.Chat_ScrollScreenEmpty, channelName)
    else
        self.emptyString = ZhString.Chat_ScreenEmpty
    end
    self:Update()
end

function MainViewChatGroup:Update()
    local _ChatRoomProxy = ChatRoomProxy.Instance
    local datas = _ChatRoomProxy:GetMessagesByChannel(self.data)
    if datas == nil then
        datas = _ChatRoomProxy:GetScrollScreenContents()
    end
    local isEmpty = true
    local index = 0
    local dataIndex = #datas
    while index < self.LevelCount[self.tweenLevel] do
        local data = datas[dataIndex]
        dataIndex = dataIndex - 1
        if data then
            local cellType = data:GetCellType()
            local channel = data:GetChannel()
            if not data.isHideInSimplify then
                isEmpty = false
                index = index + 1
                self.chatCellList[index]:SetData(data:GetMainViewText())
            end
        else
            index = index + 1
            self.chatCellList[index]:SetData("")
        end
    end
    if isEmpty then
        self.emptyTip.text = self.emptyString
    else
        self.emptyTip.text = ""
        self:Refresh()
    end
end

function MainViewChatGroup:SetTweenLevel(tweenLevel)
    if self.tweenLevel == tweenLevel then
        return
    end
    self.tweenLevel = tweenLevel
    do
        local cellCount = #self.chatCellList
        if not (cellCount < self.LevelCount[tweenLevel]) then
            self:SetData(self.data)
            return
        end
        local tableObj = self.table.gameObject
        for i = cellCount + 1, self.LevelCount[tweenLevel] do
            local obj = self:CreateObj(self.rid, tableObj)
            obj.name = "MainViewChatCell" .. i
            local cell = MainViewChatCell.new(obj)
            self.chatCellList[i] = cell
        end
        self:SetData(self.data)
    end
end

function MainViewChatGroup:Refresh()
    self.table:Reposition()
end
