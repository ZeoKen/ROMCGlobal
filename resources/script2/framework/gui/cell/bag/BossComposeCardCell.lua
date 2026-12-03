-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/BossComposeCardCell.txt

autoImport("BagCardCell")
BossComposeCardCell = class("BossComposeCardCell", BagCardCell)

function BossComposeCardCell:Init()
    BossComposeCardCell.super.Init(self)
    self.probabilityGo = self:FindGO("probabilityBg")
    self.probabilityLabel = self:FindComponent("probability", UILabel)
end

function BossComposeCardCell:SetData(data)
    BossComposeCardCell.super.SetData(self, data)
    self:SetProbability()
end

function BossComposeCardCell:SetProbability()
    if self.data then
        self.probabilityGo:SetActive(true)
        local rate = self.data.RateShow or 0
        if BranchMgr.IsNOKR() and self.data.DisplayRate then
            rate = self.data.DisplayRate
        end
        self.probabilityLabel.text = string.format(ZhString.Lottery_DetailRate, rate)
    else
        self.probabilityGo:SetActive(false)
    end
end

function BossComposeCardCell:SetCardAlpha()
    self.widget.alpha = 1
end
