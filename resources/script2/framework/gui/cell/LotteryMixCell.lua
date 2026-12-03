-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryMixCell.txt

autoImport("LotteryCell")
LotteryMixCell = class("LotteryMixCell", LotteryCell)

function LotteryMixCell:FindObjs()
    LotteryMixCell.super.FindObjs(self)
    self.rateLab = self:FindComponent("RateLab", UILabel)
    self.dressLab = self:FindComponent("DressLab", UILabel)
end

function LotteryMixCell:SetData(data)
    self.gameObject:SetActive(nil ~= data)
    if not data then
        self.data = data
        self:UpdateDressLab()
        return
    end
    LotteryMixCell.super.SetData(self, data)
    do
        local unget = AdventureDataProxy.Instance:IsFashionNeverDisplay(data.itemid, true)
        if not self.rateLab then
            self:UpdateMyselfInfo(data:GetItemData())
            self.data = data
            self:UpdateDressLab()
            return
        end
        if not ((FunctionLottery.Me())):MixLotteryRateShow() or not unget then
            self:Hide(self.rateLab)
        else
            self:Show(self.rateLab)
            self.rateLab.text = data:GetRate() .. "%"
        end
        self:UpdateMyselfInfo(data:GetItemData())
        self.data = data
        self:UpdateDressLab()
    end
end

function LotteryMixCell:UpdateGotFlag()
    if not self.gotFlag then
        return
    end
    self.gotFlag:SetActive(self.data
        and self.data.CheckGoodsGroupGot
        and self.data:CheckGoodsGroupGot()
        or false)
end
