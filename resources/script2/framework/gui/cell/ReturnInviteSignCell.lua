-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteSignCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteSignCell = class("ReturnInviteSignCell", BaseCell)
autoImport("ItemCell")
local STATE_RECEIVED = 1
local STATE_CLAIMABLE = 2
local STATE_LOCKED = 3

function ReturnInviteSignCell:Init()
    ReturnInviteSignCell.super.Init(self)
    self:FindObjs()
end

function ReturnInviteSignCell:FindObjs()
    self.finishLabel = self:FindGO("FinishLabel")
    self.receiveLabel = self:FindGO("ReceiveLabel")
    self.dayLabel = self:FindGO("DayLabel")
    self.dayLabelComp = self.dayLabel:GetComponent(UILabel)
    self.check = self:FindGO("Check")
    self.redTip = self:FindGO("RedTip")
    self.rewardContainer = self:FindGO("RewardContainer")
    self.rewardWidget = self.rewardContainer:GetComponent(UIWidget)
    local itemGo = self:FindGO("ItemCell", self.gameObject)
    if itemGo then
        self.itemCell = ItemCell.new(itemGo)
    end
    self:AddClickEvent(self.rewardContainer,
        function()
            if self.itemCell and self.itemCell.data then
                local tipData = { funcConfig = {}, itemdata = self.itemCell.data }
                self:ShowItemTip(tipData, self.itemCell.icon, NGUIUtil.AnchorSide.Center,
                    { -300, -37 })
            end
        end)
    self:AddClickEvent(self.gameObject,
        function()
            if self.claimable then
                self:PassEvent(ReturnInviteEvent.ClickSign, self)
            end
        end)
end

function ReturnInviteSignCell:SetData(data)
    self.data = data
    local reward = data.rewards and data.rewards[1]
    if self.itemCell then
        local itemData = reward and reward.itemData
        if itemData then
            itemData:SetItemNum(reward.num)
        end
        self.itemCell:SetData(itemData)
    end
    local received = data.state == STATE_RECEIVED
    local claimable = data.state == STATE_CLAIMABLE
    self.claimable = claimable
    self.finishLabel:SetActive(received)
    self.receiveLabel:SetActive(claimable)
    self.dayLabel:SetActive(data.state == STATE_LOCKED)
    if data.state == STATE_LOCKED then
        self.dayLabelComp.text = string.format(ZhString.ReturnInvite_SignDay, data.day)
    end
    if self.rewardWidget then
        self.rewardWidget.alpha = received and 0.6 or 1
    end
    self.check:SetActive(received)
    if self.redTip then
        self.redTip:SetActive(claimable)
    end
end
