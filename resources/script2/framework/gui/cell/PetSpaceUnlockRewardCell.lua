-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetSpaceUnlockRewardCell.txt

local BaseCell = autoImport("BaseCell")
autoImport("PetSpaceRewardCell")
PetSpaceUnlockRewardCell = class("PetSpaceUnlockRewardCell", BaseCell)

function PetSpaceUnlockRewardCell:Init()
    self.Desc = self:FindComponent("Desc", UILabel)
    self.RewardGrid = self:FindComponent("RewardGrid", UIGrid)
    self.RewardGrid = UIGridListCtrl.new(self.RewardGrid, PetSpaceRewardCell, "PetSpaceRewardCell")
end

function PetSpaceUnlockRewardCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    if data.desc then
        self.Desc.text = data.desc
        UIUtil.FitLabelHeight(self.Desc, 315)
    end
    if data.rewards and 0 < #data.rewards then
        self.RewardGrid:ResetDatas(data.rewards)
    end
end
