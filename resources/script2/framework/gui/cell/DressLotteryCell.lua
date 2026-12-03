-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DressLotteryCell.txt

autoImport("LotteryCell")
DressLotteryCell = class("DressLotteryCell", LotteryCell)

function DressLotteryCell:FindObjs()
    DressLotteryCell.super.FindObjs(self)
    self.dressFlag = self:FindComponent("DressFlag", UILabel)
    self.dressFlag.text = ZhString.Lottery_Dressing
end

function DressLotteryCell:UpdateDressFlag()

end

function DressLotteryCell:SetData(data)
    DressLotteryCell.super.SetData(self, data)
    if self.data then
        self:UpdateDressFlag()
        return
    else
        return
    end
end
