-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Lottery/LotteryMagicThirdView.txt

autoImport("LotteryMagicView")
LotteryMagicThirdView = class("LotteryMagicThirdView", LotteryMagicView)
LotteryMagicThirdView.ViewType = LotteryMagicView.ViewType

function LotteryMagicThirdView:UpdateLotteryType()
    self.lotteryType = LotteryType.MagicThird
end
