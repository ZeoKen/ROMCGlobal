-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/LotteryDollCell.txt

autoImport("LotteryBaseCell")
LotteryDollCell = class("LotteryDollCell", LotteryBaseCell)

function LotteryDollCell:SetData(data)
    LotteryDollCell.super.SetData(self, data)
    self.rateGO:SetActive(false)
end
