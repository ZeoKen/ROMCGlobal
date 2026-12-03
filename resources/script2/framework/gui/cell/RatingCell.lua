-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RatingCell.txt

autoImport("BaseCell")
autoImport("ColliderItemCell")
RatingCell = class("RatingCell", BaseCell)
local RewardStatus = {
    None = SceneUser2_pb.EREWEARD_STATUS_MIN,
    CanGet = SceneUser2_pb.EREWEARD_STATUS_CAN_GET,
    Get = SceneUser2_pb.EREWEARD_STATUS_GET
}

function RatingCell:Init()
    self.medal = self:FindGO("medal"):GetComponent(UIMultiSprite)
    self.title = self:FindGO("title"):GetComponent(UILabel)
    self.rewardItem = self:FindGO("rewardItem"):GetComponent(UIButton)
    self.receiveLabel = self:FindGO("receiveLabel"):GetComponent(UILabel)
    self.time = self:FindGO("completeTime"):GetComponent(UILabel)
    self.rewardsp = self:FindGO("buttonsp"):GetComponent(UISprite)
    self:AddEvent()
end

local ratinglist = GameConfig.EVA.time_rank_desc

function RatingCell:AddEvent()
    self:AddButtonEvent("rewardItem",
        function(obj)
            if not self.status or self.status ~= RewardStatus.CanGet then
                self:sendNotification(UIEvent.JumpPanel,
                    { view = PanelConfig.RatingRewardPreview, viewdata = ratinglist[self.id] })
                return
            end
            ServiceNUserProxy.Instance:CallAltmanRewardUserCmd(nil, nil, self.rewardid)
        end)
end

function RatingCell:SetData(data)
    if not data then
        return
    end
    self.id = data.id
    self.medal.CurrentState = data.id - 1
    self.rewardid = data.reward
    self.status = DungeonProxy.Instance:GetRewardStatus(self.rewardid)
    self.title.text = data.title
    self.time.text = string.format(ZhString.EVA_CompleteTime, data.time)
    self.rewardsp.spriteName = data.rewardicon
    if self.status then
        if self.status == RewardStatus.Get then
            self.rewardItem.gameObject:SetActive(false)
            self.receiveLabel.text = ZhString.EVA_ReceivedReward
            self.receiveLabel.gameObject:SetActive(true)
            self.rewardsp.color = Color(1, 1, 1)
        elseif self.status == RewardStatus.CanGet then
            self.rewardItem.enabled = true
            self.rewardItem.gameObject:SetActive(true)
            self.receiveLabel.gameObject:SetActive(false)
            self.rewardsp.color = Color(1, 1, 1)
        elseif self.status == RewardStatus.None then
            self.rewardItem.enabled = true
            self.rewardItem.gameObject:SetActive(true)
            self.receiveLabel.gameObject:SetActive(false)
            self.rewardsp.color = Color(1, 1, 1)
        end
    else
        self.rewardItem.enabled = true
        self.rewardItem.gameObject:SetActive(true)
        self.receiveLabel.gameObject:SetActive(false)
        self.rewardsp.color = Color(0.00392156862745098, 0.00784313725490196, 0.011764705882352941)
    end
end

function RatingCell:ClickItem(cell)
    local data = cell.data
    if data == nil then
        self:ShowItemTip()
        return
    end
    local sdata = {
        itemdata = data,
        funcConfig = {},
        ignoreBounds = ignoreBounds,
        hideGetPath = true
    }
    self:ShowItemTip(sdata, self.tipstick, NGUIUtil.AnchorSide.Left, { -212, 0 })
end
