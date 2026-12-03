-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CommonRewardCell.txt

local BaseCell = autoImport("BaseCell")
CommonRewardCell = class("CommonRewardCell", BaseCell)

function CommonRewardCell:Init()
    self.rewardIcon = self:FindComponent("RewardIcon", UISprite)
    self.rewardLabel = self:FindComponent("RewardLabel", UILabel)
end

function CommonRewardCell:SetData(data)
    self.data = data
    if data.multiRewardMark then
        self.rewardLabel.gameObject:SetActive(false)
        self.rewardIcon.gameObject:SetActive(false)
    else
        self.rewardLabel.gameObject:SetActive(true)
        self.rewardIcon.gameObject:SetActive(true)
        local num = data.num or 1
        self.rewardLabel.text = data.NameZh .. "x" .. tostring(num)
        IconManager:SetItemIcon(data.Icon, self.rewardIcon)
        if data.Icon == "item_300" or data.Icon == "item_400" then
            self.rewardIcon.width = 42
            self.rewardIcon.height = 42
        else
            self.rewardIcon.width = 35
            self.rewardIcon.height = 35
        end
    end
end
