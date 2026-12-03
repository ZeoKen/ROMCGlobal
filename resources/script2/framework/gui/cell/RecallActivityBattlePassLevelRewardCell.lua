-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallActivityBattlePassLevelRewardCell.txt

autoImport("ActivityBattlePassLevelRewardCell")
RecallActivityBattlePassLevelRewardCell = class("RecallActivityBattlePassLevelRewardCell",
    ActivityBattlePassLevelRewardCell)

function RecallActivityBattlePassLevelRewardCell:GetIsNormalRewardReceived(level)
    return RecallActivityBattlePassProxy.Instance:IsNormalRewardReceived(level)
end

function RecallActivityBattlePassLevelRewardCell:GetIsNormalRewardLocked(level)
    return RecallActivityBattlePassProxy.Instance:IsNormalRewardLocked(level)
end

function RecallActivityBattlePassLevelRewardCell:GetIsProRewardReceived(level)
    return RecallActivityBattlePassProxy.Instance:IsProRewardReceived(level)
end

function RecallActivityBattlePassLevelRewardCell:GetIsProRewardLocked(level)
    return RecallActivityBattlePassProxy.Instance:IsProRewardLocked(level)
end

function RecallActivityBattlePassLevelRewardCell:SetData(data)
    if not data then
        return
    end
    self.data = data
    self.level = data.Level
    self.levelLabel.text = "Lv." .. self.level
    do
        local basicRewardItem = data.NormalReward[1]
        local proRewardItem = data.AdvanceReward[1]
        if self.basicItemCell then
            local data2 = self.basicItemCell.data
            data2:ResetData(basicRewardItem[1], basicRewardItem[1])
            data2:SetItemNum(basicRewardItem[2])
            self.basicItemCell:SetData(data2)
        else
            self.basicItemCell = self:SetRewardIcon(basicRewardItem, self.basicHolder)
        end
        if self.advItemCell then
            local data2 = self.advItemCell.data
            data2:ResetData(proRewardItem[1], proRewardItem[1])
            data2:SetItemNum(proRewardItem[2])
            self.advItemCell:SetData(data2)
        else
            self.advItemCell = self:SetRewardIcon(proRewardItem, self.advHolder)
        end
        self:RefreshRecvState(self.level)
    end
end

function RecallActivityBattlePassLevelRewardCell:SetRewardIcon(data, holder)
    if data then
        local itemCell = ActivityBattlePassItemCell.new(holder)
        itemCell:AddCellClickEvent()
        local itemData = ItemData.new(data[1], data[1])
        itemData:SetItemNum(data[2])
        itemCell:SetData(itemData)
        return itemCell
    else
        return
    end
end

function RecallActivityBattlePassLevelRewardCell:UpdateBuyInfo()

end
