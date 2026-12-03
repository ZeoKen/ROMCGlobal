-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryMagicDetailCell.txt

autoImport("LotteryCell")
LotteryMagicDetailCell = class("LotteryMagicDetailCell", LotteryCell)

function LotteryMagicDetailCell:FindObjs()
    self.batchConfigField = GameConfig.Lottery
        and GameConfig.Lottery.BatchIcon
        and GameConfig.Lottery.BatchIcon.magicBatchIcon
        or "up"
    LotteryMagicDetailCell.super.FindObjs(self)
    self.rate = self:FindGO("Rate")
    if self.rate then
        self.rate = self.rate:GetComponent(UILabel)
    end
    self.fashionUnlock = self:FindGO("FashionUnlock")
    if self.fashionUnlock then
        self.fashionUnlock = self.fashionUnlock:GetComponent(UIMultiSprite)
    end
    if self.fashionUnlock then
        self:Hide(self.fashionUnlock)
    end
    self.magicLotteryRate = self:FindGO("ItemRate")
    if self.magicLotteryRate then
        self.magicLotteryRate = self.magicLotteryRate:GetComponent(UILabel)
    end
    self.dressLab = self:FindComponent("DressLab", UILabel)
end

function LotteryMagicDetailCell:SetData(data)
    self.gameObject:SetActive(data ~= nil)
    if data then
        LotteryMagicDetailCell.super.SetData(self, data)
    end
    self.data = data
    self:SetRate(self.rate)
    self:SetRate(self.magicLotteryRate)
    self:UpdateDressLab()
end

function LotteryMagicDetailCell:GetRateShowConfig()
    return GameConfig.Lottery.MagicLotteryRateShow
end

function LotteryMagicDetailCell:SetRate(lab)
    if not lab then
        return
    end
    if self.data then
        lab.text = self:GetRateShowConfig() == 1 and self.data:GetUIRate() or ""
    else
        lab.text = ""
    end
end
