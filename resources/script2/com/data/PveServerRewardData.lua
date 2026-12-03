-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PveServerRewardData.txt

autoImport("PveDropItemData")
PveServerRewardData = class("PveServerRewardData")

function PveServerRewardData:ctor(serverdata)
    self.rewards = {}
    self.showtype = serverdata.showtype
    self.guaranteed = serverdata.guaranteed
    self.showcount = serverdata.showcount
    self:SetData(serverdata)
end

function PveServerRewardData:SetData(serverdata)
    self:_setItemInfo(serverdata.item)
    self:_setRewards(serverdata.rewardids)
end

function PveServerRewardData:_setItemInfo(itemInfo)
    if not itemInfo or not itemInfo.id or not (0 < itemInfo.id) then
        return
    end
    do
        local item = PveDropItemData.new("PveDropReward", itemInfo.id)
        item.num = itemInfo.count or 1
        item:SetType(self.showtype)
        item:SetGuaranteeInfo(self.guaranteed, self.showcount)
        self.rewards[#self.rewards + 1] = item
        if self.guaranteed and 0 < self.guaranteed then
            redlog("PveServerRewardData:_setItemInfo", itemInfo.id)
        end
    end
end

local rewardTeamids, rate = nil

function PveServerRewardData:_setRewards(rewardids)
    if not rewardids or not (0 < rewardids) then
        return
    end
    rewardTeamids = ItemUtil.GetRewardItemIdsByTeamId(rewardids)
    if not rewardTeamids then
        return
    end
    for _, data in pairs(rewardTeamids) do
        local item = PveDropItemData.new("PveDropReward", data.id)
        item.num = data.num
        item:SetType(self.showtype)
        if BranchMgr.IsJapan() then
            rate = data.jp_rate
        else
            rate = data.rate
        end
        if rate then
            item:SetRate(rate)
        end
        item:SetRange(data.minnum, data.maxnum)
        self.rewards[#self.rewards + 1] = item
    end
end

function PveServerRewardData:GetRewards()
    return self.rewards
end

function PveServerRewardData:HasGuaranteeInfo()
    return 0 < (self.guaranteed or 0)
end

function PveServerRewardData:GetGuaranteeRemainCount()
    if not self:HasGuaranteeInfo() then
        return nil
    end
    local remain = self.guaranteed
    remain = remain - (self.showcount or 0)
    return 0 < remain and remain or 0
end
