-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallActivityBattlePassNextLevelRewardCell.txt

autoImport("RecallActivityBattlePassLevelRewardCell")
RecallActivityBattlePassNextLevelRewardCell = class("RecallActivityBattlePassNextLevelRewardCell",
    RecallActivityBattlePassLevelRewardCell)

function RecallActivityBattlePassNextLevelRewardCell:FindObjs()
    RecallActivityBattlePassNextLevelRewardCell.super.FindObjs(self)
    local basic = self:FindGO("Basic")
    self.basicTitleBg = self:FindGO("titleBg", basic)
end

function RecallActivityBattlePassNextLevelRewardCell:RefreshRecvState(level)
    RecallActivityBattlePassNextLevelRewardCell.super.RefreshRecvState(self, level)
    local isBasicReceived = self:GetIsNormalRewardReceived(level)
    local isAdvReceived = self:GetIsProRewardReceived(level)
    local basicTitleBg = self.basicTitleBg
    local SetActive = basicTitleBg.SetActive
    local ok
    if isBasicReceived then
        ok = isAdvReceived
    else
        ok = true
    end
    SetActive(basicTitleBg, ok)
end
