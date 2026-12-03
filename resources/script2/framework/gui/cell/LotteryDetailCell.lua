-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryDetailCell.txt

LotteryDetailCell = class("LotteryDetailCell", LotteryCell)

function LotteryDetailCell:FindObjs()
    LotteryDetailCell.super.FindObjs(self)
    self.rate = self:FindGO("Rate")
    if self.rate then
        self.rate = self.rate:GetComponent(UILabel)
    end
    self.dressLab = self:FindComponent("DressLab", UILabel)
end

function LotteryDetailCell:SetData(data)
    self.gameObject:SetActive(data ~= nil)
    if not data then
        self.data = data
        self:UpdateDressLab()
        return
    end
    LotteryDetailCell.super.SetData(self, data)
    self:UpdateMyselfInfo(data:GetItemData())
    if self.rate then
        self.rate.text = string.format(ZhString.Lottery_DetailRate, data:GetRate())
    end
    self.data = data
    self:UpdateDressLab()
end
