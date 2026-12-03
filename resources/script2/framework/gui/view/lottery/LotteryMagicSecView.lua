-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Lottery/LotteryMagicSecView.txt

autoImport("LotteryMagicView")
LotteryMagicSecView = class("LotteryMagicSecView", LotteryMagicView)
LotteryMagicSecView.ViewType = LotteryMagicView.ViewType

function LotteryMagicSecView:UpdateLotteryType()
    self.lotteryType = LotteryType.MagicSec
end
